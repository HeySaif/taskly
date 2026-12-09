import '../models/models.dart';

/// THE BACKEND CONTRACT.
///
/// The UI only ever talks to this class. Your backend teammate writes one
/// class that `implements TasklyRepository` using Supabase or Firebase, and
/// changes ONE line in main.dart. No screen needs to change.
abstract class TasklyRepository {
  // --- Session ---
  Future<UserProfile> fetchProfile();
  Future<List<AppNotification>> fetchNotifications();
  Future<void> markNotificationsRead();
  Future<void> updatePreferredLanguage(String code); // 'en' | 'ur'

  // --- Customer ---
  Future<List<ServiceCategory>> fetchCategories();
  Future<String?> fetchBannerImageUrl();
  Future<JobFormOptions> fetchJobFormOptions(String categoryId);

  /// Pick a photo from camera/gallery, upload it, return its file name.
  /// (Real version: image_picker + Supabase Storage / Firebase Storage)
  Future<String?> pickAndUploadPhoto({required String folder});
  Future<PublishResult> publishJob(JobDraft draft);

  // --- Worker ---
  Future<List<JobRequest>> fetchMyRequests();
  Future<List<HiringRequest>> fetchHiringRequests();
  Future<void> respondToHiringRequest(String id, {required bool accept});
  Future<List<ActiveWork>> fetchActiveWork();
  Future<void> updateWorkStep(String workId, WorkStep step);
  Future<void> attachCompletionPhoto(String workId, String photoName);
}
