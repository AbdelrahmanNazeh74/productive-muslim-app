class AppConstants {
  AppConstants._();

  /// Keep in step with `version` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  /// The same text that the store listing links to. Its source is
  /// web/between-prayers/privacy.html in the portfolio repository.
  static const String privacyPage =
      'https://abdelrahmannazeh74.github.io/Portfolio/between-prayers/privacy.html';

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
    'Shubra El Kheima': 'Egyptian',
    '6th of October': 'Egyptian',
    'Port Said': 'Egyptian',
    'Suez': 'Egyptian',
    'Ismailia': 'Egyptian',
    'El Mahalla El Kubra': 'Egyptian',
    'Tanta': 'Egyptian',
    'Zagazig': 'Egyptian',
    '10th of Ramadan': 'Egyptian',
    'Damanhur': 'Egyptian',
    'Damietta': 'Egyptian',
    'Shibin El Kom': 'Egyptian',
    'Banha': 'Egyptian',
    'Kafr El Sheikh': 'Egyptian',
    'Faiyum': 'Egyptian',
    'Beni Suef': 'Egyptian',
    'Minya': 'Egyptian',
    'Assiut': 'Egyptian',
    'Sohag': 'Egyptian',
    'Qena': 'Egyptian',
    'Luxor': 'Egyptian',
    'Aswan': 'Egyptian',
    'Hurghada': 'Egyptian',
    'Arish': 'Egyptian',
    'Marsa Matruh': 'Egyptian',
    'Sharm El Sheikh': 'Egyptian',
    'El Tor': 'Egyptian',
    'Dammam': 'UmmAlQura',
    'Taif': 'UmmAlQura',
    'Tabuk': 'UmmAlQura',
    'Abha': 'UmmAlQura',
    'Buraydah': 'UmmAlQura',
    'Sharjah': 'Dubai',
    'Manama': 'UmmAlQura',
    'Sanaa': 'UmmAlQura',
    'Aden': 'UmmAlQura',
    'Damascus': 'Egyptian',
    'Aleppo': 'Egyptian',
    'Jerusalem': 'Egyptian',
    'Gaza': 'Egyptian',
    'Tripoli': 'Egyptian',
    'Benghazi': 'Egyptian',
    'Mogadishu': 'Egyptian',
    'Ankara': 'Turkey',
    'Lahore': 'Karachi',
    'Islamabad': 'Karachi',
    'Dhaka': 'Karachi',
    'Delhi': 'Karachi',
    'Jakarta': 'Singapore',
    'Singapore': 'Singapore',
    'Houston': 'NorthAmerica',
    'Chicago': 'NorthAmerica',
    'Los Angeles': 'NorthAmerica',
    'Montreal': 'NorthAmerica',
    'Kharga': 'Egyptian',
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
    {'label': 'Shubra El Kheima', 'ar': 'شبرا الخيمة', 'lat': 30.1251, 'lng': 31.2505},
    {'label': '6th of October', 'ar': '٦ أكتوبر', 'lat': 29.8167, 'lng': 31.0500},
    {'label': 'Port Said', 'ar': 'بورسعيد', 'lat': 31.2653, 'lng': 32.3019},
    {'label': 'Suez', 'ar': 'السويس', 'lat': 29.9737, 'lng': 32.5263},
    {'label': 'Ismailia', 'ar': 'الإسماعيلية', 'lat': 30.6043, 'lng': 32.2722},
    {'label': 'El Mahalla El Kubra', 'ar': 'المحلة الكبرى', 'lat': 30.9706, 'lng': 31.1669},
    {'label': 'Tanta', 'ar': 'طنطا', 'lat': 30.7885, 'lng': 31.0019},
    {'label': 'Zagazig', 'ar': 'الزقازيق', 'lat': 30.5877, 'lng': 31.5020},
    {'label': '10th of Ramadan', 'ar': 'العاشر من رمضان', 'lat': 30.2964, 'lng': 31.7463},
    {'label': 'Damanhur', 'ar': 'دمنهور', 'lat': 31.0341, 'lng': 30.4682},
    {'label': 'Damietta', 'ar': 'دمياط', 'lat': 31.4165, 'lng': 31.8133},
    {'label': 'Shibin El Kom', 'ar': 'شبين الكوم', 'lat': 30.5526, 'lng': 31.0090},
    {'label': 'Banha', 'ar': 'بنها', 'lat': 30.4598, 'lng': 31.1842},
    {'label': 'Kafr El Sheikh', 'ar': 'كفر الشيخ', 'lat': 31.1117, 'lng': 30.9399},
    {'label': 'Faiyum', 'ar': 'الفيوم', 'lat': 29.3100, 'lng': 30.8418},
    {'label': 'Beni Suef', 'ar': 'بني سويف', 'lat': 29.0744, 'lng': 31.0979},
    {'label': 'Minya', 'ar': 'المنيا', 'lat': 28.0919, 'lng': 30.7581},
    {'label': 'Assiut', 'ar': 'أسيوط', 'lat': 27.1810, 'lng': 31.1837},
    {'label': 'Sohag', 'ar': 'سوهاج', 'lat': 26.5570, 'lng': 31.6948},
    {'label': 'Qena', 'ar': 'قنا', 'lat': 26.1642, 'lng': 32.7267},
    {'label': 'Luxor', 'ar': 'الأقصر', 'lat': 25.6989, 'lng': 32.6421},
    {'label': 'Aswan', 'ar': 'أسوان', 'lat': 24.0908, 'lng': 32.8994},
    {'label': 'Hurghada', 'ar': 'الغردقة', 'lat': 27.2574, 'lng': 33.8129},
    {'label': 'Arish', 'ar': 'العريش', 'lat': 31.1316, 'lng': 33.7984},
    {'label': 'Marsa Matruh', 'ar': 'مرسى مطروح', 'lat': 31.3529, 'lng': 27.2372},
    {'label': 'Sharm El Sheikh', 'ar': 'شرم الشيخ', 'lat': 27.9158, 'lng': 34.3299},
    {'label': 'El Tor', 'ar': 'الطور', 'lat': 28.2417, 'lng': 33.6222},
    {'label': 'Kharga', 'ar': 'الخارجة', 'lat': 25.4390, 'lng': 30.5586},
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
    {'label': 'Dammam', 'ar': 'الدمام', 'lat': 26.4344, 'lng': 50.1033},
    {'label': 'Taif', 'ar': 'الطائف', 'lat': 21.2703, 'lng': 40.4158},
    {'label': 'Tabuk', 'ar': 'تبوك', 'lat': 28.3998, 'lng': 36.5715},
    {'label': 'Abha', 'ar': 'أبها', 'lat': 18.2164, 'lng': 42.5053},
    {'label': 'Buraydah', 'ar': 'بريدة', 'lat': 26.3260, 'lng': 43.9750},
    {'label': 'Sharjah', 'ar': 'الشارقة', 'lat': 25.3342, 'lng': 55.4122},
    {'label': 'Manama', 'ar': 'المنامة', 'lat': 26.2279, 'lng': 50.5857},
    {'label': 'Muscat', 'ar': 'مسقط', 'lat': 23.5841, 'lng': 58.4078},
    {'label': 'Sanaa', 'ar': 'صنعاء', 'lat': 15.3545, 'lng': 44.2065},
    {'label': 'Aden', 'ar': 'عدن', 'lat': 12.7796, 'lng': 45.0385},
    {'label': 'Baghdad', 'ar': 'بغداد', 'lat': 33.3406, 'lng': 44.4009},
    {'label': 'Basra', 'ar': 'البصرة', 'lat': 30.5085, 'lng': 47.7804},
    {'label': 'Mosul', 'ar': 'الموصل', 'lat': 36.3350, 'lng': 43.1189},
    {'label': 'Damascus', 'ar': 'دمشق', 'lat': 33.5102, 'lng': 36.2913},
    {'label': 'Aleppo', 'ar': 'حلب', 'lat': 36.2012, 'lng': 37.1612},
    {'label': 'Jerusalem', 'ar': 'القدس', 'lat': 31.7683, 'lng': 35.2137},
    {'label': 'Gaza', 'ar': 'غزة', 'lat': 31.5016, 'lng': 34.4667},
    {'label': 'Tripoli', 'ar': 'طرابلس', 'lat': 32.8874, 'lng': 13.1873},
    {'label': 'Benghazi', 'ar': 'بنغازي', 'lat': 32.1149, 'lng': 20.0686},
    {'label': 'Algiers', 'ar': 'الجزائر', 'lat': 36.7323, 'lng': 3.0875},
    {'label': 'Oran', 'ar': 'وهران', 'lat': 35.6991, 'lng': -0.6359},
    {'label': 'Rabat', 'ar': 'الرباط', 'lat': 34.0132, 'lng': -6.8326},
    {'label': 'Marrakesh', 'ar': 'مراكش', 'lat': 31.6342, 'lng': -7.9999},
    {'label': 'Nouakchott', 'ar': 'نواكشوط', 'lat': 18.0858, 'lng': -15.9785},
    {'label': 'Mogadishu', 'ar': 'مقديشو', 'lat': 2.0371, 'lng': 45.3438},
    {'label': 'Ankara', 'ar': 'أنقرة', 'lat': 39.9199, 'lng': 32.8543},
    {'label': 'Lahore', 'ar': 'لاهور', 'lat': 31.5580, 'lng': 74.3507},
    {'label': 'Islamabad', 'ar': 'إسلام آباد', 'lat': 33.7215, 'lng': 73.0433},
    {'label': 'Dhaka', 'ar': 'دكا', 'lat': 23.7104, 'lng': 90.4074},
    {'label': 'Delhi', 'ar': 'دلهي', 'lat': 28.6519, 'lng': 77.2315},
    {'label': 'Jakarta', 'ar': 'جاكرتا', 'lat': -6.2146, 'lng': 106.8451},
    {'label': 'Singapore', 'ar': 'سنغافورة', 'lat': 1.2897, 'lng': 103.8501},
    {'label': 'Lagos', 'ar': 'لاغوس', 'lat': 6.4541, 'lng': 3.3947},
    {'label': 'Paris', 'ar': 'باريس', 'lat': 48.8534, 'lng': 2.3488},
    {'label': 'Milan', 'ar': 'ميلانو', 'lat': 45.4643, 'lng': 9.1895},
    {'label': 'Vienna', 'ar': 'فيينا', 'lat': 48.2085, 'lng': 16.3721},
    {'label': 'Amsterdam', 'ar': 'أمستردام', 'lat': 52.3740, 'lng': 4.8897},
    {'label': 'Brussels', 'ar': 'بروكسل', 'lat': 50.8505, 'lng': 4.3488},
    {'label': 'Stockholm', 'ar': 'ستوكهولم', 'lat': 59.3294, 'lng': 18.0687},
    {'label': 'Madrid', 'ar': 'مدريد', 'lat': 40.4165, 'lng': -3.7026},
    {'label': 'Birmingham', 'ar': 'برمنغهام', 'lat': 52.4814, 'lng': -1.8998},
    {'label': 'Houston', 'ar': 'هيوستن', 'lat': 29.7633, 'lng': -95.3633},
    {'label': 'Chicago', 'ar': 'شيكاغو', 'lat': 41.8500, 'lng': -87.6500},
    {'label': 'Los Angeles', 'ar': 'لوس أنجلوس', 'lat': 34.0522, 'lng': -118.2437},
    {'label': 'Montreal', 'ar': 'مونتريال', 'lat': 45.5088, 'lng': -73.5878},
    {'label': 'Sydney', 'ar': 'سيدني', 'lat': -33.8678, 'lng': 151.2073},
  ];
}
