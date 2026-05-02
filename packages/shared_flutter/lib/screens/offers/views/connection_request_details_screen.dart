import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:intl/intl.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/b2b_offer_service.dart';
import 'package:expandly/components/network_image_with_loader.dart';

class ConnectionRequestDetailsScreen extends StatelessWidget {
  final B2BOfferModel request;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const ConnectionRequestDetailsScreen({
    super.key,
    required this.request,
    this.onAccept,
    this.onReject,
  });

  // --- Theme Tokens (Matches OfferDetailsScreen) ---
  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  Color bgPrimary(BuildContext context) =>
      isDark(context) ? const Color(0xFF09090B) : Colors.white;
  Color bgSecondary(BuildContext context) =>
      isDark(context) ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
  Color borderColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
  Color textMain(BuildContext context) =>
      isDark(context) ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
  Color textMuted(BuildContext context) =>
      isDark(context) ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

  String _getOfferTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'partnership':
        return 'Partnership';
      case 'collaboration':
        return 'Collaboration';
      case 'wholesale':
        return 'Wholesale';
      case 'referral':
        return 'Referral';
      case 'service':
        return 'Service';
      default:
        return 'Other';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');
    final primaryBackground = bgPrimary(context);
    final outlineColor = borderColor(context);
    final primaryText = textMain(context);

    // Logic to show footer actions
    final showActions =
        request.status == 'pending' && request.direction == 'incoming';

