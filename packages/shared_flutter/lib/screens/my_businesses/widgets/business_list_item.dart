part of '../views/my_businesses_screen.dart';
// import 'package:expandly/l10n/app_localizations.dart';

class _MyBusinessesEmptyState extends StatelessWidget {
  const _MyBusinessesEmptyState({
    required this.onAddBusiness,
  });

  final VoidCallback onAddBusiness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_center_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: defaultPadding),
            Text(
              l10n.myBusinessesEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.myBusinessesEmptyDescription,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding),
            SizedBox(
              width: double.infinity,
              child: ShadcnPrimaryButton(
                onPressed: onAddBusiness,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSecondary),
                    const SizedBox(width: 8),
                    Text(l10n.addBusiness),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessListItem extends StatelessWidget {
  const _BusinessListItem({
    required this.business,
    required this.onViewListing,
    required this.onEdit,
  });

  final BusinessModel business;
  final VoidCallback onViewListing;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusText = business.isVisible
        ? (business.isVerified
            ? l10n.businessStatusVisibleVerified
            : l10n.businessStatusVisible)
        : l10n.businessStatusHidden;

    return AppCard(
      margin: const EdgeInsets.only(bottom: defaultPadding),
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (business.image.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      business.image,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.storefront, size: 36),
                  ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        business.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          business.category,
                          if ((business.cuisine ?? '').isNotEmpty)
                            business.cuisine!,
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InfoBadge(label: statusText),
                          if ((business.priceRange ?? '').isNotEmpty)
                            _InfoBadge(
                              label: business.priceRange!,
                            ),
                          _InfoBadge(
                            label:
                                '${(business.ratingAverage ?? business.rating ?? 0).toStringAsFixed(1)} ★',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (business.description.isNotEmpty) ...[
              const SizedBox(height: defaultPadding),
              Text(business.description),
            ],
            const SizedBox(height: defaultPadding),
            _DetailLine(
              icon: Icons.location_on_outlined,
              text: business.address ?? l10n.noAddressAddedYet,
            ),
            const SizedBox(height: 8),
            _DetailLine(
              icon: Icons.schedule_outlined,
              text: business.availability ??
                  AvailabilityService.formatScheduleSummary(
                    business.openingHours
                        .map(
                          (entry) => AvailabilityScheduleModel.fromMap(
                            Map<String, dynamic>.from(entry),
                          ),
                        )
                        .toList(),
                  ),
            ),
            if ((business.phone ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              _DetailLine(
                icon: Icons.phone_outlined,
                text: business.phone!,
              ),
            ],
            const SizedBox(height: defaultPadding),
            Row(
              children: [
                Expanded(
                  child: ShadcnGhostButton(
                    onPressed: onViewListing,
                    child: Text(l10n.viewListing),
                  ),
                ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: ShadcnPrimaryButton(
                    onPressed: onEdit,
                    child: Text(l10n.editAndHours),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
