import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

class StartChatScreen extends StatefulWidget {
  const StartChatScreen({
    super.key,
    required this.businessId,
    required this.businessName,
    this.businessImage,
    required this.businessOwnerId,
    this.isB2B = false,
    this.senderBusinessId,
    this.senderBusinessName,
  });

  final String businessId;
  final String businessName;
  final String? businessImage;
  final String businessOwnerId;
  final bool isB2B;
  final String? senderBusinessId;
  final String? senderBusinessName;

  @override
  State<StartChatScreen> createState() => _StartChatScreenState();
}

class _StartChatScreenState extends State<StartChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  String? _senderName;

  @override
  void initState() {
    super.initState();
    _loadSenderName();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadSenderName() async {
    final data = await UserService.getUserData();
    final name =
        data?['businessName'] as String? ?? data?['firstName'] as String?;
    if (mounted) {
      setState(() => _senderName = name);
    }
  }

  Future<void> _startChat() async {
    final l10n = AppLocalizations.of(context)!;
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _errorMessage = l10n.messageRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final chat = await ChatService.getOrCreateChat(
        widget.businessId,
        senderBusinessId: widget.senderBusinessId,
      );
      if (chat == null) {
        throw StateError(l10n.failedToOpenChat);
      }

      final senderName = _senderName?.trim().isNotEmpty == true
          ? _senderName!.trim()
          : l10n.messages;
      await ChatService.sendMessage(
        chat.id,
        message,
        notificationTitle: l10n.newMessageFrom(senderName),
        notificationBody: message,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => ChatScreen(
            chatId: chat.id,
            otherName: widget.businessName,
            otherImage: widget.businessImage,
            otherId: widget.businessId,
            isBusiness: true,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = l10n.failedToOpenChat);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.newMessage),
      ),
      useSafeArea: true,
      body: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              boxShadow: const [],
              child: Row(
                children: [
                  _BusinessAvatar(imageUrl: widget.businessImage),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.businessName,
                          style: const TextStyle(
                            color: blackColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.sendingMessageTo,
                          style: const TextStyle(
                            color: blackColor60,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: defaultPadding),
            Text(
              l10n.yourMessage,
              style: const TextStyle(
                color: blackColor,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: defaultPadding / 2),
            AppTextField(
              controller: _messageController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              hintText: l10n.writeYourMessage,
              enabled: !_isLoading,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: defaultPadding / 2),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: errorColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Spacer(),
            ShadcnPrimaryButton(
              onPressed: _isLoading ? null : _startChat,
              loading: _isLoading,
              child: Text(l10n.sendMessage),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessAvatar extends StatelessWidget {
  const _BusinessAvatar({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: 56,
        height: 56,
        color: lightGreyColor,
        child: imageUrl == null || imageUrl!.isEmpty
            ? const Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedStore03,
                  color: blackColor60,
                  size: 28,
                ),
              )
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedStore03,
                    color: blackColor60,
                    size: 28,
                  ),
                ),
              ),
      ),
    );
  }
}
