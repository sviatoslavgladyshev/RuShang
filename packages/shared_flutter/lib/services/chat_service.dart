import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:expandly/services/user_service.dart';

DateTime? _parseTimestamp(dynamic value) {
  return FirebaseBackendService.parseTimestamp(value);
}

class ChatModel {
  final String id;
  final String userId;
  final String businessId;
  final String businessOwnerId;
  final String businessName;
  final String? businessImage;
  final String userName;
  final String? userImage;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderType;
  final int unreadByUser;
  final int unreadByBusiness;
  final bool isActive;
  final DateTime createdAt;
  final String chatType;
  final String otherId;
  final String otherName;
  final String? otherImage;
  final bool isOtherBusiness;

  ChatModel({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.businessOwnerId,
    required this.businessName,
    this.businessImage,
    required this.userName,
    this.userImage,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSenderType,
    required this.unreadByUser,
    required this.unreadByBusiness,
    required this.isActive,
    required this.createdAt,
    required this.chatType,
    required this.otherId,
    required this.otherName,
    this.otherImage,
    required this.isOtherBusiness,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    final type =
        map['chatType'] as String? ?? map['type'] as String? ?? 'user_business';
    return ChatModel(
      id: id,
      userId: map['userId'] as String? ?? map['otherId'] as String? ?? '',
      businessId:
          map['businessId'] as String? ?? map['otherId'] as String? ?? '',
      businessOwnerId: map['businessOwnerId'] as String? ?? '',
      businessName:
          map['businessName'] as String? ?? map['otherName'] as String? ?? '',
      businessImage:
          map['businessImage'] as String? ?? map['otherImage'] as String?,
      userName: map['userName'] as String? ?? map['otherName'] as String? ?? '',
      userImage: map['userImage'] as String? ?? map['otherImage'] as String?,
      lastMessage: map['lastMessage'] as String?,
      lastMessageAt: _parseTimestamp(map['lastMessageAt']),
      lastMessageSenderType: map['lastMessageSenderType'] as String?,
      unreadByUser: map['unreadByUser'] as int? ?? 0,
      unreadByBusiness: map['unreadByBusiness'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
      chatType: type,
      otherId: map['otherId'] as String? ?? '',
      otherName: map['otherName'] as String? ?? '',
      otherImage: map['otherImage'] as String?,
      isOtherBusiness: map['isOtherBusiness'] as bool? ?? (type == 'b2b'),
    );
  }
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderType;
  final String content;
  final String messageType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderType,
    required this.content,
    required this.messageType,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      id: id,
      chatId: map['chatId'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      senderType: map['senderType'] as String? ?? 'user',
      content: map['content'] as String? ?? '',
      messageType: map['messageType'] as String? ?? 'text',
      isRead: map['isRead'] as bool? ?? false,
      readAt: _parseTimestamp(map['readAt']),
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
    );
  }
}

class ChatService {
  static Future<ChatModel?> getOrCreateChat(
    String businessId, {
    String? senderBusinessId,
  }) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return null;

    if (senderBusinessId != null && senderBusinessId.isNotEmpty) {
      return _getOrCreateB2BChat(
        currentUserId: currentUserId,
        senderBusinessId: senderBusinessId,
        targetBusinessId: businessId,
      );
    }

    return _getOrCreateUserBusinessChat(
      currentUserId: currentUserId,
      businessId: businessId,
    );
  }

