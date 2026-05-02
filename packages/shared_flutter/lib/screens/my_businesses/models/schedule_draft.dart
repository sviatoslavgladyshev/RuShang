part of '../views/my_businesses_screen.dart';

class _ScheduleDraft {
  _ScheduleDraft({
    required this.id,
    required this.weekday,
    required this.isOpen,
    required String? openTime,
    required String? closeTime,
    required List<AvailabilityBreakModel> breaks,
  })  : openTimeController = TextEditingController(text: openTime ?? ''),
        closeTimeController = TextEditingController(text: closeTime ?? ''),
        breaks = breaks.isEmpty
            ? <_BreakDraft>[]
            : breaks.map(_BreakDraft.fromModel).toList();

  factory _ScheduleDraft.fromModel(AvailabilityScheduleModel model) {
    return _ScheduleDraft(
      id: model.id,
      weekday: model.weekday,
      isOpen: model.isOpen,
      openTime: model.openTime,
      closeTime: model.closeTime,
      breaks: model.breaks.isNotEmpty
          ? model.breaks
          : [
              if ((model.breakStart ?? '').isNotEmpty &&
                  (model.breakEnd ?? '').isNotEmpty)
                AvailabilityBreakModel(
                  startTime: model.breakStart!,
                  endTime: model.breakEnd!,
                ),
            ],
    );
  }

  final String id;
  final int weekday;
  bool isOpen;
  final TextEditingController openTimeController;
  final TextEditingController closeTimeController;
  final List<_BreakDraft> breaks;

  void dispose() {
    openTimeController.dispose();
    closeTimeController.dispose();
    for (final item in breaks) {
      item.dispose();
    }
  }
}

class _BreakDraft {
  _BreakDraft({required String startTime, required String endTime})
      : startController = TextEditingController(text: startTime),
        endController = TextEditingController(text: endTime);

  factory _BreakDraft.fromModel(AvailabilityBreakModel model) {
    return _BreakDraft(startTime: model.startTime, endTime: model.endTime);
  }

  final TextEditingController startController;
  final TextEditingController endController;

  void dispose() {
    startController.dispose();
    endController.dispose();
  }
}
