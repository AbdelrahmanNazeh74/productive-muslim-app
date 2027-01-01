class AppConstants {
  AppConstants._();

  /// Keep in step with `version` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  /// Where a new version is found. Becomes the store pages once it is there.
  static const String downloadPage =
      'https://github.com/AbdelrahmanNazeh74/productive-muslim-app';
}

// ─── OCCUPATION CONSTANTS ────────────────────────────────────────────────────
class OccupationConstants {
  OccupationConstants._();

  static const List<Map<String, dynamic>> occupations = [
    {
      'id': 'software_engineer',
      'label': 'Software engineer',
      'ar': 'مهندس برمجيات',
      'type': 'office',
    },
    {
      'id': 'student',
      'label': 'Student',
      'ar': 'طالب',
      'type': 'student',
    },
    {
      'id': 'doctor',
      'label': 'Doctor or medical',
      'ar': 'طبيب أو مجال طبي',
      'type': 'shift',
    },
    {
      'id': 'teacher',
      'label': 'Teacher',
      'ar': 'معلم',
      'type': 'office',
    },
    {
      'id': 'engineer',
      'label': 'Engineer',
      'ar': 'مهندس',
      'type': 'office',
    },
    {
      'id': 'accountant',
      'label': 'Accountant or finance',
      'ar': 'محاسب أو مالية',
      'type': 'office',
    },
    {
      'id': 'freelancer',
      'label': 'Freelancer',
      'ar': 'عمل حر',
      'type': 'remote',
    },
    {
      'id': 'business_owner',
      'label': 'Business owner',
      'ar': 'صاحب عمل',
      'type': 'remote',
    },
    {
      'id': 'homemaker',
      'label': 'Homemaker',
      'ar': 'ربة منزل أو رب منزل',
      'type': 'home',
    },
    {
      'id': 'lawyer',
      'label': 'Lawyer',
      'ar': 'محامٍ',
      'type': 'office',
    },
    {
      'id': 'designer',
      'label': 'Designer',
      'ar': 'مصمم',
      'type': 'remote',
    },
    {
      'id': 'other',
      'label': 'Other',
      'ar': 'غير ذلك',
      'type': 'office',
    },
  ];
}

// ─── PRAYER CALCULATION METHODS ──────────────────────────────────────────────
class PrayerCalculationMethods {
  PrayerCalculationMethods._();

  static const List<Map<String, String>> methods = [
    {
      'id': 'MuslimWorldLeague',
      'label': 'Muslim World League (MWL)',
      'ar': 'رابطة العالم الإسلامي',
      'region': 'Europe, Far East, parts of America',
      'regionAr': 'أوروبا والشرق الأقصى وأجزاء من أمريكا',
    },
    {
      'id': 'Egyptian',
      'label': 'Egyptian General Authority',
      'ar': 'الهيئة المصرية العامة للمساحة',
      'region': 'Egypt, Africa, Syria, Lebanon, Malaysia',
      'regionAr': 'مصر وأفريقيا والشام',
    },
    {
      'id': 'Karachi',
      'label': 'University of Islamic Sciences, Karachi',
      'ar': 'جامعة العلوم الإسلامية بكراتشي',
      'region': 'Pakistan, Bangladesh, India, Afghanistan',
      'regionAr': 'باكستان وبنغلاديش والهند وأفغانستان',
    },
    {
      'id': 'UmmAlQura',
      'label': 'Umm Al-Qura University, Makkah',
      'ar': 'جامعة أم القرى، مكة',
      'region': 'Saudi Arabia',
      'regionAr': 'السعودية',
    },
    {
      'id': 'Dubai',
      'label': 'Dubai',
      'ar': 'دبي',
      'region': 'UAE',
      'regionAr': 'الإمارات',
    },
    {
      'id': 'Kuwait',
      'label': 'Kuwait',
      'ar': 'الكويت',
      'region': 'Kuwait',
      'regionAr': 'الكويت',
    },
    {
      'id': 'Qatar',
      'label': 'Qatar',
      'ar': 'قطر',
      'region': 'Qatar',
      'regionAr': 'قطر',
    },
    {
      'id': 'Singapore',
      'label': 'Majlis Ugama Islam Singapura',
      'ar': 'مجلس الشؤون الإسلامية، سنغافورة',
      'region': 'Singapore',
      'regionAr': 'سنغافورة',
    },
    {
      'id': 'NorthAmerica',
      'label': 'Islamic Society of North America (ISNA)',
      'ar': 'الجمعية الإسلامية لأمريكا الشمالية',
      'region': 'North America',
      'regionAr': 'أمريكا الشمالية',
    },
    {
      'id': 'Turkey',
      'label': 'Diyanet İşleri Başkanlığı',
      'ar': 'رئاسة الشؤون الدينية التركية',
      'region': 'Turkey',
      'regionAr': 'تركيا',
    },
  ];
}

