import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/messages/views/chat_screen.dart';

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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _messageController = TextEditingController();
  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _startChat() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _currentUserId == null) return;

    setState(() => _isLoading = true);

    try {
      // Get current user info
      final userDoc =
          await _firestore.collection('users').doc(_currentUserId).get();
      final userData = userDoc.data() ?? {};

      String chatId;

      if (widget.isB2B && widget.senderBusinessId != null) {
        // B2B Chat
        // Check if B2B chat already exists
        var existingChat = await _firestore
            .collection('chats')
            .where('chatType', isEqualTo: 'b2b')
            .where('senderBusinessId', isEqualTo: widget.senderBusinessId)
            .where('businessId', isEqualTo: widget.businessId)
            .limit(1)
            .get();

        // Also check reverse direction
        if (existingChat.docs.isEmpty) {
          existingChat = await _firestore
              .collection('chats')
              .where('chatType', isEqualTo: 'b2b')
              .where('senderBusinessId', isEqualTo: widget.businessId)
              .where('businessId', isEqualTo: widget.senderBusinessId)
              .limit(1)
              .get();
        }

        if (existingChat.docs.isNotEmpty) {
          chatId = existingChat.docs.first.id;
          await _firestore.collection('chats').doc(chatId).update({
            'isActive': true,
          });
        } else {
          // Get sender business info
          final senderBusinessDoc = await _firestore
              .collection('businesses')
              .doc(widget.senderBusinessId)
              .get();
          final senderBusinessData = senderBusinessDoc.data() ?? {};

          // Create new B2B chat
          final chatDoc = await _firestore.collection('chats').add({
            'chatType': 'b2b',
            'senderBusinessId': widget.senderBusinessId,
            'senderBusinessOwnerId': _currentUserId,
            'senderBusinessName': widget.senderBusinessName ?? senderBusinessData['title'] ?? 'Business',
            'senderBusinessImage': senderBusinessData['image'],
            'businessId': widget.businessId,
            'businessName': widget.businessName,
            'businessImage': widget.businessImage,
            'businessOwnerId': widget.businessOwnerId,
            // Legacy fields for compatibility
            'userId': _currentUserId,
            'userName': widget.senderBusinessName ?? senderBusinessData['title'] ?? 'Business',
            'userImage': senderBusinessData['image'],
            'lastMessage': message,
            'lastMessageAt': FieldValue.serverTimestamp(),
            'unreadBySender': 0,
            'unreadByReceiver': 1,
            'unreadByUser': 0,
            'unreadByBusiness': 1,
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
          chatId = chatDoc.id;
        }

        // Add first message with B2B sender type
        await _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .add({
          'text': message,
          'senderId': _currentUserId,
          'senderType': 'sender_business',
          'senderBusinessId': widget.senderBusinessId,
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });

        // Update last message
        await _firestore.collection('chats').doc(chatId).update({
          'lastMessage': message,
          'lastMessageAt': FieldValue.serverTimestamp(),
          'lastMessageSenderType': 'sender_business',
          'unreadByReceiver': FieldValue.increment(1),
          'unreadByBusiness': FieldValue.increment(1),
        });
      } else {
        // Regular user-to-business chat
        final existingChat = await _firestore
            .collection('chats')
            .where('userId', isEqualTo: _currentUserId)
            .where('businessId', isEqualTo: widget.businessId)
            .limit(1)
            .get();

        if (existingChat.docs.isNotEmpty) {
          chatId = existingChat.docs.first.id;
          await _firestore.collection('chats').doc(chatId).update({
            'isActive': true,
          });
        } else {
          final chatDoc = await _firestore.collection('chats').add({
            'chatType': 'user_to_business',
            'userId': _currentUserId,
            'userName': '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'.trim(),
            'userEmail': userData['email'],
            'userImage': userData['profileImageUrl'],
            'businessId': widget.businessId,
            'businessName': widget.businessName,
            'businessImage': widget.businessImage,
            'businessOwnerId': widget.businessOwnerId,
            'lastMessage': message,
            'lastMessageAt': FieldValue.serverTimestamp(),
            'unreadByBusiness': 1,
            'unreadByUser': 0,
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
          chatId = chatDoc.id;
        }

        // Add first message
        await _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .add({
          'text': message,
          'senderId': _currentUserId,
          'senderType': 'user',
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });

        // Update last message
        await _firestore.collection('chats').doc(chatId).update({
          'lastMessage': message,
          'lastMessageAt': FieldValue.serverTimestamp(),
          'unreadByBusiness': FieldValue.increment(1),
        });
      }

      if (mounted) {
        // Navigate to chat screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              chatId: chatId,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: errorColor,
          ),
        );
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

    return Scaffold(
      appBar: AppBar(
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
            TextField(
              controller: _messageController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.writeYourMessage,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const Spacer(),

            // Send Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _startChat,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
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

