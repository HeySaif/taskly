import '../core/localized_text.dart';

// ---------------------------------------------------------------------------
// Tiny helpers so a missing/odd value from the backend never crashes the app
// ---------------------------------------------------------------------------
String _s(dynamic v) => v == null ? '' : v.toString();
String? _sn(dynamic v) {
  final s = v?.toString();
  return (s == null || s.trim().isEmpty) ? null : s;
}

int _i(dynamic v) => v is num ? v.toInt() : (int.tryParse(_s(v)) ?? 0);
double _d(dynamic v) => v is num ? v.toDouble() : (double.tryParse(_s(v)) ?? 0);
DateTime _t(dynamic v) =>
    v is DateTime ? v : (DateTime.tryParse(_s(v))?.toLocal() ?? DateTime.now());

// ---------------------------------------------------------------------------
// Enums (stored as text in the database)
// ---------------------------------------------------------------------------
enum UserRole {
  customer,
  worker;

  static UserRole parse(dynamic v) =>
      _s(v) == 'worker' ? UserRole.worker : UserRole.customer;
}

enum RequestStatus {
  pending,
  selected,
  declined,
  closed;

  static RequestStatus parse(dynamic v) => RequestStatus.values.firstWhere(
        (e) => e.name == _s(v),
        orElse: () => RequestStatus.pending,
      );
}

enum HiringStatus {
  open,
  accepted,
  declined;

  static HiringStatus parse(dynamic v) => HiringStatus.values.firstWhere(
        (e) => e.name == _s(v),
        orElse: () => HiringStatus.open,
      );
}

enum WorkStep {
  accepted,
  inProgress,
  completed;

  /// How the step is written in the database.
  String get dbValue => this == WorkStep.inProgress ? 'in_progress' : name;

  static WorkStep parse(dynamic v) {
    switch (_s(v)) {
      case 'in_progress':
        return WorkStep.inProgress;
      case 'completed':
        return WorkStep.completed;
      default:
        return WorkStep.accepted;
    }
  }
}

// ---------------------------------------------------------------------------
// Profile + notifications
// ---------------------------------------------------------------------------
class UserProfile {
  final String id;
  final String? name; // can be empty for a new user
  final String? photoUrl; // can be empty
  final LocalizedText city;
  final UserRole role; // which side of the app they start in
  final bool hasWorkerProfile; // can they switch to worker mode?
  final String preferredLanguage; // 'en' or 'ur'

  const UserProfile({
    required this.id,
    this.name,
    this.photoUrl,
    required this.city,
    required this.role,
    required this.hasWorkerProfile,
    required this.preferredLanguage,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: _s(j['id']),
        name: _sn(j['name']),
        photoUrl: _sn(j['photo_url']),
        city: LocalizedText.fromJson(j, 'city'),
        role: UserRole.parse(j['role']),
        hasWorkerProfile: j['has_worker_profile'] == true,
        preferredLanguage: _s(j['preferred_language']) == 'ur' ? 'ur' : 'en',
      );
}

class AppNotification {
  final String id;
  final LocalizedText text;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.text,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: _s(j['id']),
        text: LocalizedText.fromJson(j, 'text'),
        isRead: j['is_read'] == true,
        createdAt: _t(j['created_at']),
      );

  AppNotification asRead() =>
      AppNotification(id: id, text: text, isRead: true, createdAt: createdAt);
}

// ---------------------------------------------------------------------------
// Customer side: categories + posting a job
// ---------------------------------------------------------------------------
class BudgetPreset {
  final String label; // "Rs. 4,000+"
  final int amount; // 4000

  const BudgetPreset({required this.label, required this.amount});

  factory BudgetPreset.fromJson(Map<String, dynamic> j) =>
      BudgetPreset(label: _s(j['label']), amount: _i(j['amount']));
}

