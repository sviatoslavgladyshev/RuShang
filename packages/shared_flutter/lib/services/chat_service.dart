import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:expandly/services/user_service.dart';

DateTime? _parseTimestamp(dynamic value) {
  return FirebaseBackendService.parseTimestamp(value);
}

class ChatModel {
  const ChatModel({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.businessOwnerId,
    required this.businessName,
    this.businessImage,
    required this.userName,
    this.userImage,
    this.latestMessage,
    this.latestMessageAt,
    this.latestSenderId,
    required this.unreadByUser,
    required this.unreadByBusiness,
    required this.isActive,
    required this.createdAt,
    required this.otherId,
    required this.otherName,
    this.otherImage,
    required this.isOtherBusiness,
  });

  final String id;
  final String userId;
  final String businessId;
  final String businessOwnerId;
  final String businessName;
  final String? businessImage;
  final String userName;
  final String? userImage;
  final String? latestMessage;
  final DateTime? latestMessageAt;
  final String? latestSenderId;
  final int unreadByUser;
  final int unreadByBusiness;
  final bool isActive;
  final DateTime createdAt;
  final String otherId;
  final String otherName;
  final String? otherImage;
  final bool isOtherBusiness;

  String? get lastMessage => latestMessage;
  DateTime? get lastMessageAt => latestMessageAt;
  String? get lastMessageSenderType => null;
  String get chatType => 'user_business';

  factory ChatModel.fromMap(
    Map<String, dynamic> map,
    String id, {
    String? currentUserId,
  }) {
    final viewerId = currentUserId ?? FirebaseBackendService.currentUserId;
    final isBusinessView = map['businessOwnerId'] == viewerId;
    final otherId =
        (isBusinessView ? map['userId'] : map['businessId']) as String? ?? '';
    final otherName =
        (isBusinessView ? map['userName'] : map['businessName']) as String? ??
            '';
    final otherImage =
        (isBusinessView ? map['userImage'] : map['businessImage']) as String?;

    return ChatModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      businessOwnerId: map['businessOwnerId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      userName: map['userName'] as String? ?? '',
      userImage: map['userImage'] as String?,
      latestMessage:
          map['latestMessage'] as String? ?? map['lastMessage'] as String?,
      latestMessageAt: _parseTimestamp(
        map['latestMessageAt'] ?? map['lastMessageAt'],
      ),
      latestSenderId: map['latestSenderId'] as String? ??
          map['lastMessageSenderId'] as String?,
      unreadByUser: (map['unreadByUser'] as num?)?.toInt() ?? 0,
      unreadByBusiness: (map['unreadByBusiness'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
      otherId: otherId,
      otherName: otherName,
      otherImage: otherImage,
      isOtherBusiness: !isBusinessView,
    );
  }
}

class MessageModel {
  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.read,
    required this.timestamp,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final bool read;
  final DateTime timestamp;

  String get content => text;
  bool get isRead => read;
  DateTime get createdAt => timestamp;
  String get senderType => 'user';
  String get messageType => 'text';
  DateTime? get readAt => null;

  factory MessageModel.fromMap(
    Map<String, dynamic> map,
    String id, {
    required String chatId,
  }) {
    return MessageModel(
      id: id,
      chatId: chatId,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? map['content'] as String? ?? '',
      read: map['read'] as bool? ?? map['isRead'] as bool? ?? false,
      timestamp: _parseTimestamp(map['timestamp'] ?? map['createdAt']) ??
          DateTime.now(),
    );
  }
}

class ChatService {
  static String buildChatId({
    required String userId,
    required String businessId,
  }) {
    return '${userId}_$businessId';
  }

  static Future<ChatModel?> getOrCreateChat(
    String businessId, {
    String? senderBusinessId,
  }) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null || businessId.isEmpty) return null;

    final business = await BusinessService.getBusinessById(businessId);
    if (business?.id == null) return null;
    final resolvedBusiness = business!;

    final userData = await UserService.getUserData();
    final userName =
        (userData?['businessName'] as String?)?.trim().isNotEmpty == true
            ? userData!['businessName'] as String
            : (userData?['firstName'] as String?)?.trim().isNotEmpty == true
                ? userData!['firstName'] as String
                : FirebaseBackendService.auth.currentUser?.displayName ?? '';
    final userImage = userData?['profileImageUrl'] as String?;
    final chatId = buildChatId(
      userId: currentUserId,
      businessId: resolvedBusiness.id!,
    );
    final chatRef = FirebaseBackendService.chats.doc(chatId);
    final snapshot = await chatRef.get();

    final payload = <String, dynamic>{
      'userId': currentUserId,
      'businessId': resolvedBusiness.id,
      'businessOwnerId': resolvedBusiness.ownerId,
      'businessName': resolvedBusiness.title,
      'businessImage': resolvedBusiness.image,
      'userName': userName,
      'userImage': userImage,
      'unreadByUser': snapshot.data()?['unreadByUser'] ?? 0,
      'unreadByBusiness': snapshot.data()?['unreadByBusiness'] ?? 0,
      'isActive': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    if (!snapshot.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await chatRef.set(payload, SetOptions(merge: true));

    return ChatModel.fromMap(
      {
        ...(snapshot.data() ?? const <String, dynamic>{}),
        ...payload,
        'createdAt':
            snapshot.data()?['createdAt'] ?? DateTime.now().toIso8601String(),
      },
      chatId,
      currentUserId: currentUserId,
    );
  }

  static Future<List<ChatModel>> getUserChats() async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final snapshot = await FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .get();
    return _sortChats(_mapChatDocs(snapshot.docs, currentUserId));
  }

  static Future<List<ChatModel>> getBusinessChats() async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final ownedBusinessChats = await FirebaseBackendService.chats
        .where('businessOwnerId', isEqualTo: currentUserId)
        .get();
    final outgoingChats = await FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .get();

    final merged = <String, ChatModel>{};
    for (final chat in [
      ..._mapChatDocs(ownedBusinessChats.docs, currentUserId),
      ..._mapChatDocs(outgoingChats.docs, currentUserId),
    ]) {
      merged[chat.id] = chat;
    }
    return _sortChats(merged.values.toList());
  }

