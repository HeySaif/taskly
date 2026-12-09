import '../models/models.dart';
import 'taskly_repository.dart';

/// A pretend backend that lives in memory so you can build the UI today.
///
/// Notice the data below is written as JSON maps with snake_case keys.
/// That is EXACTLY the shape a Supabase table row or a Firestore document
/// would have, so your teammate can copy these as the table columns.
///
/// ---- How the real version will look (Supabase) ----
/// class SupabaseRepository implements TasklyRepository {
///   final _db = Supabase.instance.client;
///
///   @override
///   Future<List<ServiceCategory>> fetchCategories() async {
///     final rows = await _db.from('categories').select();
///     return rows.map((r) => ServiceCategory.fromJson(r)).toList();
///   }
///   ...
/// }
/// ---- Firebase is the same idea: doc.data() instead of the row ----
class FakeTasklyRepository implements TasklyRepository {
  /// Change to 'worker' to start the app on the worker screens (09-12).
  FakeTasklyRepository({String startAs = 'customer'}) : _startAs = startAs;
  final String _startAs;

  Future<void> _latency() => Future.delayed(const Duration(milliseconds: 450));

  // ------------------------------------------------------------------ data
  late final List<Map<String, dynamic>> _notifications = [
    {
      'id': 'n1',
      'text_en': 'Ali Ahmed showed interest in your Electrical job.',
      'text_ur': 'علی احمد نے آپ کے الیکٹریکل کام میں دلچسپی ظاہر کی۔',
      'is_read': false,
      'created_at': DateTime.now().subtract(const Duration(minutes: 12)).toIso8601String(),
    },
    {
      'id': 'n2',
      'text_en': 'Job #TSK-4812 is active.',
      'text_ur': 'کام #TSK-4812 جاری ہے۔',
      'is_read': false,
      'created_at': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    },
  ];

  static const _presets = [
    {'label': 'Rs. 1,500', 'amount': 1500},
    {'label': 'Rs. 2,500', 'amount': 2500},
    {'label': 'Rs. 4,000+', 'amount': 4000},
  ];

  static const _categories = <Map<String, dynamic>>[
    {
      'id': 'electrician', 'name_en': 'Electrician', 'name_ur': 'الیکٹریشن',
      'subtitle_en': 'Wiring & UPS', 'subtitle_ur': 'وائرنگ اور یو پی ایس',
      'starting_rate': 1500, 'badge': 'TOP RATED', 'avg_rating': 4.9, 'is_featured': true,
      'image_url': 'assets/images/electrician.jpg',
      'quick_titles': ['Switch Repair', 'Fan Installation', 'UPS Wiring'],
      'budget_presets': _presets,
    },
    {
      'id': 'plumber', 'name_en': 'Plumber', 'name_ur': 'پلمبر',
      'subtitle_en': 'Pipes & Motors', 'subtitle_ur': 'پائپ اور موٹر',
      'starting_rate': 1200, 'badge': 'FAST', 'avg_rating': 4.8, 'is_featured': true,
      'image_url': 'assets/images/plumber.jpg',
      'quick_titles': ['Tap Leakage', 'Motor Fitting', 'Geyser Repair'],
      'budget_presets': _presets,
    },
    {
      'id': 'ac', 'name_en': 'AC Repair', 'name_ur': 'اے سی مرمت',
      'subtitle_en': 'Gas & Service', 'subtitle_ur': 'سروس اور گیس',
      'starting_rate': 2500, 'badge': 'POPULAR', 'avg_rating': 4.8, 'is_featured': true,
      'image_url': 'assets/images/ac.jpg',
      'quick_titles': ['AC Gas Refill', 'AC Deep Service', 'AC Installation'],
      'budget_presets': _presets,
    },
    {
      'id': 'carpenter', 'name_en': 'Carpenter', 'name_ur': 'بڑھئی',
      'subtitle_en': 'Doors & Locks', 'subtitle_ur': 'دروازے اور تالے',
      'starting_rate': 1800, 'badge': 'VERIFIED', 'avg_rating': 4.7, 'is_featured': true,
      'image_url': 'assets/images/carpenter.jpg',
      'quick_titles': ['Door Lock Fix', 'Cupboard Repair', 'Furniture Assembly'],
      'budget_presets': _presets,
    },
    {
      'id': 'painter', 'name_en': 'Painter', 'name_ur': 'پینٹر',
      'subtitle_en': 'Walls & Polish', 'subtitle_ur': 'رنگ و روغن',
      'starting_rate': 3000, 'badge': 'PRO', 'avg_rating': 4.9, 'is_featured': false,
      'image_url': 'assets/images/painter.jpg',
      'quick_titles': ['Wall Painting', 'Ceiling Polish', 'Touch-up'],
      'budget_presets': _presets,
    },
    {
      'id': 'cleaner', 'name_en': 'Cleaner', 'name_ur': 'صفائی',
      'subtitle_en': 'Home & Tank', 'subtitle_ur': 'گھر اور ٹینک',
      'starting_rate': 1400, 'badge': 'CLEAN', 'avg_rating': 4.6, 'is_featured': false,
      'image_url': 'assets/images/plumber.jpg',
      'quick_titles': ['Water Tank Cleaning', 'Deep House Clean', 'Sofa Cleaning'],
      'budget_presets': _presets,
    },
  ];

