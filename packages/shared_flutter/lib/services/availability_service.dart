import 'package:expandly/services/backend_api_service.dart';

class AvailabilityScheduleModel {
  const AvailabilityScheduleModel({
    required this.id,
    required this.businessId,
    required this.weekday,
    required this.isOpen,
    this.openTime,
    this.closeTime,
    this.breakStart,
    this.breakEnd,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String businessId;
  final int weekday;
  final bool isOpen;
  final String? openTime;
  final String? closeTime;
  final String? breakStart;
  final String? breakEnd;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AvailabilityScheduleModel.fromMap(Map<String, dynamic> map) {
    return AvailabilityScheduleModel(
      id: map['id'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      weekday: (map['weekday'] as num?)?.toInt() ?? 1,
      isOpen: map['isOpen'] as bool? ?? false,
      openTime: map['openTime'] as String?,
      closeTime: map['closeTime'] as String?,
      breakStart: map['breakStart'] as String?,
      breakEnd: map['breakEnd'] as String?,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weekday': weekday,
      'isOpen': isOpen,
      'openTime': openTime,
      'closeTime': closeTime,
      'breakStart': breakStart,
      'breakEnd': breakEnd,
    };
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
