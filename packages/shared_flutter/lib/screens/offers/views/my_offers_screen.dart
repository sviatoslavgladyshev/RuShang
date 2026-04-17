import 'package:flutter/material.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/services/b2b_offer_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/coupon_service.dart';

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
      final connections = await B2BOfferService.getMyOffers();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _candidateBusinesses = allBusinesses
            .where((item) => !ownBusinessIds.contains(item.id))
            .toList();
        _selectedBusinessId = selectedBusinessId;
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

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: defaultPadding,
                top: defaultPadding,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom + defaultPadding,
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
                  DropdownButtonFormField<String>(
                    initialValue: senderBusinessId,
                    decoration:
                        const InputDecoration(labelText: 'From business'),
                    items: _businesses
                        .map(
                          (business) => DropdownMenuItem<String>(
                            value: business.id,
                            child: Text(business.title),
                          ),
                        )
                        .toList(),
                    onChanged: null,
                  ),
                  const SizedBox(height: defaultPadding),
                  DropdownButtonFormField<String>(
                    initialValue: targetBusinessId,
                    decoration:
                        const InputDecoration(labelText: 'Target business'),
                    items: _candidateBusinesses
                        .where((business) => business.id != null)
                        .map(
                          (business) => DropdownMenuItem<String>(
                            value: business.id,
                            child: Text(business.title),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => targetBusinessId = value);
                      }
                    },
                  ),
                  const SizedBox(height: defaultPadding),
                  DropdownButtonFormField<String>(
                    initialValue: relationshipType,
                    decoration: const InputDecoration(
                      labelText: 'Relationship type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'partnership',
                        child: Text('Partnership'),
                      ),
                      DropdownMenuItem(
                        value: 'collaboration',
                        child: Text('Collaboration'),
                      ),
                      DropdownMenuItem(
                        value: 'referral',
                        child: Text('Referral'),
                      ),
                      DropdownMenuItem(
                        value: 'service',
                        child: Text('Service'),
                      ),
                      DropdownMenuItem(
                        value: 'wholesale',
                        child: Text('Wholesale'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => relationshipType = value);
                      }
                    },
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
                                  description:
                                      notesController.text.trim().isEmpty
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
        );
      },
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
    final codeController = TextEditingController(text: coupon?.code ?? '');
    final valueController = TextEditingController(
      text: coupon?.value.toStringAsFixed(0) ?? '',
    );
    String type = coupon?.type ?? 'percentage';
    bool isPublic = coupon?.isPublic ?? true;
    bool isActive = coupon?.isActive ?? true;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: defaultPadding,
                top: defaultPadding,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom + defaultPadding,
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
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    items: const [
                      DropdownMenuItem(
                          value: 'percentage', child: Text('Percentage')),
                      DropdownMenuItem(value: 'fixed', child: Text('Fixed')),
                      DropdownMenuItem(
                          value: 'special_offer', child: Text('Special Offer')),
                      DropdownMenuItem(value: 'bundle', child: Text('Bundle')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => type = value);
                      }
                    },
                  ),
                  const SizedBox(height: defaultPadding),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isPublic,
                    title: const Text('Public'),
                    onChanged: (value) => setModalState(() => isPublic = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isActive,
                    title: const Text('Active'),
                    onChanged: (value) => setModalState(() => isActive = value),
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
                            'code': codeController.text.trim().toUpperCase(),
                            'type': type,
                            'value':
                                double.tryParse(valueController.text.trim()) ??
                                    0.0,
                            'isPublic': isPublic,
                            'isActive': isActive,
                          };
                          if (coupon == null) {
                            await CouponService.createCoupon(
                              CouponModel(
                                id: '',
                                businessId: businessId,
                                title: payload['title'] as String,
                                code: payload['code'] as String,
                                type: payload['type'] as String,
                                value: payload['value'] as double,
                                isPublic: payload['isPublic'] as bool,
                                isActive: payload['isActive'] as bool,
                              ),
                            );
                          } else {
                            await CouponService.updateCoupon(
                                coupon.id, payload);
                          }
                          if (context.mounted) {
                            Navigator.pop(context, true);
                          }
                        } catch (error) {
                          AppToast.show(context, message: error.toString());
                        }
                      },
                      child: Text(
                          coupon == null ? 'Create Coupon' : 'Save Changes'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    codeController.dispose();
    valueController.dispose();

    if (saved == true) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.myOffers),
        actions: [
          AppIconButton(
            icon: const Icon(Icons.handshake_outlined),
            onPressed:
                _selectedBusinessId == null ? null : _openConnectionEditor,
          ),
          AppIconButton(
            icon: const Icon(Icons.add),
            onPressed: _selectedBusinessId == null ? null : _openCouponEditor,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(defaultPadding),
                children: [
                  if (_businesses.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: _selectedBusinessId,
                      decoration: const InputDecoration(labelText: 'Business'),
                      items: _businesses
                          .map(
                            (business) => DropdownMenuItem<String>(
                              value: business.id,
                              child: Text(business.title),
                            ),
                          )
                          .toList(),
                      onChanged: (value) async {
                        if (value == null) return;
                        setState(() => _selectedBusinessId = value);
                        await _loadData();
                      },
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
                                  (coupon) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(coupon.title),
                                    subtitle:
                                        Text('${coupon.code} · ${coupon.type}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Switch(
                                          value: coupon.isActive,
                                          onChanged: (_) =>
                                              _toggleCoupon(coupon),
                                        ),
                                        AppIconButton(
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () =>
                                              _openCouponEditor(coupon: coupon),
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
                                        Text(offer.description ?? offer.title),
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
                                  (offer) => ListTile(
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
                                  (offer) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(offer.targetBusinessName),
                                    subtitle: Text(offer.offerType),
                                    trailing: ShadcnGhostButton(
                                      onPressed: () => _cancelConnection(offer),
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