  static const _options = <String, dynamic>{
    'urgencies': [
      {'id': 'today', 'label_en': 'Today', 'label_ur': 'آج'},
      {'id': 'tomorrow', 'label_en': 'Tomorrow', 'label_ur': 'کل'},
      {'id': 'flexible', 'label_en': 'Flexible', 'label_ur': 'کوئی بھی وقت'},
    ],
    'zones': [
      {'id': 'g11', 'label_en': 'G-11 Markaz', 'label_ur': 'جی-11 مرکز'},
      {'id': 'f10', 'label_en': 'F-10', 'label_ur': 'ایف-10'},
      {'id': 'e11', 'label_en': 'E-11', 'label_ur': 'ای-11'},
    ],
  };

  late final List<Map<String, dynamic>> _requests = [
    {
      'id': 'r1', 'category_id': 'electrician', 'image_url': 'assets/images/electrician.jpg',
      'title_en': 'Main DB Box & Switch Repair', 'title_ur': 'مین ڈی بی باکس اور سوئچ مرمت',
      'area_en': 'G-11/2, Islamabad', 'area_ur': 'جی-11/2، اسلام آباد',
      'distance_km': 1.8, 'budget': 2500, 'status': 'pending',
    },
    {
      'id': 'r2', 'category_id': 'plumber', 'image_url': 'assets/images/plumber.jpg',
      'title_en': 'Kitchen Sink Leakage Fix', 'title_ur': 'کچن سنک لیکیج کی مرمت',
      'area_en': 'F-10/4, Islamabad', 'area_ur': 'ایف-10/4، اسلام آباد',
      'distance_km': 3.1, 'budget': 1800, 'status': 'selected',
    },
    {
      'id': 'r3', 'category_id': 'ac', 'image_url': 'assets/images/ac.jpg',
      'title_en': 'Split AC Deep Service', 'title_ur': 'سپِلٹ اے سی مکمل سروس',
      'area_en': 'E-11/3, Islamabad', 'area_ur': 'ای-11/3، اسلام آباد',
      'distance_km': 4.2, 'budget': 3000, 'status': 'declined',
    },
  ];

  late final List<Map<String, dynamic>> _hiring = [
    {
      'id': 'hr1', 'category_id': 'electrician', 'image_url': 'assets/images/electrician.jpg',
      'customer_name': 'Ayesha Khan', 'customer_rating': 4.9, 'customer_verified': true,
      'service_en': 'Electrical Repair', 'service_ur': 'الیکٹریکل مرمت',
      'area_en': 'G-11/3, Islamabad', 'area_ur': 'جی-11/3، اسلام آباد',
      'budget': 2800,
      'expires_at': DateTime.now().add(const Duration(hours: 2, minutes: 14)).toIso8601String(),
      'message_en': '"Saw your 4.9 rating. Can you visit today at 4 PM?"',
      'message_ur': '"آپ کی ریٹنگ اچھی ہے۔ کیا آپ آج 4 بجے آ سکتے ہیں؟"',
      'status': 'open',
    },
    {
      'id': 'hr2', 'category_id': 'ac', 'image_url': 'assets/images/ac.jpg',
      'customer_name': 'Bilal Ahmed', 'customer_rating': 4.7, 'customer_verified': true,
      'service_en': 'AC Gas & Service', 'service_ur': 'اے سی گیس اور سروس',
      'area_en': 'F-10 Markaz, Islamabad', 'area_ur': 'ایف-10 مرکز، اسلام آباد',
      'budget': 3500,
      'expires_at': DateTime.now().add(const Duration(hours: 5, minutes: 40)).toIso8601String(),
      'message_en': '"Cooling is low on 1.5 ton split AC. Need full check."',
      'message_ur': '"سپِلٹ اے سی کی کولنگ کم ہے۔ چیک اپ کروانا ہے۔"',
      'status': 'open',
    },
  ];

