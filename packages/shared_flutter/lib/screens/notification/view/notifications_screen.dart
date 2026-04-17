import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/notification/view/no_notification_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
        appBar: AppTopBar(
        showBackButton: true,
          title: Text(AppLocalizations.of(context)!.notifications),
          actions: [
            AppIconButton(
              onPressed: () {},
              icon: SvgPicture.asset(
                "assets/icons/DotsV.svg",
                colorFilter: ColorFilter.mode(
                  Theme.of(context).iconTheme.color!,
                  BlendMode.srcIn,
                ),
              ),
            )
          ],
        ),
        body: const NoNotificationScreen());
  }
}
