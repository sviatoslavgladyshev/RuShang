import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/offers/views/create_offer_screen.dart';
import 'package:shop/screens/offers/views/offer_details_screen.dart';
import 'package:shop/screens/offers/views/connection_request_details_screen.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/services/b2b_offer_service.dart';
import 'package:shop/core/text_styles.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:shop/components/offers/connection_request_card.dart';
import 'package:shop/components/offers/offer_card.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  List<BusinessOfferModel> _activeOffers = [];
  List<BusinessOfferModel> _expiredOffers = [];
  List<B2BOfferModel> _connectionRequests = [];
  List<BusinessOfferModel> _filteredActiveOffers = [];
  List<BusinessOfferModel> _filteredExpiredOffers = [];
  List<B2BOfferModel> _filteredConnectionRequests = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _filterScrollController = ScrollController();
  String _selectedFilter = 'all'; // all, connections, active, expired, or category name
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterOffers);
    _loadOffers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filterScrollController.dispose();
    super.dispose();
  }

  void _filterOffers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredActiveOffers = _activeOffers.where((offer) {
        return offer.title.toLowerCase().contains(query) ||
            (offer.description?.toLowerCase().contains(query) ?? false) ||
            offer.businessName.toLowerCase().contains(query);
      }).toList();
      
      _filteredExpiredOffers = _expiredOffers.where((offer) {
        return offer.title.toLowerCase().contains(query) ||
            (offer.description?.toLowerCase().contains(query) ?? false) ||
            offer.businessName.toLowerCase().contains(query);
      }).toList();
      
      _filteredConnectionRequests = _connectionRequests.where((request) {
        return request.title.toLowerCase().contains(query) ||
            (request.description?.toLowerCase().contains(query) ?? false) ||
            request.senderBusinessName.toLowerCase().contains(query) ||
            request.offerType.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _loadOffers() async {
    setState(() => _isLoading = true);
    try {
      final offers = await BusinessOfferService.getMyOffers();
      final connectionRequests = await B2BOfferService.getMyOffers(status: 'pending');
      final now = DateTime.now();

      // Add sample offers if no offers exist
      List<BusinessOfferModel> allOffers = offers;
      if (offers.isEmpty) {
        allOffers = _getSampleOffers();
      }

      // Filter incoming connection requests
      List<B2BOfferModel> incomingRequests = connectionRequests
          .where((r) => r.direction == 'incoming' && r.status == 'pending')
          .toList();
      
      // If no connection requests from API, use sample data
      if (incomingRequests.isEmpty) {
        incomingRequests = _getSampleConnectionRequests();
      }

      setState(() {
        _activeOffers = allOffers
            .where((o) =>
                o.isActive && (o.expiresAt == null || o.expiresAt!.isAfter(now)))
            .toList();
        _expiredOffers = allOffers
            .where((o) =>
                !o.isActive || (o.expiresAt != null && o.expiresAt!.isBefore(now)))
            .toList();
        _connectionRequests = incomingRequests;
        // Extract unique categories from offers, excluding Beauty, Entertainment, and Restaurants
        _categories = [
          ...allOffers
              .where((o) => o.businessCategory != null && o.businessCategory!.isNotEmpty)
              .map((o) => o.businessCategory!)
              .where((category) => 
                  category.toLowerCase() != 'beauty' &&
                  category.toLowerCase() != 'entertainment' &&
                  category.toLowerCase() != 'restaurants')
              .toSet()
        ]..sort();
        _filterOffers();
        _isLoading = false;
      });
    } catch (e) {
      // If API fails, use sample data
      final sampleOffers = _getSampleOffers();
      setState(() {
        _activeOffers = sampleOffers;
        _expiredOffers = [];
        _connectionRequests = _getSampleConnectionRequests();
        // Extract unique categories from sample offers, excluding Beauty, Entertainment, and Restaurants
        _categories = [
          ...sampleOffers
              .where((o) => o.businessCategory != null && o.businessCategory!.isNotEmpty)
              .map((o) => o.businessCategory!)
              .where((category) => 
                  category.toLowerCase() != 'beauty' &&
                  category.toLowerCase() != 'entertainment' &&
                  category.toLowerCase() != 'restaurants')
              .toSet()
        ]..sort();
        _filterOffers();
        _isLoading = false;
      });
    }
  }

  List<BusinessOfferModel> _getSampleOffers() {
    final now = DateTime.now();
    return [
      BusinessOfferModel(
        id: 'sample1',
        ownerId: 'sample_owner',
        businessId: 'sample_business',
        businessName: 'My Business',
        businessImage: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80',
        businessCategory: 'Restaurants',
        title: 'Summer Sale - 30% Off',
        description: 'Get 30% off on all services this summer. Limited time offer!',
        image: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80',
        discountPercent: 30,
        views: 245,
        clicks: 18,
        isActive: true,
        expiresAt: now.add(const Duration(days: 15)),
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      BusinessOfferModel(
        id: 'sample2',
        ownerId: 'sample_owner',
        businessId: 'sample_business',
        businessName: 'My Business',
        businessImage: 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80',
        businessCategory: 'Entertainment',
        title: 'New Customer Special',
        description: 'Special discount for new customers. Use code WELCOME20',
        image: 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80',
        discountPercent: 20,
        promoCode: 'WELCOME20',
        views: 189,
        clicks: 32,
        isActive: true,
        expiresAt: now.add(const Duration(days: 30)),
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      BusinessOfferModel(
        id: 'sample3',
        ownerId: 'sample_owner',
        businessId: 'sample_business',
        businessName: 'My Business',
        businessImage: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        businessCategory: 'Beauty',
        title: 'Weekend Special',
        description: 'Enjoy our weekend special offers every Friday to Sunday',
        image: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        discountPercent: 15,
        views: 156,
        clicks: 24,
        isActive: true,
        expiresAt: now.add(const Duration(days: 7)),
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  List<B2BOfferModel> _getSampleConnectionRequests() {
    final now = DateTime.now();
    return [
      B2BOfferModel(
        id: 'b2b1',
        senderBusinessId: 'sender1',
        senderBusinessName: 'Tech Solutions Inc.',
        senderBusinessImage: 'https://images.unsplash.com/photo-1560179707-f14e90ef3623?w=400&q=80',
        senderBusinessOwnerId: 'owner1',
        targetBusinessId: 'target1',
        targetBusinessName: 'My Business',
        targetBusinessImage: null,
        targetBusinessOwnerId: 'my_owner',
        offerType: 'partnership',
        title: 'Partnership Opportunity',
        description: 'We would like to partner with you to offer combined services to our customers.',
        terms: 'Mutual referral program with 10% commission',
        proposedValue: 5000,
        currency: 'CNY',
        status: 'pending',
        createdAt: now.subtract(const Duration(days: 2)),
        direction: 'incoming',
      ),
      B2BOfferModel(
        id: 'b2b2',
        senderBusinessId: 'sender2',
        senderBusinessName: 'Marketing Pro',
        senderBusinessImage: 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400&q=80',
        senderBusinessOwnerId: 'owner2',
        targetBusinessId: 'target1',
        targetBusinessName: 'My Business',
        targetBusinessImage: null,
        targetBusinessOwnerId: 'my_owner',
        offerType: 'collaboration',
        title: 'Collaboration Proposal',
        description: 'Let\'s collaborate on a joint marketing campaign to reach more customers.',
        terms: 'Shared marketing costs and benefits',
        proposedValue: 3000,
        currency: 'CNY',
        status: 'pending',
        createdAt: now.subtract(const Duration(days: 1)),
        direction: 'incoming',
      ),
      B2BOfferModel(
        id: 'b2b3',
        senderBusinessId: 'sender3',
        senderBusinessName: 'Global Wholesale Co.',
        senderBusinessImage: 'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=400&q=80',
        senderBusinessOwnerId: 'owner3',
        targetBusinessId: 'target1',
        targetBusinessName: 'My Business',
        targetBusinessImage: null,
        targetBusinessOwnerId: 'my_owner',
        offerType: 'wholesale',
        title: 'Wholesale Partnership',
        description: 'Interested in purchasing your products/services in bulk at wholesale prices.',
        terms: 'Minimum order quantity: 100 units, 20% discount on bulk orders',
        proposedValue: 10000,
        currency: 'CNY',
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 12)),
        direction: 'incoming',
      ),
      B2BOfferModel(
        id: 'b2b4',
        senderBusinessId: 'sender4',
        senderBusinessName: 'Service Network Hub',
        senderBusinessImage: 'https://images.unsplash.com/photo-1556761175-4b46a572b786?w=400&q=80',
        senderBusinessOwnerId: 'owner4',
        targetBusinessId: 'target1',
        targetBusinessName: 'My Business',
        targetBusinessImage: null,
        targetBusinessOwnerId: 'my_owner',
        offerType: 'service',
        title: 'Service Integration Offer',
        description: 'We want to integrate your services into our platform and share revenue.',
        terms: 'Revenue sharing: 70% to you, 30% to us. We handle all platform costs.',
        proposedValue: 8000,
        currency: 'CNY',
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 6)),
        direction: 'incoming',
      ),
      B2BOfferModel(
        id: 'b2b5',
        senderBusinessId: 'sender5',
        senderBusinessName: 'Referral Partners LLC',
        senderBusinessImage: 'https://images.unsplash.com/photo-1551434678-e076c223a692?w=400&q=80',
        senderBusinessOwnerId: 'owner5',
        targetBusinessId: 'target1',
        targetBusinessName: 'My Business',
        targetBusinessImage: null,
        targetBusinessOwnerId: 'my_owner',
        offerType: 'referral',
        title: 'Referral Program Partnership',
        description: 'Join our referral network and earn commissions for every customer you refer.',
        terms: '15% commission on successful referrals, paid monthly',
        proposedValue: null,
        currency: 'CNY',
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 3)),
        direction: 'incoming',
      ),
    ];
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadOffers,
                child: CustomScrollView(
                  slivers: [
                  // Sticky header section with title, search bar, and filter pills
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyHeaderDelegate(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Add space between header and section title
                            SizedBox(height: defaultPadding),
                            // Section title
                            SectionTitle(
                              title: l10n.myOffers,
                            ),
                            const SizedBox(height: defaultPadding / 2),
                            // Search bar
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                              child: Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  style: const TextStyle(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: l10n.search,
                                    prefixIcon: const Icon(Icons.search, size: 20),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear, size: 20),
                                            onPressed: () {
                                              _searchController.clear();
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: defaultPadding * 0.75),
                            // Filter pills carousel
                            Padding(
                              padding: EdgeInsets.only(bottom: defaultPadding * 0.75),
                              child: SizedBox(
                                height: 32,
                                child: ListView(
                                  controller: _filterScrollController,
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                                  children: [
                                  _FilterPill(
                                    label: 'All',
                                    count: _activeOffers.length + _expiredOffers.length + _connectionRequests.length,
                                    isSelected: _selectedFilter == 'all',
                                    onTap: () => setState(() => _selectedFilter = 'all'),
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                  _FilterPill(
                                    label: 'Connections',
                                    count: _connectionRequests.length,
                                    isSelected: _selectedFilter == 'connections',
                                    onTap: () => setState(() => _selectedFilter = 'connections'),
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                  _FilterPill(
                                    label: l10n.active,
                                    count: _activeOffers.length,
                                    isSelected: _selectedFilter == 'active',
                                    onTap: () => setState(() => _selectedFilter = 'active'),
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                  _FilterPill(
                                    label: l10n.expired,
                                    count: _expiredOffers.length,
                                    isSelected: _selectedFilter == 'expired',
                                    onTap: () => setState(() => _selectedFilter = 'expired'),
                                  ),
                                  // Category pills (excluding Beauty, Entertainment, and Restaurants)
                                  ..._categories
                                      .where((category) => 
                                          category.toLowerCase() != 'beauty' &&
                                          category.toLowerCase() != 'entertainment' &&
                                          category.toLowerCase() != 'restaurants')
                                      .map((category) => [
                                    const SizedBox(width: defaultPadding / 2),
                                    _FilterPill(
                                      label: category,
                                      count: [
                                        ..._activeOffers.where((o) => o.businessCategory == category),
                                        ..._expiredOffers.where((o) => o.businessCategory == category),
                                      ].length,
                                      isSelected: _selectedFilter == category,
                                      onTap: () => setState(() => _selectedFilter = category),
                                    ),
                                  ]).expand((x) => x),
                                ],
                              ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                    // Content based on filter
                    ..._buildSliverContent(),
                  ],
                ),
              ),
      ),
      ),
    );
  }

  Widget _buildContent() {
    if (_selectedFilter == 'connections') {
      return _buildConnectionsList();
    } else if (_selectedFilter == 'active') {
      return _buildOffersList(_filteredActiveOffers, isActive: true);
    } else if (_selectedFilter == 'expired') {
      return _buildOffersList(_filteredExpiredOffers, isActive: false);
    } else if (_categories.contains(_selectedFilter)) {
      // Filter by category
      final categoryOffers = [
        ..._filteredActiveOffers.where((o) => o.businessCategory == _selectedFilter),
        ..._filteredExpiredOffers.where((o) => o.businessCategory == _selectedFilter),
      ];
      return _buildOffersList(categoryOffers, isActive: true);
    } else {
      return _buildAllContent();
    }
  }

  List<Widget> _buildSliverContent() {
    if (_selectedFilter == 'connections') {
      return _buildConnectionsSliver();
    } else if (_selectedFilter == 'active') {
      return _buildOffersSliver(_filteredActiveOffers, isActive: true);
    } else if (_selectedFilter == 'expired') {
      return _buildOffersSliver(_filteredExpiredOffers, isActive: false);
    } else if (_categories.contains(_selectedFilter)) {
      // Filter by category
      final categoryOffers = [
        ..._filteredActiveOffers.where((o) => o.businessCategory == _selectedFilter),
        ..._filteredExpiredOffers.where((o) => o.businessCategory == _selectedFilter),
      ];
      return _buildOffersSliver(categoryOffers, isActive: true);
    } else {
      return _buildAllSliverContent();
    }
  }

  /// Reusable method to create a section title in a sliver list
  Widget _buildSectionTitleSliver(String title, {bool isSmaller = false}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(
          top: isSmaller ? defaultPadding / 2 : defaultPadding,
          bottom: isSmaller ? defaultPadding / 8 : defaultPadding / 2,
        ),
        child: SectionTitle(
          title: title,
          textStyle: isSmaller
              ? Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
              : null,
        ),
      ),
    );
  }

  Widget _buildAllContent() {
    final l10n = AppLocalizations.of(context)!;
    final hasConnections = _filteredConnectionRequests.isNotEmpty;
    final hasActiveOffers = _filteredActiveOffers.isNotEmpty;
    final hasExpiredOffers = _filteredExpiredOffers.isNotEmpty;

    if (!hasConnections && !hasActiveOffers && !hasExpiredOffers) {
      return RefreshIndicator(
        onRefresh: _loadOffers,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_offer_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: defaultPadding),
              Text(
                l10n.noActiveOffers,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOffers,
      child: CustomScrollView(
        slivers: [
          // Connection requests section
          if (hasConnections)
            SliverToBoxAdapter(
              child: ClipRect(
                clipBehavior: Clip.hardEdge,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    _filteredConnectionRequests.length,
                    (index) {
                      final request = _filteredConnectionRequests[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          left: defaultPadding,
                          right: defaultPadding,
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ConnectionRequestDetailsScreen(
                                  request: request,
                                  onAccept: () {
                                    Navigator.pop(context);
                                    _handleAcceptRequest(request);
                                  },
                                  onReject: () {
                                    Navigator.pop(context);
                                    _handleRejectRequest(request);
                                  },
                                ),
                              ),
                            );
                          },
                          child: ConnectionRequestCard(
                            request: request,
                            onAccept: () => _handleAcceptRequest(request),
                            onReject: () => _handleRejectRequest(request),
                            overlapPrevious: index > 0,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          if (hasConnections && (hasActiveOffers || hasExpiredOffers))
            const SliverToBoxAdapter(
              child: SizedBox(height: defaultPadding),
            ),
          // Active offers section
          if (hasActiveOffers)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final offer = _filteredActiveOffers[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding / 4,
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OfferDetailsScreen(offer: offer),
                          ),
                        );
                      },
                      child: OfferCard(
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
                      ),
                    ),
                  );
                },
                childCount: _filteredActiveOffers.length,
              ),
            ),
          if (hasExpiredOffers)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final offer = _filteredExpiredOffers[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding / 4,
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OfferDetailsScreen(offer: offer),
                          ),
                        );
                      },
                      child: OfferCard(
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
                      ),
                    ),
                  );
                },
                childCount: _filteredExpiredOffers.length,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildAllSliverContent() {
    final l10n = AppLocalizations.of(context)!;
    final hasConnections = _filteredConnectionRequests.isNotEmpty;
    final hasActiveOffers = _filteredActiveOffers.isNotEmpty;
    final hasExpiredOffers = _filteredExpiredOffers.isNotEmpty;

    if (!hasConnections && !hasActiveOffers && !hasExpiredOffers) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: RefreshIndicator(
            onRefresh: _loadOffers,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    l10n.noActiveOffers,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      // Add spacing after header (same as spacing between cards)
      SliverToBoxAdapter(
        child: SizedBox(height: defaultPadding / 4),
      ),
      // Connection requests section - show only first 2 cards
      if (hasConnections) ...[
        _buildSectionTitleSliver(l10n.connectionRequestsTitle, isSmaller: true),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final request = _filteredConnectionRequests[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: defaultPadding,
                  top: index == 0 ? defaultPadding / 2 : 0,
                  bottom: defaultPadding * 0.75,
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConnectionRequestDetailsScreen(
                          request: request,
                          onAccept: () {
                            Navigator.pop(context);
                            _handleAcceptRequest(request);
                          },
                          onReject: () {
                            Navigator.pop(context);
                            _handleRejectRequest(request);
                          },
                        ),
                      ),
                    );
                  },
                  child: ConnectionRequestCard(
                    request: request,
                    onAccept: () => _handleAcceptRequest(request),
                    onReject: () => _handleRejectRequest(request),
                  ),
                ),
              );
            },
            childCount: _filteredConnectionRequests.length > 2 ? 2 : _filteredConnectionRequests.length,
          ),
        ),
        // Show "See All" button if there are more than 2 connection requests
        if (_filteredConnectionRequests.length > 2)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedFilter = 'connections';
                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: Colors.grey.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.viewAll,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right,
                        color: Theme.of(context).colorScheme.secondary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
      if (hasConnections && (hasActiveOffers || hasExpiredOffers))
        const SliverToBoxAdapter(
          child: SizedBox(height: defaultPadding),
        ),
      // Active offers section
      if (hasActiveOffers) ...[
        _buildSectionTitleSliver(l10n.activeOffersTitle, isSmaller: true),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final offer = _filteredActiveOffers[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: defaultPadding / 2,
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OfferDetailsScreen(offer: offer),
                      ),
                    );
                  },
                  child: OfferCard(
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
                  ),
                ),
              );
            },
            childCount: _filteredActiveOffers.length,
          ),
        ),
      ],
      if (hasExpiredOffers) ...[
        _buildSectionTitleSliver(l10n.expiredOffersTitle, isSmaller: true),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final offer = _filteredExpiredOffers[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: defaultPadding / 2,
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OfferDetailsScreen(offer: offer),
                      ),
                    );
                  },
                  child: OfferCard(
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
                  ),
                ),
              );
            },
            childCount: _filteredExpiredOffers.length,
          ),
        ),
      ],
    ];
  }

  Widget _buildConnectionsList() {
    final l10n = AppLocalizations.of(context)!;

    if (_filteredConnectionRequests.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadOffers,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.handshake_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: defaultPadding),
              Text(
                'No connection requests',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOffers,
      child: ListView.builder(
        padding: const EdgeInsets.all(defaultPadding),
        itemCount: _filteredConnectionRequests.length,
        itemBuilder: (context, index) {
          final request = _filteredConnectionRequests[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: defaultPadding),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConnectionRequestDetailsScreen(
                      request: request,
                      onAccept: () {
                        Navigator.pop(context);
                        _handleAcceptRequest(request);
                      },
                      onReject: () {
                        Navigator.pop(context);
                        _handleRejectRequest(request);
                      },
                    ),
                  ),
                );
              },
              child: ConnectionRequestCard(
                request: request,
                onAccept: () => _handleAcceptRequest(request),
                onReject: () => _handleRejectRequest(request),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildConnectionsSliver() {
    final l10n = AppLocalizations.of(context)!;

    if (_filteredConnectionRequests.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: RefreshIndicator(
            onRefresh: _loadOffers,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.handshake_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    'No connection requests',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      // Add spacing after header (same as spacing between cards)
      SliverToBoxAdapter(
        child: SizedBox(height: defaultPadding / 2),
      ),
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final request = _filteredConnectionRequests[index];
            return Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: defaultPadding,
                top: index == 0 ? defaultPadding / 2 : 0,
                bottom: defaultPadding * 0.75,
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConnectionRequestDetailsScreen(
                        request: request,
                        onAccept: () {
                          Navigator.pop(context);
                          _handleAcceptRequest(request);
                        },
                        onReject: () {
                          Navigator.pop(context);
                          _handleRejectRequest(request);
                        },
                      ),
                    ),
                  );
                },
                child: ConnectionRequestCard(
                  request: request,
                  onAccept: () => _handleAcceptRequest(request),
                  onReject: () => _handleRejectRequest(request),
                ),
              ),
            );
          },
          childCount: _filteredConnectionRequests.length,
        ),
      ),
    ];
  }

  Widget _buildOffersList(List<BusinessOfferModel> offers,
      {required bool isActive}) {
    final l10n = AppLocalizations.of(context)!;

    if (offers.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadOffers,
        child: Center(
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
          return Padding(
            padding: const EdgeInsets.only(bottom: defaultPadding / 2),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OfferDetailsScreen(offer: offer),
                  ),
                );
              },
              child: OfferCard(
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
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildOffersSliver(List<BusinessOfferModel> offers,
      {required bool isActive}) {
    final l10n = AppLocalizations.of(context)!;

    if (offers.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: RefreshIndicator(
            onRefresh: _loadOffers,
            child: Center(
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
            ),
          ),
        ),
      ];
    }

    return [
      // Add spacing after header (same as spacing between cards)
      SliverToBoxAdapter(
        child: SizedBox(height: defaultPadding / 2),
      ),
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final offer = offers[index];
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical: defaultPadding / 2,
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OfferDetailsScreen(offer: offer),
                    ),
                  );
                },
                child: OfferCard(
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
                ),
              ),
            );
          },
          childCount: offers.length,
        ),
      ),
    ];
  }

  Future<void> _handleAcceptRequest(B2BOfferModel request) async {
    try {
      // TODO: Implement accept request API call
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection request accepted'),
          backgroundColor: successColor,
        ),
      );
      _loadOffers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error accepting request: $e'),
          backgroundColor: errorColor,
        ),
      );
    }
  }

  Future<void> _handleRejectRequest(B2BOfferModel request) async {
    try {
      // TODO: Implement reject request API call
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection request rejected'),
        ),
      );
      _loadOffers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error rejecting request: $e'),
          backgroundColor: errorColor,
        ),
      );
    }
  }
}


class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.secondary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.secondary : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.white.withOpacity(0.3)
                      : Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Theme.of(context).colorScheme.secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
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


class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  double get minExtent => _calculateHeight();

  @override
  double get maxExtent => _calculateHeight();

  double _calculateHeight() {
    // Section title: ~48px + padding
    // Search bar: 40px + padding  
    // Filter pills: 32px + bottom padding (defaultPadding * 0.75)
    // Total height - matches actual rendered height
    return 149.0; // Matches actual paintExtent
  }

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}

