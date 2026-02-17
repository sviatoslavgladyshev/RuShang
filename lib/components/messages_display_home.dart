import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/messages/views/chat_screen.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/components/online_status_indicator.dart';
import 'package:shop/services/presence_service.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/translation_service.dart';
import 'package:shop/services/chat_service.dart';

class MessagesDisplayHome extends StatefulWidget {
  const MessagesDisplayHome({super.key});

  @override
  State<MessagesDisplayHome> createState() => _MessagesDisplayHomeState();
}

class _MessagesDisplayHomeState extends State<MessagesDisplayHome> {
  final Map<String, String> _translatedMessages = {};
  final Map<String, String> _messageSourceLang = {};
  List<dynamic>? _lastChats;
  String? _lastLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocale = Localizations.localeOf(context).languageCode;
    // If locale changed, clear translations and retranslate
    if (_lastLocale != null && _lastLocale != currentLocale) {
      _translatedMessages.clear();
      _messageSourceLang.clear();
      if (_lastChats != null) {
        _translateChats(_lastChats!);
      }
    }
    _lastLocale = currentLocale;
  }

  Stream<QuerySnapshot> _getChatsStream() {
    if (_currentUserId == null) {
      return const Stream.empty();
    }

    final isBusiness = AccountTypeManager.isBusiness();
    if (isBusiness) {
      // Business user - get chats where they are the business owner
      return _firestore
          .collection('chats')
          .where('businessOwnerId', isEqualTo: _currentUserId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastMessageAt', descending: true)
          .limit(5)
          .snapshots();
    } else {
      // Individual user - get chats where they are the user
      return _firestore
          .collection('chats')
          .where('userId', isEqualTo: _currentUserId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastMessageAt', descending: true)
          .limit(5)
          .snapshots();
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  bool get isBusiness => AccountTypeManager.isBusiness();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_currentUserId == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<List<ChatModel>>(
      future: AccountTypeManager.isBusiness() ? ChatService.getBusinessChats() : ChatService.getUserChats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        final chats = snapshot.data ?? [];

        // Convert ChatModel to map for existing UI code
        final mapped = chats.map((c) => {
          'id': c.id,
          'userName': c.userName,
          'businessName': c.businessName,
          'userImage': c.userImage,
          'businessImage': c.businessImage,
          'userId': c.userId,
          'businessId': c.businessId,
          'lastMessage': c.lastMessage,
          'lastMessageAt': c.lastMessageAt?.toIso8601String(),
          'unreadByBusiness': c.unreadByBusiness,
          'unreadByUser': c.unreadByUser,
        }).toList();

        // Use sample data for UI testing if no real chats
        final displayChats = mapped.isEmpty ? _getSampleChats() : mapped;

        if (displayChats.isEmpty) {
          return const SizedBox.shrink();
        }

        // Translate messages only (names are NOT translated) - trigger immediately
        // Check if chats have changed to retranslate
        final chatsChanged = _lastChats == null || 
            _lastChats!.length != displayChats.length ||
            !_areChatsEqual(_lastChats!, displayChats);
        
        if (chatsChanged) {
          _lastChats = displayChats;
          _translateChats(displayChats);
  }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Card(
            color: isDark ? Theme.of(context).cardColor : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadious),
              side: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
                width: 1.0,
              ),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayChats.length > 5 ? 5 : displayChats.length,
              itemBuilder: (context, index) {
                final chat = displayChats[index] as Map<String, dynamic>;
                final chatId = chat['id'] as String? ?? 'sample_$index';

                // Get the other party's info (names are NOT translated)
                final String otherName = isBusiness
                    ? (chat['userName'] ?? 'User')
                    : (chat['businessName'] ?? 'Business');
                final String? otherImage =
                    isBusiness ? chat['userImage'] : chat['businessImage'];
                final String otherId = isBusiness ? chat['userId'] : chat['businessId'];
                final String chatKey = chatId;

                final String originalMessage = chat['lastMessage'] ?? '';
                // Translate message
                final String lastMessage = _translatedMessages[chatKey] ?? originalMessage;
                final String? sourceLang = _messageSourceLang[chatKey];
                final Timestamp? lastMessageAt = chat['lastMessageAt'] is Timestamp
                    ? chat['lastMessageAt'] as Timestamp
                    : chat['lastMessageAt'] != null
                        ? Timestamp.fromDate(DateTime.parse(chat['lastMessageAt']))
                        : null;
                final int unreadCount = isBusiness
                    ? (chat['unreadByBusiness'] ?? 0)
                    : (chat['unreadByUser'] ?? 0);

                return Column(
                  children: [
                    InkWell(
                      onTap: () {
                        // Navigate to chat screen instead of showing detail modal
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: chatId,
                              otherName: otherName,
                              otherImage: otherImage,
                              otherId: otherId,
                              isBusiness: !isBusiness, // If current user is business, other is user; if current user is user, other is business
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding,
                          vertical: defaultPadding,
                        ),
                        child: Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: otherImage != null && otherImage.isNotEmpty
                                  ? CachedNetworkImageProvider(otherImage)
                                  : null,
                              child: otherImage == null || otherImage.isEmpty
                                  ? Text(
                                      otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: chatId.startsWith('sample_')
                                  ? OnlineStatusIndicator.fromStatus(
                                      status: OnlineStatus(isOnline: true, lastSeenAt: DateTime.now()),
                                      size: 12,
                                    )
                                  : (isBusiness
                                      ? StreamingUserOnlineStatus(userId: otherId, size: 12)
                                      : StreamingBusinessOnlineStatus(businessId: otherId, size: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      otherName,
                                      style: TextStyle(
                                        fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                                        fontSize: 14,
                                        color: Theme.of(context).textTheme.bodyLarge?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (lastMessageAt != null)
                                    Text(
                                      _formatTime(lastMessageAt.toDate()),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontSize: 11,
                                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                                          ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (sourceLang != null && sourceLang != Localizations.localeOf(context).languageCode) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).brightness == Brightness.dark
                                            ? Colors.grey[800]
                                            : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        sourceLang.toUpperCase(),
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              fontSize: 10,
                                              color: Theme.of(context).textTheme.bodySmall?.color,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Expanded(
                                    child: Text(
                                      lastMessage.isNotEmpty ? lastMessage : 'No messages yet',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontSize: 12,
                                            color: unreadCount > 0 
                                                ? Theme.of(context).textTheme.bodyLarge?.color
                                                : Theme.of(context).textTheme.bodySmall?.color,
                                            fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (unreadCount > 0) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: primaryColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '$unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                      ),
                    ),
                    if (index < (displayChats.length > 5 ? 5 : displayChats.length) - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: Divider(
                          height: 1,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[700]
                              : Colors.grey[200],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _translateChats(List<dynamic> chats) async {
    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;
    
    // Translate all messages, even if target is English (in case source is different)
    final List<Future<void>> translationFutures = [];

    for (final chat in chats) {
      final chatData = chat is DocumentSnapshot
          ? chat.data() as Map<String, dynamic>
          : chat as Map<String, dynamic>;
      final chatId = chat is DocumentSnapshot
          ? chat.id
          : chatData['id'] as String? ?? 'sample_${chats.indexOf(chat)}';

      // Translate message
      final originalMessage = chatData['lastMessage'] ?? '';
      if (originalMessage.isEmpty) continue;
      
      // Skip if already translated
      if (_translatedMessages.containsKey(chatId)) continue;
      
      // Add translation future
      translationFutures.add(_translateSingleMessage(chatId, originalMessage, targetLanguage));
    }
    
    // Wait for all translations to complete
    await Future.wait(translationFutures);
  }

  Future<void> _translateSingleMessage(String chatId, String originalMessage, String targetLanguage) async {
    try {
      final sourceLang = TranslationService.detectSourceLanguage(originalMessage);
      
      // If source language matches target, no translation needed
      if (sourceLang == targetLanguage) {
        if (mounted) {
          setState(() {
            _translatedMessages[chatId] = originalMessage;
            _messageSourceLang[chatId] = sourceLang;
          });
        }
        return;
      }
      
      final translated = await TranslationService.translateSimple(
        originalMessage,
        sourceLang,
        targetLanguage,
      );
      
      if (mounted) {
        setState(() {
          _translatedMessages[chatId] = translated;
          _messageSourceLang[chatId] = sourceLang;
        });
      }
    } catch (e) {
      // If translation fails, use original text
      if (mounted) {
        setState(() {
          _translatedMessages[chatId] = originalMessage;
        });
      }
    }
  }

  bool _areChatsEqual(List<dynamic> chats1, List<dynamic> chats2) {
    if (chats1.length != chats2.length) return false;
    for (int i = 0; i < chats1.length; i++) {
      final id1 = chats1[i] is DocumentSnapshot
          ? (chats1[i] as DocumentSnapshot).id
          : (chats1[i] as Map<String, dynamic>)['id'] as String?;
      final id2 = chats2[i] is DocumentSnapshot
          ? (chats2[i] as DocumentSnapshot).id
          : (chats2[i] as Map<String, dynamic>)['id'] as String?;
      if (id1 != id2) return false;
    }
    return true;
  }

  void _showMessageDetail(
    BuildContext context, {
    required Map<String, dynamic> chat,
    required String chatId,
    required String otherName,
    required String? otherImage,
    required String otherId,
    required String lastMessage,
    required String translatedMessage,
    required Timestamp? lastMessageAt,
    required int unreadCount,
    required String? sourceLang,
  }) {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: otherImage != null && otherImage.isNotEmpty
                            ? CachedNetworkImageProvider(otherImage)
                            : null,
                        child: otherImage == null || otherImage.isEmpty
                            ? Text(
                                otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      if (!chatId.startsWith('sample_'))
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: isBusiness
                              ? StreamingUserOnlineStatus(userId: otherId, size: 14)
                              : StreamingBusinessOnlineStatus(businessId: otherId, size: 14),
                        ),
                    ],
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          otherName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (lastMessageAt != null)
                          Text(
                            _formatTime(lastMessageAt.toDate()),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        if (sourceLang != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${l10n.originalMessage} (${sourceLang.toUpperCase()})',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[700],
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!chatId.startsWith('sample_'))
                    IconButton(
                      icon: const Icon(Icons.chat),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: chatId,
                              otherName: otherName,
                              otherImage: otherImage,
                              otherId: otherId,
                              isBusiness: !isBusiness, // If current user is business, other is user; if current user is user, other is business
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const Divider(),
            // Message content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(
                        l10n.lastMessage,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                      ),
                    const SizedBox(height: defaultPadding / 2),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        translatedMessage.isNotEmpty ? translatedMessage : l10n.noMessagesYet,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (translatedMessage != lastMessage && lastMessage.isNotEmpty) ...[
                      const SizedBox(height: defaultPadding),
                      Text(
                        l10n.originalMessage,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(defaultPadding),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Text(
                          lastMessage,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ),
                    ],
                    if (unreadCount > 0) ...[
                      const SizedBox(height: defaultPadding),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.notifications_active, color: primaryColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '$unreadCount ${l10n.unread}',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<dynamic> _getSampleChats() {
    final now = DateTime.now();
    return [
      {
        'id': 'sample_1',
        'userName': isBusiness ? 'Alex Johnson' : null,
        'businessName': isBusiness ? null : 'Russian Medical Center',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=1' : null,
        'businessImage': isBusiness ? null : 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&q=80',
        'userId': isBusiness ? 'user_1' : null,
        'businessId': isBusiness ? null : 'business_1',
        'lastMessage': isBusiness ? 'Спасибо за вашу помощь!' : 'Мы готовы помочь вам!',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt': now.subtract(const Duration(minutes: 30)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 2 : 0,
        'unreadByUser': isBusiness ? 0 : 1,
      },
      {
        'id': 'sample_2',
        'userName': isBusiness ? 'Maria Petrov' : null,
        'businessName': isBusiness ? null : 'Russian Restaurant',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=5' : null,
        'businessImage': isBusiness ? null : 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        'userId': isBusiness ? 'user_2' : null,
        'businessId': isBusiness ? null : 'business_2',
        'lastMessage': isBusiness ? 'Можем ли мы назначить встречу?' : 'Конечно! Когда вам удобно?',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_3',
        'userName': isBusiness ? 'Ivan Smirnov' : null,
        'businessName': isBusiness ? null : 'Beauty Salon',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=12' : null,
        'businessImage': isBusiness ? null : 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80',
        'userId': isBusiness ? 'user_3' : null,
        'businessId': isBusiness ? null : 'business_3',
        'lastMessage': isBusiness ? 'Меня интересуют ваши услуги' : 'Мы будем рады помочь вам!',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 1 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_4',
        'userName': isBusiness ? 'Elena Volkova' : null,
        'businessName': isBusiness ? null : 'Fitness Club',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=9' : null,
        'businessImage': isBusiness ? null : 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80',
        'userId': isBusiness ? 'user_4' : null,
        'businessId': isBusiness ? null : 'business_4',
        'lastMessage': isBusiness ? 'Увидимся завтра!' : 'До встречи! Будем ждать вас.',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt': now.subtract(const Duration(days: 2)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_5',
        'userName': isBusiness ? 'Dmitry Kuznetsov' : null,
        'businessName': isBusiness ? null : 'Legal Services',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=15' : null,
        'businessImage': isBusiness ? null : 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=800&q=80',
        'userId': isBusiness ? 'user_5' : null,
        'businessId': isBusiness ? null : 'business_5',
        'lastMessage': isBusiness ? 'Спасибо за консультацию' : 'Рады были помочь! Обращайтесь в любое время.',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt': now.subtract(const Duration(days: 3)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
    ];
  }
}