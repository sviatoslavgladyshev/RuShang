import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final userId = await AuthService.currentUserId();
    if (mounted) {
      setState(() => _currentUserId = userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusiness = AccountTypeManager.isBusiness();

    return AppScaffold(
      useSafeArea: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              defaultPadding,
              defaultPadding,
              defaultPadding,
              defaultPadding / 2,
            ),
            child: Text(
              l10n.messages,
              style: const TextStyle(
                color: blackColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: _currentUserId == null
                ? _CenteredMessage(message: l10n.pleaseLogin)
                : StreamBuilder<List<ChatModel>>(
                    stream: ChatService.getChatsStream(
                      type: isBusiness ? 'business' : 'user',
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _CenteredMessage(message: l10n.errorOccurred);
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: AppSpinner());
                      }

                      final chats = snapshot.data!;
                      if (chats.isEmpty) {
                        return _CenteredMessage(
                          message: isBusiness
                              ? l10n.noMessagesBusinessDescription
                              : l10n.noMessagesUserDescription,
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding,
                          vertical: defaultPadding / 2,
                        ),
                        itemCount: chats.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: defaultPadding / 2),
                        itemBuilder: (context, index) {
                          return _ConversationTile(
                            chat: chats[index],
                            unreadCount: isBusiness
                                ? chats[index].unreadByBusiness
                                : chats[index].unreadByUser,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.chat,
    required this.unreadCount,
  });

  final ChatModel chat;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final latestAt = chat.latestMessageAt;
    final timeLabel =
        latestAt == null ? null : DateFormat.MMMd(locale).format(latestAt);
    final latestMessage = chat.latestMessage?.trim().isNotEmpty == true
        ? chat.latestMessage!
        : l10n.noMessagesYet;

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: defaultBorderRadious,
      boxShadow: const [],
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            pageBuilder: (_, __, ___) => ChatScreen(
              chatId: chat.id,
              otherName: chat.otherName,
              otherImage: chat.otherImage,
              otherId: chat.otherId,
              isBusiness: chat.isOtherBusiness,
            ),
          ),
        );
      },
      child: AppListTile(
        minLeadingWidth: 44,
        leading: _ChatAvatar(
          imageUrl: chat.otherImage,
          isBusiness: chat.isOtherBusiness,
        ),
        title: Text(chat.otherName),
        subtitle: Text(latestMessage),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (timeLabel != null)
              Text(
                timeLabel,
                style: const TextStyle(
                  color: blackColor60,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (unreadCount > 0) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({
    required this.imageUrl,
    required this.isBusiness,
  });

  final String? imageUrl;
  final bool isBusiness;

  @override
  Widget build(BuildContext context) {
    final icon = isBusiness
        ? HugeIcons.strokeRoundedStore03
        : HugeIcons.strokeRoundedUserCircle;

    return ClipOval(
      child: Container(
        width: 44,
        height: 44,
        color: lightGreyColor,
        child: imageUrl == null || imageUrl!.isEmpty
            ? Center(
                child: HugeIcon(
                  icon: icon,
                  color: blackColor60,
                  size: 22,
                ),
              )
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: HugeIcon(
                    icon: icon,
                    color: blackColor60,
                    size: 22,
                  ),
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
