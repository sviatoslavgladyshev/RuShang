import 'package:flutter/material.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/components/custom_ui.dart';

/// Screen to start a new chat with a business
/// Supports both user-to-business and B2B chats
class StartChatScreen extends StatefulWidget {
  final String businessId;
  final String businessName;
  final String? businessImage;
  final String businessOwnerId;
  final bool isB2B;
  final String? senderBusinessId;
  final String? senderBusinessName;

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

  @override
  State<StartChatScreen> createState() => _StartChatScreenState();
}

class _StartChatScreenState extends State<StartChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _startChat() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // Use backend API to get or create chat
      final chat = await ChatService.getOrCreateChat(widget.businessId, senderBusinessId: widget.senderBusinessId);
      if (chat == null) throw Exception('Failed to create or get chat');

      // Send the first message
      await ChatService.sendMessage(chat.id, message);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          createCustomPageRoute(child: ChatScreen(
              chatId: chat.id,
              otherName: widget.businessName,
              otherImage: widget.businessImage,
              otherId: widget.businessId,
              isBusiness: widget.isB2B,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, message: 'Error: $e');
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
      body: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Business Info
            Container(
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: widget.businessImage != null
                        ? NetworkImage(widget.businessImage!)
                        : null,
                    child: widget.businessImage == null
                        ? Text(
                            widget.businessName.isNotEmpty
                                ? widget.businessName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.businessName,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          l10n.sendingMessageTo,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            // Message Input
            Text(
              l10n.yourMessage,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: defaultPadding),
            AppTextField(
              controller: _messageController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              hintText: l10n.writeYourMessage,
            ),
            const Spacer(),

            // Send Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ShadcnPrimaryButton(
                onPressed: _isLoading ? null : _startChat,
                child: _isLoading
                    ? const AppSpinner(size: 5)
                    : Text(
                        l10n.sendMessage,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}