// ─── FITNESS CONSTANTS ────────────────────────────────────────────────────────
class FitnessConstants {
  FitnessConstants._();

  static const List<Map<String, String>> activities = [
    {'id': 'gym', 'label': 'Gym and weights', 'ar': 'الجيم والأوزان'},
    {'id': 'running', 'label': 'Running', 'ar': 'الجري'},
    {'id': 'cycling', 'label': 'Cycling', 'ar': 'ركوب الدراجة'},
    {'id': 'swimming', 'label': 'Swimming', 'ar': 'السباحة'},
    {'id': 'football', 'label': 'Football', 'ar': 'كرة القدم'},
    {'id': 'basketball', 'label': 'Basketball', 'ar': 'كرة السلة'},
    {'id': 'martial_arts', 'label': 'Martial arts', 'ar': 'فنون قتالية'},
    {'id': 'yoga', 'label': 'Yoga and stretching', 'ar': 'يوغا وإطالة'},
    {'id': 'walking', 'label': 'Daily walking', 'ar': 'المشي اليومي'},
    {'id': 'home_workout', 'label': 'Home workout', 'ar': 'تمرين منزلي'},
    {'id': 'none', 'label': 'No regular exercise', 'ar': 'لا أتمرن بانتظام'},
  ];

  static const List<Map<String, dynamic>> durations = [
    {'id': 30, 'label': '30 minutes'},
    {'id': 45, 'label': '45 minutes'},
    {'id': 60, 'label': '1 hour'},
    {'id': 90, 'label': '1.5 hours'},
    {'id': 120, 'label': '2 hours'},
  ];

  static const List<Map<String, String>> preferredTimes = [
    {'id': 'post_fajr', 'label': 'After Fajr', 'ar': 'بعد الفجر'},
    {'id': 'morning', 'label': 'Morning (7–10 AM)', 'ar': 'الصباح (٧–١٠ ص)'},
    {'id': 'midday', 'label': 'Midday (11 AM–1 PM)', 'ar': 'الظهر (١١ ص–١ م)'},
    {'id': 'evening', 'label': 'Evening (4–7 PM)', 'ar': 'المساء (٤–٧ م)'},
    {'id': 'night', 'label': 'Night (after Isha)', 'ar': 'الليل (بعد العشاء)'},
  ];
}

// ─── SLEEP CONSTANTS ──────────────────────────────────────────────────────────
class SleepConstants {
  SleepConstants._();

  static const List<Map<String, dynamic>> targetHours = [
    {'id': 6, 'label': '6 hours'},
    {'id': 7, 'label': '7 hours (recommended)'},
    {'id': 8, 'label': '8 hours'},
    {'id': 9, 'label': '9 hours'},
  ];

  static const List<Map<String, dynamic>> fajrOffsets = [
    {'id': 0, 'label': 'Exactly at Fajr'},
    {'id': -15, 'label': '15 min before Fajr'},
    {'id': -30, 'label': '30 min before Fajr'},
    {'id': -45, 'label': '45 min before Fajr'},
    {'id': 15, 'label': '15 min after Fajr'},
    {'id': 30, 'label': '30 min after Fajr'},
  ];
}

// ─── MADHAB CONSTANTS ─────────────────────────────────────────────────────────
class MadhabConstants {
  MadhabConstants._();

  static const List<Map<String, String>> madhhabs = [
    {
      'id': 'shafi',
      'label': 'Shafi\'i, Maliki and Hanbali',
      'ar': 'الشافعي والمالكي والحنبلي',
      'description': 'Asr starts when a shadow is as long as its object',
      'descriptionAr': 'يدخل العصر حين يصير ظل الشيء مثله',
    },
    {
      'id': 'hanafi',
      'label': 'Hanafi',
      'ar': 'الحنفي',
      'description': 'Asr starts when a shadow is twice its object',
      'descriptionAr': 'يدخل العصر حين يصير ظل الشيء مثليه',
    },
  ];
}

