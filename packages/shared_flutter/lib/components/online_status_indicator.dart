import 'package:flutter/material.dart';
import 'package:expandly/services/presence_service.dart';

/// A widget that displays online status with a colored indicator
class OnlineStatusIndicator extends StatelessWidget {
  final bool isOnline;
  final DateTime? lastSeenAt;
  final double size;
  final bool showText;

  const OnlineStatusIndicator({
    super.key,
    required this.isOnline,
    this.lastSeenAt,
    this.size = 12,
    this.showText = false,
  });

  /// Create from OnlineStatus model
  factory OnlineStatusIndicator.fromStatus({
    required OnlineStatus? status,
    double size = 12,
    bool showText = false,
  }) {
    return OnlineStatusIndicator(
      isOnline: status?.isOnline ?? false,
      lastSeenAt: status?.lastSeenAt,
      size: size,
      showText: showText,
    );
  }

  String get _lastSeenText {
    if (isOnline) return 'Online';
    if (lastSeenAt == null) return 'Offline';

    final now = DateTime.now();
    final difference = now.difference(lastSeenAt!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return 'Long time ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? Colors.black : Colors.grey;

    if (showText) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 2,
              ),
              boxShadow: isOnline
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 4,
                        spreadRadius: 1,
                      )
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _lastSeenText,
            style: TextStyle(
              fontSize: 12,
              color: isOnline ? Colors.black : Colors.grey,
              fontWeight: isOnline ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).scaffoldBackgroundColor,
          width: 2,
        ),
        boxShadow: isOnline
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 4,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
    );
  }
}

/// A widget that streams and displays online status for a user
class StreamingUserOnlineStatus extends StatelessWidget {
  final String userId;
  final double size;
  final bool showText;

  const StreamingUserOnlineStatus({
    super.key,
    required this.userId,
    this.size = 12,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OnlineStatus?>(
      stream: PresenceService.streamUserOnlineStatus(userId),
      builder: (context, snapshot) {
        final status = snapshot.data;
        return OnlineStatusIndicator.fromStatus(
          status: status,
          size: size,
          showText: showText,
        );
      },
    );
  }
}

/// A widget that streams and displays online status for a business
class StreamingBusinessOnlineStatus extends StatelessWidget {
  final String businessId;
  final double size;
  final bool showText;

  const StreamingBusinessOnlineStatus({
    super.key,
    required this.businessId,
    this.size = 12,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OnlineStatus?>(
      stream: PresenceService.streamBusinessOnlineStatus(businessId),
      builder: (context, snapshot) {
        final status = snapshot.data;
        return OnlineStatusIndicator.fromStatus(
          status: status,
          size: size,
          showText: showText,
        );
      },
    );
  }
}
