import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

class NotificationOptionsScreen extends StatelessWidget {
  const NotificationOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.notifications),
      ),
      useSafeArea: true,
      body: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            children: [
              AppListTile(
                title: Text(AppLocalizations.of(context)!.notificationsEnabled),
                trailing: AppSwitch(
                  value: true,
                  onChanged: (value) {},
                ),
              ),
              const AppDivider(),
              AppListTile(
                title: Text(AppLocalizations.of(context)!.emailNotifications),
                trailing: AppSwitch(
                  value: false,
                  onChanged: (value) {},
                ),
              ),
            ],
          ),
        ),
    );
  }
}