// ─── CITIES ───────────────────────────────────────────────────────────────────
/// A start for people who would rather not share their location.
class CityConstants {
  /// The calculation method mosques near these coordinates usually follow:
  /// the one of the nearest city below, or the Muslim World League's when none
  /// is near. Only a starting point; people can change it.
  static String usualMethod(double latitude, double longitude) {
    var nearest = 12.0 * 12.0; // degrees, squared
    var method = 'MuslimWorldLeague';
    for (final city in cities) {
      final dLat = latitude - (city['lat'] as double);
      final dLng = longitude - (city['lng'] as double);
      final distance = dLat * dLat + dLng * dLng;
      if (distance < nearest) {
        nearest = distance;
        method = _methods[city['label']] ?? 'MuslimWorldLeague';
      }
    }
    return method;
  }

  static const _methods = {
    'Cairo': 'Egyptian',
    'Alexandria': 'Egyptian',
    'Giza': 'Egyptian',
    'Mansoura': 'Egyptian',
    'Beirut': 'Egyptian',
    'Khartoum': 'Egyptian',
    'Makkah': 'UmmAlQura',
    'Madinah': 'UmmAlQura',
    'Riyadh': 'UmmAlQura',
    'Jeddah': 'UmmAlQura',
    'Dubai': 'Dubai',
    'Abu Dhabi': 'Dubai',
    'Doha': 'Qatar',
    'Kuwait City': 'Kuwait',
    'Istanbul': 'Turkey',
    'New York': 'NorthAmerica',
    'Toronto': 'NorthAmerica',
    'Karachi': 'Karachi',
  };

  CityConstants._();

  static const List<Map<String, dynamic>> cities = [
    {'label': 'Cairo', 'ar': 'القاهرة', 'lat': 30.0444, 'lng': 31.2357},
    {'label': 'Alexandria', 'ar': 'الإسكندرية', 'lat': 31.2001, 'lng': 29.9187},
    {'label': 'Giza', 'ar': 'الجيزة', 'lat': 30.0131, 'lng': 31.2089},
    {'label': 'Mansoura', 'ar': 'المنصورة', 'lat': 31.0409, 'lng': 31.3785},
    {'label': 'Makkah', 'ar': 'مكة المكرمة', 'lat': 21.4225, 'lng': 39.8262},
    {
      'label': 'Madinah',
      'ar': 'المدينة المنورة',
      'lat': 24.4672,
      'lng': 39.6112
    },
    {'label': 'Riyadh', 'ar': 'الرياض', 'lat': 24.7136, 'lng': 46.6753},
    {'label': 'Jeddah', 'ar': 'جدة', 'lat': 21.4858, 'lng': 39.1925},
    {'label': 'Dubai', 'ar': 'دبي', 'lat': 25.2048, 'lng': 55.2708},
    {'label': 'Abu Dhabi', 'ar': 'أبوظبي', 'lat': 24.4539, 'lng': 54.3773},
    {'label': 'Doha', 'ar': 'الدوحة', 'lat': 25.2854, 'lng': 51.5310},
    {'label': 'Kuwait City', 'ar': 'الكويت', 'lat': 29.3759, 'lng': 47.9774},
    {'label': 'Amman', 'ar': 'عمّان', 'lat': 31.9539, 'lng': 35.9106},
    {'label': 'Beirut', 'ar': 'بيروت', 'lat': 33.8938, 'lng': 35.5018},
    {'label': 'Khartoum', 'ar': 'الخرطوم', 'lat': 15.5007, 'lng': 32.5599},
    {
      'label': 'Casablanca',
      'ar': 'الدار البيضاء',
      'lat': 33.5731,
      'lng': -7.5898
    },
    {'label': 'Tunis', 'ar': 'تونس', 'lat': 36.8065, 'lng': 10.1815},
    {'label': 'Istanbul', 'ar': 'إسطنبول', 'lat': 41.0082, 'lng': 28.9784},
    {'label': 'London', 'ar': 'لندن', 'lat': 51.5074, 'lng': -0.1278},
    {'label': 'Berlin', 'ar': 'برلين', 'lat': 52.5200, 'lng': 13.4050},
    {'label': 'New York', 'ar': 'نيويورك', 'lat': 40.7128, 'lng': -74.0060},
    {'label': 'Toronto', 'ar': 'تورونتو', 'lat': 43.6532, 'lng': -79.3832},
    {
      'label': 'Kuala Lumpur',
      'ar': 'كوالالمبور',
      'lat': 3.1390,
      'lng': 101.6869
    },
    {'label': 'Karachi', 'ar': 'كراتشي', 'lat': 24.8607, 'lng': 67.0011},
  ];
}
