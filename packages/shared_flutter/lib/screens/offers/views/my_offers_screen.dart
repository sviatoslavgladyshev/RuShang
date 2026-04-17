import 'package:flutter/material.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/core/text_styles.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/b2b_offer_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/entry_point.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  List<BusinessModel> _businesses = [];
  List<BusinessModel> _candidateBusinesses = [];
  List<CouponModel> _coupons = [];
  List<B2BOfferModel> _connections = [];
  List<BusinessServiceCatalogModel> _selectedBusinessServices = [];
  String? _selectedBusinessId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final businesses = await BusinessService.getMyBusinesses();
      final allBusinesses = await BusinessService.getBusinesses(limit: 50);
      final ownBusinessIds =
          businesses.map((item) => item.id).whereType<String>().toSet();
      final selectedBusinessId = _selectedBusinessId ??
          (businesses.isNotEmpty ? businesses.first.id : null);
      final coupons = selectedBusinessId == null
          ? <CouponModel>[]
          : await CouponService.getMyCoupons(businessId: selectedBusinessId);
      final services = selectedBusinessId == null
          ? <BusinessServiceCatalogModel>[]
          : await BusinessServiceCatalogService.getOwnedBusinessServices(
              selectedBusinessId,
            );
      final connections = await B2BOfferService.getMyOffers();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _candidateBusinesses = allBusinesses
            .where((item) => !ownBusinessIds.contains(item.id))
            .toList();
        _selectedBusinessId = selectedBusinessId;
        _selectedBusinessServices = services;
        _coupons = coupons;
        _connections = connections;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _openConnectionEditor() async {
    final senderBusinessId = _selectedBusinessId;
    if (senderBusinessId == null || _candidateBusinesses.isEmpty) {
      AppToast.show(
        context,
        message: 'No eligible partner businesses are available yet.',
      );
      return;
    }

    final senderBusiness = _businesses.firstWhere(
      (item) => item.id == senderBusinessId,
      orElse: () => _businesses.first,
    );
    String targetBusinessId = _candidateBusinesses.first.id ?? '';
    String relationshipType = 'partnership';
    bool isSubmitting = false;
    final titleController = TextEditingController(
        text: 'Partnership request from ${senderBusiness.title}');
    final notesController = TextEditingController();

    final submitted = await showAppBottomSheet<bool>(
      context,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          final targetBusinesses = _candidateBusinesses
              .where((business) => business.id != null)
              .toList();
          final selectedTarget = targetBusinesses.isEmpty
              ? null
              : targetBusinesses.firstWhere(
                  (b) => b.id == targetBusinessId,
                  orElse: () => targetBusinesses.first,
                );

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: defaultPadding,
              right: defaultPadding,
              top: defaultPadding,
              bottom: MediaQuery.of(context).viewInsets.bottom + defaultPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send connection request',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Create a durable business connection that can turn into a partnership or cross-promo relationship.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: defaultPadding),
                Text('From business',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                AppCard(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Text(senderBusiness.title),
                ),
                const SizedBox(height: defaultPadding),
                Text('Target business',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                if (selectedTarget == null)
                  AppCard(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: const Text('No eligible businesses'),
                  )
                else
                  AppPopupMenu<String>(
                    items: targetBusinesses
                        .map(
                          (business) => AppPopupMenuItem<String>(
                            value: business.id!,
                            child: Text(business.title),
                          ),
                        )
                        .toList(),
                    onSelected: (value) {
                      setModalState(() => targetBusinessId = value);
                    },
                    icon: AppCard(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Row(
                        children: [
                          Expanded(child: Text(selectedTarget.title)),
                          const Text('v'),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: defaultPadding),
                Text('Relationship type',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                AppPopupMenu<String>(
                  items: const [
                    AppPopupMenuItem(
                        value: 'partnership', child: Text('Partnership')),
                    AppPopupMenuItem(
                        value: 'collaboration', child: Text('Collaboration')),
                    AppPopupMenuItem(
                        value: 'referral', child: Text('Referral')),
                    AppPopupMenuItem(value: 'service', child: Text('Service')),
                    AppPopupMenuItem(
                        value: 'wholesale', child: Text('Wholesale')),
                  ],
                  onSelected: (value) {
                    setModalState(() => relationshipType = value);
                  },
                  icon: AppCard(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Row(
                      children: [
                        Expanded(child: Text(relationshipType)),
                        const Text('v'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: titleController,
                  hintText: 'Request title',
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: notesController,
                  hintText: 'Collaboration notes',
                  maxLines: 4,
                ),
                const SizedBox(height: defaultPadding),
                SizedBox(
                  width: double.infinity,
                  child: ShadcnPrimaryButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            try {
                              setModalState(() => isSubmitting = true);
                              await B2BOfferService.create(
                                senderBusinessId: senderBusinessId,
                                targetBusinessId: targetBusinessId,
                                offerType: relationshipType,
                                title: titleController.text.trim().isEmpty
                                    ? 'Connection request'
                                    : titleController.text.trim(),
                                description: notesController.text.trim().isEmpty
                                    ? null
                                    : notesController.text.trim(),
                              );
                              if (context.mounted) {
                                Navigator.pop(context, true);
                              }
                            } catch (error) {
                              setModalState(() => isSubmitting = false);
                              AppToast.show(
                                context,
                                message: error.toString(),
                              );
                            }
                          },
                    loading: isSubmitting,
                    child: const Text('Send Request'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    titleController.dispose();
    notesController.dispose();

    if (submitted == true) {
      await _loadData();
    }
  }

  Future<void> _toggleCoupon(CouponModel coupon) async {
    try {
      await CouponService.setCouponActive(coupon.id, !coupon.isActive);
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _deleteCoupon(CouponModel coupon) async {
    try {
      await CouponService.deleteCoupon(coupon.id);
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _respondToConnection(B2BOfferModel offer, String status) async {
    try {
      if (status == 'accepted') {
        await B2BOfferService.accept(offer.id);
      } else {
        await B2BOfferService.reject(offer.id);
      }
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _cancelConnection(B2BOfferModel offer) async {
    try {
      await B2BOfferService.cancel(offer.id);
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _openCouponEditor({CouponModel? coupon}) async {
    final businessId = _selectedBusinessId;
    if (businessId == null) return;

    final titleController = TextEditingController(text: coupon?.title ?? '');
    final descriptionController =
        TextEditingController(text: coupon?.description ?? '');
    final codeController = TextEditingController(text: coupon?.code ?? '');
    final valueController = TextEditingController(
      text: coupon?.value.toStringAsFixed(0) ?? '',
    );
    final minimumSpendController = TextEditingController(
      text: coupon?.minimumSpend?.toStringAsFixed(0) ?? '',
    );
    final usageLimitController = TextEditingController(
      text: coupon?.totalRedemptionLimit?.toString() ?? '',
    );
    final perUserLimitController = TextEditingController(
      text: coupon?.perUserRedemptionLimit?.toString() ?? '',
    );
    final validUntilController = TextEditingController(
      text: coupon?.validUntil?.toIso8601String().split('T').first ?? '',
    );
    String type = coupon?.type ?? 'percentage';
    bool isPublic = coupon?.isPublic ?? true;
    bool isActive = coupon?.isActive ?? true;
    bool firstTimeCustomerOnly = coupon?.firstTimeCustomerOnly ?? false;
    final applicableServiceIds = <String>{
      ...coupon?.applicableServiceIds ?? const <String>[]
    };

    final saved = await showAppBottomSheet<bool>(
      context,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: defaultPadding,
              right: defaultPadding,
              top: defaultPadding,
              bottom: MediaQuery.of(context).viewInsets.bottom + defaultPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon == null ? 'New Coupon' : 'Edit Coupon',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: titleController,
                  hintText: 'Coupon title',
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: descriptionController,
                  hintText: 'Description',
                  maxLines: 3,
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: codeController,
                  hintText: 'Code',
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: valueController,
                  hintText: 'Value',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: defaultPadding),
                Text('Type', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                AppPopupMenu<String>(
                  items: const [
                    AppPopupMenuItem(
                        value: 'percentage', child: Text('Percentage')),
                    AppPopupMenuItem(value: 'fixed', child: Text('Fixed')),
                  ],
                  onSelected: (value) => setModalState(() => type = value),
                  icon: AppCard(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Row(
                      children: [
                        Expanded(child: Text(type)),
                        const Text('v'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: minimumSpendController,
                  hintText: 'Minimum spend',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: usageLimitController,
                  hintText: 'Usage limit',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: perUserLimitController,
                  hintText: 'Per-user limit',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: defaultPadding),
                AppTextFormField(
                  controller: validUntilController,
                  hintText: 'Expiration date (YYYY-MM-DD)',
                ),
                const SizedBox(height: defaultPadding),
                if (_selectedBusinessServices.isNotEmpty) ...[
                  Text(
                    'Applies to services',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedBusinessServices.map((service) {
                      final isSelected =
                          applicableServiceIds.contains(service.id);
                      return FilterChip(
                        label: Text(service.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          setModalState(() {
                            if (selected) {
                              applicableServiceIds.add(service.id);
                            } else {
                              applicableServiceIds.remove(service.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ] else
                  Text(
                    'Add bookable services first to target coupons to specific services.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: defaultPadding),
                Row(
                  children: [
                    const Expanded(child: Text('Public')),
                    AppSwitch(
                      value: isPublic,
                      onChanged: (value) =>
                          setModalState(() => isPublic = value),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding / 2),
                Row(
                  children: [
                    const Expanded(child: Text('First-time customers only')),
                    AppSwitch(
                      value: firstTimeCustomerOnly,
                      onChanged: (value) => setModalState(
                        () => firstTimeCustomerOnly = value,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding / 2),
                Row(
                  children: [
                    const Expanded(child: Text('Active')),
                    AppSwitch(
                      value: isActive,
                      onChanged: (value) =>
                          setModalState(() => isActive = value),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),
                SizedBox(
                  width: double.infinity,
                  child: ShadcnPrimaryButton(
                    onPressed: () async {
                      try {
                        final payload = {
                          'businessId': businessId,
                          'title': titleController.text.trim(),
                          'description': descriptionController.text.trim(),
                          'code': codeController.text.trim().toUpperCase(),
                          'type': type,
                          'value':
                              double.tryParse(valueController.text.trim()) ??
                                  0.0,
                          'minimumSpend': double.tryParse(
                            minimumSpendController.text.trim(),
                          ),
                          'totalRedemptionLimit':
                              int.tryParse(usageLimitController.text.trim()),
                          'perUserRedemptionLimit':
                              int.tryParse(perUserLimitController.text.trim()),
                          'validUntil': validUntilController.text.trim().isEmpty
                              ? null
                              : validUntilController.text.trim(),
                          'applicableServiceIds': applicableServiceIds.toList(),
                          'isPublic': isPublic,
                          'isActive': isActive,
                          'firstTimeCustomerOnly': firstTimeCustomerOnly,
                        }..removeWhere((key, value) => value == null);
                        if (coupon == null) {
                          await CouponService.createCoupon(
                            CouponModel(
                              id: '',
                              businessId: businessId,
                              title: payload['title'] as String,
                              description: payload['description'] as String?,
                              code: payload['code'] as String,
                              type: payload['type'] as String,
                              value: payload['value'] as double,
                              minimumSpend: payload['minimumSpend'] as double?,
                              totalRedemptionLimit:
                                  payload['totalRedemptionLimit'] as int?,
                              perUserRedemptionLimit:
                                  payload['perUserRedemptionLimit'] as int?,
                              validUntil: payload['validUntil'] == null
                                  ? null
                                  : DateTime.tryParse(
                                      payload['validUntil'] as String,
                                    ),
                              isPublic: payload['isPublic'] as bool,
                              isActive: payload['isActive'] as bool,
                              firstTimeCustomerOnly:
                                  payload['firstTimeCustomerOnly'] as bool,
                              applicableServiceIds: List<String>.from(
                                  payload['applicableServiceIds'] as List),
                            ),
                          );
                        } else {
                          await CouponService.updateCoupon(coupon.id, payload);
                        }
                        if (context.mounted) {
                          Navigator.pop(context, true);
                        }
                      } catch (error) {
                        AppToast.show(context, message: error.toString());
                      }
                    },
                    child:
                        Text(coupon == null ? 'Create Coupon' : 'Save Changes'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    titleController.dispose();
    descriptionController.dispose();
    codeController.dispose();
    valueController.dispose();
    minimumSpendController.dispose();
    usageLimitController.dispose();
    perUserLimitController.dispose();
    validUntilController.dispose();

    if (saved == true) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEmbeddedInEntryPoint = EntryPoint.of(context) != null;
    final pendingIncoming = _connections
        .where(
            (item) => item.direction == 'incoming' && item.status == 'pending')
        .toList();
    final activeConnections =
        _connections.where((item) => item.status == 'accepted').toList();
    final outgoingPending = _connections
        .where(
            (item) => item.direction == 'outgoing' && item.status == 'pending')
        .toList();

    return AppScaffold(
      useSafeArea: false,
      appBar: isEmbeddedInEntryPoint
          ? null
          : AppTopBar(
              showBackButton: true,
              title: Text(l10n.myOffers),
              actions: [
                AppIconButton(
                  icon: const Icon(Icons.handshake_outlined),
                  onPressed: _selectedBusinessId == null
                      ? null
                      : _openConnectionEditor,
                ),
                AppIconButton(
                  icon: const Icon(Icons.add),
                  onPressed:
                      _selectedBusinessId == null ? null : _openCouponEditor,
                ),
              ],
            ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : AppPullToRefresh(
              onRefresh: _loadData,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    defaultPadding,
                    0,
                    defaultPadding,
                    defaultPadding,
                  ),
                  children: [
                    if (isEmbeddedInEntryPoint) ...[
                      const SizedBox(height: primaryTabHeaderContentGap),
                      SectionTitle(
                        title: l10n.myOffers,
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                    ],
                    if (_businesses.isNotEmpty)
                      AppPopupMenu<String>(
                        padding: EdgeInsets.zero,
                        items: _businesses
                            .where((business) => business.id != null)
                            .map(
                              (business) => AppPopupMenuItem<String>(
                                value: business.id!,
                                child: Text(business.title),
                              ),
                            )
                            .toList(),
                        onSelected: (value) async {
                          setState(() => _selectedBusinessId = value);
                          await _loadData();
                        },
                        icon: AppCard(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _businesses
                                      .firstWhere(
                                        (business) =>
                                            business.id == _selectedBusinessId,
                                        orElse: () => _businesses.first,
                                      )
                                      .title,
                                ),
                              ),
                              const Text('v'),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: defaultPadding),
                    _SectionCard(
                      title: 'Business Connections',
                      trailing: ShadcnGhostButton(
                        onPressed: _selectedBusinessId == null
                            ? null
                            : _openConnectionEditor,
                        child: const Text('New Request'),
                      ),
                      child: _candidateBusinesses.isEmpty
                          ? Text(
                              'No partner suggestions are available yet.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Text(
                              'Send connection requests to nearby businesses and manage accepted partnerships below.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                    ),
                    const SizedBox(height: defaultPadding),
                    _SectionCard(
                      title: 'Coupons',
                      trailing: ShadcnGhostButton(
                        onPressed: _selectedBusinessId == null
                            ? null
                            : _openCouponEditor,
                        child: const Text('New Coupon'),
                      ),
                      child: _coupons.isEmpty
                          ? Text(
                              'No coupons yet',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: _coupons
                                  .map(
                                    (coupon) => AppListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(coupon.title),
                                      subtitle: Text([
                                        coupon.code,
                                        coupon.type == 'percentage'
                                            ? '${coupon.value.toStringAsFixed(0)}% off'
                                            : '${coupon.value.toStringAsFixed(0)} off',
                                        'Used ${coupon.usageCount}',
                                        coupon.status,
                                      ].join(' · ')),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AppSwitch(
                                            value: coupon.isActive,
                                            onChanged: (_) =>
                                                _toggleCoupon(coupon),
                                          ),
                                          const SizedBox(width: 8),
                                          AppIconButton(
                                            icon:
                                                const Icon(Icons.edit_outlined),
                                            onPressed: () => _openCouponEditor(
                                                coupon: coupon),
                                          ),
                                          AppIconButton(
                                            icon: const Icon(
                                                Icons.delete_outline),
                                            onPressed: () =>
                                                _deleteCoupon(coupon),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                    const SizedBox(height: defaultPadding),
                    _SectionCard(
                      title: l10n.connectionRequestsTitle,
                      child: pendingIncoming.isEmpty
                          ? Text(
                              'No pending requests',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: pendingIncoming
                                  .map(
                                    (offer) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: defaultPadding,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            offer.senderBusinessName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                              offer.description ?? offer.title),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ShadcnPrimaryButton(
                                                  onPressed: () =>
                                                      _respondToConnection(
                                                    offer,
                                                    'accepted',
                                                  ),
                                                  child: Text(l10n.accepted),
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: defaultPadding),
                                              Expanded(
                                                child: ShadcnGhostButton(
                                                  onPressed: () =>
                                                      _respondToConnection(
                                                    offer,
                                                    'rejected',
                                                  ),
                                                  child: Text(l10n.rejected),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                    const SizedBox(height: defaultPadding),
                    _SectionCard(
                      title: 'Active Partnerships',
                      child: activeConnections.isEmpty
                          ? Text(
                              'No active partnerships yet',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: activeConnections
                                  .map(
                                    (offer) => AppListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(
                                        offer.direction == 'incoming'
                                            ? offer.senderBusinessName
                                            : offer.targetBusinessName,
                                      ),
                                      subtitle: Text(offer.offerType),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                    const SizedBox(height: defaultPadding),
                    _SectionCard(
                      title: 'Outgoing Requests',
                      child: outgoingPending.isEmpty
                          ? Text(
                              'No outgoing requests',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: outgoingPending
                                  .map(
                                    (offer) => AppListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(offer.targetBusinessName),
                                      subtitle: Text(offer.offerType),
                                      trailing: ShadcnGhostButton(
                                        onPressed: () =>
                                            _cancelConnection(offer),
                                        child: Text(l10n.cancelled),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: defaultPadding),
            child,
          ],
        ),
      ),
    );
  }
}