    return Container(
      color: primaryBackground,
      child: SafeArea(
        child: AppScaffold(
          backgroundColor: primaryBackground,
          body: Column(
            children: [
              // 1. Custom Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: outlineColor)),
                ),
                child: Row(
                  children: [
                    _ShadcnIconButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                      isDark: isDark(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.connectionRequestDetails,
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            'ID: ${request.senderBusinessId.substring(0, 8)}...',
                            style: TextStyle(
                              color: textMuted(context),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Hero: Business & Status ---
                      _buildBusinessHero(context),

                      const SizedBox(height: 32),

                      // --- Request Title & Description ---
                      const _SectionHeader(title: "Request Overview"),
                      Text(
                        request.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryText,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (request.description != null)
                        Text(
                          request.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: textMain(context).withValues(alpha: 0.9),
                            height: 1.6,
                          ),
                        ),

                      const SizedBox(height: 32),

                      // --- Commercial Terms (Value & Conditions) ---
                      if (request.proposedValue != null ||
                          request.terms != null)
                        _buildTermsSection(context, l10n),

                      if (request.proposedValue != null ||
                          request.terms != null)
                        const SizedBox(height: 32),

                      // --- Timeline ---
                      _SectionHeader(title: l10n.timeline),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: outlineColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            _TimelineItem(
                              icon: Icons.create_new_folder_outlined,
                              label: l10n.created,
                              date: dateFormat.format(request.createdAt),
                              isFirst: true,
                            ),
                            if (request.validUntil != null)
                              _TimelineItem(
                                icon: Icons.event_busy_outlined,
                                label: l10n.validUntil,
                                date: dateFormat.format(request.validUntil!),
                                isDestructive: request.validUntil!
                                    .isBefore(DateTime.now()),
                              ),
                            if (request.respondedAt != null)
                              _TimelineItem(
                                icon: request.status == 'rejected'
                                    ? Icons.cancel_outlined
                                    : Icons.check_circle_outline,
                                label: l10n.respondedAt,
                                date: dateFormat.format(request.respondedAt!),
                                isLast: true,
                              ),
                          ],
                        ),
                      ),

                      // --- Response Message ---
                      if (request.responseMessage != null) ...[
                        const SizedBox(height: 32),
                        _SectionHeader(title: l10n.responseMessage),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: request.status == 'accepted'
                                ? (isDark(context)
                                    ? const Color(0xFF064E3B)
                                    : const Color(0xFFECFDF5))
                                : (isDark(context)
                                    ? const Color(0xFF450A0A)
                                    : const Color(0xFFFEF2F2)),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: request.status == 'accepted'
                                  ? (isDark(context)
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF10B981)
                                          .withValues(alpha: 0.3))
                                  : (isDark(context)
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFEF4444)
                                          .withValues(alpha: 0.3)),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    request.status == 'accepted'
                                        ? Icons.check_circle
                                        : Icons.error_outline,
                                    size: 16,
                                    color: request.status == 'accepted'
                                        ? (isDark(context)
                                            ? const Color(0xFF34D399)
                                            : const Color(0xFF059669))
                                        : (isDark(context)
                                            ? const Color(0xFFFCA5A5)
                                            : const Color(0xFFDC2626)),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    request.status == 'accepted'
                                        ? "Accepted"
                                        : "Rejected",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: request.status == 'accepted'
                                          ? (isDark(context)
                                              ? const Color(0xFF34D399)
                                              : const Color(0xFF059669))
                                          : (isDark(context)
                                              ? const Color(0xFFFCA5A5)
                                              : const Color(0xFFDC2626)),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                request.responseMessage!,
                                style: TextStyle(
                                  color: textMain(context),
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Bottom spacing for sticky footer
                      if (showActions) const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              // 3. Sticky Action Footer (Only if Pending)
              if (showActions)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryBackground,
                    border: Border(top: BorderSide(color: outlineColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ShadcnButton(
                          label: l10n.reject ?? 'Reject',
                          onTap: onReject ?? () {},
                          isDestructive: true,
                          isOutline: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ShadcnButton(
                          label: l10n.accept ?? 'Accept',
                          onTap: onAccept ?? () {},
                          isPrimary: true,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets ---

  Widget _buildBusinessHero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor(context)),
        borderRadius: BorderRadius.circular(12),
        color: bgSecondary(context).withValues(alpha: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor(context)),
              color: bgPrimary(context),
            ),
            clipBehavior: Clip.antiAlias,
            child: request.senderBusinessImage != null
                ? NetworkImageWithLoader(request.senderBusinessImage!,
                    fit: BoxFit.cover)
                : Icon(Icons.business, color: textMuted(context)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getOfferTypeLabel(request.offerType).toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textMuted(context),
                        letterSpacing: 0.5,
                      ),
                    ),
                    _StatusBadge(status: request.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  request.senderBusinessName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textMain(context),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 12, color: textMuted(context)),
                    const SizedBox(width: 4),
                    Text(
                      'Shanghai, China', // Placeholder
                      style: TextStyle(fontSize: 12, color: textMuted(context)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: "Commercial Terms"),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor(context)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              if (request.proposedValue != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.proposedValue,
                              style: TextStyle(
                                  fontSize: 12, color: textMuted(context))),
                          const SizedBox(height: 4),
                          Text(
                            '${request.proposedValue!.toStringAsFixed(2)} ${request.currency}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: textMain(context),
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark(context)
                              ? const Color(0xFF064E3B)
                              : const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.attach_money,
                          color: isDark(context)
                              ? const Color(0xFF34D399)
                              : const Color(0xFF059669),
                        ),
                      )
                    ],
                  ),
                ),
              if (request.proposedValue != null && request.terms != null)
                AppDivider(color: borderColor(context)),
              if (request.terms != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description_outlined,
                              size: 14, color: textMuted(context)),
                          const SizedBox(width: 8),
                          Text(l10n.termsAndConditions,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textMuted(context))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.terms!,
                        style: TextStyle(
                            fontSize: 14,
                            color: textMain(context),
                            height: 1.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER COMPONENTS
// -----------------------------------------------------------------------------

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String date;
  final bool isFirst;
  final bool isLast;
  final bool isDestructive;

  const _TimelineItem({
    required this.icon,
    required this.label,
    required this.date,
    this.isFirst = false,
    this.isLast = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Container(
      decoration: BoxDecoration(
        border: !isLast ? Border(bottom: BorderSide(color: borderColor)) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isDestructive ? Colors.red : textMuted),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  fontSize: 13, color: textMuted, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(date,
              style: TextStyle(
                  fontSize: 13,
                  color: isDestructive ? Colors.red : textMain,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B),
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _ShadcnIconButton(
      {required this.icon, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: Colors.transparent,
          border: Border.all(
              color:
                  isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7)),
        ),
        child: Icon(icon,
            size: 18,
            color: isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B)),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    bool isSuccess = s == 'accepted';
    bool isWarning = s == 'pending';
    bool isDestructive = s == 'rejected' || s == 'cancelled' || s == 'expired';

    Color bg, text;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSuccess) {
      bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5);
      text = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
    } else if (isWarning) {
      bg = isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB);
      text = isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706);
    } else if (isDestructive) {
      bg = isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2);
      text = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
    } else {
      bg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
      text = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: text.withValues(alpha: 0.1)),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: text),
      ),
    );
  }
}

class _ShadcnButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isPrimary;
  final bool isOutline;

  const _ShadcnButton({
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isPrimary = false,
    this.isOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg = Colors.transparent;
    Color border = Colors.transparent;
    Color text = isDark ? Colors.white : const Color(0xFF09090B);

    if (isPrimary) {
      bg = isDark ? Colors.white : const Color(0xFF09090B);
      text = isDark ? const Color(0xFF09090B) : Colors.white;
    } else if (isDestructive) {
      if (isOutline) {
        text = Colors.red;
        border = Colors.red.withValues(alpha: 0.5);
        bg = Colors.red.withValues(alpha: 0.05);
      } else {
        bg = Colors.red;
        text = Colors.white;
      }
    } else if (isOutline) {
      border = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
      text = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: text,
          ),
        ),
      ),
    );
  }
}
