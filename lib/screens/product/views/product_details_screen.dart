import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shop/components/custom_modal_bottom_sheet.dart';
import 'package:shop/components/product/product_card.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/product/views/product_returns_screen.dart';
import 'package:shop/screens/messages/views/start_chat_screen.dart';
import 'package:shop/screens/b2b/views/create_b2b_offer_screen.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/chat_service.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/category_translator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:shop/route/screen_export.dart';

import 'components/notify_me_card.dart';
import 'components/product_images.dart';
import 'components/product_info.dart';
import 'components/product_list_tile.dart';
import '../../../components/review_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, this.isProductAvailable = true, this.businessId});

  final bool isProductAvailable;
  final String? businessId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  BusinessModel? _business;
  bool _isLoadingBusiness = false;
  String? _userBusinessId;
  String? _userBusinessName;
  static BusinessModel? _cachedBusiness;
  static String? _cachedBusinessId;
  
  // Clear cache when navigating away
  @override
  void dispose() {
    // Keep cache for faster navigation back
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

    // Check cache first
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
      if (mounted) {
        setState(() {
          _business = business;
          _isLoadingBusiness = false;
        });
        // Cache the business data
        _cachedBusiness = business;
        _cachedBusinessId = widget.businessId;
      }
    } catch (e) {
      print('Error loading business: $e');
      if (mounted) {
        setState(() => _isLoadingBusiness = false);
      }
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
    required String actionType, // 'offer' or 'booking'
    required String? businessId,
    required String businessName,
    String? businessImage,
    String? businessPhone,
  }) {
    final l10n = AppLocalizations.of(context)!;
    // Use cached business data if available to avoid reload
    final phone = businessPhone ?? _business?.phone ?? _cachedBusiness?.phone;
    final image = businessImage ?? _business?.image ?? _cachedBusiness?.image;
    final ownerId = _business?.ownerId ?? _cachedBusiness?.ownerId ?? businessId ?? '';
    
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
              'Choose how you want to contact ${businessName}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: defaultPadding * 1.5),
            // Phone Option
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
            // Message Option
            _ContactOptionTile(
              icon: Icons.message_outlined,
              title: l10n.sendMessage,
              subtitle: 'Start a conversation',
              onTap: () {
                Navigator.pop(context);
                if (businessId != null) {
                  if (AccountTypeManager.isBusiness() && _userBusinessId != null) {
                    // B2B chat
                    ChatService.getOrCreateChat(
                      businessId,
                      senderBusinessId: _userBusinessId,
                    ).then((chat) {
                      if (chat != null && mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StartChatScreen(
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
                      MaterialPageRoute(
                        builder: (_) => StartChatScreen(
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
            // Form Option
            _ContactOptionTile(
              icon: Icons.description_outlined,
              title: 'Fill up the form',
              subtitle: actionType == 'offer' ? 'Send offer details' : 'Book service details',
              onTap: () {
                Navigator.pop(context);
                _showContactForm(actionType: actionType, businessId: businessId, businessName: businessName);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showContactForm({
    required String actionType,
    required String? businessId,
    required String businessName,
  }) {
    customModalBottomSheet(
      context,
      height: MediaQuery.of(context).size.height * 0.85,
      child: _ContactForm(
        actionType: actionType,
        businessId: businessId,
        businessName: businessName,
        businessImage: _business?.image,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final businessId = widget.businessId ?? _business?.id;
    final businessName = _business?.title ?? 'Business';
    final businessImage = _business?.image;
    final businessPhone = _business?.phone;
    
    final isBusiness = AccountTypeManager.isBusiness();
    
    return Scaffold(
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
                      // Create B2B chat
                      final chat = await ChatService.getOrCreateChat(
                        businessId,
                        senderBusinessId: _userBusinessId,
                      );
                      if (chat != null && mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StartChatScreen(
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
                        MaterialPageRoute(
                          builder: (_) => StartChatScreen(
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
                        MaterialPageRoute(
                          builder: (_) => StartChatScreen(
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
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              floating: true,
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: SvgPicture.asset("assets/icons/Bookmark.svg",
                      color: Theme.of(context).textTheme.bodyLarge!.color),
                ),
              ],
            ),
            if (_isLoadingBusiness)
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 400,
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (_business != null) ...[
              ProductImages(
                images: [_business!.image], // Use business image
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
              // Fallback if business not loaded
              ProductImages(
                images: [
                  "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80"
                ],
              ),
              ProductInfo(
                brand: sampleBrandName,
                title: sampleProductName,
                isAvailable: widget.isProductAvailable,
                description:
                    "A cool gray cap in soft corduroy. Watch me.' By buying cotton products from Lindex, you're supporting more responsibly...",
                rating: 4.4,
                numOfReviews: 126,
              ),
            ],
            ProductListTile(
              svgSrc: "assets/icons/Product.svg",
              title: AppLocalizations.of(context)!.productDetails,
              press: () {
                customModalBottomSheet(
                  context,
                  height: MediaQuery.of(context).size.height * 0.92,
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.placeDetails,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: defaultPadding),
                        if (_business != null) ...[
                          if (_business!.description.isNotEmpty)
                            Text(
                              _business!.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          if (_business!.address != null && _business!.address!.isNotEmpty) ...[
                            const SizedBox(height: defaultPadding),
                            Text(
                              '${l10n.addressLabel.replaceAll(' *', '')}: ${_business!.address}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          if (_business!.website != null && _business!.website!.isNotEmpty) ...[
                            const SizedBox(height: defaultPadding / 2),
                            Text(
                              'Website: ${_business!.website}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            ProductListTile(
              svgSrc: "assets/icons/Return.svg",
              title: AppLocalizations.of(context)!.returns,
              isShowBottomBorder: true,
              press: () {
                customModalBottomSheet(
                  context,
                  height: MediaQuery.of(context).size.height * 0.92,
                  child: const ProductReturnsScreen(),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: ReviewCard(
                  rating: _business?.rating ?? 4.3,
                  numOfReviews: _business?.reviewCount ?? 128,
                  numOfFiveStar: _business != null && _business!.reviewCount != null
                      ? ((_business!.reviewCount! * 0.625).round())
                      : 80,
                  numOfFourStar: _business != null && _business!.reviewCount != null
                      ? ((_business!.reviewCount! * 0.234).round())
                      : 30,
                  numOfThreeStar: _business != null && _business!.reviewCount != null
                      ? ((_business!.reviewCount! * 0.039).round())
                      : 5,
                  numOfTwoStar: _business != null && _business!.reviewCount != null
                      ? ((_business!.reviewCount! * 0.031).round())
                      : 4,
                  numOfOneStar: _business != null && _business!.reviewCount != null
                      ? ((_business!.reviewCount! * 0.008).round())
                      : 1,
                ),
              ),
            ),
            ProductListTile(
              svgSrc: "assets/icons/Chat.svg",
              title: AppLocalizations.of(context)!.reviews,
              isShowBottomBorder: true,
              press: () {
                Navigator.pushNamed(context, productReviewsScreenRoute);
              },
            ),
            SliverPadding(
              padding: const EdgeInsets.all(defaultPadding),
              sliver: SliverToBoxAdapter(
                child: Text(
                  AppLocalizations.of(context)!.youMayAlsoLike,
                  style: Theme.of(context).textTheme.titleSmall!,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (context, index) => Padding(
                    padding: EdgeInsets.only(
                        left: defaultPadding,
                        right: index == 4 ? defaultPadding : 0),
                    child: ProductCard(
                      image: "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80",
                      title: sampleProductNameAlt,
                      brandName: sampleBrandName,
                      price: 24.65,
                      priceAfetDiscount: index.isEven ? 20.99 : null,
                      dicountpercent: index.isEven ? 25 : null,
                      press: () {},
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: defaultPadding),
            )
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    // Map categories to specific vibrant colors (same as BusinessCard)
    final categoryLower = category.toLowerCase();
    
    if (categoryLower.contains('restaurant') || categoryLower.contains('food') || categoryLower.contains('еда')) {
      return const Color(0xFFE63946); // Vibrant Red
    } else if (categoryLower.contains('entertainment') || categoryLower.contains('развлеч')) {
      return const Color(0xFF06FFA5); // Bright Teal
    } else if (categoryLower.contains('beauty') || categoryLower.contains('красот')) {
      return const Color(0xFFFF006E); // Hot Pink
    } else if (categoryLower.contains('health') || categoryLower.contains('здоров')) {
      return const Color(0xFF4A90E2); // Soft Blue
    } else if (categoryLower.contains('education') || categoryLower.contains('образован')) {
      return const Color(0xFF8338EC); // Bright Purple
    } else if (categoryLower.contains('sport') || categoryLower.contains('спорт')) {
      return const Color(0xFF06FF00); // Bright Green
    } else if (categoryLower.contains('shop') || categoryLower.contains('магазин')) {
      return const Color(0xFFFF8500); // Bright Orange
    } else if (categoryLower.contains('service') || categoryLower.contains('услуг')) {
      return const Color(0xFF3A86FF); // Bright Blue
    } else if (categoryLower.contains('business') || categoryLower.contains('бизнес')) {
      return const Color(0xFF8B5CF6); // Vibrant Purple
    } else if (categoryLower.contains('legal') || categoryLower.contains('юридич')) {
      return const Color(0xFF1A1A2E); // Dark Blue/Navy
    } else {
      return primaryColor; // Default primary color
    }
  }
}

/// B2B Action Bar for business users viewing other businesses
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Send Offer Button (Primary)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onSendOffer,
                icon: const Icon(Icons.handshake_outlined, size: 20),
                label: Text(l10n.sendOffer),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            // Book B2B Button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBookB2B,
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
                label: Text(l10n.bookService),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Book Button (Big Button)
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
    this.isIconOnly = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final bool isIconOnly;

  @override
  Widget build(BuildContext context) {
    if (isIconOnly) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: primaryColor),
          borderRadius: BorderRadius.circular(defaultBorderRadious),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: primaryColor),
          tooltip: label,
          padding: const EdgeInsets.all(12),
        ),
      );
    }

    if (isPrimary) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(defaultBorderRadious),
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: const BorderSide(color: primaryColor),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultBorderRadious),
        ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(defaultBorderRadious),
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
                color: primaryColor.withOpacity(0.1),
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
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _ContactForm extends StatefulWidget {
  const _ContactForm({
    required this.actionType,
    required this.businessId,
    required this.businessName,
    this.businessImage,
  });

  final String actionType; // 'offer' or 'booking'
  final String? businessId;
  final String businessName;
  final String? businessImage;

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    // TODO: Implement form submission logic
    // This could send an email, create a database entry, etc.
    
    await Future.delayed(const Duration(seconds: 1)); // Simulate API call

    if (mounted) {
      setState(() => _isSubmitting = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.actionType == 'offer'
                ? 'Your offer has been sent successfully!'
                : 'Your booking request has been sent successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.actionType == 'offer' ? 'Send Offer Form' : 'Book Service Form',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            Text(
              'Contact ${widget.businessName}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: defaultPadding * 1.5),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Your Name *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: defaultPadding),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: defaultPadding),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: defaultPadding),
                    TextFormField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        labelText: widget.actionType == 'offer' 
                            ? 'Offer Details *' 
                            : 'Booking Details *',
                        hintText: widget.actionType == 'offer'
                            ? 'Describe your offer...'
                            : 'Describe what service you need...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter details';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.actionType == 'offer' ? 'Send Offer' : 'Submit Booking',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
