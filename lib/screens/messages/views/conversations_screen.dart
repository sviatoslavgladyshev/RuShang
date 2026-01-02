import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop/components/online_status_indicator.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/messages/views/chat_screen.dart';
import 'package:shop/utils/account_type_manager.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot> _getChatsStream() {
    if (_currentUserId == null) {
      return const Stream.empty();
    }

    if (AccountTypeManager.isBusiness()) {
      // Business user - get chats where they are the business owner
      return _firestore
          .collection('chats')
          .where('businessOwnerId', isEqualTo: _currentUserId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastMessageAt', descending: true)
          .snapshots();
    } else {
      // Individual user - get chats where they are the user
      return _firestore
          .collection('chats')
          .where('userId', isEqualTo: _currentUserId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastMessageAt', descending: true)
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusiness = AccountTypeManager.isBusiness();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messages),
      ),
      body: _currentUserId == null
          ? Center(child: Text(l10n.pleaseLogin))
          : StreamBuilder<QuerySnapshot>(
              stream: _getChatsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final chats = snapshot.data?.docs ?? [];

                if (chats.isEmpty) {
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
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                        const SizedBox(height: defaultPadding / 2),
                        Text(
                          isBusiness
                              ? l10n.noMessagesBusinessDescription
                              : l10n.noMessagesUserDescription,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index].data() as Map<String, dynamic>;
                    final chatId = chats[index].id;

                    return _ConversationTile(
                      chatId: chatId,
                      chat: chat,
                      isBusiness: isBusiness,
                      currentUserId: _currentUserId!,
                    );
                  },
                );
              },
            ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final String chatId;
  final Map<String, dynamic> chat;
  final bool isBusiness;
  final String currentUserId;

  const _ConversationTile({
    required this.chatId,
    required this.chat,
    required this.isBusiness,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    // Get the other party's info
    final String otherName = isBusiness
        ? (chat['userName'] ?? 'User')
        : (chat['businessName'] ?? 'Business');
    final String? otherImage =
        isBusiness ? chat['userImage'] : chat['businessImage'];
    final String otherId = isBusiness ? chat['userId'] : chat['businessId'];

    final String lastMessage = chat['lastMessage'] ?? '';
    final Timestamp? lastMessageAt = chat['lastMessageAt'];
    final int unreadCount = isBusiness
        ? (chat['unreadByBusiness'] ?? 0)
        : (chat['unreadByUser'] ?? 0);

    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              chatId: chatId,
              otherName: otherName,
              otherImage: otherImage,
              otherId: otherId,
              isBusiness: isBusiness,
            ),
          ),
        );
      },
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: otherImage != null ? NetworkImage(otherImage) : null,
            child: otherImage == null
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
            child: isBusiness
                ? StreamingUserOnlineStatus(userId: otherId, size: 14)
                : StreamingBusinessOnlineStatus(businessId: otherId, size: 14),
          ),
        ],
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              otherName,
              style: TextStyle(
                fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (lastMessageAt != null)
            Text(
              _formatTime(lastMessageAt.toDate()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: unreadCount > 0 ? primaryColor : Colors.grey[600],
                  ),
            ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: unreadCount > 0 ? Colors.black87 : Colors.grey[600],
                fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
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