  late final List<Map<String, dynamic>> _work = () {
    final now = DateTime.now();
    return [
      {
        'id': 'w1', 'reference': '#TSK-4812', 'category_id': 'electrician',
        'image_url': 'assets/images/electrician.jpg',
        'title_en': 'Electrical Switch & Wiring', 'title_ur': 'الیکٹریکل سوئچ اور وائرنگ',
        'customer_name': 'Ayesha Khan', 'area_short': 'G-11/3', 'budget': 2800,
        'scheduled_at': DateTime(now.year, now.month, now.day, 16).toIso8601String(),
        'step': 'accepted', 'contact_unlocked': true,
        'address': 'House 14-B, Street 22, G-11/3, Islamabad',
        'customer_phone': '+92 300 555 0148',
      },
      {
        'id': 'w2', 'reference': '#TSK-4815', 'category_id': 'plumber',
        'image_url': 'assets/images/plumber.jpg',
        'title_en': 'Kitchen Sink Pipe Fix', 'title_ur': 'کچن سنک پائپ کی تبدیلی',
        'customer_name': 'Usman Tariq', 'area_short': 'F-10/4', 'budget': 1800,
        'scheduled_at': DateTime(now.year, now.month, now.day + 1, 11).toIso8601String(),
        'step': 'accepted', 'contact_unlocked': false,
      },
    ];
  }();

  int _jobCounter = 4829;

  // --------------------------------------------------------------- session
  @override
  Future<UserProfile> fetchProfile() async {
    await _latency();
    return UserProfile.fromJson({
      'id': 'u1',
      'name': 'Saifullah Khan',
      'photo_url': 'assets/images/avatar.jpg',
      'city_en': 'Islamabad',
      'city_ur': 'اسلام آباد',
      'role': _startAs,
      'has_worker_profile': true,
      'preferred_language': 'en',
    });
  }

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    await _latency();
    return _notifications.map(AppNotification.fromJson).toList();
  }

  @override
  Future<void> markNotificationsRead() async {
    for (final n in _notifications) {
      n['is_read'] = true;
    }
  }

  @override
  Future<void> updatePreferredLanguage(String code) async {}

  // -------------------------------------------------------------- customer
  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    await _latency();
    return _categories.map(ServiceCategory.fromJson).toList();
  }

  @override
  Future<String?> fetchBannerImageUrl() async => 'assets/images/electrician.jpg';

  @override
  Future<JobFormOptions> fetchJobFormOptions(String categoryId) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return JobFormOptions.fromJson(Map<String, dynamic>.from(_options));
  }

  @override
  Future<String?> pickAndUploadPhoto({required String folder}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  @override
  Future<PublishResult> publishJob(JobDraft draft) async {
    await Future.delayed(const Duration(milliseconds: 900));
    // Real version: insert draft.toJson() into the `jobs` table.
    _jobCounter++;
    return PublishResult.fromJson({'id': 'job_$_jobCounter', 'reference': '#TSK-$_jobCounter'});
  }

  // ---------------------------------------------------------------- worker
  @override
  Future<List<JobRequest>> fetchMyRequests() async {
    await _latency();
    return _requests.map(JobRequest.fromJson).toList();
  }

  @override
  Future<List<HiringRequest>> fetchHiringRequests() async {
    await _latency();
    return _hiring.map(HiringRequest.fromJson).toList();
  }

  @override
  Future<void> respondToHiringRequest(String id, {required bool accept}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final hr = _hiring.firstWhere((h) => h['id'] == id);
    hr['status'] = accept ? 'accepted' : 'declined';
    if (accept) {
      // The backend creates the assignment when a worker accepts.
      _work.add({
        'id': 'w_$id',
        'reference': '#TSK-${4900 + _work.length}',
        'category_id': hr['category_id'],
        'image_url': hr['image_url'],
        'title_en': hr['service_en'],
        'title_ur': hr['service_ur'],
        'customer_name': hr['customer_name'],
        'area_short': (hr['area_en'] as String).split(',').first,
        'budget': hr['budget'],
        'scheduled_at': DateTime.now().add(const Duration(hours: 5)).toIso8601String(),
        'step': 'accepted',
        'contact_unlocked': true,
        'address': hr['area_en'],
        'customer_phone': '+92 300 555 0100',
      });
    }
  }

  @override
  Future<List<ActiveWork>> fetchActiveWork() async {
    await _latency();
    return _work.map(ActiveWork.fromJson).toList();
  }

  @override
  Future<void> updateWorkStep(String workId, WorkStep step) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _work.firstWhere((w) => w['id'] == workId)['step'] = step.dbValue;
  }

  @override
  Future<void> attachCompletionPhoto(String workId, String photoName) async {
    _work.firstWhere((w) => w['id'] == workId)['completion_photo_name'] = photoName;
  }
}