class ServiceCategory {
  final String id;
  final LocalizedText name;
  final LocalizedText subtitle;
  final int startingRate;
  final String badge; // TOP RATED, FAST...
  final String? imageUrl;
  final double avgRating;
  final bool isFeatured; // shown on Home when "All" is selected
  final List<String> quickTitles; // chips under the Job Title field
  final List<BudgetPreset> budgetPresets;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.startingRate,
    required this.badge,
    this.imageUrl,
    required this.avgRating,
    required this.isFeatured,
    required this.quickTitles,
    required this.budgetPresets,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> j) => ServiceCategory(
        id: _s(j['id']),
        name: LocalizedText.fromJson(j, 'name'),
        subtitle: LocalizedText.fromJson(j, 'subtitle'),
        startingRate: _i(j['starting_rate']),
        badge: _s(j['badge']),
        imageUrl: _sn(j['image_url']),
        avgRating: _d(j['avg_rating']),
        isFeatured: j['is_featured'] == true,
        quickTitles: ((j['quick_titles'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        budgetPresets: ((j['budget_presets'] as List?) ?? const [])
            .map((e) => BudgetPreset.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

/// One option in a pill row (When: Today / Tomorrow, Area: G-11 / F-10 ...)
class ChoiceOption {
  final String id;
  final LocalizedText label;
  const ChoiceOption({required this.id, required this.label});

  factory ChoiceOption.fromJson(Map<String, dynamic> j) =>
      ChoiceOption(id: _s(j['id']), label: LocalizedText.fromJson(j, 'label'));
}

class JobFormOptions {
  final List<ChoiceOption> urgencies;
  final List<ChoiceOption> zones;
  const JobFormOptions({required this.urgencies, required this.zones});

  factory JobFormOptions.fromJson(Map<String, dynamic> j) => JobFormOptions(
        urgencies: ((j['urgencies'] as List?) ?? const [])
            .map((e) => ChoiceOption.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        zones: ((j['zones'] as List?) ?? const [])
            .map((e) => ChoiceOption.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

enum DraftIssue { none, category, title, area, budget }

/// What the customer is typing right now (not saved in the backend yet).
class JobDraft {
  String? categoryId;
  String title = '';
  String description = '';
  String areaText = '';
  BudgetPreset? budget;
  String? photoName;
  String? urgencyId;
  String? zoneId;
  bool saved = false;

  bool get hasCategory => categoryId != null;

  DraftIssue get firstIssue {
    if (categoryId == null) return DraftIssue.category;
    if (title.trim().isEmpty) return DraftIssue.title;
    if (areaText.trim().isEmpty) return DraftIssue.area;
    if (budget == null) return DraftIssue.budget;
    return DraftIssue.none;
  }

  /// This is exactly what we send to the backend when publishing.
  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'title': title.trim(),
        'description': description.trim(),
        'area_text': areaText.trim(),
        'budget_amount': budget?.amount,
        'budget_label': budget?.label,
        'photo_name': photoName,
        'urgency_id': urgencyId,
        'zone_id': zoneId,
      };

  void clear() {
    categoryId = null;
    title = '';
    description = '';
    areaText = '';
    budget = null;
    photoName = null;
    urgencyId = null;
    zoneId = null;
    saved = false;
  }
}

/// Backend answer after publishing.
class PublishResult {
  final String id;
  final String reference; // "#TSK-4829"
  const PublishResult({required this.id, required this.reference});

  factory PublishResult.fromJson(Map<String, dynamic> j) =>
      PublishResult(id: _s(j['id']), reference: _s(j['reference']));
}

/// What screen 16b shows.
class PublishedJob {
  final String id;
  final String reference;
  final String title;
  final String budgetLabel;
  final LocalizedText zone;
  const PublishedJob({
    required this.id,
    required this.reference,
    required this.title,
    required this.budgetLabel,
    required this.zone,
  });
}

// ---------------------------------------------------------------------------
// Worker side: requests, hiring offers, active work
// ---------------------------------------------------------------------------

/// Screen 09: jobs the worker applied to.
class JobRequest {
  final String id;
  final String categoryId;
  final String? imageUrl;
  final LocalizedText title;
  final LocalizedText area;
  final double? distanceKm;
  final int budget;
  final RequestStatus status;

  const JobRequest({
    required this.id,
    required this.categoryId,
    this.imageUrl,
    required this.title,
    required this.area,
    this.distanceKm,
    required this.budget,
    required this.status,
  });

  factory JobRequest.fromJson(Map<String, dynamic> j) => JobRequest(
        id: _s(j['id']),
        categoryId: _s(j['category_id']),
        imageUrl: _sn(j['image_url']),
        title: LocalizedText.fromJson(j, 'title'),
        area: LocalizedText.fromJson(j, 'area'),
        distanceKm: j['distance_km'] == null ? null : _d(j['distance_km']),
        budget: _i(j['budget']),
        status: RequestStatus.parse(j['status']),
      );
}

/// Screen 10: a customer asking this worker to do a job.
class HiringRequest {
  final String id;
  final String categoryId;
  final String? imageUrl;
  final String customerName;
  final double customerRating;
  final bool customerVerified;
  final LocalizedText service;
  final LocalizedText area;
  final int budget;
  final DateTime expiresAt; // countdown is calculated from this
  final LocalizedText message;
  final HiringStatus status;

  const HiringRequest({
    required this.id,
    required this.categoryId,
    this.imageUrl,
    required this.customerName,
    required this.customerRating,
    required this.customerVerified,
    required this.service,
    required this.area,
    required this.budget,
    required this.expiresAt,
    required this.message,
    required this.status,
  });

  factory HiringRequest.fromJson(Map<String, dynamic> j) => HiringRequest(
        id: _s(j['id']),
        categoryId: _s(j['category_id']),
        imageUrl: _sn(j['image_url']),
        customerName: _s(j['customer_name']),
        customerRating: _d(j['customer_rating']),
        customerVerified: j['customer_verified'] == true,
        service: LocalizedText.fromJson(j, 'service'),
        area: LocalizedText.fromJson(j, 'area'),
        budget: _i(j['budget']),
        expiresAt: _t(j['expires_at']),
        message: LocalizedText.fromJson(j, 'message'),
        status: HiringStatus.parse(j['status']),
      );
}

/// Screens 11 + 12: a confirmed job the worker is doing.
class ActiveWork {
  final String id;
  final String reference; // "#TSK-4812"
  final String categoryId;
  final String? imageUrl;
  final LocalizedText title;
  final String customerName;
  final String areaShort; // "G-11/3"
  final int budget;
  final DateTime scheduledAt;
  final WorkStep step;
  final bool contactUnlocked; // backend decides when address/phone unlock
  final String? address;
  final String? customerPhone;
  final String? completionPhotoName;

  const ActiveWork({
    required this.id,
    required this.reference,
    required this.categoryId,
    this.imageUrl,
    required this.title,
    required this.customerName,
    required this.areaShort,
    required this.budget,
    required this.scheduledAt,
    required this.step,
    required this.contactUnlocked,
    this.address,
    this.customerPhone,
    this.completionPhotoName,
  });

  factory ActiveWork.fromJson(Map<String, dynamic> j) => ActiveWork(
        id: _s(j['id']),
        reference: _s(j['reference']),
        categoryId: _s(j['category_id']),
        imageUrl: _sn(j['image_url']),
        title: LocalizedText.fromJson(j, 'title'),
        customerName: _s(j['customer_name']),
        areaShort: _s(j['area_short']),
        budget: _i(j['budget']),
        scheduledAt: _t(j['scheduled_at']),
        step: WorkStep.parse(j['step']),
        contactUnlocked: j['contact_unlocked'] == true,
        address: _sn(j['address']),
        customerPhone: _sn(j['customer_phone']),
        completionPhotoName: _sn(j['completion_photo_name']),
      );

  ActiveWork copyWith({WorkStep? step, String? completionPhotoName}) => ActiveWork(
        id: id,
        reference: reference,
        categoryId: categoryId,
        imageUrl: imageUrl,
        title: title,
        customerName: customerName,
        areaShort: areaShort,
        budget: budget,
        scheduledAt: scheduledAt,
        step: step ?? this.step,
        contactUnlocked: contactUnlocked,
        address: address,
        customerPhone: customerPhone,
        completionPhotoName: completionPhotoName ?? this.completionPhotoName,
      );
}
