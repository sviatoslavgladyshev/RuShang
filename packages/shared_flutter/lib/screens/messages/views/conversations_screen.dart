import 'package:flutter/material.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:expandly/components/online_status_indicator.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/core/text_styles.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/services/presence_service.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:expandly/components/custom_ui.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  String? _currentUserId;
  final Map<String, String> _translatedMessages = {};
  final Map<String, String> _messageSourceLang = {};
  List<dynamic>? _lastChats;
  String? _lastLocale;
  String _filterType = 'all'; // 'all' or 'unread'
  final Map<String, double> _swipeOffsets =
      {}; // Track swipe offsets for each chat

  @override
  void initState() {
    super.initState();
    // Get current user id from stored JWT
    AuthService.currentUserId().then((id) {
      if (mounted) setState(() => _currentUserId = id);
    });
  }

  void _preloadChatImages(List<dynamic> chats) {
    // Preload all chat images in parallel
    final List<ImageProvider> imagesToPreload = [];
    for (final chat in chats) {
      final Map<String, dynamic> chatData = chat is Map<String, dynamic>
          ? chat
          : (chat is ChatModel
              ? {
                  'otherName': chat.otherName,
                  'otherImage': chat.otherImage,
                  'otherId': chat.otherId,
                  'isOtherBusiness': chat.isOtherBusiness,
                  'userImage': chat.userImage,
                  'businessImage': chat.businessImage,
                  'lastMessageAt': chat.lastMessageAt?.toIso8601String(),
                  'lastMessage': chat.lastMessage,
                  'id': chat.id,
                  'userId': chat.userId,
                  'businessId': chat.businessId,
                  'unreadByBusiness': chat.unreadByBusiness,
                  'unreadByUser': chat.unreadByUser,
                }
              : <String, dynamic>{});
      final String? imageUrl = chatData['otherImage'] as String? ??
          (AccountTypeManager.isBusiness()
              ? chatData['userImage'] as String?
              : chatData['businessImage'] as String?);
      if (imageUrl != null && imageUrl.isNotEmpty) {
        imagesToPreload.add(CachedNetworkImageProvider(imageUrl));
      }
    }

    // Preload all images
    for (final imageProvider in imagesToPreload) {
      if (mounted) {
        precacheImage(imageProvider, context);
      }
    }
  }

  List<dynamic> _getSampleChats(bool isBusiness) {
    final now = DateTime.now();
    return [
      {
        'id': 'sample_1',
        'userName': isBusiness ? 'Alex Johnson' : null,
        'businessName': isBusiness ? null : 'Russian Medical Center',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=1' : null,
        'businessImage': isBusiness
            ? null
            : 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&q=80',
        'userId': isBusiness ? 'user_1' : null,
        'businessId': isBusiness ? null : 'business_1',
        'lastMessage':
            isBusiness ? 'Спасибо за вашу помощь!' : 'Мы готовы помочь вам!',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt':
            now.subtract(const Duration(minutes: 30)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 2 : 0,
        'unreadByUser': isBusiness ? 0 : 1,
      },
      {
        'id': 'sample_2',
        'userName': isBusiness ? 'Maria Petrov' : null,
        'businessName': isBusiness ? null : 'Russian Restaurant',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=5' : null,
        'businessImage': isBusiness
            ? null
            : 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        'userId': isBusiness ? 'user_2' : null,
        'businessId': isBusiness ? null : 'business_2',
        'lastMessage': isBusiness
            ? 'Можем ли мы назначить встречу?'
            : 'Конечно! Когда вам удобно?',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt':
            now.subtract(const Duration(hours: 2)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_3',
        'userName': isBusiness ? 'Ivan Smirnov' : null,
        'businessName': isBusiness ? null : 'Beauty Salon',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=12' : null,
        'businessImage': isBusiness
            ? null
            : 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80',
        'userId': isBusiness ? 'user_3' : null,
        'businessId': isBusiness ? null : 'business_3',
        'lastMessage': isBusiness
            ? 'Меня интересуют ваши услуги'
            : 'Мы будем рады помочь вам!',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt':
            now.subtract(const Duration(days: 1)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 1 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_4',
        'userName': isBusiness ? 'Elena Volkova' : null,
        'businessName': isBusiness ? null : 'Fitness Club',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=9' : null,
        'businessImage': isBusiness
            ? null
            : 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80',
        'userId': isBusiness ? 'user_4' : null,
        'businessId': isBusiness ? null : 'business_4',
        'lastMessage':
            isBusiness ? 'Увидимся завтра!' : 'До встречи! Будем ждать вас.',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt':
            now.subtract(const Duration(days: 2)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
      {
        'id': 'sample_5',
        'userName': isBusiness ? 'Dmitry Kuznetsov' : null,
        'businessName': isBusiness ? null : 'Legal Services',
        'userImage': isBusiness ? 'https://i.pravatar.cc/150?img=15' : null,
        'businessImage': isBusiness
            ? null
            : 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=800&q=80',
        'userId': isBusiness ? 'user_5' : null,
        'businessId': isBusiness ? null : 'business_5',
        'lastMessage': isBusiness
            ? 'Спасибо за консультацию'
            : 'Рады были помочь! Обращайтесь в любое время.',
        'lastMessageSender': isBusiness ? 'user' : 'business',
        'lastMessageAt':
            now.subtract(const Duration(days: 3)).toIso8601String(),
        'unreadByBusiness': isBusiness ? 0 : 0,
        'unreadByUser': isBusiness ? 0 : 0,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusiness = AccountTypeManager.isBusiness();

    return AppScaffold(
      useSafeArea: true,
      body: Column(
        children: [
          // Add space between header and section title (like home screen)
          const SizedBox(height: tabHeaderContentGap),
          // Section title with filter button
          SectionTitle(
            title: l10n.messages,
            action: _FilterButton(
              filterType: _filterType,
              onFilterChanged: (type) {
                setState(() {
                  _filterType = type;
                });
              },
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          // Messages list
          Expanded(
            child: _currentUserId == null
                ? Center(child: Text(l10n.pleaseLogin))
                : Column(
                    children: [
                      // Regular chats
                      Expanded(
                        child: FutureBuilder<List<ChatModel>>(
                          future: isBusiness
                              ? ChatService.getBusinessChats()
                              : ChatService.getUserChats(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(child: AppSpinner());
                            }

                            if (snapshot.hasError) {
                              return Center(
                                child: Text('Error: ${snapshot.error}'),
                              );
                            }

                            final chats = snapshot.data ?? [];

                            // Convert ChatModel -> Map<String,dynamic> for existing UI helpers
                            final mappedChats = chats
                                .map((c) => {
                                      'id': c.id,
                                      'userName': c.userName,
                                      'businessName': c.businessName,
                                      'userImage': c.userImage,
                                      'businessImage': c.businessImage,
                                      'userId': c.userId,
                                      'businessId': c.businessId,
                                      'otherName': c.otherName,
                                      'otherImage': c.otherImage,
                                      'otherId': c.otherId,
                                      'isOtherBusiness': c.isOtherBusiness,
                                      'lastMessage': c.lastMessage,
                                      'lastMessageSender':
                                          c.lastMessageSenderType,
                                      'lastMessageAt':
                                          c.lastMessageAt?.toIso8601String(),
                                      'unreadByBusiness': c.unreadByBusiness,
                                      'unreadByUser': c.unreadByUser,
                                      'isHidden': false,
                                    })
                                .toList();

                            var displayChats = mappedChats;

                            // Apply filter
                            if (_filterType == 'unread') {
                              displayChats = displayChats.where((chat) {
                                final chatData = chat as Map<String, dynamic>;
                                final unreadCount = isBusiness
                                    ? (chatData['unreadByBusiness'] ?? 0)
                                    : (chatData['unreadByUser'] ?? 0);
                                return unreadCount > 0;
                              }).toList();
                            }

                            // Preload images immediately
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                _preloadChatImages(displayChats);
                              }
                            });

                            // Translate messages
                            final chatsChanged = _lastChats == null ||
                                _lastChats!.length != displayChats.length ||
                                !_areChatsEqual(_lastChats!, displayChats);

                            if (chatsChanged) {
                              _lastChats = displayChats;
                              _translateChats(displayChats);
                            }

                            if (displayChats.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 80,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: defaultPadding),
                                    Text(
                                      l10n.noMessages,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: Colors.grey[600],
                                          ),
                                    ),
                                    const SizedBox(height: defaultPadding / 2),
                                    Text(
                                      isBusiness
                                          ? l10n.noMessagesBusinessDescription
                                          : l10n.noMessagesUserDescription,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Colors.grey[500],
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ListView.builder(
                              itemCount: displayChats.length,
                              itemBuilder: (context, index) {
                                final chatData =
                                    displayChats[index] as Map<String, dynamic>;
                                final chatId = chatData['id'] as String? ??
                                    'sample_$index';

                                return _SwipeableChatTile(
                                  key: Key(chatId),
                                  chatId: chatId,
                                  chatData: chatData,
                                  isBusiness: isBusiness,
                                  currentUserId: _currentUserId ?? '',
                                  translatedMessage:
                                      _translatedMessages[chatId],
                                  sourceLang: _messageSourceLang[chatId],
                                  swipeOffset: _swipeOffsets[chatId] ?? 0.0,
                                  onSwipeUpdate: (offset) {
                                    setState(() {
                                      _swipeOffsets[chatId] = offset;
                                    });
                                  },
                                  onSwipeEnd: () {
                                    setState(() {
                                      _swipeOffsets[chatId] = 0.0;
                                    });
                                  },
                                  onMarkAsUnread: () => _markAsUnread(
                                      chatId, chatData, isBusiness),
                                  onHide: () => _hideChat(chatId),
                                  onDelete: () => _deleteChat(chatId),
                                  showDivider: index < displayChats.length - 1,
                                );
                              },
                            );
                          },
                        ),
                      ),
                      // Hidden messages section (backend does not currently return hidden chats via API)
                      FutureBuilder<List<ChatModel>>(
                        future: isBusiness
                            ? ChatService.getBusinessChats()
                            : ChatService.getUserChats(),
                        builder: (context, hiddenSnapshot) {
                          if (hiddenSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const SizedBox.shrink();
                          }

                          final hiddenChats =
                              <dynamic>[]; // no hidden chats returned by backend currently
                          if (hiddenChats.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: defaultPadding,
                                  vertical: defaultPadding / 2,
                                ),
                                child: Text(
                                  l10n.hiddenMessages,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey[700],
                                      ),
                                ),
                              ),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: hiddenChats.length,
                                itemBuilder: (context, index) {
                                  final chatData = hiddenChats[index].data()
                                      as Map<String, dynamic>;
                                  final chatId = hiddenChats[index].id;

                                  return _SwipeableHiddenChatTile(
                                    key: Key('hidden_$chatId'),
                                    chatId: chatId,
                                    chatData: chatData,
                                    isBusiness: isBusiness,
                                    currentUserId: _currentUserId!,
                                    translatedMessage:
                                        _translatedMessages[chatId],
                                    sourceLang: _messageSourceLang[chatId],
                                    swipeOffset:
                                        _swipeOffsets['hidden_$chatId'] ?? 0.0,
                                    onSwipeUpdate: (offset) {
                                      setState(() {
                                        _swipeOffsets['hidden_$chatId'] =
                                            offset;
                                      });
                                    },
                                    onSwipeEnd: () {
                                      setState(() {
                                        _swipeOffsets['hidden_$chatId'] = 0.0;
                                      });
                                    },
                                    onUnhide: () => _unhideChat(chatId),
                                    onDelete: () => _deleteChat(chatId),
                                    showDivider: index < hiddenChats.length - 1,
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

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

  void _markAsUnread(
      String chatId, Map<String, dynamic> chatData, bool isBusiness) {
    if (chatId.startsWith('sample_')) {
      AppToast.show(context, message: 'Sample chats cannot be modified');
      return;
    }

    // Backend does not support marking a chat "unread" yet — show a user-facing message.
    AppToast.show(context,
        message: 'Mark as unread is not supported on the server');
  }

  void _hideChat(String chatId) {
    if (chatId.startsWith('sample_')) {
      AppToast.show(context, message: 'Sample chats cannot be modified');
      return;
    }

    // Hide/unhide is currently a client-side UI feature only. Show a message.
    AppToast.show(context, message: 'Hide chat is not supported on the server');
  }

  Future<void> _deleteChat(String chatId) async {
    if (chatId.startsWith('sample_')) {
      AppToast.show(context, message: 'Sample chats cannot be deleted');
      return;
    }

    final success = await ChatService.archiveChat(chatId);
    if (success) {
      AppToast.show(context, message: 'Chat archived');
      // Trigger UI refresh — FutureBuilder will refetch chats on rebuild
      setState(() {});
    } else {
      AppToast.show(context, message: 'Failed to archive chat');
    }
  }

  void _unhideChat(String chatId) {
    if (chatId.startsWith('sample_')) {
      AppToast.show(context, message: 'Sample chats cannot be modified');
      return;
    }

    // Unhide is a client-side action for now
    AppToast.show(context, message: 'Unhide is not supported on the server');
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
      translationFutures.add(
          _translateSingleMessage(chatId, originalMessage, targetLanguage));
    }

    // Wait for all translations to complete
    await Future.wait(translationFutures);
  }

  Future<void> _translateSingleMessage(
      String chatId, String originalMessage, String targetLanguage) async {
    try {
      final sourceLang =
          TranslationService.detectSourceLanguage(originalMessage);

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
}

class _ConversationTile extends StatelessWidget {
  final String chatId;
  final Map<String, dynamic> chat;
  final bool isBusiness;
  final String currentUserId;
  final String? translatedMessage;
  final String? sourceLang;

  const _ConversationTile({
    required this.chatId,
    required this.chat,
    required this.isBusiness,
    required this.currentUserId,
    this.translatedMessage,
    this.sourceLang,
  });

  @override
  Widget build(BuildContext context) {
    // Get the other party's info
    final bool isOtherBusiness =
        chat['isOtherBusiness'] as bool? ?? !isBusiness;
    final String otherName = chat['otherName'] as String? ??
        (isBusiness
            ? (chat['userName'] ?? 'User')
            : (chat['businessName'] ?? 'Business'));
    final String? otherImage = chat['otherImage'] as String? ??
        (isBusiness
            ? chat['userImage'] as String?
            : chat['businessImage'] as String?);
    final String otherId = chat['otherId'] as String? ??
        (isBusiness
            ? (chat['userId'] as String? ?? '')
            : (chat['businessId'] as String? ?? ''));

    final String originalMessage = chat['lastMessage'] ?? '';
    final String lastMessage = translatedMessage ?? originalMessage;
    final dynamic rawLastMessageAt = chat['lastMessageAt'];
    DateTime? lastMessageAt;
    if (rawLastMessageAt is DateTime) {
      lastMessageAt = rawLastMessageAt;
    } else if (rawLastMessageAt is String) {
      try {
        lastMessageAt = DateTime.parse(rawLastMessageAt);
      } catch (_) {
        lastMessageAt = null;
      }
    } else if (rawLastMessageAt is int) {
      lastMessageAt = DateTime.fromMillisecondsSinceEpoch(rawLastMessageAt);
    }
    final int unreadCount = isBusiness
        ? (chat['unreadByBusiness'] ?? 0)
        : (chat['unreadByUser'] ?? 0);

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: AppListTile(
        onTap: () {
          Navigator.push(
            context,
            createCustomPageRoute(
              child: ChatScreen(
                chatId: chatId,
                otherName: otherName,
                otherImage: otherImage,
                otherId: otherId,
                isBusiness: isOtherBusiness,
              ),
            ),
          );
        },
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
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
              child: isOtherBusiness
                  ? StreamingBusinessOnlineStatus(businessId: otherId, size: 14)
                  : StreamingUserOnlineStatus(userId: otherId, size: 14),
            ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                otherName,
                style: TextStyle(
                  fontWeight:
                      unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (lastMessageAt != null)
              Text(
                _formatTime(lastMessageAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: unreadCount > 0
                          ? primaryColor
                          : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
              ),
          ],
        ),
        subtitle: Row(
          children: [
            if (sourceLang != null &&
                sourceLang != Localizations.localeOf(context).languageCode) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  sourceLang!.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[300]
                            : Colors.grey[700],
                      ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: unreadCount > 0
                      ? Theme.of(context).textTheme.bodyLarge?.color
                      : Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight:
                      unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
            if (unreadCount > 0)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }
}

class _FilterButton extends StatelessWidget {
  final String filterType;
  final Function(String) onFilterChanged;

  const _FilterButton({
    required this.filterType,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () {
        showMenu(
          context: context,
          position: RelativeRect.fromLTRB(
            MediaQuery.of(context).size.width - 200,
            100,
            20,
            MediaQuery.of(context).size.height - 100,
          ),
          items: [
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(
                    filterType == 'all' ? Icons.check : null,
                    size: 20,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.allChats),
                ],
              ),
              onTap: () => onFilterChanged('all'),
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(
                    filterType == 'unread' ? Icons.check : null,
                    size: 20,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.unreadOnly),
                ],
              ),
              onTap: () => onFilterChanged('unread'),
            ),
          ],
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: filterType == 'all' ? primaryColor : Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: filterType == 'unread' ? primaryColor : Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 12,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeableChatTile extends StatefulWidget {
  final String chatId;
  final Map<String, dynamic> chatData;
  final bool isBusiness;
  final String currentUserId;
  final String? translatedMessage;
  final String? sourceLang;
  final double swipeOffset;
  final ValueChanged<double> onSwipeUpdate;
  final VoidCallback onSwipeEnd;
  final VoidCallback onMarkAsUnread;
  final VoidCallback onHide;
  final VoidCallback onDelete;
  final bool showDivider;

  const _SwipeableChatTile({
    super.key,
    required this.chatId,
    required this.chatData,
    required this.isBusiness,
    required this.currentUserId,
    this.translatedMessage,
    this.sourceLang,
    required this.swipeOffset,
    required this.onSwipeUpdate,
    required this.onSwipeEnd,
    required this.onMarkAsUnread,
    required this.onHide,
    required this.onDelete,
    required this.showDivider,
  });

  @override
  State<_SwipeableChatTile> createState() => _SwipeableChatTileState();
}

class _SwipeableChatTileState extends State<_SwipeableChatTile> {
  double _dragOffset = 0.0;
  bool _isDragging = false;
  double _startX = 0.0;
  double _startY = 0.0;
  double _currentX = 0.0;

  @override
  void initState() {
    super.initState();
    _dragOffset = widget.swipeOffset;
  }

  @override
  void didUpdateWidget(_SwipeableChatTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.swipeOffset == 0.0 && _dragOffset != 0.0) {
      _dragOffset = 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const maxSwipeDistance = 200.0; // Maximum swipe distance
    final swipeProgress =
        (_dragOffset.abs() / maxSwipeDistance).clamp(0.0, 1.0);

    return Listener(
      onPointerDown: (event) {
        _startX = event.position.dx;
        _startY = event.position.dy;
        _currentX = event.position.dx;
        _isDragging = false;
      },
      onPointerMove: (event) {
        if (!mounted) return;

        if (!_isDragging) {
          final deltaX = (event.position.dx - _startX).abs();
          final deltaY = (event.position.dy - _startY).abs();
          // Only start dragging if horizontal movement is greater than vertical
          if (deltaX > 10 && deltaX > deltaY) {
            _isDragging = true;
          }
        }

        if (_isDragging && mounted) {
          final delta = event.position.dx - _currentX;
          _currentX = event.position.dx;

          // Only allow swiping left (negative delta) or right if already swiped
          if (delta < 0 || _dragOffset < 0) {
            setState(() {
              _dragOffset = (_dragOffset + delta).clamp(-maxSwipeDistance, 0.0);
              widget.onSwipeUpdate(_dragOffset.abs() / maxSwipeDistance);
            });
          }
        }
      },
      onPointerUp: (event) {
        if (!mounted) return;

        if (_isDragging) {
          _isDragging = false;
          // If swiped more than 30% of max distance, keep it open, otherwise snap back
          if (_dragOffset.abs() > maxSwipeDistance * 0.3) {
            setState(() {
              _dragOffset = -maxSwipeDistance;
            });
          } else {
            setState(() {
              _dragOffset = 0.0;
            });
            widget.onSwipeEnd();
          }
        }
      },
      onPointerCancel: (event) {
        if (!mounted) return;

        _isDragging = false;
        setState(() {
          _dragOffset = 0.0;
        });
        widget.onSwipeEnd();
      },
      child: GestureDetector(
        onTap: () {
          // Reset swipe if tapped
          if (!mounted) return;
          if (_dragOffset < 0) {
            setState(() {
              _dragOffset = 0.0;
            });
            widget.onSwipeEnd();
          }
        },
        child: Stack(
          children: [
            // Background menu
            Positioned.fill(
              child: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[200]!,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Opacity(
                  opacity: swipeProgress,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _SwipeActionButton(
                        icon: Icons.mark_chat_unread,
                        label: l10n.markAsUnread,
                        color: Colors.blue,
                        onTap: () {
                          widget.onMarkAsUnread();
                          setState(() {
                            _dragOffset = 0.0;
                          });
                          widget.onSwipeEnd();
                        },
                      ),
                      const SizedBox(width: 12),
                      _SwipeActionButton(
                        icon: Icons.visibility_off,
                        label: l10n.hideChat,
                        color: Colors.orange,
                        onTap: () {
                          widget.onHide();
                          setState(() {
                            _dragOffset = 0.0;
                          });
                          widget.onSwipeEnd();
                        },
                      ),
                      const SizedBox(width: 12),
                      _SwipeActionButton(
                        icon: Icons.delete,
                        label: l10n.delete,
                        color: Colors.red,
                        onTap: () {
                          widget.onDelete();
                          setState(() {
                            _dragOffset = 0.0;
                          });
                          widget.onSwipeEnd();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Chat tile content
            Transform.translate(
              offset: Offset(_dragOffset, 0),
              child: Column(
                children: [
                  _ConversationTile(
                    chatId: widget.chatId,
                    chat: widget.chatData,
                    isBusiness: widget.isBusiness,
                    currentUserId: widget.currentUserId,
                    translatedMessage: widget.translatedMessage,
                    sourceLang: widget.sourceLang,
                  ),
                  if (widget.showDivider)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      child: AppDivider(
                        height: 1,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[700]
                            : Colors.grey[200],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeableHiddenChatTile extends StatefulWidget {
  final String chatId;
  final Map<String, dynamic> chatData;
  final bool isBusiness;
  final String currentUserId;
  final String? translatedMessage;
  final String? sourceLang;
  final double swipeOffset;
  final ValueChanged<double> onSwipeUpdate;
  final VoidCallback onSwipeEnd;
  final VoidCallback onUnhide;
  final VoidCallback onDelete;
  final bool showDivider;

  const _SwipeableHiddenChatTile({
    super.key,
    required this.chatId,
    required this.chatData,
    required this.isBusiness,
    required this.currentUserId,
    this.translatedMessage,
    this.sourceLang,
    required this.swipeOffset,
    required this.onSwipeUpdate,
    required this.onSwipeEnd,
    required this.onUnhide,
    required this.onDelete,
    required this.showDivider,
  });

  @override
  State<_SwipeableHiddenChatTile> createState() =>
      _SwipeableHiddenChatTileState();
}

class _SwipeableHiddenChatTileState extends State<_SwipeableHiddenChatTile> {
  double _dragOffset = 0.0;
  bool _isDragging = false;
  double _startX = 0.0;
  double _startY = 0.0;
  double _currentX = 0.0;

  @override
  void initState() {
    super.initState();
    _dragOffset = widget.swipeOffset;
  }

  @override
  void didUpdateWidget(_SwipeableHiddenChatTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.swipeOffset == 0.0 && _dragOffset != 0.0) {
      _dragOffset = 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const maxSwipeDistance = 150.0; // Maximum swipe distance for hidden chats
    final swipeProgress =
        (_dragOffset.abs() / maxSwipeDistance).clamp(0.0, 1.0);

    return Listener(
      onPointerDown: (event) {
        _startX = event.position.dx;
        _startY = event.position.dy;
        _currentX = event.position.dx;
        _isDragging = false;
      },
      onPointerMove: (event) {
        if (!mounted) return;

        if (!_isDragging) {
          final deltaX = (event.position.dx - _startX).abs();
          final deltaY = (event.position.dy - _startY).abs();
          // Only start dragging if horizontal movement is greater than vertical
          if (deltaX > 10 && deltaX > deltaY) {
            _isDragging = true;
          }
        }

        if (_isDragging && mounted) {
          final delta = event.position.dx - _currentX;
          _currentX = event.position.dx;

          // Only allow swiping left (negative delta) or right if already swiped
          if (delta < 0 || _dragOffset < 0) {
            setState(() {
              _dragOffset = (_dragOffset + delta).clamp(-maxSwipeDistance, 0.0);
              widget.onSwipeUpdate(_dragOffset.abs() / maxSwipeDistance);
            });
          }
        }
      },
      onPointerUp: (event) {
        if (!mounted) return;

        if (_isDragging) {
          _isDragging = false;
          // If swiped more than 30% of max distance, keep it open, otherwise snap back
          if (_dragOffset.abs() > maxSwipeDistance * 0.3) {
            setState(() {
              _dragOffset = -maxSwipeDistance;
            });
          } else {
            setState(() {
              _dragOffset = 0.0;
            });
            widget.onSwipeEnd();
          }
        }
      },
      onPointerCancel: (event) {
        if (!mounted) return;

        _isDragging = false;
        setState(() {
          _dragOffset = 0.0;
        });
        widget.onSwipeEnd();
      },
      child: GestureDetector(
        onTap: () {
          // Reset swipe if tapped
          if (!mounted) return;
          if (_dragOffset < 0) {
            setState(() {
              _dragOffset = 0.0;
            });
            widget.onSwipeEnd();
          }
        },
        child: Stack(
          children: [
            // Background menu
            Positioned.fill(
              child: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[200]!,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Opacity(
                  opacity: swipeProgress,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _SwipeActionButton(
                        icon: Icons.visibility,
                        label: l10n.unhideChat,
                        color: Colors.black,
                        onTap: () {
                          widget.onUnhide();
                          setState(() {
                            _dragOffset = 0.0;
                          });
                          widget.onSwipeEnd();
                        },
                      ),
                      const SizedBox(width: 12),
                      _SwipeActionButton(
                        icon: Icons.delete,
                        label: l10n.delete,
                        color: Colors.red,
                        onTap: () {
                          widget.onDelete();
                          setState(() {
                            _dragOffset = 0.0;
                          });
                          widget.onSwipeEnd();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Chat tile content
            Transform.translate(
              offset: Offset(_dragOffset, 0),
              child: Column(
                children: [
                  _ConversationTile(
                    chatId: widget.chatId,
                    chat: widget.chatData,
                    isBusiness: widget.isBusiness,
                    currentUserId: widget.currentUserId,
                    translatedMessage: widget.translatedMessage,
                    sourceLang: widget.sourceLang,
                  ),
                  if (widget.showDivider)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      child: AppDivider(
                        height: 1,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[700]
                            : Colors.grey[200],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SwipeActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
