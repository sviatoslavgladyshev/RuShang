import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop/components/online_status_indicator.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/chat_service.dart';
import 'package:shop/services/image_upload_service.dart';
import 'package:shop/services/presence_service.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/utils/translation_service.dart';
import 'package:shop/screens/profile/views/account_screen.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String otherName;
  final String? otherImage;
  final String otherId;
  final bool isBusiness;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherName,
    this.otherImage,
    required this.otherId,
    required this.isBusiness,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;
  final Map<String, String> _translatedMessages = {};
  final Map<String, String> _messageSourceLang = {};
  final Map<String, bool> _showOriginalMessage = {}; // Track which messages show original
  String? _currentUserImage;
  bool _isLoadingUserImage = false;
  static String? _cachedCurrentUserImage; // Static cache for current user image
  String? _replyingToMessageId;
  String? _replyingToMessageText;

  @override
  void initState() {
    super.initState();
    // Use cached image immediately if available (synchronous)
    if (_cachedCurrentUserImage != null) {
      _currentUserImage = _cachedCurrentUserImage;
    } else {
      // Try AccountScreen cache immediately (synchronous)
      final accountScreenImageUrl = AccountScreen.getCachedUserImageUrl();
      if (accountScreenImageUrl != null && accountScreenImageUrl.isNotEmpty) {
        _currentUserImage = accountScreenImageUrl;
        _cachedCurrentUserImage = accountScreenImageUrl;
      }
    }
    
    // Preload cached image immediately
    if (_currentUserImage != null && _currentUserImage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          precacheImage(CachedNetworkImageProvider(_currentUserImage!), context);
        }
      });
    }
    
    _markAsRead(); // Mark messages as read (async, don't await)
    _loadCurrentUserImageFromCache(); // Try Firestore cache
    _loadCurrentUserImage(); // Then load fresh from server
    _preloadImages();
  }

  Future<void> _loadCurrentUserImageFromCache() async {
    if (_currentUserId == null) return;
    
    // First try AccountScreen cache (fastest, synchronous access)
    final accountScreenImageUrl = AccountScreen.getCachedUserImageUrl();
    if (accountScreenImageUrl != null && accountScreenImageUrl.isNotEmpty && mounted) {
      setState(() {
        _currentUserImage = accountScreenImageUrl;
        _cachedCurrentUserImage = accountScreenImageUrl;
      });
      // Preload immediately
      if (mounted) {
        precacheImage(CachedNetworkImageProvider(accountScreenImageUrl), context);
      }
      return; // Got from AccountScreen cache, no need to check Firestore cache
    }
    
    try {
      // Try to get from Firestore cache (faster than server)
      final userDoc = await _firestore
          .collection('users')
          .doc(_currentUserId)
          .get(const GetOptions(source: Source.cache));
      
      if (userDoc.exists) {
        final userData = userDoc.data();
        final isBusiness = AccountTypeManager.isBusiness();
        
        String? imageUrl;
        if (isBusiness) {
          final businessId = userData?['businessId'] as String?;
          if (businessId != null) {
            // Try to get business from cache
            try {
              final businessDoc = await _firestore
                  .collection('businesses')
                  .doc(businessId)
                  .get(const GetOptions(source: Source.cache));
              if (businessDoc.exists) {
                final businessData = businessDoc.data();
                imageUrl = businessData?['image'] as String?;
              }
            } catch (e) {
              // Cache miss, will load from server
            }
          }
        } else {
          imageUrl = userData?['profileImageUrl'] as String?;
        }
        
        if (imageUrl != null && imageUrl.isNotEmpty && mounted) {
          setState(() {
            _currentUserImage = imageUrl;
            _cachedCurrentUserImage = imageUrl;
          });
          // Preload immediately
          if (mounted) {
            precacheImage(CachedNetworkImageProvider(imageUrl), context);
          }
        }
      }
    } catch (e) {
      // Cache miss or error, will load from server
    }
  }

  void _preloadImages() {
    // Preload other user's image immediately
    if (widget.otherImage != null && widget.otherImage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          precacheImage(CachedNetworkImageProvider(widget.otherImage!), context);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Trigger translation when locale changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This will be handled by the StreamBuilder's builder
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _markAsRead() async {
    if (_currentUserId == null) return;
    
    // Don't try to update sample chats (they don't exist in Firestore)
    if (widget.chatId.startsWith('sample_')) return;

    try {
      // Mark all unread messages from the other party as read
      final messagesQuery = await _firestore
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .where('senderId', isNotEqualTo: _currentUserId)
          .get();

      // Update all unread messages in a batch
      final batch = _firestore.batch();
      for (var doc in messagesQuery.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }

      // Reset unread count for this chat
      final field = widget.isBusiness ? 'unreadByBusiness' : 'unreadByUser';
      batch.update(
        _firestore.collection('chats').doc(widget.chatId),
        Map<String, dynamic>.fromEntries([MapEntry(field, 0)]),
      );

      await batch.commit();
    } catch (e) {
      print('Error marking messages as read: $e');
      // Fallback: just reset the unread count if batch update fails
      try {
        final field = widget.isBusiness ? 'unreadByBusiness' : 'unreadByUser';
        await _firestore.collection('chats').doc(widget.chatId).update(
          Map<String, dynamic>.fromEntries([MapEntry(field, 0)]),
        );
      } catch (e2) {
        print('Error resetting unread count: $e2');
      }
    }
  }

  Future<void> _loadCurrentUserImage() async {
    if (_currentUserId == null) return;
    
    // Don't reload if we already have cached image
    if (_currentUserImage != null && _cachedCurrentUserImage == _currentUserImage) {
      return;
    }
    
    // Only show loading if we don't have an image yet
    if (_currentUserImage == null) {
      setState(() => _isLoadingUserImage = true);
    }
    
    try {
      // Load user data and business data in parallel for faster loading
      final userData = await UserService.getUserData();
      final isBusiness = AccountTypeManager.isBusiness();
      
      String? imageUrl;
      if (isBusiness) {
        // For business accounts, get business logo
        final businessId = userData?['businessId'] as String?;
        if (businessId != null) {
          try {
            final business = await BusinessService.getBusinessById(businessId);
            imageUrl = business?.image;
          } catch (e) {
            print('Error fetching business logo: $e');
          }
        }
      } else {
        // For individual users, get profile image
        imageUrl = userData?['profileImageUrl'] as String?;
      }
      
      if (mounted) {
        setState(() {
          _currentUserImage = imageUrl;
          _isLoadingUserImage = false;
        });
        // Cache the image for future use
        if (imageUrl != null && imageUrl.isNotEmpty) {
          _cachedCurrentUserImage = imageUrl;
          // Preload current user image immediately
          if (mounted) {
            precacheImage(CachedNetworkImageProvider(imageUrl), context);
          }
        }
      }
    } catch (e) {
      print('Error loading current user image: $e');
      if (mounted) {
        setState(() => _isLoadingUserImage = false);
      }
    }
  }

  Widget _buildSampleMessages() {
    final sampleMessages = _getSampleMessages();
    
    // Translate sample messages immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _translateSampleMessages(sampleMessages);
    });
    
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding / 2,
      ),
      itemCount: sampleMessages.length,
      itemBuilder: (context, index) {
        final message = sampleMessages[index];
        final isMe = message['isMe'] as bool;
        final messageKey = 'sample_${widget.chatId}_$index';
        final originalText = message['text'] as String;
        final translatedText = _translatedMessages[messageKey] ?? originalText;

        // Check if previous message is from same sender
        final prevMessage = index < sampleMessages.length - 1
            ? sampleMessages[index + 1]
            : null;
        final isSameSender = prevMessage != null &&
            prevMessage['isMe'] == message['isMe'];
        
        // Check if next message is from same sender
        final nextMessage = index > 0
            ? sampleMessages[index - 1]
            : null;
        final isLastInGroup = nextMessage == null ||
            nextMessage['isMe'] != message['isMe'];

        // Only translate and show translation button for received messages (not sent by current user)
        final shouldTranslate = !isMe;
        
        // Detect source language immediately (synchronous) - only for received messages
        final detectedSourceLang = shouldTranslate 
            ? (_messageSourceLang[messageKey] ?? TranslationService.detectSourceLanguage(originalText))
            : null;
        final currentLang = Localizations.localeOf(context).languageCode;
        final hasTranslation = shouldTranslate && 
            detectedSourceLang != null && 
            detectedSourceLang != currentLang && 
            originalText.isNotEmpty &&
            isLastInGroup; // Only show translation button on last message in group
        final showOriginal = _showOriginalMessage[messageKey] ?? false;
        
        // Store detected language if not already stored (only for received messages)
        if (shouldTranslate && _messageSourceLang[messageKey] == null && originalText.isNotEmpty && detectedSourceLang != null) {
          _messageSourceLang[messageKey] = detectedSourceLang!;
        }
        
        // For sent messages, always use original text (no translation)
        // For received messages: if showing original, show originalText; otherwise show translatedText
        // Only use translatedText if it's different from originalText and not empty
        final useTranslated = !showOriginal && 
            translatedText.isNotEmpty && 
            translatedText != originalText;
        final displayText = isMe 
            ? originalText 
            : (showOriginal ? originalText : (useTranslated ? translatedText : originalText));
        
        // Determine message status for sample messages
        String? messageStatus;
        if (isMe) {
          // For sample messages, simulate status based on message age
          final messageTime = message['timestamp'] as Timestamp?;
          if (messageTime != null) {
            final age = DateTime.now().difference(messageTime.toDate());
            if (age.inMinutes < 1) {
              messageStatus = 'sent';
            } else if (age.inMinutes < 5) {
              messageStatus = 'delivered';
            } else {
              messageStatus = 'read';
            }
          } else {
            messageStatus = 'delivered';
          }
        }
        
        return _MessageBubble(
          text: displayText,
          isMe: isMe,
          timestamp: message['timestamp'] as Timestamp?,
          isSameSender: isSameSender,
          isLastInGroup: isLastInGroup,
          avatarImage: isMe ? _currentUserImage : widget.otherImage,
          originalText: hasTranslation ? originalText : null,
          sourceLang: hasTranslation ? detectedSourceLang : null,
          isShowingOriginal: showOriginal,
          onToggleOriginal: hasTranslation ? () {
            setState(() {
              _showOriginalMessage[messageKey] = !showOriginal;
            });
          } : null,
          messageStatus: messageStatus,
          onLongPress: () => _showMessageMenu(
            context, 
            messageKey, 
            displayText, 
            isMe, 
            messageStatus,
            message['timestamp'] as Timestamp?,
            null, // readAt not available for sample messages
          ),
          onSwipeReply: !isMe ? () => _replyToMessage(messageKey, displayText) : null,
        );
      },
    );
  }

  Future<void> _translateSampleMessages(List<Map<String, dynamic>> messages) async {
    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;
    
    // Detect source languages immediately (synchronous) and prepare translation tasks
    final List<Future<void>> translationTasks = [];
    
    for (int index = 0; index < messages.length; index++) {
      final message = messages[index];
      final isMe = message['isMe'] as bool;
      
      // Only translate received messages (not sent by current user)
      if (isMe) continue;
      
      final messageKey = 'sample_${widget.chatId}_$index';
      final originalText = message['text'] as String;
      
      if (originalText.isEmpty) continue;
      
      // Detect and store source language immediately (synchronous)
      if (!_messageSourceLang.containsKey(messageKey)) {
        final sourceLang = TranslationService.detectSourceLanguage(originalText);
        _messageSourceLang[messageKey] = sourceLang;
      }
      
      // Skip translation if already translated
      if (_translatedMessages.containsKey(messageKey)) continue;
      
      final sourceLang = _messageSourceLang[messageKey]!;
      
      // If source == target, no translation needed
      if (sourceLang == targetLanguage) {
        _translatedMessages[messageKey] = originalText;
        continue;
      }
      
      // Add translation task (will run in parallel)
      translationTasks.add(_translateSingleSampleMessage(messageKey, originalText, sourceLang, targetLanguage));
    }
    
    // Trigger UI update with detected source languages
    if (mounted && _messageSourceLang.isNotEmpty) {
      setState(() {});
    }
    
    // Translate all messages in parallel for maximum speed
    if (translationTasks.isNotEmpty) {
      await Future.wait(translationTasks);
    }
  }

  Future<void> _translateSingleSampleMessage(String messageKey, String originalText, String sourceLang, String targetLanguage) async {
    try {
      final translated = await TranslationService.translateSimple(
        originalText,
        sourceLang,
        targetLanguage,
      );
      if (mounted) {
        setState(() {
          _translatedMessages[messageKey] = translated;
        });
      }
    } catch (e) {
      // If translation fails, use original text
      if (mounted) {
        setState(() {
          _translatedMessages[messageKey] = originalText;
        });
      }
    }
  }

  List<Map<String, dynamic>> _getSampleMessages() {
    final now = DateTime.now();
    final isBusiness = widget.isBusiness;
    
    // Generate sample conversation based on chat ID
    if (widget.chatId == 'sample_1') {
      return [
        {
          'text': isBusiness ? 'Спасибо за вашу помощь!' : 'Мы готовы помочь вам!',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(minutes: 30))),
        },
        {
          'text': isBusiness ? 'Все было отлично!' : 'Рады были помочь!',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(minutes: 25))),
        },
        {
          'text': isBusiness ? 'Буду рекомендовать ваши услуги' : 'Спасибо за отзыв!',
          'isMe': isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(minutes: 20))),
        },
      ];
    } else if (widget.chatId == 'sample_2') {
      return [
        {
          'text': isBusiness ? 'Можем ли мы назначить встречу?' : 'Конечно! Когда вам удобно?',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 2))),
        },
        {
          'text': isBusiness ? 'Завтра в 14:00 подойдет?' : 'Да, завтра в 14:00 отлично!',
          'isMe': isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 1, minutes: 50))),
        },
      ];
    } else if (widget.chatId == 'sample_3') {
      return [
        {
          'text': isBusiness ? 'Меня интересуют ваши услуги' : 'Мы будем рады помочь вам!',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
        },
        {
          'text': isBusiness ? 'Можете рассказать подробнее?' : 'Конечно! Какие услуги вас интересуют?',
          'isMe': isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 1, hours: -1))),
        },
      ];
    } else if (widget.chatId == 'sample_4') {
      return [
        {
          'text': isBusiness ? 'Увидимся завтра!' : 'До встречи! Будем ждать вас.',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 2))),
        },
      ];
    } else if (widget.chatId == 'sample_5') {
      return [
        {
          'text': isBusiness ? 'Спасибо за консультацию' : 'Рады были помочь! Обращайтесь в любое время.',
          'isMe': !isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
        },
        {
          'text': isBusiness ? 'Очень полезная информация' : 'Спасибо за обратную связь!',
          'isMe': isBusiness,
          'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 3, hours: -1))),
        },
      ];
    }
    
    // Default sample messages
    return [
      {
        'text': 'Hello!',
        'isMe': true,
        'timestamp': Timestamp.fromDate(now.subtract(const Duration(minutes: 10))),
      },
      {
        'text': 'Hi there!',
        'isMe': false,
        'timestamp': Timestamp.fromDate(now.subtract(const Duration(minutes: 5))),
      },
    ];
  }

  Future<void> _translateMessages(List<QueryDocumentSnapshot> messages) async {
    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;
    
    // Detect source languages immediately (synchronous) and prepare translation tasks
    final List<Future<void>> translationTasks = [];
    
    for (final messageDoc in messages) {
      final messageId = messageDoc.id;
      final message = messageDoc.data() as Map<String, dynamic>;
      final originalText = message['text'] ?? '';
      final senderId = message['senderId'] as String?;
      final isMe = senderId == _currentUserId;
      
      // Only translate received messages (not sent by current user)
      if (isMe) continue;
      
      if (originalText.isEmpty) continue;
      
      // Detect and store source language immediately (synchronous)
      if (!_messageSourceLang.containsKey(messageId)) {
        final sourceLang = TranslationService.detectSourceLanguage(originalText);
        _messageSourceLang[messageId] = sourceLang;
      }
      
      // Skip translation if already translated
      if (_translatedMessages.containsKey(messageId)) continue;
      
      final sourceLang = _messageSourceLang[messageId]!;
      
      // If source == target, no translation needed
      if (sourceLang == targetLanguage) {
        _translatedMessages[messageId] = originalText;
        continue;
      }
      
      // Add translation task (will run in parallel)
      translationTasks.add(_translateSingleMessage(messageId, originalText, sourceLang, targetLanguage));
    }
    
    // Trigger UI update with detected source languages
    if (mounted && _messageSourceLang.isNotEmpty) {
      setState(() {});
    }
    
    // Translate all messages in parallel for maximum speed
    if (translationTasks.isNotEmpty) {
      await Future.wait(translationTasks);
    }
  }

  Future<void> _translateSingleMessage(String messageId, String originalText, String sourceLang, String targetLanguage) async {
    try {
      final translated = await TranslationService.translateSimple(
        originalText,
        sourceLang,
        targetLanguage,
      );
      if (mounted) {
        setState(() {
          _translatedMessages[messageId] = translated;
        });
      }
    } catch (e) {
      // If translation fails, use original text
      if (mounted) {
        setState(() {
          _translatedMessages[messageId] = originalText;
        });
      }
    }
  }

  void _showMessageMenu(
    BuildContext context, 
    String messageId, 
    String messageText, 
    bool isMe,
    String? messageStatus,
    Timestamp? timestamp,
    [Timestamp? readAt]
  ) {
    final l10n = AppLocalizations.of(context)!;
    
    // Format status text
    String statusText = '';
    IconData statusIcon = Icons.info_outline;
    Color statusColor = Colors.grey;
    
    if (isMe && messageStatus != null) {
      switch (messageStatus) {
        case 'sent':
          statusText = l10n.messageSent;
          statusIcon = Icons.check;
          statusColor = Colors.grey;
          break;
        case 'delivered':
          statusText = l10n.messageDelivered;
          statusIcon = Icons.check;
          statusColor = Colors.grey;
          break;
        case 'read':
          statusText = l10n.messageRead;
          statusIcon = Icons.done_all;
          statusColor = primaryColor;
          break;
      }
    }
    
    // Format timestamp
    String timeText = '';
    if (timestamp != null) {
      final dateTime = timestamp.toDate();
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      
      if (difference.inDays == 0) {
        timeText = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays == 1) {
        timeText = 'Yesterday ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else {
        timeText = '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
    }
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Message info section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    isMe && messageStatus != null ? statusIcon : Icons.info_outline,
                    color: isMe && messageStatus != null ? statusColor : Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isMe && messageStatus != null)
                          Text(
                            statusText,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                              fontSize: 14,
                            ),
                          )
                        else if (!isMe)
                          Text(
                            l10n.messageSent,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        if (timeText.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              timeText,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        if (readAt != null && messageStatus == 'read')
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '${l10n.messageRead} at ${readAt.toDate().hour.toString().padLeft(2, '0')}:${readAt.toDate().minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.reply),
              title: Text(l10n.reply),
              onTap: () {
                Navigator.pop(context);
                _replyToMessage(messageId, messageText);
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward),
              title: Text(l10n.forward),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${l10n.forward} feature coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(l10n.copy),
              onTap: () {
                Navigator.pop(context);
                Clipboard.setData(ClipboardData(text: messageText));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.messageCopied)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: Text(l10n.deleteMessage, style: const TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteMessage(context, messageId);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMessage(BuildContext context, String messageId) {
    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteMessage),
        content: Text('${l10n.areYouSure} This message will be deleted for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMessage(messageId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMessage(String messageId) async {
    final l10n = AppLocalizations.of(context)!;
    
    if (widget.chatId.startsWith('sample_')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample messages cannot be deleted')),
      );
      return;
    }

    try {
      // Delete message from Firestore (this will remove it for both users since they share the same document)
      await _firestore
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.deleteMessage} successful')),
      );
    } catch (e) {
      print('Error deleting message: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to ${l10n.deleteMessage.toLowerCase()}')),
      );
    }
  }

  void _replyToMessage(String messageId, String messageText) {
    setState(() {
      _replyingToMessageId = messageId;
      _replyingToMessageText = messageText;
    });
    // Focus on text field
    FocusScope.of(context).requestFocus(FocusNode());
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _currentUserId == null) return;
    
    // For sample chats, just add to local state (don't save to Firestore)
    if (widget.chatId.startsWith('sample_')) {
      _messageController.clear();
      setState(() {
        _replyingToMessageId = null;
        _replyingToMessageText = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample conversations are read-only. Start a real conversation to send messages.')),
      );
      return;
    }

    final replyToId = _replyingToMessageId;
    _messageController.clear();
    setState(() {
      _replyingToMessageId = null;
      _replyingToMessageText = null;
    });

    try {
      // Use ChatService to send message (with reply info if available)
      await ChatService.sendMessage(widget.chatId, text);
      
      // Scroll to bottom
      _scrollToBottom();
    } catch (e) {
      print('Error sending message: $e');
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToSendMessage}: ${e.toString()}')),
      );
    }
  }


  void _showAttachmentMenu() {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: Text(l10n.attachImage),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.camera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: Text(l10n.attachDocument),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.imageAttachmentComingSoon)),
                );
              },
            ),
          ],
        ),
      ),
    ).then((source) {
      if (source != null) {
        _attachFile(source);
      }
    });
  }

  void _showOptionsMenu() {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.block),
              title: Text(l10n.blockUser),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.blockUserComingSoon)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.deleteChat),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.deleteChatComingSoon)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.report),
              title: Text(l10n.report),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.reportComingSoon)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _attachFile(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await ImageUploadService.pickImage(source: source);
      if (file != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.imageAttachmentComingSoon)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.failedToSendMessage)),
      );
    }
  }

  void _navigateToProfile() {
    if (widget.isBusiness) {
      // Navigate to business detail screen
      Navigator.pushNamed(
        context,
        productDetailsScreenRoute,
        arguments: widget.otherId,
      );
    } else {
      // Navigate to user profile screen
      Navigator.pushNamed(
        context,
        userProfileScreenRoute,
        arguments: {
          'userId': widget.otherId,
          'userName': widget.otherName,
          'userImage': widget.otherImage,
        },
      );
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: _navigateToProfile,
              child: CircleAvatar(
                radius: 20,
                backgroundImage: widget.otherImage != null && widget.otherImage!.isNotEmpty
                    ? CachedNetworkImageProvider(widget.otherImage!)
                    : null,
                child: widget.otherImage == null || widget.otherImage!.isEmpty
                    ? Text(
                        widget.otherName.isNotEmpty
                            ? widget.otherName[0].toUpperCase()
                            : '?',
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _navigateToProfile,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherName,
                      style: const TextStyle(fontSize: 16),
                    ),
                  widget.chatId.startsWith('sample_')
                      ? Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                  ),
                            ),
                          ],
                        )
                      : StreamBuilder<OnlineStatus?>(
                          stream: widget.isBusiness
                              ? PresenceService.streamUserOnlineStatus(widget.otherId)
                              : PresenceService.streamBusinessOnlineStatus(
                                  widget.otherId),
                          builder: (context, snapshot) {
                            final status = snapshot.data;
                            return Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: status?.isOnline == true ? Colors.green : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  status?.lastSeenText ?? 'Offline',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: status?.isOnline == true
                                        ? successColor
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'profile') {
                _navigateToProfile();
              } else if (value == 'attach') {
                _showAttachmentMenu();
              } else if (value == 'options') {
                _showOptionsMenu();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.viewProfile),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'attach',
                child: Row(
                  children: [
                    const Icon(Icons.attach_file, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.attachFile),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'options',
                child: Row(
                  children: [
                    const Icon(Icons.settings_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.moreOptions),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: widget.chatId.startsWith('sample_')
                ? _buildSampleMessages()
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('chats')
                        .doc(widget.chatId)
                        .collection('messages')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final messages = snapshot.data?.docs ?? [];

                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: defaultPadding),
                              Text(
                                l10n.startConversation,
                                style:
                                    Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Translate messages immediately
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _translateMessages(messages);
                      });

                      return ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding,
                          vertical: defaultPadding / 2,
                        ),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message =
                              messages[index].data() as Map<String, dynamic>;
                          final isMe = message['senderId'] == _currentUserId;
                          final messageId = messages[index].id;
                          final originalText = message['text'] ?? '';
                          final translatedText = _translatedMessages[messageId] ?? originalText;
                          
                          // Check if previous message is from same sender
                          final prevMessage = index < messages.length - 1
                              ? messages[index + 1].data() as Map<String, dynamic>
                              : null;
                          final isSameSender = prevMessage != null &&
                              prevMessage['senderId'] == message['senderId'];
                          
                          // Check if next message is from same sender
                          final nextMessage = index > 0
                              ? messages[index - 1].data() as Map<String, dynamic>
                              : null;
                          final isLastInGroup = nextMessage == null ||
                              nextMessage['senderId'] != message['senderId'];

                          // Only translate and show translation button for received messages (not sent by current user)
                          final shouldTranslate = !isMe;
                          
                          // Detect source language immediately (synchronous) - only for received messages
                          final detectedSourceLang = shouldTranslate 
                              ? (_messageSourceLang[messageId] ?? TranslationService.detectSourceLanguage(originalText))
                              : null;
                          final currentLang = Localizations.localeOf(context).languageCode;
                          final hasTranslation = shouldTranslate && 
                              detectedSourceLang != null && 
                              detectedSourceLang != currentLang && 
                              originalText.isNotEmpty &&
                              isLastInGroup; // Only show translation button on last message in group
                          final showOriginal = _showOriginalMessage[messageId] ?? false;
                          
                          // Store detected language if not already stored (only for received messages)
                          if (shouldTranslate && _messageSourceLang[messageId] == null && originalText.isNotEmpty && detectedSourceLang != null) {
                            _messageSourceLang[messageId] = detectedSourceLang!;
                          }
                          
                          // For sent messages, always use original text (no translation)
                          // For received messages: if showing original, show originalText; otherwise show translatedText
                          // Only use translatedText if it's different from originalText and not empty
                          final useTranslated = !showOriginal && 
                              translatedText.isNotEmpty && 
                              translatedText != originalText;
                          final displayText = isMe 
                              ? originalText 
                              : (showOriginal ? originalText : (useTranslated ? translatedText : originalText));
                          
                          // Get message status (read, delivered, sent)
                          String? messageStatus;
                          if (isMe) {
                            final isRead = message['isRead'] as bool? ?? false;
                            final readAt = message['readAt'] as Timestamp?;
                            if (isRead && readAt != null) {
                              messageStatus = 'read';
                            } else {
                              // Assume delivered if message exists
                              messageStatus = 'delivered';
                            }
                          }
                          
                          return _MessageBubble(
                            text: displayText,
                            isMe: isMe,
                            timestamp: message['createdAt'] as Timestamp?,
                            isSameSender: isSameSender,
                            isLastInGroup: isLastInGroup,
                            avatarImage: isMe ? _currentUserImage : widget.otherImage,
                            originalText: hasTranslation ? originalText : null,
                            sourceLang: hasTranslation ? detectedSourceLang : null,
                            isShowingOriginal: showOriginal,
                            onToggleOriginal: hasTranslation ? () {
                              setState(() {
                                _showOriginalMessage[messageId] = !showOriginal;
                              });
                            } : null,
                            messageStatus: messageStatus,
                            onLongPress: () => _showMessageMenu(
                              context, 
                              messageId, 
                              displayText, 
                              isMe, 
                              messageStatus,
                              message['createdAt'] as Timestamp?,
                              message['readAt'] as Timestamp?,
                            ),
                            onSwipeReply: !isMe ? () => _replyToMessage(messageId, displayText) : null,
                          );
                        },
                      );
              },
            ),
          ),

          // Reply indicator
          if (_replyingToMessageText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding, vertical: 8),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.reply, size: 20, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reply,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        Text(
                          _replyingToMessageText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      setState(() {
                        _replyingToMessageId = null;
                        _replyingToMessageText = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          // Message Input
          Container(
            padding: EdgeInsets.only(
              left: defaultPadding,
              right: defaultPadding,
              top: defaultPadding / 2,
              bottom: MediaQuery.of(context).padding.bottom + defaultPadding / 2,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () => _showAttachmentMenu(),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.typeMessage,
                      hintStyle: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final Timestamp? timestamp;
  final bool isSameSender;
  final bool isLastInGroup;
  final String? avatarImage;
  final String? originalText;
  final String? sourceLang;
  final bool isShowingOriginal;
  final VoidCallback? onToggleOriginal;
  final String? messageStatus; // 'sent', 'delivered', 'read'
  final VoidCallback? onLongPress;
  final VoidCallback? onSwipeReply;

  const _MessageBubble({
    required this.text,
    required this.isMe,
    this.timestamp,
    this.isSameSender = false,
    this.isLastInGroup = true,
    this.avatarImage,
    this.originalText,
    this.sourceLang,
    this.isShowingOriginal = false,
    this.onToggleOriginal,
    this.messageStatus,
    this.onLongPress,
    this.onSwipeReply,
  });

  @override
  Widget build(BuildContext context) {
    Widget messageContent = Padding(
      padding: EdgeInsets.only(
        bottom: isLastInGroup ? 16 : 6,
        top: isSameSender ? 4 : 12,
      ),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe && isLastInGroup) ...[
            CircleAvatar(
              radius: 16,
              backgroundImage: avatarImage != null && avatarImage!.isNotEmpty
                  ? CachedNetworkImageProvider(avatarImage!)
                  : null,
              backgroundColor: Theme.of(context).brightness == Brightness.dark 
                ? Colors.grey[800] 
                : Colors.grey[200],
              child: avatarImage == null || avatarImage!.isEmpty
                  ? Icon(
                      Icons.person,
                      size: 16,
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.grey[600] 
                          : Colors.grey[400],
                    )
                  : null,
            ),
            const SizedBox(width: 8),
          ] else if (!isMe) ...[
            const SizedBox(width: 40),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isMe 
                    ? primaryColor 
                    : (Theme.of(context).brightness == Brightness.dark 
                        ? Colors.grey[800] 
                        : Colors.grey[200]),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? (isLastInGroup ? 20 : 4) : 4),
                  bottomRight: Radius.circular(isMe ? 4 : (isLastInGroup ? 20 : 4)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: isMe 
                          ? Colors.white 
                          : Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  if (timestamp != null && isLastInGroup) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (sourceLang != null && onToggleOriginal != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: InkWell(
                              onTap: onToggleOriginal,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: (isMe ? Colors.white : Colors.grey[300])!.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isShowingOriginal ? Icons.translate : Icons.language,
                                      size: 10,
                                      color: isMe ? Colors.white70 : Colors.grey[700],
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      isShowingOriginal 
                                          ? '${AppLocalizations.of(context)!.originalMessage} (${sourceLang!.toUpperCase()})'
                                          : sourceLang!.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: isMe ? Colors.white70 : Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        Text(
                          _formatTime(timestamp!.toDate()),
                          style: TextStyle(
                            fontSize: 11,
                            color: isMe ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                        if (isMe && isLastInGroup && messageStatus != null) ...[
                          const SizedBox(width: 4),
                          _MessageStatusIndicator(status: messageStatus!),
                        ],
                      ],
                    ),
                  ] else if (sourceLang != null && onToggleOriginal != null) ...[
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: onToggleOriginal,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isMe ? Colors.white : Colors.grey[300])!.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isShowingOriginal ? Icons.translate : Icons.language,
                              size: 12,
                              color: isMe ? Colors.white70 : Colors.grey[700],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isShowingOriginal 
                                  ? '${AppLocalizations.of(context)!.originalMessage} (${sourceLang!.toUpperCase()})'
                                  : sourceLang!.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isMe && isLastInGroup) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundImage: avatarImage != null && avatarImage!.isNotEmpty
                  ? CachedNetworkImageProvider(avatarImage!)
                  : null,
              backgroundColor: Colors.white.withOpacity(0.3),
              child: avatarImage == null || avatarImage!.isEmpty
                  ? Icon(
                      Icons.person,
                      size: 16,
                      color: Colors.white70,
                    )
                  : null,
            ),
          ] else if (isMe) ...[
            const SizedBox(width: 40),
          ],
        ],
      ),
    );

    // Wrap with GestureDetector for long press
    messageContent = GestureDetector(
      onLongPress: onLongPress,
      child: messageContent,
    );

    // Wrap received messages with Dismissible for swipe-to-reply
    if (!isMe && onSwipeReply != null) {
      final uniqueKey = timestamp != null 
          ? 'message_${timestamp!.millisecondsSinceEpoch}_${text.hashCode}'
          : 'message_${text.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
      
      return Dismissible(
        key: Key(uniqueKey),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.reply, color: primaryColor, size: 24),
          ),
        ),
        onDismissed: (direction) {
          onSwipeReply?.call();
        },
        child: messageContent,
      );
    }

    return messageContent;
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays == 0) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}


class _MessageStatusIndicator extends StatelessWidget {
  final String status; // 'sent', 'delivered', 'read'

  const _MessageStatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    IconData icon;
    Color color;
    String tooltip;
    bool showCircle = false;
    
    switch (status) {
      case 'sent':
        icon = Icons.check;
        color = Colors.white70;
        tooltip = l10n.messageSent;
        break;
      case 'delivered':
        icon = Icons.check;
        color = Colors.white70;
        tooltip = l10n.messageDelivered;
        break;
      case 'read':
        icon = Icons.done_all;
        color = primaryColor; // Purple color
        tooltip = l10n.messageRead;
        showCircle = true; // Show white circle for read status
        break;
      default:
        icon = Icons.check;
        color = Colors.white70;
        tooltip = l10n.messageSent;
    }
    
    Widget indicator = Icon(
      icon,
      size: 14,
      color: color,
    );
    
    if (showCircle) {
      indicator = Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 14,
          color: color,
        ),
      );
    }
    
    return Tooltip(
      message: tooltip,
      child: indicator,
    );
  }
}

