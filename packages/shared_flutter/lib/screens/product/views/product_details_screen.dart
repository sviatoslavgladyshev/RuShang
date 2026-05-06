import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/components/custom_modal_bottom_sheet.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/product/views/product_returns_screen.dart';
import 'package:expandly/screens/messages/views/start_chat_screen.dart';
import 'package:expandly/screens/b2b/views/create_b2b_offer_screen.dart';
import 'package:expandly/screens/booking/views/booking_screen.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/services/favorite_service.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/utils/category_translator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:expandly/route/screen_export.dart';

import 'components/notify_me_card.dart';
import 'components/product_images.dart';
import 'components/product_info.dart';
import 'components/product_list_tile.dart';
import '../../../components/review_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen(
      {super.key, this.isProductAvailable = true, this.businessId});

  final bool isProductAvailable;
  final String? businessId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  BusinessModel? _business;
  bool _isLoadingBusiness = false;
  bool _isFavorite = false;
  String? _userBusinessId;
  String? _userBusinessName;
  List<CouponModel> _publicCoupons = [];
  List<BusinessServiceCatalogModel> _services = [];
  static BusinessModel? _cachedBusiness;
  static String? _cachedBusinessId;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.businessId != null) {
      _loadBusiness();
    }
    if (AccountTypeManager.isBusiness()) {
      _loadUserBusiness();
    }
  }

  Future<void> _loadBusiness() async {
    if (widget.businessId == null) return;

    if (_cachedBusiness != null && _cachedBusinessId == widget.businessId) {
      if (mounted) {
        setState(() {
          _business = _cachedBusiness;
          _isLoadingBusiness = false;
        });
      }
      return;
    }

    setState(() => _isLoadingBusiness = true);
    try {
      final business = await BusinessService.getBusinessById(widget.businessId!);
      final coupons =
          await CouponService.getBusinessCoupons(widget.businessId!);
      final services = await BusinessServiceCatalogService.getBusinessServices(
        widget.businessId!,
      );
      final isFavorite = await FavoriteService.isFavorite(widget.businessId!);
      final resolvedBusiness = business ?? _buildMockBusiness(widget.businessId!);

      if (mounted) {
        setState(() {
          _business = resolvedBusiness;
          _publicCoupons = coupons;
          _services = services;
          _isFavorite = isFavorite;
          _isLoadingBusiness = false;
        });
        _cachedBusiness = resolvedBusiness;
        _cachedBusinessId = widget.businessId;
      }
    } catch (e) {
      print('Error loading business: $e');
      if (mounted) {
        setState(() {
          _business = _buildMockBusiness(widget.businessId!);
          _isLoadingBusiness = false;
        });
      }
    }
  }

  BusinessModel _buildMockBusiness(String businessId) {
    final seed = businessId.hashCode.abs();

    const mockNames = [
      'Aurora Coffee Lab',
      'Lotus Wellness Studio',
      'Nova Beauty Atelier',
      'Skyline Paddle Club',
      'Mandarin Legal Advisory',
      'Northbridge School',
    ];

    const mockCategories = [
      'Restaurants',
      'Health',
      'Beauty',
      'Sports',
      'Legal Services',
      'Education',
    ];

    const mockImages = [
      'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=1200&q=80',
      'https://images.unsplash.com/photo-1545205597-3d9d02c29597?w=1200&q=80',
      'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=1200&q=80',
      'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=1200&q=80',
      'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1200&q=80',
      'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=1200&q=80',
    ];

    final idx = seed % mockNames.length;
    final rating = 4.4 + ((seed % 5) * 0.1);

    return BusinessModel(
      id: businessId,
      image: mockImages[idx],
      photos: [mockImages[idx]],
      category: mockCategories[idx],
      title: mockNames[idx],
      description:
          'Preview profile for this company. Data is mocked so you can continue exploring the UI without backend dependencies.',
      address: '123 Preview Street, Shanghai',
      phone: '+86 13800138000',
      website: 'https://preview.example.com',
      availability: 'Mon-Sun: 10:00-22:00',
       priceRange: 'mid-range',
      amenities: const ['Wi-Fi', 'Card payment', 'English support'],
      rating: rating,
      reviewCount: 80 + (seed % 170),
      isFeatured: true,
      isRecommended: true,
    );
  }

  Future<void> _toggleFavorite() async {
    final businessId = widget.businessId;
    if (businessId == null) return;

    try {
      if (_isFavorite) {
        await FavoriteService.removeFavorite(businessId);
      } else {
        await FavoriteService.addFavorite(businessId);
      }
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      AppToast.show(
        context,
        message: _isFavorite ? 'Saved to favorites' : 'Removed from favorites',
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.showError(context, error);
    }
  }

  Future<void> _loadUserBusiness() async {
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (mounted && businesses.isNotEmpty) {
        setState(() {
          _userBusinessId = businesses.first.id;
          _userBusinessName = businesses.first.title;
        });
      }
    } catch (e) {
      print('Error loading user business: $e');
    }
  }

  void _showContactOptionsModal({
    required String actionType,
    required String? businessId,
    required String businessName,
    String? businessImage,
    String? businessPhone,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final phone = businessPhone ?? _business?.phone ?? _cachedBusiness?.phone;
    final image = businessImage ?? _business?.image ?? _cachedBusiness?.image;
    final ownerId =
        _business?.ownerId ?? _cachedBusiness?.ownerId ?? businessId ?? '';

    customModalBottomSheet(
      context,
      height: MediaQuery.of(context).size.height * 0.5,
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              actionType == 'offer' ? l10n.sendOffer : l10n.bookService,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: defaultPadding),
            Text(
              'Choose how you want to contact $businessName',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: defaultPadding * 1.5),
            if (phone != null && phone.isNotEmpty)
              _ContactOptionTile(
                icon: Icons.phone_outlined,
                title: l10n.phoneNumber,
                subtitle: phone,
                onTap: () {
                  Navigator.pop(context);
                  final Uri launchUri = Uri(scheme: 'tel', path: phone);
                  launchUrl(launchUri);
                },
              ),
            if (phone != null && phone.isNotEmpty)
              const SizedBox(height: defaultPadding / 2),
            _ContactOptionTile(
              icon: Icons.message_outlined,
              title: l10n.sendMessage,
              subtitle: 'Start a conversation',
              onTap: () {
                Navigator.pop(context);
                if (businessId != null) {
                  if (AccountTypeManager.isBusiness() &&
                      _userBusinessId != null) {
                    ChatService.getOrCreateChat(
                      businessId,
                      senderBusinessId: _userBusinessId,
                    ).then((chat) {
                      if (chat != null && mounted) {
                        Navigator.push(
                          context,
                          createCustomPageRoute(
                            child: StartChatScreen(
                              businessId: businessId,
                              businessName: businessName,
                              businessImage: image ?? '',
                              businessOwnerId: ownerId,
                              isB2B: true,
                              senderBusinessId: _userBusinessId,
                              senderBusinessName: _userBusinessName,
                            ),
                          ),
                        );
                      }
                    });
                  } else {
                    Navigator.push(
                      context,
                      createCustomPageRoute(
                        child: StartChatScreen(
                          businessId: businessId,
                          businessName: businessName,
                          businessImage: image ?? '',
                          businessOwnerId: ownerId,
                        ),
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: defaultPadding / 2),
            _ContactOptionTile(
              icon: Icons.description_outlined,
              title: actionType == 'offer' ? 'Send proposal' : 'Book online',
              subtitle: actionType == 'offer'
                  ? 'Open the partnership request form'
                  : 'Open the booking form',
              onTap: () {
                Navigator.pop(context);
                if (actionType == 'offer' &&
                    businessId != null &&
                    _userBusinessId != null &&
                    _userBusinessName != null) {
                  Navigator.push(
                    context,
                    createCustomPageRoute(
                      child: CreateB2BOfferScreen(
                        targetBusinessId: businessId,
                        targetBusinessName: businessName,
                        senderBusinessId: _userBusinessId!,
                        senderBusinessName: _userBusinessName!,
                      ),
                    ),
                  );
                } else if (businessId != null) {
                  Navigator.push(
                    context,
                    createCustomPageRoute(
                      child: BookingScreen(
                        businessId: businessId,
                        businessName: businessName,
                        businessImage: image,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businessId = widget.businessId ?? _business?.id;
    final businessName = _business?.title ?? 'Business';
    final businessImage = _business?.image;
    final businessPhone = _business?.phone;

    final isBusiness = AccountTypeManager.isBusiness();

    return AppScaffold(
      useSafeArea: true,
      bottomNavigationBar: widget.isProductAvailable
          ? (isBusiness
              ? _B2BActionBar(
                  targetBusinessId: businessId ?? '',
                  targetBusinessName: businessName,
                  targetBusinessImage: businessImage,
                  targetBusinessPhone: businessPhone,
                  senderBusinessId: _userBusinessId,
                  senderBusinessName: _userBusinessName,
                  onMessage: () async {
                    if (businessId != null && _userBusinessId != null) {
                      final chat = await ChatService.getOrCreateChat(
                        businessId,
                        senderBusinessId: _userBusinessId,
                      );
                      if (chat != null && mounted) {
                        Navigator.push(
                          context,
                          createCustomPageRoute(
                            child: StartChatScreen(
                              businessId: businessId,
                              businessName: businessName,
                              businessImage: businessImage ?? '',
                              businessOwnerId: _business?.ownerId ?? businessId,
                              isB2B: true,
                              senderBusinessId: _userBusinessId,
                              senderBusinessName: _userBusinessName,
                            ),
                          ),
                        );
                      }
                    } else if (businessId != null) {
                      Navigator.push(
                        context,
                        createCustomPageRoute(
                          child: StartChatScreen(
                            businessId: businessId,
                            businessName: businessName,
                            businessImage: businessImage ?? '',
                            businessOwnerId: _business?.ownerId ?? businessId,
                          ),
                        ),
                      );
                    }
                  },
                  onSendOffer: () {
                    _showContactOptionsModal(
                      actionType: 'offer',
                      businessId: businessId,
                      businessName: businessName,
                      businessImage: businessImage,
                      businessPhone: businessPhone,
                    );
                  },
                  onBookB2B: () {
                    _showContactOptionsModal(
                      actionType: 'booking',
                      businessId: businessId,
                      businessName: businessName,
                      businessImage: businessImage,
                      businessPhone: businessPhone,
                    );
                  },
                )
              : _BusinessActionBar(
                  businessId: businessId ?? '',
                  businessName: businessName,
                  businessImage: businessImage,
                  businessPhone: businessPhone,
                  onMessage: () {
                    if (businessId != null) {
                      Navigator.push(
                        context,
                        createCustomPageRoute(
                          child: StartChatScreen(
                            businessId: businessId,
                            businessName: businessName,
                            businessImage: businessImage ?? '',
                            businessOwnerId: _business?.ownerId ?? businessId,
                          ),
                        ),
                      );
                    }
                  },
                  onBook: () {
                    _showContactOptionsModal(
                      actionType: 'booking',
                      businessId: businessId,
                      businessName: businessName,
                      businessImage: businessImage,
                      businessPhone: businessPhone,
                    );
                  },
                ))
          : NotifyMeCard(
              isNotify: false,
              onChanged: (value) {},
            ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floating: true,
            actions: [
              AppIconButton(
                onPressed: widget.businessId == null ? null : _toggleFavorite,
                icon: Icon(
                  _isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: Theme.of(context).textTheme.bodyLarge!.color!,
                ),
              ),
            ],
          ),
          if (_isLoadingBusiness)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(child: AppSpinner()),
              ),
            )
          else if (_business != null) ...[
            ProductImages(
              images: _business!.photos.isNotEmpty
                  ? _business!.photos
                  : [_business!.image],
            ),
            ProductInfo(
              brand: translateCategory(context, _business!.category),
              title: _business!.title,
              isAvailable: widget.isProductAvailable,
              description: _business!.description,
              rating: _business!.rating ?? 0.0,
              numOfReviews: _business!.reviewCount ?? 0,
              brandColor: _getCategoryColor(_business!.category),
            ),
          ] else ...[
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding * 2),
                  child: Text(
                    'This business is no longer available.',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
          if (_business != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(defaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.placeDetails,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: defaultPadding),
                            if (_business!.address?.isNotEmpty == true)
                              _BusinessMetaRow(
                                icon: Icons.location_on_outlined,
                                label: 'Address',
                                value: _business!.address!,
                              ),
                            if (_business!.phone?.isNotEmpty == true) ...[
                              const SizedBox(height: defaultPadding / 1.5),
                              _BusinessMetaRow(
                                icon: Icons.phone_outlined,
                                label: 'Phone',
                                value: _business!.phone!,
                              ),
                            ],
                            if (_business!.website?.isNotEmpty == true) ...[
                              const SizedBox(height: defaultPadding / 1.5),
                              _BusinessMetaRow(
                                icon: Icons.public_outlined,
                                label: 'Website',
                                value: _business!.website!,
                              ),
                            ],
                            if (_business!.availability?.isNotEmpty ==
                                true) ...[
                              const SizedBox(height: defaultPadding / 1.5),
                              _BusinessMetaRow(
                                icon: Icons.schedule_outlined,
                                label: 'Hours',
                                value: _business!.availability!,
                              ),
                            ],
                            if (_business!.priceRange?.isNotEmpty == true) ...[
                              const SizedBox(height: defaultPadding / 1.5),
                              _BusinessMetaRow(
                                icon: Icons.payments_outlined,
                                label: 'Price range',
                                value: _business!.priceRange!,
                              ),
                            ],
                            if (_business!.amenities.isNotEmpty) ...[
                              const SizedBox(height: defaultPadding),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _business!.amenities
                                    .map(
                                      (item) => Chip(
                                        label: Text(item),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_services.isNotEmpty)
                      AppCard(
                        margin: const EdgeInsets.only(top: defaultPadding),
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bookable services',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              Column(
                                children: _services
                                    .map(
                                      (service) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: defaultPadding / 2,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    service.name,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  if ((service.description ??
                                                          '')
                                                      .isNotEmpty)
                                                    Text(
                                                      service.description!,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall,
                                                    ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                                width: defaultPadding / 2),
                                            Text(
                                              service.isPerPerson
                                                  ? '${service.price.toStringAsFixed(service.price.truncateToDouble() == service.price ? 0 : 2)} ${service.currency} / guest'
                                                  : '${service.price.toStringAsFixed(service.price.truncateToDouble() == service.price ? 0 : 2)} ${service.currency}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_publicCoupons.isNotEmpty)
                      AppCard(
                        margin: const EdgeInsets.only(top: defaultPadding),
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active offers',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              ..._publicCoupons.take(4).map(
                                    (coupon) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: defaultPadding / 2,
                                      ),
                                      child: Text(
                                        '${coupon.code} · ${coupon.title}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: defaultPadding),
                    ReviewCard(
                      rating: _business?.rating ?? 0,
                      numOfReviews: _business?.reviewCount ?? 0,
                      numOfFiveStar:
                          ((_business?.reviewCount ?? 0) * 0.6).round(),
                      numOfFourStar:
                          ((_business?.reviewCount ?? 0) * 0.22).round(),
                      numOfThreeStar:
                          ((_business?.reviewCount ?? 0) * 0.1).round(),
                      numOfTwoStar:
                          ((_business?.reviewCount ?? 0) * 0.05).round(),
                      numOfOneStar:
                          ((_business?.reviewCount ?? 0) * 0.03).round(),
                    ),
                  ],
                ),
              ),
            ),
          if (_business != null)
            ProductListTile(
              svgSrc: "assets/icons/Chat.svg",
              title: AppLocalizations.of(context)!.reviews,
              isShowBottomBorder: true,
              press: () {
                Navigator.push(
                  context,
                  createCustomPageRoute(
                    child: ProductReviewsScreen(
                      businessId: businessId,
                    ),
                  ),
                );
              },
            ),
          if (_business != null)
            ProductListTile(
              svgSrc: "assets/icons/Return.svg",
              title: 'Booking and cancellation policy',
              isShowBottomBorder: true,
              press: () {
                customModalBottomSheet(
                  context,
                  height: MediaQuery.of(context).size.height * 0.92,
                  child: const ProductReturnsScreen(),
                );
              },
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: defaultPadding),
          )
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('restaurant') ||
        categoryLower.contains('food') ||
        categoryLower.contains('еда')) {
      return const Color(0xFFE63946);
    } else if (categoryLower.contains('entertainment') ||
        categoryLower.contains('развлеч')) {
      return const Color(0xFF06FFA5);
    } else if (categoryLower.contains('beauty') ||
        categoryLower.contains('красот')) {
      return const Color(0xFFFF006E);
    } else if (categoryLower.contains('health') ||
        categoryLower.contains('здоров')) {
      return const Color(0xFF4A90E2);
    } else if (categoryLower.contains('education') ||
        categoryLower.contains('образован')) {
      return const Color(0xFF8338EC);
    } else if (categoryLower.contains('sport') ||
        categoryLower.contains('спорт')) {
      return const Color(0xFF16161E);
    } else if (categoryLower.contains('shop') ||
        categoryLower.contains('магазин')) {
      return const Color(0xFFFF8500);
    } else if (categoryLower.contains('service') ||
        categoryLower.contains('услуг')) {
      return const Color(0xFF3A86FF);
    } else if (categoryLower.contains('business') ||
        categoryLower.contains('бизнес')) {
      return const Color(0xFF8B5CF6);
    } else if (categoryLower.contains('legal') ||
        categoryLower.contains('юридич')) {
      return const Color(0xFF1A1A2E);
    } else {
      return primaryColor;
    }
  }
}

class _BusinessMetaRow extends StatelessWidget {
  const _BusinessMetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: defaultPadding / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _B2BActionBar extends StatelessWidget {
  const _B2BActionBar({
    required this.targetBusinessId,
    required this.targetBusinessName,
    this.targetBusinessImage,
    this.targetBusinessPhone,
    this.senderBusinessId,
    this.senderBusinessName,
    required this.onMessage,
    required this.onSendOffer,
    required this.onBookB2B,
  });

  final String targetBusinessId;
  final String targetBusinessName;
  final String? targetBusinessImage;
  final String? targetBusinessPhone;
  final String? senderBusinessId;
  final String? senderBusinessName;
  final VoidCallback onMessage;
  final VoidCallback onSendOffer;
  final VoidCallback onBookB2B;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ShadcnPrimaryButton(
                onPressed: onSendOffer,
                color: primaryColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.handshake_outlined,
                        size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(l10n.sendOffer,
                        style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: ShadcnGhostButton(
                onPressed: onBookB2B,
                borderColor: primaryColor,
                textColor: primaryColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 20, color: primaryColor),
                    const SizedBox(width: 8),
                    Text(l10n.bookService,
                        style: const TextStyle(color: primaryColor)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessActionBar extends StatelessWidget {
  const _BusinessActionBar({
    required this.businessId,
    required this.businessName,
    this.businessImage,
    this.businessPhone,
    required this.onMessage,
    required this.onBook,
  });

  final String businessId;
  final String businessName;
  final String? businessImage;
  final String? businessPhone;
  final VoidCallback onMessage;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.calendar_today_outlined,
                label: l10n.visit,
                onPressed: onBook,
                isPrimary: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return ShadcnPrimaryButton(
        onPressed: onPressed,
        color: primaryColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    return ShadcnGhostButton(
      onPressed: onPressed,
      borderColor: primaryColor,
      textColor: primaryColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: primaryColor)),
        ],
      ),
    );
  }
}

class _ContactOptionTile extends StatelessWidget {
  const _ContactOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(defaultBorderRadious),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(defaultBorderRadious),
              ),
              child: Icon(icon, color: primaryColor, size: 24),
            ),
            const SizedBox(width: defaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
