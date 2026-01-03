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

    setState(() => _isLoadingBusiness = true);
    try {
      final business = await BusinessService.getBusinessById(widget.businessId!);
      if (mounted) {
        setState(() {
          _business = business;
          _isLoadingBusiness = false;
        });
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

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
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
                  onCall: () {
                    if (businessPhone != null && businessPhone.isNotEmpty) {
                      _makePhoneCall(businessPhone);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.phoneNumberMissing)),
                      );
                    }
                  },
                  onSendOffer: () {
                    if (businessId != null && _userBusinessId != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateB2BOfferScreen(
                            targetBusinessId: businessId,
                            targetBusinessName: businessName,
                            senderBusinessId: _userBusinessId!,
                            senderBusinessName: _userBusinessName ?? '',
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.noBusinessSelected)),
                      );
                    }
                  },
                  onBookB2B: () {
                    if (businessId != null) {
                      Navigator.pushNamed(
                        context,
                        bookingScreenRoute,
                        arguments: {
                          'businessId': businessId,
                          'businessName': businessName,
                          'businessImage': businessImage,
                          'senderBusinessId': _userBusinessId,
                          'senderBusinessName': _userBusinessName,
                          'isB2B': true,
                        },
                      );
                    }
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
                  onCall: () {
                    if (businessPhone != null && businessPhone.isNotEmpty) {
                      _makePhoneCall(businessPhone);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.phoneNumberMissing)),
                      );
                    }
                  },
                  onBook: () {
                    if (businessId != null) {
                      Navigator.pushNamed(
                        context,
                        bookingScreenRoute,
                        arguments: {
                          'businessId': businessId,
                          'businessName': businessName,
                          'businessImage': businessImage,
                        },
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.noResultsFound)),
                      );
                    }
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
            const ProductImages(
              images: [
                "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80",
                "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80",
                "https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=800&q=80"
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
            ProductListTile(
              svgSrc: "assets/icons/Product.svg",
              title: AppLocalizations.of(context)!.productDetails,
              press: () {
                customModalBottomSheet(
                  context,
                  height: MediaQuery.of(context).size.height * 0.92,
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Center(
                      child: Text(AppLocalizations.of(context)!.placeDetails),
                    ),
                  ),
                );
              },
            ),
            ProductListTile(
              svgSrc: "assets/icons/Delivery.svg",
              title: AppLocalizations.of(context)!.shippingInformation,
              press: () {
                customModalBottomSheet(
                  context,
                  height: MediaQuery.of(context).size.height * 0.92,
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Center(
                      child: Text(AppLocalizations.of(context)!.locationInformation),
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
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(defaultPadding),
                child: ReviewCard(
                  rating: 4.3,
                  numOfReviews: 128,
                  numOfFiveStar: 80,
                  numOfFourStar: 30,
                  numOfThreeStar: 5,
                  numOfTwoStar: 4,
                  numOfOneStar: 1,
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
    required this.onCall,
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
  final VoidCallback onCall;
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Primary actions row
            Row(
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
            const SizedBox(height: defaultPadding / 2),
            // Secondary actions row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Message Button
                _ActionButton(
                  icon: Icons.message_outlined,
                  label: l10n.sendMessage,
                  onPressed: onMessage,
                  isPrimary: false,
                  isIconOnly: true,
                ),
                const SizedBox(width: defaultPadding / 2),
                // Call Button
                _ActionButton(
                  icon: Icons.phone_outlined,
                  label: l10n.phoneNumber,
                  onPressed: onCall,
                  isPrimary: false,
                  isIconOnly: true,
                ),
              ],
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
    required this.onCall,
    required this.onBook,
  });

  final String businessId;
  final String businessName;
  final String? businessImage;
  final String? businessPhone;
  final VoidCallback onMessage;
  final VoidCallback onCall;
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
            const SizedBox(width: defaultPadding / 2),
            // Message Button (Small)
            _ActionButton(
              icon: Icons.message_outlined,
              label: l10n.sendMessage,
              onPressed: onMessage,
              isPrimary: false,
              isIconOnly: true,
            ),
            const SizedBox(width: defaultPadding / 2),
            // Call Button
            _ActionButton(
              icon: Icons.phone_outlined,
              label: l10n.phoneNumber,
              onPressed: onCall,
              isPrimary: false,
              isIconOnly: true,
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