  static Future<ChatModel?> _getOrCreateUserBusinessChat({
    required String currentUserId,
    required String businessId,
  }) async {
    final existingSnapshot = await FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .get();

    for (final doc in existingSnapshot.docs) {
      final data = doc.data();
      if (data['type'] == 'user_business' && data['businessId'] == businessId) {
        return _mapChatForCurrentUser(data, doc.id, currentUserId);
      }
    }

    final business = await BusinessService.getBusinessById(businessId);
    if (business?.id == null) return null;

    final userData = await UserService.getUserData();
    final userName = userData?['firstName'] as String? ??
        FirebaseBackendService.auth.currentUser?.displayName ??
        'User';

    final doc = FirebaseBackendService.chats.doc();
    final payload = <String, dynamic>{
      'type': 'user_business',
      'userId': currentUserId,
      'userName': userName,
      'userImage': userData?['profileImageUrl'],
      'businessId': business!.id,
      'businessName': business.title,
      'businessImage': business.image,
      'businessOwnerId': business.ownerId,
      'unreadByUser': 0,
      'unreadByBusiness': 0,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return _mapChatForCurrentUser(
      {
        ...payload,
        'createdAt': DateTime.now().toIso8601String(),
      },
      doc.id,
      currentUserId,
    );
  }

  static Future<ChatModel?> _getOrCreateB2BChat({
    required String currentUserId,
    required String senderBusinessId,
    required String targetBusinessId,
  }) async {
    final senderBusiness =
        await BusinessService.getBusinessById(senderBusinessId);
    final targetBusiness =
        await BusinessService.getBusinessById(targetBusinessId);
    if (senderBusiness?.id == null || targetBusiness?.id == null) return null;
    if (senderBusiness!.ownerId != null &&
        senderBusiness.ownerId != currentUserId) {
      return null;
    }
    final resolvedTargetBusiness = targetBusiness!;

    final businessPair =
        _buildBusinessPair(senderBusiness.id!, resolvedTargetBusiness.id!);
    final existingSnapshot = await FirebaseBackendService.chats
        .where('businessPair', isEqualTo: businessPair)
        .get();

    for (final doc in existingSnapshot.docs) {
      final data = doc.data();
      if (data['type'] == 'b2b') {
        return _mapChatForCurrentUser(data, doc.id, currentUserId);
      }
    }

    final doc = FirebaseBackendService.chats.doc();
    final payload = <String, dynamic>{
      'type': 'b2b',
      'businessPair': businessPair,
      'senderBusinessId': senderBusiness.id,
      'senderBusinessName': senderBusiness.title,
      'senderBusinessImage': senderBusiness.image,
      'senderBusinessOwnerId': senderBusiness.ownerId,
      'targetBusinessId': resolvedTargetBusiness.id,
      'targetBusinessName': resolvedTargetBusiness.title,
      'targetBusinessImage': resolvedTargetBusiness.image,
      'targetBusinessOwnerId': resolvedTargetBusiness.ownerId,
      'unreadBySenderBusiness': 0,
      'unreadByTargetBusiness': 0,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return _mapChatForCurrentUser(
      {
        ...payload,
        'createdAt': DateTime.now().toIso8601String(),
      },
      doc.id,
      currentUserId,
    );
  }

  static Future<List<ChatModel>> getUserChats() async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final snapshot = await FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .get();

    return _sortChats(
      snapshot.docs
          .where((doc) => doc.data()['type'] == 'user_business')
          .where((doc) => doc.data()['isActive'] != false)
          .map((doc) =>
              _mapChatForCurrentUser(doc.data(), doc.id, currentUserId))
          .whereType<ChatModel>()
          .toList(),
    );
  }

  static Future<List<ChatModel>> getBusinessChats() async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final userBusiness = await FirebaseBackendService.chats
        .where('businessOwnerId', isEqualTo: currentUserId)
        .get();
    final outgoingB2B = await FirebaseBackendService.chats
        .where('senderBusinessOwnerId', isEqualTo: currentUserId)
        .get();
    final incomingB2B = await FirebaseBackendService.chats
        .where('targetBusinessOwnerId', isEqualTo: currentUserId)
        .get();

    final merged = <String, ChatModel>{};
    for (final snapshot in [userBusiness, outgoingB2B, incomingB2B]) {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['isActive'] == false) continue;
        final chat = _mapChatForCurrentUser(data, doc.id, currentUserId);
        if (chat != null) {
          merged[chat.id] = chat;
        }
      }
    }

    return _sortChats(merged.values.toList());
  }

  static Future<List<ChatModel>> getB2BChats({String? businessId}) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final chats = await getBusinessChats();
    return chats.where((chat) {
      if (chat.chatType != 'b2b') return false;
      if (businessId == null || businessId.isEmpty) return true;
      return chat.otherId == businessId || chat.businessId == businessId;
    }).toList();
  }

  static Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return FirebaseBackendService.messagesForChat(chatId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  static Future<MessageModel?> sendMessage(
    String chatId,
    String content, {
    String messageType = 'text',
  }) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    final trimmed = content.trim();
    if (currentUserId == null || trimmed.isEmpty) return null;

    final chatDoc = await FirebaseBackendService.chats.doc(chatId).get();
    if (!chatDoc.exists || chatDoc.data() == null) return null;

    final chatData = chatDoc.data()!;
    final senderType = _senderTypeForChat(chatData, currentUserId);
    final messageDoc = FirebaseBackendService.messagesForChat(chatId).doc();
    final messagePayload = <String, dynamic>{
      'chatId': chatId,
      'senderId': currentUserId,
      'senderType': senderType,
      'content': trimmed,
      'messageType': messageType,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final chatPayload = <String, dynamic>{
      'lastMessage': trimmed,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageSenderId': currentUserId,
      'lastMessageSenderType': senderType,
      'updatedAt': FieldValue.serverTimestamp(),
      'isActive': true,
    };

    if (chatData['type'] == 'b2b') {
      final isSenderBusiness =
          chatData['senderBusinessOwnerId'] == currentUserId;
      chatPayload[isSenderBusiness
          ? 'unreadByTargetBusiness'
          : 'unreadBySenderBusiness'] = FieldValue.increment(1);
      chatPayload[isSenderBusiness
          ? 'unreadBySenderBusiness'
          : 'unreadByTargetBusiness'] = 0;
    } else if (senderType == 'business') {
      chatPayload['unreadByUser'] = FieldValue.increment(1);
      chatPayload['unreadByBusiness'] = 0;
    } else {
      chatPayload['unreadByBusiness'] = FieldValue.increment(1);
      chatPayload['unreadByUser'] = 0;
    }

    final batch = FirebaseBackendService.firestore.batch();
    batch.set(messageDoc, messagePayload);
    batch.set(
      FirebaseBackendService.chats.doc(chatId),
      chatPayload,
      SetOptions(merge: true),
    );
    await batch.commit();

    return MessageModel.fromMap(
      {
        ...messagePayload,
        'createdAt': DateTime.now().toIso8601String(),
      },
      messageDoc.id,
    );
  }

  static Future<bool> markAsRead(String chatId) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return false;

    final chatDoc = await FirebaseBackendService.chats.doc(chatId).get();
    if (!chatDoc.exists || chatDoc.data() == null) return false;

    final chatData = chatDoc.data()!;
    final unreadMessages = await FirebaseBackendService.messagesForChat(chatId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = FirebaseBackendService.firestore.batch();
    for (final doc in unreadMessages.docs) {
      final data = doc.data();
      if (data['senderId'] == currentUserId) continue;
      batch.set(
        doc.reference,
        {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    if (chatData['type'] == 'b2b') {
      final isSenderBusiness =
          chatData['senderBusinessOwnerId'] == currentUserId;
      batch.set(
        chatDoc.reference,
        {
          isSenderBusiness
              ? 'unreadBySenderBusiness'
              : 'unreadByTargetBusiness': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } else {
      final isBusiness = chatData['businessOwnerId'] == currentUserId;
      batch.set(
        chatDoc.reference,
        {
          isBusiness ? 'unreadByBusiness' : 'unreadByUser': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();
    return true;
  }

  static Future<bool> archiveChat(String chatId) async {
    await FirebaseBackendService.chats.doc(chatId).set(
      {
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<int> getUnreadCount({String type = 'user'}) async {
    final chats =
        type == 'business' ? await getBusinessChats() : await getUserChats();

    return chats.fold<int>(
      0,
      (total, chat) =>
          total +
          (type == 'business' ? chat.unreadByBusiness : chat.unreadByUser),
    );
  }

  static Stream<List<ChatModel>> getChatsStream({
    String type = 'user',
    int pollSeconds = 3,
  }) async* {
    while (true) {
      yield type == 'business'
          ? await getBusinessChats()
          : await getUserChats();
      await Future.delayed(Duration(seconds: pollSeconds));
    }
  }

  static ChatModel? _mapChatForCurrentUser(
    Map<String, dynamic> data,
    String id,
    String currentUserId,
  ) {
    final type = data['type'] as String? ?? 'user_business';
    if (type == 'b2b') {
      final isSenderBusiness = data['senderBusinessOwnerId'] == currentUserId;
      final otherId = (isSenderBusiness
              ? data['targetBusinessId']
              : data['senderBusinessId']) as String? ??
          '';
      final otherName = (isSenderBusiness
              ? data['targetBusinessName']
              : data['senderBusinessName']) as String? ??
          'Business';
      final otherImage = (isSenderBusiness
          ? data['targetBusinessImage']
          : data['senderBusinessImage']) as String?;
      final unreadByBusiness = isSenderBusiness
          ? data['unreadBySenderBusiness'] as int? ?? 0
          : data['unreadByTargetBusiness'] as int? ?? 0;

      return ChatModel(
        id: id,
        userId: otherId,
        businessId: otherId,
        businessOwnerId: (isSenderBusiness
                ? data['targetBusinessOwnerId']
                : data['senderBusinessOwnerId']) as String? ??
            '',
        businessName: otherName,
        businessImage: otherImage,
        userName: otherName,
        userImage: otherImage,
        lastMessage: data['lastMessage'] as String?,
        lastMessageAt: _parseTimestamp(data['lastMessageAt']),
        lastMessageSenderType: data['lastMessageSenderType'] as String?,
        unreadByUser: 0,
        unreadByBusiness: unreadByBusiness,
        isActive: data['isActive'] as bool? ?? true,
        createdAt: _parseTimestamp(data['createdAt']) ?? DateTime.now(),
        chatType: type,
        otherId: otherId,
        otherName: otherName,
        otherImage: otherImage,
        isOtherBusiness: true,
      );
    }

    final isBusinessView = data['businessOwnerId'] == currentUserId;
    final otherId =
        (isBusinessView ? data['userId'] : data['businessId']) as String? ?? '';
    final otherName =
        (isBusinessView ? data['userName'] : data['businessName']) as String? ??
            (isBusinessView ? 'User' : 'Business');
    final otherImage =
        (isBusinessView ? data['userImage'] : data['businessImage']) as String?;

    return ChatModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      businessId: data['businessId'] as String? ?? '',
      businessOwnerId: data['businessOwnerId'] as String? ?? '',
      businessName: data['businessName'] as String? ?? '',
      businessImage: data['businessImage'] as String?,
      userName: data['userName'] as String? ?? '',
      userImage: data['userImage'] as String?,
      lastMessage: data['lastMessage'] as String?,
      lastMessageAt: _parseTimestamp(data['lastMessageAt']),
      lastMessageSenderType: data['lastMessageSenderType'] as String?,
      unreadByUser: data['unreadByUser'] as int? ?? 0,
      unreadByBusiness: data['unreadByBusiness'] as int? ?? 0,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: _parseTimestamp(data['createdAt']) ?? DateTime.now(),
      chatType: type,
      otherId: otherId,
      otherName: otherName,
      otherImage: otherImage,
      isOtherBusiness: !isBusinessView,
    );
  }

  static List<ChatModel> _sortChats(List<ChatModel> chats) {
    chats.sort((a, b) {
      final left = a.lastMessageAt ?? a.createdAt;
      final right = b.lastMessageAt ?? b.createdAt;
      return right.compareTo(left);
    });
    return chats;
  }

  static String _buildBusinessPair(
      String firstBusinessId, String secondBusinessId) {
    final values = [firstBusinessId, secondBusinessId]..sort();
    return values.join('_');
  }

  static String _senderTypeForChat(
      Map<String, dynamic> chatData, String currentUserId) {
    if (chatData['type'] == 'b2b') {
      return 'business';
    }
    if (chatData['businessOwnerId'] == currentUserId) {
      return 'business';
    }
    return 'user';
  }
}
