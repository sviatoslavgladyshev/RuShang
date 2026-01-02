import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/offers/views/create_offer_screen.dart';
import 'package:shop/services/business_offer_service.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<BusinessOfferModel> _activeOffers = [];
  List<BusinessOfferModel> _expiredOffers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadOffers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOffers() async {
    setState(() => _isLoading = true);
    try {
      final offers = await BusinessOfferService.getMyOffers();
      final now = DateTime.now();

      setState(() {
        _activeOffers = offers
            .where((o) =>
                o.isActive && (o.expiresAt == null || o.expiresAt!.isAfter(now)))
            .toList();
        _expiredOffers = offers
            .where((o) =>
                !o.isActive || (o.expiresAt != null && o.expiresAt!.isBefore(now)))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteOffer(BusinessOfferModel offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteOffer),
        content: Text(AppLocalizations.of(context)!.deleteOfferConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: errorColor),
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await BusinessOfferService.delete(offer.id);
      if (success) {
        _loadOffers();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.offerDeleted),
              backgroundColor: successColor,
            ),
          );
        }
      }
    }
  }

  Future<void> _toggleOfferStatus(BusinessOfferModel offer) async {
    bool success;
    if (offer.isActive) {
      success = await BusinessOfferService.deactivate(offer.id);
    } else {
      success = await BusinessOfferService.reactivate(offer.id);
    }

    if (success) {
      _loadOffers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myOffers),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: '${l10n.active} (${_activeOffers.length})'),
            Tab(text: '${l10n.expired} (${_expiredOffers.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const CreateOfferScreen()),
          );
          if (result == true) {
            _loadOffers();
          }
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.newOffer),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOffersList(_activeOffers, isActive: true),
                _buildOffersList(_expiredOffers, isActive: false),
              ],
            ),
    );
  }

  Widget _buildOffersList(List<BusinessOfferModel> offers,
      {required bool isActive}) {
    final l10n = AppLocalizations.of(context)!;

    if (offers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.local_offer_outlined : Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: defaultPadding),
            Text(
              isActive ? l10n.noActiveOffers : l10n.noExpiredOffers,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            if (isActive) ...[
              const SizedBox(height: defaultPadding),
              Text(
                l10n.createFirstOffer,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOffers,
      child: ListView.builder(
        padding: const EdgeInsets.all(defaultPadding),
        itemCount: offers.length,
        itemBuilder: (context, index) {
          final offer = offers[index];
          return _OfferCard(
            offer: offer,
            onEdit: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateOfferScreen(existingOffer: offer),
                ),
              );
              if (result == true) {
                _loadOffers();
              }
            },
            onDelete: () => _deleteOffer(offer),
            onToggleStatus: () => _toggleOfferStatus(offer),
          );
        },
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final BusinessOfferModel offer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const _OfferCard({
    required this.offer,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isExpired = offer.isExpired;

    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          if (offer.image != null)
            Stack(
              children: [
                Image.network(
                  offer.image!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 150,
                    color: Colors.grey[300],
                    child: const Center(child: Icon(Icons.image, size: 50)),
                  ),
                ),
                if (offer.discountPercent != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '-${offer.discountPercent!.toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isExpired ? errorColor : successColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isExpired ? l10n.expired : l10n.active,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // Content
          Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (offer.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    offer.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
                const SizedBox(height: defaultPadding),

                // Stats Row
                Row(
                  children: [
                    _StatChip(
                      icon: Icons.visibility,
                      value: offer.views.toString(),
                      label: l10n.views,
                    ),
                    const SizedBox(width: defaultPadding),
                    _StatChip(
                      icon: Icons.touch_app,
                      value: offer.clicks.toString(),
                      label: l10n.clicks,
                    ),
                    const Spacer(),
                    if (offer.expiresAt != null)
                      Text(
                        '${offer.daysRemaining} ${l10n.daysLeft}',
                        style: TextStyle(
                          color: offer.daysRemaining <= 3
                              ? errorColor
                              : Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: defaultPadding),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit, size: 18),
                        label: Text(l10n.edit),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onToggleStatus,
                        icon: Icon(
                          offer.isActive ? Icons.pause : Icons.play_arrow,
                          size: 18,
                        ),
                        label: Text(offer.isActive ? l10n.pause : l10n.activate),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      color: errorColor,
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
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

