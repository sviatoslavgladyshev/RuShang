import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';

class SizeGuideScreen extends StatefulWidget {
  const SizeGuideScreen({super.key});

  @override
  State<SizeGuideScreen> createState() => _SizeGuideScreenState();
}

class _SizeGuideScreenState extends State<SizeGuideScreen> {
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        title: Text(AppLocalizations.of(context)!.information),
        showBackButton: true,
      ),
      useSafeArea: true,
      body: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Center(
          child: Text(
            AppLocalizations.of(context)!.placeInformation,
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
