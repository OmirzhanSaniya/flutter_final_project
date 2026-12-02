import 'trip_status.dart';
import 'trip_timing.dart';

// R13 / R14: immutable, const, copyWith, fromJson / toJson round-trip.
class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.rating,
    this.status = TripStatus.planned,
    this.notes,
  });

  final String id; // MockAPI ids are strings; '' = not saved yet
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final double budget; // read as num
  final int rating; // 1..5, read as num
  final TripStatus status;
  final String? notes; // optional

  /// Nights between start and end.
  int get nights => endDate.difference(startDate).inDays;

  /// Upcoming (with days left), ongoing or past — relative to [now].
  TripTiming timingAt(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    if (today.isBefore(startDate)) {
      return Upcoming(startDate.difference(today).inDays);
    }
    if (today.isAfter(endDate)) return const Past();
    return const Ongoing();
  }

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    countryCode: json['countryCode'] as String,
    countryName: json['countryName'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    budget: (json['budget'] as num).toDouble(),
    rating: (json['rating'] as num).toInt(),
    status: TripStatus.fromName(json['status'] as String?),
    notes: json['notes'] as String?,
  );

  /// The server assigns the id, so a new trip is sent without one.
  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': _date(startDate),
    'endDate': _date(endDate),
    'budget': budget,
    'rating': rating,
    'status': status.name,
    'notes': notes,
  };

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  Trip copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    int? rating,
    TripStatus? status,
    String? notes,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode,
    countryName: countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    rating: rating ?? this.rating,
    status: status ?? this.status,
    notes: notes ?? this.notes,
  );

  @override
  bool operator ==(Object other) => other is Trip && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Trip($id $countryName)';
}
