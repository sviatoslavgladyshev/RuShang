import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/b2b_offer_service.dart';

class B2BOffersScreen extends StatefulWidget {
  const B2BOffersScreen({super.key});

  @override
  State<B2BOffersScreen> createState() => _B2BOffersScreenState();
}

class _B2BOffersScreenState extends State<B2BOffersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<B2BOfferModel> _incomingOffers = [];
  List<B2BOfferModel> _outgoingOffers = [];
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
      final offers = await B2BOfferService.getMyOffers();
      if (mounted) {
        setState(() {
          _incomingOffers =
              offers.where((o) => o.direction == 'incoming').toList();
          _outgoingOffers =
              offers.where((o) => o.direction == 'outgoing').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading B2B offers: $e');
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
        title: Text(l10n.b2bOffers),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.incoming),
            Tab(text: l10n.outgoing),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOffersList(_incomingOffers, isIncoming: true),
                _buildOffersList(_outgoingOffers, isIncoming: false),
              ],
            ),
    );
  }

  Widget _buildOffersList(List<B2BOfferModel> offers, {required bool isIncoming}) {
    final l10n = AppLocalizations.of(context)!;

    if (offers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.handshake_outlined,
              size: 64,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            const SizedBox(height: defaultPadding),
            Text(
              isIncoming ? l10n.noIncomingOffers : l10n.noOutgoingOffers,
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
          return B2BOfferCard(
            offer: offers[index],
            isIncoming: isIncoming,
            onAccept: isIncoming ? () => _handleAccept(offers[index]) : null,
            onReject: isIncoming ? () => _handleReject(offers[index]) : null,
            onCancel: !isIncoming && offers[index].status == 'pending'
                ? () => _handleCancel(offers[index])
                : null,
          );
        },
      ),
    );
  }

  Future<void> _handleAccept(B2BOfferModel offer) async {
    final l10n = AppLocalizations.of(context)!;
    final success = await B2BOfferService.accept(offer.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.offerAccepted : l10n.errorOccurred),
        ),
      );
      if (success) _loadOffers();
    }
  }

  Future<void> _handleReject(B2BOfferModel offer) async {
    final l10n = AppLocalizations.of(context)!;
    final success = await B2BOfferService.reject(offer.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.offerRejected : l10n.errorOccurred),
        ),
      );
      if (success) _loadOffers();
    }
  }

  Future<void> _handleCancel(B2BOfferModel offer) async {
    final l10n = AppLocalizations.of(context)!;
    final success = await B2BOfferService.cancel(offer.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.offerCancelled : l10n.errorOccurred),
        ),
      );
      if (success) _loadOffers();
    }
  }
}

class B2BOfferCard extends StatelessWidget {
  const B2BOfferCard({
    super.key,
    required this.offer,
    required this.isIncoming,
    this.onAccept,
    this.onReject,
    this.onCancel,
  });

  final B2BOfferModel offer;
  final bool isIncoming;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      case 'expired':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  String _getOfferTypeText(AppLocalizations l10n, String type) {
    switch (type) {
      case 'partnership':
        return l10n.partnership;
      case 'collaboration':
        return l10n.collaboration;
      case 'wholesale':
        return l10n.wholesale;
      case 'referral':
        return l10n.referral;
      case 'service':
        return l10n.service;
      default:
        return l10n.other;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final businessName =
        isIncoming ? offer.senderBusinessName : offer.targetBusinessName;
    final businessImage =
        isIncoming ? offer.senderBusinessImage : offer.targetBusinessImage;

    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: NetworkImageWithLoader(
                    businessImage ?? '',
                    radius: 20,
                  ),
                ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        businessName,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _getOfferTypeText(l10n, offer.offerType),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: primaryColor,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(offer.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(defaultBorderRadious / 2),
                  ),
                  child: Text(
                    offer.status.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getStatusColor(offer.status),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),

            // Title
            Text(
              offer.title,
              style: Theme.of(context).textTheme.titleSmall,
            ),

            // Description
            if (offer.description != null) ...[
              const SizedBox(height: defaultPadding / 2),
              Text(
                offer.description!,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // Value
            if (offer.proposedValue != null) ...[
              const SizedBox(height: defaultPadding / 2),
              Row(
                children: [
                  Icon(
                    Icons.attach_money,
                    size: 16,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  Text(
                    '${offer.currency} ${offer.proposedValue!.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],

            // Date
            const SizedBox(height: defaultPadding / 2),
            Text(
              DateFormat.yMMMd().format(offer.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),

            // Actions
            if (offer.status == 'pending') ...[
              const SizedBox(height: defaultPadding),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onCancel != null)
                    TextButton(
                      onPressed: onCancel,
                      child: Text(l10n.cancel),
                    ),
                  if (onReject != null)
                    TextButton(
                      onPressed: onReject,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: Text(l10n.reject),
                    ),
                  if (onAccept != null) ...[
                    const SizedBox(width: defaultPadding / 2),
                    ElevatedButton(
                      onPressed: onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                      child: Text(l10n.accept),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

