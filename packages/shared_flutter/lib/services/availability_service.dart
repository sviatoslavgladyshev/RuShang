import 'package:expandly/services/backend_api_service.dart';

class AvailabilityScheduleModel {
  const AvailabilityScheduleModel({
    required this.id,
    required this.businessId,
    required this.weekday,
    required this.isOpen,
    this.openTime,
    this.closeTime,
    this.breaks = const <AvailabilityBreakModel>[],
    this.breakStart,
    this.breakEnd,
    this.timezone = 'Asia/Shanghai',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String businessId;
  final int weekday;
  final bool isOpen;
  final String? openTime;
  final String? closeTime;
  final List<AvailabilityBreakModel> breaks;
  final String? breakStart;
  final String? breakEnd;
  final String timezone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AvailabilityScheduleModel.fromMap(Map<String, dynamic> map) {
    final breaks = (map['breaks'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => AvailabilityBreakModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
    return AvailabilityScheduleModel(
      id: map['id'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      weekday: (map['weekday'] as num?)?.toInt() ?? 1,
      isOpen: map['isOpen'] as bool? ?? false,
      openTime: map['openTime'] as String?,
      closeTime: map['closeTime'] as String?,
      breaks: breaks,
      breakStart: map['breakStart'] as String? ??
          (breaks.isNotEmpty ? breaks.first.startTime : null),
      breakEnd: map['breakEnd'] as String? ??
          (breaks.isNotEmpty ? breaks.first.endTime : null),
      timezone: map['timezone'] as String? ?? 'Asia/Shanghai',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    final mappedBreaks = breaks
        .where((item) => item.startTime.isNotEmpty && item.endTime.isNotEmpty)
        .map((item) => item.toMap())
        .toList();
    return {
      'weekday': weekday,
      'dayOfWeek': weekday % 7,
      'isOpen': isOpen,
      'openTime': openTime,
      'closeTime': closeTime,
      'breaks': mappedBreaks,
      'breakStart':
          breakStart ?? (mappedBreaks.isNotEmpty ? mappedBreaks.first['startTime'] : null),
      'breakEnd':
          breakEnd ?? (mappedBreaks.isNotEmpty ? mappedBreaks.first['endTime'] : null),
      'timezone': timezone,
    };
  }
}

class AvailabilityBreakModel {
  const AvailabilityBreakModel({
    required this.startTime,
    required this.endTime,
  });

  final String startTime;
  final String endTime;

  factory AvailabilityBreakModel.fromMap(Map<String, dynamic> map) {
    return AvailabilityBreakModel(
      startTime:
          map['startTime'] as String? ?? map['breakStart'] as String? ?? '',
      endTime: map['endTime'] as String? ?? map['breakEnd'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}

class AvailableBookingSlotModel {
  const AvailableBookingSlotModel({
    required this.bookingDate,
    required this.bookingTime,
    required this.startTime,
    required this.endTime,
    required this.timezone,
    required this.remainingCapacity,
  });

  final String bookingDate;
  final String bookingTime;
  final DateTime startTime;
  final DateTime endTime;
  final String timezone;
  final int remainingCapacity;

  factory AvailableBookingSlotModel.fromMap(Map<String, dynamic> map) {
    return AvailableBookingSlotModel(
      bookingDate: map['bookingDate'] as String? ?? '',
      bookingTime: map['bookingTime'] as String? ?? '',
      startTime: DateTime.tryParse(map['startTime']?.toString() ?? '') ??
          DateTime.now(),
      endTime:
          DateTime.tryParse(map['endTime']?.toString() ?? '') ?? DateTime.now(),
      timezone: map['timezone'] as String? ?? 'Asia/Shanghai',
      remainingCapacity: (map['remainingCapacity'] as num?)?.toInt() ?? 1,
    );
  }
}

class AvailabilityService {
  static Future<List<AvailabilityScheduleModel>> getBusinessSchedule(
    String businessId,
  ) async {
    final response = await BackendApiService.getClient(
      '/client/businesses/$businessId/availability',
    );
    final data = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => AvailabilityScheduleModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
    data.sort((a, b) => a.weekday.compareTo(b.weekday));
    return data;
  }

  static Future<List<AvailabilityScheduleModel>> getOwnedBusinessSchedule(
    String businessId,
  ) async {
    final response = await BackendApiService.getBusiness(
      '/business/businesses/$businessId/availability',
    );
    final data = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => AvailabilityScheduleModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
    data.sort((a, b) => a.weekday.compareTo(b.weekday));
    return data;
  }

  static Future<List<AvailabilityScheduleModel>> setOwnedBusinessSchedule(
    String businessId,
    List<AvailabilityScheduleModel> schedules,
  ) async {
    final response = await BackendApiService.putBusiness(
      '/business/businesses/$businessId/availability',
      body: {
        'schedules': schedules.map((item) => item.toMap()).toList(),
      },
    );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => AvailabilityScheduleModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static Future<List<AvailableBookingSlotModel>> getAvailableBookingSlots({
    required String businessId,
    required String serviceId,
    required DateTime date,
  }) async {
    final normalizedDate =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final response = await BackendApiService.getClient(
      '/client/businesses/$businessId/slots',
      queryParameters: {
        'serviceId': serviceId,
        'date': normalizedDate,
      },
    );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => AvailableBookingSlotModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static String formatScheduleSummary(
      List<AvailabilityScheduleModel> schedules) {
    final openDays = schedules.where((item) => item.isOpen).toList();
    if (openDays.isEmpty) return 'Closed';
    return openDays.map((item) {
      final hours = item.openTime != null && item.closeTime != null
          ? '${item.openTime}-${item.closeTime}'
          : 'Open';
      return '${_weekdayLabel(item.weekday)} $hours';
    }).join(' | ');
  }

  static String _weekdayLabel(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
      default:
        return 'Sun';
    }
  }
}
