import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherName,
    this.otherImage,
    required this.otherId,
    required this.isBusiness,
  });

  final String chatId;
  final String otherName;
  final String? otherImage;
  final String otherId;
  final bool isBusiness;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _currentUserId;
  String? _currentSenderName;
  String? _errorMessage;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    ChatService.markAsRead(widget.chatId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    final userId = await AuthService.currentUserId();
    final userData = await UserService.getUserData();
    final senderName = userData?['businessName'] as String? ??
        userData?['firstName'] as String?;
    if (mounted) {
      setState(() {
        _currentUserId = userId;
        _currentSenderName = senderName;
      });
    }
  }

  Future<void> _sendMessage() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = l10n.messageRequired);
      return;
    }

    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    final senderName = _resolveSenderName(l10n);
    try {
      await ChatService.sendMessage(
        widget.chatId,
        text,
        notificationTitle: l10n.newMessageFrom(senderName),
        notificationBody: text,
      );
      _messageController.clear();
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: defaultDuration,
          curve: Curves.easeOut,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = l10n.failedToSendMessage);
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  String _resolveSenderName(AppLocalizations l10n) {
    final trimmed = _currentSenderName?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : l10n.messages;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(widget.otherName),
      ),
      useSafeArea: true,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: ChatService.getMessagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _CenteredMessage(message: l10n.errorOccurred);
                }
                if (!snapshot.hasData) {
                  return const Center(child: AppSpinner());
                }

                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return _CenteredMessage(message: l10n.noMessagesYet);
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ChatService.markAsRead(widget.chatId);
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(defaultPadding),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == _currentUserId;
                    return _MessageBubble(
                      message: message,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical: defaultPadding / 2,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: errorColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              defaultPadding,
              defaultPadding / 2,
              defaultPadding,
              defaultPadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _messageController,
                    hintText: l10n.typeMessage,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    enabled: !_isSending,
                    onSubmitted: (_) => _isSending ? null : _sendMessage(),
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                AppIconButton(
                  onPressed: _isSending ? null : _sendMessage,
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSent,
                    color: primaryColor,
                    size: 24,
                  ),
                  tooltip: l10n.send,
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
  const _MessageBubble({
    required this.message,
    required this.isMe,
  });

  final MessageModel message;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale).format(message.timestamp);
    final backgroundColor = isMe ? primaryColor : lightGreyColor;
    final foregroundColor = isMe ? whiteColor : blackColor;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: defaultPadding / 2),
          padding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: defaultPadding / 2,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(defaultBorderRadious),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(
                  color: foregroundColor.withValues(alpha: 0.65),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: blackColor60,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
