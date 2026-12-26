/// A personal note or reminder saved locally by the user for a Hijri date.
class UserEvent {
  const UserEvent({
    required this.id,
    required this.hijriYear,
    required this.hijriMonth,
    required this.hijriDay,
    required this.title,
    this.notes = '',
  });

  final String id;
  final int hijriYear;
  final int hijriMonth;
  final int hijriDay;
  final String title;
  final String notes;

  String get dateKey =>
      '${hijriYear.toString().padLeft(4, '0')}-'
      '${hijriMonth.toString().padLeft(2, '0')}-'
      '${hijriDay.toString().padLeft(2, '0')}';

  UserEvent copyWith({
    String? id,
    int? hijriYear,
    int? hijriMonth,
    int? hijriDay,
    String? title,
    String? notes,
  }) {
    return UserEvent(
      id: id ?? this.id,
      hijriYear: hijriYear ?? this.hijriYear,
      hijriMonth: hijriMonth ?? this.hijriMonth,
      hijriDay: hijriDay ?? this.hijriDay,
      title: title ?? this.title,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hijriYear': hijriYear,
      'hijriMonth': hijriMonth,
      'hijriDay': hijriDay,
      'title': title,
      'notes': notes,
    };
  }

  factory UserEvent.fromJson(Map<String, dynamic> json) {
    return UserEvent(
      id: json['id'] as String? ?? '',
      hijriYear: json['hijriYear'] as int? ?? 1448,
      hijriMonth: json['hijriMonth'] as int? ?? 1,
      hijriDay: json['hijriDay'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}
