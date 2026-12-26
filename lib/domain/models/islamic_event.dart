/// Category of a pre-defined Islamic occasion.
enum IslamicEventCategory {
  major,
  fasting,
  blessedNight,
  holyMonth,
}

/// Static Islamic calendar occasion defined by Hijri month and day.
class IslamicEvent {
  const IslamicEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.month,
    required this.day,
    required this.category,
  });

  final String id;
  final String title;
  final String description;
  final int month;
  final int day;
  final IslamicEventCategory category;

  /// Pre-defined Islamic occasions bundled offline.
  static const List<IslamicEvent> all = [
    IslamicEvent(
      id: 'islamic_new_year',
      title: 'رأس السنة الهجرية',
      description: 'بداية العام الهجري الجديد في غرة شهر محرم الحرام.',
      month: 1,
      day: 1,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'tasua',
      title: 'يوم تاسوعاء',
      description: 'يستحب صيام التاسع من محرم اقتداءً بالسنة النبوية.',
      month: 1,
      day: 9,
      category: IslamicEventCategory.fasting,
    ),
    IslamicEvent(
      id: 'ashura',
      title: 'يوم عاشوراء',
      description: 'العاشر من محرم، صيامه يكفر سنة ماضية.',
      month: 1,
      day: 10,
      category: IslamicEventCategory.fasting,
    ),
    IslamicEvent(
      id: 'isra_miraj',
      title: 'ليلة الإسراء والمعراج',
      description: 'ذكرى رحلة الإسراء والمعراج المباركة في السابع والعشرين من رجب.',
      month: 7,
      day: 27,
      category: IslamicEventCategory.blessedNight,
    ),
    IslamicEvent(
      id: 'mid_shaban',
      title: 'ليلة النصف من شعبان',
      description: 'ليلة مباركة يُستحب فيها الإكثار من الدعاء والطاعات.',
      month: 8,
      day: 15,
      category: IslamicEventCategory.blessedNight,
    ),
    IslamicEvent(
      id: 'ramadan_start',
      title: 'أول أيام شهر رمضان',
      description: 'بداية شهر الصيام والقرآن والمغفرة.',
      month: 9,
      day: 1,
      category: IslamicEventCategory.holyMonth,
    ),
    IslamicEvent(
      id: 'last_ten_ramadan',
      title: 'بداية العشر الأواخر من رمضان',
      description: 'أيام عظيمة يُتحرى فيها ليلة القدر.',
      month: 9,
      day: 21,
      category: IslamicEventCategory.blessedNight,
    ),
    IslamicEvent(
      id: 'laylat_al_qadr',
      title: 'ليلة السابع والعشرين من رمضان',
      description: 'من أرجى الليالي الوترية لتحري ليلة القدر المباركة.',
      month: 9,
      day: 27,
      category: IslamicEventCategory.blessedNight,
    ),
    IslamicEvent(
      id: 'eid_al_fitr',
      title: 'عيد الفطر المبارك',
      description: 'أول أيام عيد الفطر السعيد في غرة شهر شوال.',
      month: 10,
      day: 1,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'shawwal_fasting',
      title: 'بداية الست من شوال',
      description: 'من صام رمضان وأتبعه ستاً من شوال كان كصيام الدهر.',
      month: 10,
      day: 2,
      category: IslamicEventCategory.fasting,
    ),
    IslamicEvent(
      id: 'dhul_hijjah_first',
      title: 'أول العشر من ذي الحجة',
      description: 'خير أيام الدنيا، يستحب فيها العمل الصالح والذكر والتكبير.',
      month: 12,
      day: 1,
      category: IslamicEventCategory.holyMonth,
    ),
    IslamicEvent(
      id: 'tarwiyah',
      title: 'يوم التروية',
      description: 'الثامن من ذي الحجة، بداية مناسك الحج.',
      month: 12,
      day: 8,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'arafah',
      title: 'يوم عرفة',
      description: 'التاسع من ذي الحجة، صيامه لغير الحاج يكفر سنتين.',
      month: 12,
      day: 9,
      category: IslamicEventCategory.fasting,
    ),
    IslamicEvent(
      id: 'eid_al_adha',
      title: 'عيد الأضحى المبارك',
      description: 'العاشر من ذي الحجة، يوم النحر والأضحية.',
      month: 12,
      day: 10,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'tashreeq_1',
      title: 'أول أيام التشريق',
      description: 'الحادي عشر من ذي الحجة، أيام أكل وشرب وذكر لله.',
      month: 12,
      day: 11,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'tashreeq_2',
      title: 'ثاني أيام التشريق',
      description: 'الثاني عشر من ذي الحجة، يوم التعجل للمتعجلين.',
      month: 12,
      day: 12,
      category: IslamicEventCategory.major,
    ),
    IslamicEvent(
      id: 'tashreeq_3',
      title: 'ثالث أيام التشريق',
      description: 'الثالث عشر من ذي الحجة، ختام أيام التشريق.',
      month: 12,
      day: 13,
      category: IslamicEventCategory.major,
    ),
  ];

  /// Returns all pre-defined Islamic events falling on [month] and [day].
  static List<IslamicEvent> forDate(int month, int day) {
    return all.where((e) => e.month == month && e.day == day).toList();
  }
}

/// An Islamic occasion resolved to a concrete Hijri & Gregorian date.
class UpcomingIslamicEvent {
  const UpcomingIslamicEvent({
    required this.event,
    required this.hijriYear,
    required this.gregorianDate,
    required this.daysFromToday,
    required this.monthName,
  });

  final IslamicEvent event;
  final int hijriYear;
  final DateTime gregorianDate;
  final int daysFromToday;
  final String monthName;
}
