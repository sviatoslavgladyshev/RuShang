import 'dart:async';
import 'package:shop/services/api_service.dart';

// Helper to parse timestamps coming from API (ISO string, epoch, Firestore-like map)
DateTime? _parseTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
  if (value is Map<String, dynamic>) {
    final seconds = (value['_seconds'] ?? value['seconds']) as int?;
    final nanoseconds = (value['_nanoseconds'] ?? value['nanoseconds'] ?? 0) as int;
    if (seconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000 + (nanoseconds ~/ 1000000));
    }
    if (value.isEmpty) return null;
  }
  // Fallback: try dynamic .toDate() (covers Firestore Timestamp without importing its type)
  try {
    final dyn = value as dynamic;
    if (dyn != null && dyn.toDate is Function) {
      final dt = dyn.toDate();
      if (dt is DateTime) return dt;
    }
  } catch (_) {}
  return null;
}

/// Model for a chat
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
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      businessOwnerId: map['businessOwnerId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      userName: map['userName'] as String? ?? '',
      userImage: map['userImage'] as String?,
      lastMessage: map['lastMessage'] as String?,
      lastMessageAt: _parseTimestamp(map['lastMessageAt']),
      lastMessageSenderType: map['lastMessageSenderType'] as String?,
      unreadByUser: map['unreadByUser'] as int? ?? 0,
      unreadByBusiness: map['unreadByBusiness'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
    );
  }
}

/// Model for a message
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderType; // 'user' or 'business'
  final String content;
  final String messageType; // 'text', 'image', 'service_request', 'system'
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

/// Chat Service for messaging functionality
class ChatService {

  /// Create or get existing chat with a business
  /// If senderBusinessId is provided, this is a B2B chat
  static Future<ChatModel?> getOrCreateChat(String businessId, {String? senderBusinessId}) async {
    try {
      final body = <String, dynamic>{
        'businessId': businessId,
      };
      if (senderBusinessId != null) {
        body['senderBusinessId'] = senderBusinessId;
      }

      final response = await ApiService.post('/chats', body: body);

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return ChatModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error creating chat: $e');
      return null;
    }
  }

  /// Get all chats for the current user
  static Future<List<ChatModel>> getUserChats() async {
    try {
      final response = await ApiService.get('/chats', queryParams: {'type': 'user'});

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> chatsData = response['data'];
        return chatsData.map((data) {
          return ChatModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting user chats: $e');
      return [];
    }
  }

  /// Get all chats for business owner
  static Future<List<ChatModel>> getBusinessChats() async {
    try {
      final response = await ApiService.get('/chats', queryParams: {'type': 'business'});

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> chatsData = response['data'];
        return chatsData.map((data) {
          return ChatModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting business chats: $e');
      return [];
    }
  }

  /// Get B2B chats for a business
  static Future<List<ChatModel>> getB2BChats({String? businessId}) async {
    try {
      final queryParams = <String, String>{'type': 'b2b'};
      if (businessId != null) {
        queryParams['businessId'] = businessId;
      }

      final response = await ApiService.get('/chats', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> chatsData = response['data'];
        return chatsData.map((data) {
          return ChatModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting B2B chats: $e');
      return [];
    }
  }

  /// Get messages for a chat (polling stream backed by the API)
  static Stream<List<MessageModel>> getMessagesStream(String chatId, {int pollSeconds = 2}) async* {
    while (true) {
      try {
        final response = await ApiService.get('/chats/$chatId/messages');
        if (response['success'] == true && response['data'] != null) {
          final List<dynamic> messagesData = response['data'];
          yield messagesData.map((m) => MessageModel.fromMap(m as Map<String, dynamic>, m['id'] ?? '')).toList();
        } else {
          yield [];
        }
      } catch (e) {
        print('Error polling messages for $chatId: $e');
        yield [];
      }
      await Future.delayed(Duration(seconds: pollSeconds));
    }
  }

  /// Send a message
  static Future<MessageModel?> sendMessage(String chatId, String content, {String messageType = 'text'}) async {
    try {
      final response = await ApiService.post('/chats/$chatId/messages', body: {
        'content': content,
        'messageType': messageType,
      });

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return MessageModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error sending message: $e');
      return null;
    }
  }

  /// Mark messages as read
  static Future<bool> markAsRead(String chatId) async {
    try {
      final response = await ApiService.put('/chats/$chatId/read');
      return response['success'] == true;
    } catch (e) {
      print('Error marking as read: $e');
      return false;
    }
  }

  /// Archive a chat (DELETE /chats/:id)
  static Future<bool> archiveChat(String chatId) async {
    try {
      final resp = await ApiService.delete('/chats/$chatId');
      return resp['success'] == true;
    } catch (e) {
      print('Error archiving chat: $e');
      return false;
    }
  }

  /// Get unread message count
  static Future<int> getUnreadCount({String type = 'user'}) async {
    try {
      final response = await ApiService.get('/chats/unread-count', queryParams: {'type': type});
      if (response['success'] == true && response['data'] != null) {
        return response['data']['unreadCount'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  /// Get chats stream for real-time updates (polling via API)
  static Stream<List<ChatModel>> getChatsStream({String type = 'user', int pollSeconds = 3}) async* {
    while (true) {
      try {
        final response = await ApiService.get('/chats', queryParams: {'type': type});
        if (response['success'] == true && response['data'] != null) {
          final List<dynamic> chatsData = response['data'];
          yield chatsData.map((c) => ChatModel.fromMap(c as Map<String, dynamic>, c['id'] ?? '')).toList();
        } else {
          yield [];
        }
      } catch (e) {
        print('Error polling chats: $e');
        yield [];
      }
      await Future.delayed(Duration(seconds: pollSeconds));
    }
  }
}

