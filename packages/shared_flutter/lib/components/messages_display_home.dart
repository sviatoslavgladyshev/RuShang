import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/components/online_status_indicator.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    final id = await AuthService.currentUserId();
    if (mounted) setState(() => _currentUserId = id);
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
    if (_currentUserId == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<List<ChatModel>>(
      future: AccountTypeManager.isBusiness()
          ? ChatService.getBusinessChats()
          : ChatService.getUserChats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: AppSpinner()),
          );
        }

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        final chats = snapshot.data ?? [];

        // Convert ChatModel to map for existing UI code
        final mapped = chats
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
                  'lastMessageAt': c.lastMessageAt?.toIso8601String(),
                  'unreadByBusiness': c.unreadByBusiness,
                  'unreadByUser': c.unreadByUser,
                })
            .toList();

        final displayChats = mapped;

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
          child: AppCard(
            color: isDark ? Theme.of(context).cardColor : Colors.white,
            borderRadius: defaultBorderRadious,
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
              width: 1.0,
            ),
            padding: EdgeInsets.zero,
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayChats.length > 5 ? 5 : displayChats.length,
              itemBuilder: (context, index) {
                final chat = displayChats[index] as Map<String, dynamic>;
                final chatId = chat['id'] as String? ?? 'sample_$index';

                // Get the other party's info (names are NOT translated)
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
                final String chatKey = chatId;

                final String originalMessage = chat['lastMessage'] ?? '';
                // Translate message
                final String lastMessage =
                    _translatedMessages[chatKey] ?? originalMessage;
                final String? sourceLang = _messageSourceLang[chatKey];
                final dynamic lastMessageRaw = chat['lastMessageAt'];
                DateTime? lastMessageAt;
                if (lastMessageRaw is DateTime) {
                  lastMessageAt = lastMessageRaw;
                } else if (lastMessageRaw is String) {
                  try {
                    lastMessageAt = DateTime.parse(lastMessageRaw);
                  } catch (_) {
                    lastMessageAt = null;
                  }
                } else if (lastMessageRaw is int) {
                  lastMessageAt =
                      DateTime.fromMillisecondsSinceEpoch(lastMessageRaw);
                }
                final int unreadCount = isBusiness
                    ? (chat['unreadByBusiness'] ?? 0)
                    : (chat['unreadByUser'] ?? 0);

                return Column(
                  children: [
                    GestureDetector(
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
                                  backgroundImage: otherImage != null &&
                                          otherImage.isNotEmpty
                                      ? CachedNetworkImageProvider(otherImage)
                                      : null,
                                  child:
                                      otherImage == null || otherImage.isEmpty
                                          ? Text(
                                              otherName.isNotEmpty
                                                  ? otherName[0].toUpperCase()
                                                  : '?',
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
                                      ? StreamingBusinessOnlineStatus(
                                          businessId: otherId,
                                          size: 12,
                                        )
                                      : StreamingUserOnlineStatus(
                                          userId: otherId,
                                          size: 12,
                                        ),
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
                                            fontWeight: unreadCount > 0
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.color,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (lastMessageAt != null)
                                        Text(
                                          _formatTime(lastMessageAt),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontSize: 11,
                                                color: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.color
                                                    ?.withValues(alpha: 0.7),
                                              ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (sourceLang != null &&
                                          sourceLang !=
                                              Localizations.localeOf(context)
                                                  .languageCode) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.grey[800]
                                                    : Colors.grey[200],
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            sourceLang.toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 10,
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.color,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Expanded(
                                        child: Text(
                                          lastMessage.isNotEmpty
                                              ? lastMessage
                                              : 'No messages yet',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontSize: 12,
                                                color: unreadCount > 0
                                                    ? Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.color
                                                    : Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.color,
                                                fontWeight: unreadCount > 0
                                                    ? FontWeight.w500
                                                    : FontWeight.normal,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (unreadCount > 0) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: primaryColor,
                                            borderRadius:
                                                BorderRadius.circular(12),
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
                    if (index <
                        (displayChats.length > 5 ? 5 : displayChats.length) - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: defaultPadding),
                        child: AppDivider(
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
      final id1 = chats1[i] is Map<String, dynamic>
          ? (chats1[i] as Map<String, dynamic>)['id'] as String?
          : (chats1[i] is ChatModel ? (chats1[i] as ChatModel).id : null);
      final id2 = chats2[i] is Map<String, dynamic>
          ? (chats2[i] as Map<String, dynamic>)['id'] as String?
          : (chats2[i] is ChatModel ? (chats2[i] as ChatModel).id : null);
      if (id1 != id2) return false;
    }
    return true;
  }
}
