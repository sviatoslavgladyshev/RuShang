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
                  _weekdayLabel(draft.weekday),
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
              'Closed all day',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: draft.openTimeController,
                    hintText: 'Open 09:00',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextFormField(
                    controller: draft.closeTimeController,
                    hintText: 'Close 18:00',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Breaks',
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
                  child: const Text('Add break'),
                ),
              ],
            ),
            if (draft.breaks.isEmpty)
              Text(
                'No breaks',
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
                        hintText: 'Start',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextFormField(
                        controller: draft.breaks[index].endController,
                        hintText: 'End',
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppIconButton(
                      onPressed: () {
                        draft.breaks.removeAt(index).dispose();
                        onChanged();
                      },
                      icon: const Icon(Icons.close, size: 18),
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

String _weekdayLabel(int weekday) {
  switch (weekday) {
    case 1:
      return 'Monday';
    case 2:
      return 'Tuesday';
    case 3:
      return 'Wednesday';
    case 4:
      return 'Thursday';
    case 5:
      return 'Friday';
    case 6:
      return 'Saturday';
    case 7:
    default:
      return 'Sunday';
  }
}
