import 'package:flutter/material.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/components/custom_text_field.dart';
import 'package:expandly/components/select_business_field.dart';
import 'package:expandly/components/image_uploader_field.dart';
import 'package:expandly/components/custom_date_picker.dart';
import 'package:expandly/components/custom_time_picker.dart';
import 'package:expandly/components/custom_date_range_picker.dart';
import 'package:expandly/models/publish_mode.dart';

class BusinessPublishScreen extends StatefulWidget {
  const BusinessPublishScreen({super.key});

  @override
  State<BusinessPublishScreen> createState() => _BusinessPublishScreenState();
}

class _BusinessPublishScreenState extends State<BusinessPublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();

  // Current step: 0 = type selection, 1 = details form
  int _currentStep = 0;

  // Mode selection (null until user picks a type)
  PublishMode? _selectedMode;

  // Validation errors
  String? _offerTitleError;
  String? _serviceNameError;
  String? _businessSelectionError;

  // Business Service (Offer) fields
  final _offerTitleController = TextEditingController();
  final _offerDescriptionController = TextEditingController();
  final _offerImageController = TextEditingController();
  final _discountController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _offerPriceController = TextEditingController();
  final _promoCodeController = TextEditingController();
  final _termsController = TextEditingController();
  final _priceController = TextEditingController(); // For events
  DateTime? _expiresAt;

  // Event-specific fields
  DateTime? _eventStartDate;
  DateTime? _eventEndDate;
  TimeOfDay? _eventStartTime;
  TimeOfDay? _eventEndTime;

  // Request fields
  final _requestServiceNameController = TextEditingController();
  final _requestDescriptionController = TextEditingController();
  String? _selectedBusinessId;
  String? _selectedBusinessName;
  List<BusinessModel> _availableBusinesses = [];
  bool _isLoadingBusinesses = false;
  DateTime? _preferredDateStart;
  DateTime? _preferredDateEnd;
  String? _preferredTime;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
    // Default expiration: 30 days from now for offers
    _expiresAt = DateTime.now().add(const Duration(days: 30));
    // Default event dates
    _eventStartDate = DateTime.now().add(const Duration(days: 7));
    _eventEndDate = DateTime.now().add(const Duration(days: 7));
    _eventStartTime = const TimeOfDay(hour: 10, minute: 0);
    _eventEndTime = const TimeOfDay(hour: 18, minute: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _offerTitleController.dispose();
    _offerDescriptionController.dispose();
    _offerImageController.dispose();
    _discountController.dispose();
    _originalPriceController.dispose();
    _offerPriceController.dispose();
    _promoCodeController.dispose();
    _termsController.dispose();
    _priceController.dispose();
    _requestServiceNameController.dispose();
    _requestDescriptionController.dispose();
    super.dispose();
  }

  // Navigation methods for multi-step form
  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _selectType(PublishMode mode) {
    setState(() => _selectedMode = mode);
  }

  void _goBack() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    } else {
      Navigator.pop(context);
    }
  }

  // Darken a color by reducing its lightness in HSL space.
  Color _darkenColor(Color color, [double amount = 0.12]) {
    final hsl = HSLColor.fromColor(color);
    final newLightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(newLightness).toColor();
  }

  String _getStepTitle() {
    final l10n = AppLocalizations.of(context)!;
    switch (_selectedMode) {
      case PublishMode.event:
        return 'Create ${l10n.postTypeEvent}';
      case PublishMode.service:
        return 'Create ${l10n.postTypeService}';
      case PublishMode.product:
        return 'Create ${l10n.postTypeProduct}';
      case PublishMode.request:
        return 'New ${l10n.postTypeRequest}';
      default:
        return l10n.createPost;
    }
  }

  Future<void> _loadBusinesses() async {
    setState(() {
      _isLoadingBusinesses = true;
    });
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (mounted) {
        setState(() {
          _availableBusinesses = businesses;
          if (_selectedBusinessId == null && businesses.isNotEmpty) {
            _selectedBusinessId = businesses.first.id;
            _selectedBusinessName = businesses.first.title;
          }
          _isLoadingBusinesses = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading businesses: $e');
      if (mounted) {
        setState(() {
          _isLoadingBusinesses = false;
        });
      }
    }
  }

  // Custom business selector
  void _showBusinessSelector() {
    final l10n = AppLocalizations.of(context)!;
    showAppBottomSheet(
      context,
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding,
              vertical: defaultPadding * 0.75,
            ),
            child: Row(
              children: [
                Text(
                  l10n.selectBusiness,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                    ),
                    child: AppIconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoadingBusinesses
                ? const Center(child: AppSpinner())
                : _availableBusinesses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.business_center,
                              size: 64,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: defaultPadding),
                            Text(
                              l10n.noResultsFound,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding,
                          vertical: defaultPadding * 0.5,
                        ),
                        itemCount: _availableBusinesses.length,
                        itemBuilder: (context, index) {
                          final business = _availableBusinesses[index];
                          final isSelected = _selectedBusinessId == business.id;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedBusinessId = business.id;
                                _selectedBusinessName = business.title;
                                _businessSelectionError = null;
                              });
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: defaultPadding,
                              ),
                              margin: const EdgeInsets.only(
                                  bottom: defaultPadding * 0.75),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? LinearGradient(
                                        colors: [
                                          Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.1),
                                          Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.05),
                                        ],
                                      )
                                    : null,
                                color: isSelected
                                    ? null
                                    : Theme.of(context).colorScheme.surface,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.6)
                                      : greyColor.withValues(alpha: 0.3),
                                  width: isSelected ? 2 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.15),
                                    ),
                                    child: Icon(
                                      Icons.business,
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: defaultPadding),
                                  Expanded(
                                    child: Text(
                                      business.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                            letterSpacing: 0.2,
                                          ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: 0.15),
                                      ),
                                      child: Icon(
                                        Icons.check,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        size: 18,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  bool _isPublishing = false;

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context)!;

    // Manual validation
    bool isValid = true;
    setState(() {
      _offerTitleError = null;
      _serviceNameError = null;
      _businessSelectionError = null;
    });

    if (_selectedMode == PublishMode.service ||
        _selectedMode == PublishMode.event ||
        _selectedMode == PublishMode.product) {
      if (_selectedBusinessId == null) {
        setState(() {
          _businessSelectionError = l10n.pleaseSelectBusiness;
        });
        isValid = false;
      }
      if (_offerTitleController.text.isEmpty) {
        setState(() {
          _offerTitleError = l10n.pleaseEnterOfferTitle;
        });
        isValid = false;
      }
    } else {
      if (_selectedBusinessId == null) {
        setState(() {
          _businessSelectionError = l10n.pleaseSelectBusiness;
        });
        isValid = false;
      }
      if (_requestServiceNameController.text.isEmpty) {
        setState(() {
          _serviceNameError = l10n.pleaseEnterServiceName;
        });
        isValid = false;
      }
    }

    if (!isValid) {
      return;
    }

    setState(() {
      _isPublishing = true;
    });

    try {
      if (_selectedMode == PublishMode.service ||
          _selectedMode == PublishMode.event ||
          _selectedMode == PublishMode.product) {
        // Publish Business Offer (Proposal)
        final offer = await BusinessOfferService.create(
          businessId: _selectedBusinessId,
          title: _offerTitleController.text,
          description: _offerDescriptionController.text.isNotEmpty
              ? _offerDescriptionController.text
              : null,
          image: _offerImageController.text.isNotEmpty
              ? _offerImageController.text
              : null,
          discountPercent: _discountController.text.isNotEmpty
              ? double.tryParse(_discountController.text)
              : null,
          originalPrice: _originalPriceController.text.isNotEmpty
              ? double.tryParse(_originalPriceController.text)
              : null,
          offerPrice: _offerPriceController.text.isNotEmpty
              ? double.tryParse(_offerPriceController.text)
              : null,
          promoCode: _promoCodeController.text.isNotEmpty
              ? _promoCodeController.text
              : null,
          termsAndConditions:
              _termsController.text.isNotEmpty ? _termsController.text : null,
          expiresAt: _expiresAt,
        );

        if (mounted) {
          if (offer != null) {
            AppToast.show(context, message: l10n.offerCreated);
            Navigator.pop(context, true);
          } else {
            AppToast.show(context, message: l10n.failedToSaveUserData);
          }
        }
      } else {
        // Publish Service Request
        final request = await ServiceRequestService.create(
          businessId: _selectedBusinessId!,
          serviceName: _requestServiceNameController.text,
          description: _requestDescriptionController.text.isNotEmpty
              ? _requestDescriptionController.text
              : null,
          preferredDate: _preferredDateStart != null
              ? _preferredDateStart!.toIso8601String().split('T')[0]
              : null,
          preferredTime: _preferredTime,
        );

        if (mounted) {
          if (request != null) {
            AppToast.show(context, message: l10n.bookingRequestSent);
            Navigator.pop(context, true);
          } else {
            AppToast.show(context, message: l10n.failedToSaveUserData);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, message: '${l10n.errorOccurred}: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appBarBackgroundColor = isDark ? backgroundDarkColor : whiteColor;

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical: defaultPadding * 0.5,
              ),
              decoration: BoxDecoration(
                color: appBarBackgroundColor,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    width: 0.5,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Left: back / close button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: _goBack,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _currentStep == 0 ? Icons.close : Icons.arrow_back,
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 22,
                          ),
                        ),
                      ),
                    ),

                    // Center: title (always centered)
                    Center(
                      child: Text(
                        _currentStep == 0 ? l10n.createPost : _getStepTitle(),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Right: Next / Publish button (size to intrinsic width)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 0),
                        child: IntrinsicWidth(
                          child: _currentStep > 0
                              ? GestureDetector(
                                  onTap: _isPublishing ? null : _publish,
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 4),
                                    decoration: BoxDecoration(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: _isPublishing
                                          ? const AppSpinner(size: 5)
                                          : Text(
                                              l10n.publish,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                  ),
                                            ),
                                    ),
                                  ),
                                )
                              : GestureDetector(
                                  onTap: _selectedMode == null
                                      ? null
                                      : () => _goToStep(1),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _selectedMode == null
                                          ? Theme.of(context).disabledColor
                                          : Theme.of(context)
                                              .colorScheme
                                              .primary,
                                      border: _selectedMode == null
                                          ? Border.all(
                                              color: Theme.of(context)
                                                  .dividerColor)
                                          : null,
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: _selectedMode == null
                                          ? []
                                          : [
                                              BoxShadow(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                    .withValues(alpha: 0.12),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        l10n.next,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: _selectedMode == null
                                                  ? Theme.of(context).hintColor
                                                  : Colors.white,
                                              fontSize: 12,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Main Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildTypeSelectionStep(),
                  _buildDetailsStep(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ STEP 0: TYPE SELECTION WITH BIG ICONS ============
  Widget _buildTypeSelectionStep() {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.whatWouldYouLikeToPost,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chooseContentType,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: defaultPadding * 1.5),

          // Type cards grid with big icons
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: defaultPadding,
            crossAxisSpacing: defaultPadding,
            childAspectRatio: 0.95,
            children: [
              _buildTypeCard(
                mode: PublishMode.event,
                icon: Icons.event,
                title: l10n.postTypeEvent,
                subtitle: l10n.postTypeEventSubtitle,
                gradient: [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)],
              ),
              _buildTypeCard(
                mode: PublishMode.service,
                icon: Icons.build_circle,
                title: l10n.postTypeService,
                subtitle: l10n.postTypeServiceSubtitle,
                gradient: [const Color(0xFF4FACFE), const Color(0xFF00F2FE)],
              ),
              _buildTypeCard(
                mode: PublishMode.product,
                icon: Icons.shopping_bag,
                title: l10n.postTypeProduct,
                subtitle: l10n.postTypeProductSubtitle,
                gradient: [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
              ),
              _buildTypeCard(
                mode: PublishMode.request,
                icon: Icons.volunteer_activism,
                title: l10n.postTypeRequest,
                subtitle: l10n.postTypeRequestSubtitle,
                gradient: [const Color(0xFFA18CD1), const Color(0xFFFBC2EB)],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCard({
    required PublishMode mode,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
  }) {
    final isSelected = _selectedMode == mode;
    // Unselected: white card with subtle shadow. Selected: use the icon gradient for the card.
    const unselectedColor = Colors.white;
    // Make the selected gradient much darker for stronger contrast.
    final selectedGradient =
        gradient.map((c) => _darkenColor(c, 0.32)).toList();
    final primary = gradient[0];
    final darkPrimary = _darkenColor(primary, 0.36);
    final boxShadowColor = isSelected
        ? _darkenColor(primary, 0.42).withValues(alpha: 0.32)
        : darkPrimary.withValues(alpha: 0.18);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: isSelected ? null : unselectedColor,
        gradient: isSelected
            ? LinearGradient(
                colors: selectedGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: boxShadowColor,
            blurRadius: isSelected ? 14 : 8,
            offset: const Offset(0, 6),
          ),
        ],
        border: isSelected
            ? null
            : Border.all(
                color: darkPrimary.withValues(alpha: 0.28),
                width: 1.6,
              ),
      ),
      child: GestureDetector(
        onTap: () => _selectType(mode),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // colorful icon area always shows the provided gradient
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color:
                        _darkenColor(gradient[0], 0.28).withValues(alpha: 0.36),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 36, color: Colors.white),
            ),
            const SizedBox(height: defaultPadding * 0.75),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.95)
                    : Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ STEP 1: DETAILS FORM ============
  Widget _buildDetailsStep() {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedMode == null) {
      return Center(child: Text(l10n.pleaseSelectTypeFirst));
    }

    // Get gradient colors based on mode
    final List<Color> modeGradient = _getModeGradient();
    final Color accentColor = modeGradient[0];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
          horizontal: defaultPadding, vertical: defaultPadding * 0.5),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mode indicator intentionally hidden (don't show selected type in the form)
            const SizedBox.shrink(),

            // Conditional form fields based on mode
            if (_selectedMode == PublishMode.service ||
                _selectedMode == PublishMode.event ||
                _selectedMode == PublishMode.product) ...[
              _buildFormSection(
                title: 'Publishing business',
                subtitle:
                    'Choose which of your businesses will publish this post',
                accentColor: accentColor,
                child: SelectBusinessField(
                  label: l10n.selectBusiness,
                  selectedName: _selectedBusinessName,
                  hint: l10n.selectBusiness,
                  isLoading: _isLoadingBusinesses,
                  errorText: _businessSelectionError,
                  onTap: _showBusinessSelector,
                ),
              ),
              const SizedBox(height: defaultPadding * 1.25),

              // ===== HERO IMAGE UPLOAD (no card wrapper - it's already beautiful) =====
              ImageUploaderField(
                label: l10n.imageUrlLabel,
                value: _offerImageController.text.isNotEmpty
                    ? _offerImageController.text
                    : null,
                onChanged: (url) =>
                    setState(() => _offerImageController.text = url ?? ''),
                icon: Icons.image,
                storagePathPrefix: _selectedMode?.name ?? 'posts',
              ),
              const SizedBox(height: defaultPadding * 1.5),

              // ===== BASIC INFO SECTION =====
              _buildFormSection(
                title: '✨ Basic Information',
                subtitle: 'Tell people what you\'re offering',
                accentColor: accentColor,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _offerTitleController,
                      label: _getTitleLabel(),
                      hint: _getTitleHint(),
                      icon: _getTitleIcon(),
                      errorText: _offerTitleError,
                      onChanged: (value) {
                        if (_offerTitleError != null) {
                          setState(() => _offerTitleError = null);
                        }
                      },
                    ),
                    const SizedBox(height: defaultPadding),
                    CustomTextField(
                      controller: _offerDescriptionController,
                      label: l10n.descriptionLabel,
                      hint: 'Describe your ${_selectedMode?.name ?? "post"}...',
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding * 1.25),

              // ===== DETAILS SECTION (Mode-specific) =====
              ..._buildModeSpecificSections(accentColor, l10n),
            ] else ...[
              // ===== REQUEST FORM =====
              _buildFormSection(
                title: '🏪 Select Business',
                subtitle: 'Choose which business you want to request from',
                accentColor: accentColor,
                child: SelectBusinessField(
                  label: l10n.requestFromBusiness,
                  selectedName: _selectedBusinessName,
                  hint: l10n.selectBusiness,
                  isLoading: _isLoadingBusinesses,
                  errorText: _businessSelectionError,
                  onTap: _showBusinessSelector,
                ),
              ),
              const SizedBox(height: defaultPadding * 1.25),

              _buildFormSection(
                title: '💭 Your Request',
                subtitle: 'Describe what you need from this business',
                accentColor: accentColor,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _requestServiceNameController,
                      label: l10n.whatDoYouNeed,
                      hint: l10n.whatDoYouNeedHint,
                      icon: Icons.help_outline,
                      errorText: _serviceNameError,
                      onChanged: (value) {
                        if (_serviceNameError != null) {
                          setState(() => _serviceNameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: defaultPadding),
                    CustomTextField(
                      controller: _requestDescriptionController,
                      label: l10n.descriptionLabel,
                      hint: 'Describe what you need in detail...',
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding * 1.25),

              _buildFormSection(
                title: '📅 Scheduling',
                subtitle: 'When would you like this service?',
                accentColor: accentColor,
                child: Column(
                  children: [
                    CustomDateRangePicker(
                      label: l10n.preferredDateRange,
                      startValue: _preferredDateStart,
                      endValue: _preferredDateEnd,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      onChanged: (range) {
                        setState(() {
                          _preferredDateStart = range.startDate;
                          _preferredDateEnd = range.endDate;
                        });
                      },
                    ),
                    const SizedBox(height: defaultPadding),
                    CustomTimePicker(
                      label: l10n.preferredTime,
                      value: _preferredTime != null
                          ? TimeOfDay(
                              hour: int.parse(_preferredTime!.split(':')[0]),
                              minute: int.parse(_preferredTime!.split(':')[1]))
                          : null,
                      onChanged: (time) => setState(() => _preferredTime =
                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: defaultPadding * 2.5),
          ],
        ),
      ),
    );
  }

  // Get gradient colors based on selected mode
  List<Color> _getModeGradient() {
    switch (_selectedMode) {
      case PublishMode.event:
        return [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)];
      case PublishMode.service:
        return [const Color(0xFF4FACFE), const Color(0xFF00F2FE)];
      case PublishMode.product:
        return [const Color(0xFF43E97B), const Color(0xFF38F9D7)];
      case PublishMode.request:
        return [const Color(0xFFA18CD1), const Color(0xFFFBC2EB)];
      default:
        return [
          Theme.of(context).colorScheme.primary,
          Theme.of(context).colorScheme.secondary
        ];
    }
  }

  // Reusable form section card
  Widget _buildFormSection({
    required String title,
    required String subtitle,
    required Color accentColor,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: accentColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header with gradient accent
          Container(
            padding: const EdgeInsets.all(defaultPadding),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.08),
                  accentColor.withValues(alpha: 0.02),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              border: Border(
                bottom: BorderSide(
                  color: accentColor.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, accentColor.withValues(alpha: 0.5)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey[850],
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Section content
          Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: child,
          ),
        ],
      ),
    );
  }

  // Build mode-specific sections with better grouping
  List<Widget> _buildModeSpecificSections(
      Color accentColor, AppLocalizations l10n) {
    switch (_selectedMode) {
      case PublishMode.event:
        return [
          _buildFormSection(
            title: '🗓 Event Schedule',
            subtitle: 'When does your event start and end?',
            accentColor: accentColor,
            child: Column(
              children: [
                // Start Date & Time Row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CustomDatePicker(
                        label: l10n.startDate,
                        value: _eventStartDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        onChanged: (date) => setState(() {
                          _eventStartDate = date;
                          // If end date is before start date, update it
                          if (_eventEndDate != null &&
                              _eventEndDate!.isBefore(date)) {
                            _eventEndDate = date;
                          }
                        }),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      flex: 2,
                      child: CustomTimePicker(
                        label: l10n.startTime,
                        value: _eventStartTime,
                        onChanged: (time) =>
                            setState(() => _eventStartTime = time),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),
                // End Date & Time Row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CustomDatePicker(
                        label: l10n.endDate,
                        value: _eventEndDate,
                        firstDate: _eventStartDate ?? DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        onChanged: (date) =>
                            setState(() => _eventEndDate = date),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      flex: 2,
                      child: CustomTimePicker(
                        label: l10n.endTime,
                        value: _eventEndTime,
                        onChanged: (time) =>
                            setState(() => _eventEndTime = time),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.25),
          _buildFormSection(
            title: '🎟️ Ticket Info',
            subtitle: 'Set pricing for your event',
            accentColor: accentColor,
            child: CustomTextField(
              controller: _priceController,
              label: l10n.ticketPrice,
              hint: '0 for free events',
              keyboardType: TextInputType.number,
              prefixText: '¥ ',
              icon: Icons.confirmation_number_outlined,
            ),
          ),
        ];
      case PublishMode.service:
      case PublishMode.product:
        return [
          _buildFormSection(
            title: '💰 Pricing',
            subtitle: 'Set your prices and discounts',
            accentColor: accentColor,
            child: Column(
              children: [
                // Price row with original and offer price side by side
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _originalPriceController,
                        label: l10n.originalPrice,
                        hint: '1000',
                        keyboardType: TextInputType.number,
                        prefixText: '¥ ',
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: CustomTextField(
                        controller: _offerPriceController,
                        label: l10n.offerPrice,
                        hint: '800',
                        keyboardType: TextInputType.number,
                        prefixText: '¥ ',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _discountController,
                        label: l10n.discountPercent,
                        hint: '20',
                        keyboardType: TextInputType.number,
                        suffixText: '%',
                        icon: Icons.percent,
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: CustomTextField(
                        controller: _promoCodeController,
                        label: l10n.promoCode,
                        hint: 'PROMO123',
                        icon: Icons.local_offer_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.25),
          _buildFormSection(
            title: '📋 Terms & Validity',
            subtitle: 'Set conditions and expiration',
            accentColor: accentColor,
            child: Column(
              children: [
                CustomTextField(
                  controller: _termsController,
                  label: l10n.termsAndConditions,
                  hint: 'Any terms customers should know...',
                  maxLines: 3,
                  icon: Icons.description_outlined,
                ),
                const SizedBox(height: defaultPadding),
                if (_selectedMode != PublishMode.service)
                  CustomDatePicker(
                    label: l10n.expirationDate,
                    value: _expiresAt,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    onChanged: (date) => setState(() => _expiresAt = date),
                  ),
              ],
            ),
          ),
        ];
      default:
        return [];
    }
  }

  String _getTitleLabel() {
    switch (_selectedMode) {
      case PublishMode.event:
        return 'Event Name *';
      case PublishMode.service:
        return 'Service Name *';
      case PublishMode.product:
        return 'Product Name *';
      default:
        return 'Title *';
    }
  }

  String _getTitleHint() {
    switch (_selectedMode) {
      case PublishMode.event:
        return 'e.g., Weekend Workshop';
      case PublishMode.service:
        return 'e.g., Web Design Services';
      case PublishMode.product:
        return 'e.g., Handmade Jewelry';
      default:
        return 'Enter title';
    }
  }

  IconData _getTitleIcon() {
    switch (_selectedMode) {
      case PublishMode.event:
        return Icons.event;
      case PublishMode.service:
        return Icons.build;
      case PublishMode.product:
        return Icons.shopping_bag;
      default:
        return Icons.title;
    }
  }
}
