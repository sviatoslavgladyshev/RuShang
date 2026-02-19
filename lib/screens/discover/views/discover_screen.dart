import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/category/category_card.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/screens/search/views/components/search_form.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: true,
      body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(defaultPadding),
              child: SearchForm(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding, vertical: defaultPadding / 2),
              child: Text(
                AppLocalizations.of(context)!.categories,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            // While loading use 👇
            // const Expanded(
            //   child: DiscoverCategoriesSkelton(),
            // ),
            Expanded(
              child: Builder(
                builder: (context) {
                  final categories = getDemoCategoriesWithImage(context);
                  return GridView.builder(
                    padding: const EdgeInsets.all(defaultPadding),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: defaultPadding / 2,
                      mainAxisSpacing: defaultPadding / 2,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) => CategoryCard(
                      image: categories[index].image!,
                      title: categories[index].title,
                      press: () {
                        Navigator.pushNamed(context, onSaleScreenRoute);
                      },
                    ),
                  );
                },
              ),
            )
          ],
        ),
    );
  }
}