  static Future<List<ChatModel>> getB2BChats({String? businessId}) async {
    return getBusinessChats();
  }

  static Stream<List<ChatModel>> getChatsStream({
    String type = 'user',
    int pollSeconds = 3,
  }) {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return const Stream.empty();

    if (type == 'business') {
      return _businessChatsStream(currentUserId);
    }

    return FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) => _sortChats(_mapChatDocs(
              snapshot.docs,
              currentUserId,
            )));
  }

  static Stream<List<ChatModel>> _businessChatsStream(String currentUserId) {
    final controller = StreamController<List<ChatModel>>.broadcast();
    QuerySnapshot<Map<String, dynamic>>? ownedSnapshot;
    QuerySnapshot<Map<String, dynamic>>? outgoingSnapshot;

    void emit() {
      if (ownedSnapshot == null || outgoingSnapshot == null) return;
      final merged = <String, ChatModel>{};
      for (final chat in [
        ..._mapChatDocs(ownedSnapshot!.docs, currentUserId),
        ..._mapChatDocs(outgoingSnapshot!.docs, currentUserId),
      ]) {
        merged[chat.id] = chat;
      }
      if (!controller.isClosed) {
        controller.add(_sortChats(merged.values.toList()));
      }
    }

    final ownedSubscription = FirebaseBackendService.chats
        .where('businessOwnerId', isEqualTo: currentUserId)
        .snapshots()
        .listen((snapshot) {
      ownedSnapshot = snapshot;
      emit();
    }, onError: controller.addError);

    final outgoingSubscription = FirebaseBackendService.chats
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .listen((snapshot) {
      outgoingSnapshot = snapshot;
      emit();
    }, onError: controller.addError);

    controller.onCancel = () async {
      await ownedSubscription.cancel();
      await outgoingSubscription.cancel();
    };

    return controller.stream;
  }

  static Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return FirebaseBackendService.messagesForChat(chatId)
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(
                  doc.data(),
                  doc.id,
                  chatId: chatId,
                ))
            .toList());
  }

  static Future<MessageModel?> sendMessage(
    String chatId,
    String content, {
    String messageType = 'text',
    String? notificationTitle,
    String? notificationBody,
  }) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    final trimmed = content.trim();
    if (currentUserId == null || trimmed.isEmpty) return null;

    final chatRef = FirebaseBackendService.chats.doc(chatId);
    final chatSnapshot = await chatRef.get();
    if (!chatSnapshot.exists || chatSnapshot.data() == null) return null;

    final chatData = chatSnapshot.data()!;
    final messageRef = FirebaseBackendService.messagesForChat(chatId).doc();
    final timestamp = FieldValue.serverTimestamp();
    final isBusinessSender = chatData['businessOwnerId'] == currentUserId;
    final recipientId =
        isBusinessSender ? chatData['userId'] : chatData['businessOwnerId'];

    final messagePayload = <String, dynamic>{
      'senderId': currentUserId,
      'text': trimmed,
      'timestamp': timestamp,
      'read': false,
    };
    final chatPayload = <String, dynamic>{
      'latestMessage': trimmed,
      'latestMessageAt': timestamp,
      'latestSenderId': currentUserId,
      'updatedAt': timestamp,
      'isActive': true,
      if (isBusinessSender)
        'unreadByUser': FieldValue.increment(1)
      else
        'unreadByBusiness': FieldValue.increment(1),
      if (isBusinessSender) 'unreadByBusiness': 0 else 'unreadByUser': 0,
    };

    final batch = FirebaseBackendService.firestore.batch();
    batch.set(messageRef, messagePayload);
    batch.set(chatRef, chatPayload, SetOptions(merge: true));
    await batch.commit();

    if (recipientId is String &&
        recipientId.isNotEmpty &&
        notificationTitle != null &&
        notificationBody != null) {
      unawaited(_sendChatNotification(
        recipientId: recipientId,
        chatId: chatId,
        messageId: messageRef.id,
        senderId: currentUserId,
        title: notificationTitle,
        body: notificationBody,
      ).catchError((_) {}));
    }

    return MessageModel(
      id: messageRef.id,
      chatId: chatId,
      senderId: currentUserId,
      text: trimmed,
      read: false,
      timestamp: DateTime.now(),
    );
  }

  static Future<bool> markAsRead(String chatId) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return false;

    final chatRef = FirebaseBackendService.chats.doc(chatId);
    final chatSnapshot = await chatRef.get();
    if (!chatSnapshot.exists || chatSnapshot.data() == null) return false;
    final chatData = chatSnapshot.data()!;
    final isBusinessReader = chatData['businessOwnerId'] == currentUserId;

    final unreadMessages = await FirebaseBackendService.messagesForChat(chatId)
        .where('read', isEqualTo: false)
        .get();

    final batch = FirebaseBackendService.firestore.batch();
    for (final doc in unreadMessages.docs) {
      if (doc.data()['senderId'] == currentUserId) continue;
      batch.set(
        doc.reference,
        {'read': true},
        SetOptions(merge: true),
      );
    }

    batch.set(
      chatRef,
      {
        if (isBusinessReader) 'unreadByBusiness': 0 else 'unreadByUser': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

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

  static Future<void> _sendChatNotification({
    required String recipientId,
    required String chatId,
    required String messageId,
    required String senderId,
    required String title,
    required String body,
  }) async {
    final requestBody = {
      'recipientId': recipientId,
      'chatId': chatId,
      'messageId': messageId,
      'senderId': senderId,
      'title': title,
      'body': body,
    };

    if (ProductContext.isBusinessApp) {
      await BackendApiService.postBusiness(
        '/business/notifications/chat-message',
        body: requestBody,
      );
    } else {
      await BackendApiService.postClient(
        '/client/notifications/chat-message',
        body: requestBody,
      );
    }
  }

  static List<ChatModel> _mapChatDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String currentUserId,
  ) {
    return docs
        .where((doc) => doc.data()['isActive'] != false)
        .map((doc) => ChatModel.fromMap(
              doc.data(),
              doc.id,
              currentUserId: currentUserId,
            ))
        .toList();
  }

  static List<ChatModel> _sortChats(List<ChatModel> chats) {
    chats.sort((a, b) {
      final left = a.latestMessageAt ?? a.createdAt;
      final right = b.latestMessageAt ?? b.createdAt;
      return right.compareTo(left);
    });
    return chats;
  }
}
