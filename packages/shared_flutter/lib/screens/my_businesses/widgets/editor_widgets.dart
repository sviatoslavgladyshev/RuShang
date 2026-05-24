part of '../views/my_businesses_screen.dart';

class _EditorSection extends StatelessWidget {
  const _EditorSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: defaultPadding),
            child,
          ],
        ),
      ),
    );
  }
}

class _ScheduleEditorCard extends StatelessWidget {
  const _ScheduleEditorCard({
    required this.draft,
    required this.onChanged,
  });

  final _ScheduleDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _weekdayLabel(draft.weekday, context),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              AppSwitch(
                value: draft.isOpen,
                onChanged: (value) {
                  draft.isOpen = value;
                  onChanged();
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!draft.isOpen)
            Text(
              AppLocalizations.of(context)!.closedAllDay,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: draft.openTimeController,
                    hintText: AppLocalizations.of(context)!.openTimeHint,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextFormField(
                    controller: draft.closeTimeController,
                    hintText: AppLocalizations.of(context)!.closeTimeHint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.breaks,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                AppTextButton(
                  onPressed: () {
                    draft.breaks.add(_BreakDraft(
                      startTime: '',
                      endTime: '',
                    ));
                    onChanged();
                  },
                  child: Text(AppLocalizations.of(context)!.addBreak),
                ),
              ],
            ),
            if (draft.breaks.isEmpty)
              Text(
                AppLocalizations.of(context)!.noBreaks,
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              for (var index = 0; index < draft.breaks.length; index++) ...[
                if (index > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTextFormField(
                        controller: draft.breaks[index].startController,
                        hintText: AppLocalizations.of(context)!.startHint,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextFormField(
                        controller: draft.breaks[index].endController,
                        hintText: AppLocalizations.of(context)!.endHint,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppIconButton(
                      onPressed: () {
                        draft.breaks.removeAt(index).dispose();
                        onChanged();
                      },
                      icon: HugeIcon(
                        icon: HugeIcons.strokeRoundedCancel01,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
          ],
        ],
      ),
    );
  }
}

String _weekdayLabel(int weekday, BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  switch (weekday) {
    case 1:
      return l10n.monday;
    case 2:
      return l10n.tuesday;
    case 3:
      return l10n.wednesday;
    case 4:
      return l10n.thursday;
    case 5:
      return l10n.friday;
    case 6:
      return l10n.saturday;
    case 7:
    default:
      return l10n.sunday;
  }
}
