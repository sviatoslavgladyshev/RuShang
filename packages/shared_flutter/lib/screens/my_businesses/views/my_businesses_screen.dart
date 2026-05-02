import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/availability_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/image_upload_service.dart';

part '../models/schedule_draft.dart';
part '../widgets/business_editor_sheet.dart';
part '../widgets/business_list_item.dart';
part '../widgets/create_business_fields.dart';
part '../widgets/create_business_sheet.dart';
part '../widgets/editor_widgets.dart';

class MyBusinessesScreen extends StatefulWidget {
  const MyBusinessesScreen({super.key});

  @override
  State<MyBusinessesScreen> createState() => _MyBusinessesScreenState();
}

class _MyBusinessesScreenState extends State<MyBusinessesScreen> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() => _isLoading = true);
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppToast.show(context, message: error.toString());
    }
  }

  List<String> _businessCategories() {
    final seen = <String>{};
    final ordered = <String>[];

    for (final category in getDemoCategoriesWithImage(context)) {
      final title = category.title.trim();
      if (title.isEmpty || !seen.add(title)) continue;
      ordered.add(title);
    }

    return ordered;
  }

  IconData _categoryIcon(String category, AppLocalizations l10n) {
    if (category == l10n.entertainment) return Icons.local_activity_outlined;
    if (category == l10n.restaurants) return Icons.restaurant_outlined;
    if (category == l10n.services) return Icons.handyman_outlined;
    if (category == l10n.shops) return Icons.storefront_outlined;
    if (category == l10n.businesses) return Icons.business_center_outlined;
    if (category == l10n.education) return Icons.school_outlined;
    if (category == l10n.health) return Icons.local_hospital_outlined;
    if (category == l10n.sports) return Icons.sports_basketball_outlined;
    if (category == l10n.beauty) return Icons.spa_outlined;
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.myBusinesses),
        actions: [
          AppIconButton(
            onPressed: _openBusinessCreator,
            tooltip: 'Add business',
            icon: const Icon(Icons.add_business_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : _businesses.isEmpty
              ? _MyBusinessesEmptyState(
                  onAddBusiness: _openBusinessCreator,
                  onRefresh: _loadBusinesses,
                )
              : RefreshIndicator(
                  onRefresh: _loadBusinesses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(defaultPadding),
                    itemCount: _businesses.length,
                    itemBuilder: (context, index) {
                      final business = _businesses[index];
                      return _BusinessListItem(
                        business: business,
                        onViewListing: () {
                          Navigator.pushNamed(
                            context,
                            productDetailsScreenRoute,
                            arguments: business.id,
                          );
                        },
                        onEdit: () => _openBusinessEditor(business),
                      );
                    },
                  ),
                ),
    );
  }
}

String? _nullIfEmpty(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

List<String> _splitList(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}
