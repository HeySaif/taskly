import 'package:flutter/foundation.dart';

import '../core/localized_text.dart';
import '../data/taskly_repository.dart';
import '../models/models.dart';
import 'load_status.dart';

/// Everything for the customer screens 13 - 16b.
class CustomerController extends ChangeNotifier {
  CustomerController(this._repo);
  final TasklyRepository _repo;

  // --- categories (Home + Select Category) ---
  LoadStatus status = LoadStatus.idle;
  String? error;
  List<ServiceCategory> categories = [];
  String? bannerImageUrl;
  String homeFilter = 'all'; // 'all' or a category id

  // --- the job being posted ---
  final JobDraft draft = JobDraft();
  JobFormOptions? options;
  LoadStatus optionsStatus = LoadStatus.idle;
  bool photoBusy = false;
  bool publishing = false;
  String? publishError;
  PublishedJob? published;

  // ------------------------------------------------------------ loading
  Future<void> ensureLoaded() async {
    if (status == LoadStatus.idle || status == LoadStatus.error) {
      await load();
    }
  }

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      categories = await _repo.fetchCategories();
      bannerImageUrl = await _repo.fetchBannerImageUrl();
      status = LoadStatus.ready;
    } catch (e) {
      error = e.toString();
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ home
  /// "All" shows the featured ones. A pill shows only that category.
  List<ServiceCategory> get homeCategories {
    if (homeFilter == 'all') {
      final featured = categories.where((c) => c.isFeatured).toList();
      return featured.isNotEmpty ? featured : categories.take(4).toList();
    }
    return categories.where((c) => c.id == homeFilter).toList();
  }

  void setHomeFilter(String id) {
    homeFilter = id;
    notifyListeners();
  }

  // ------------------------------------------------------------ select category
  List<ServiceCategory> searchCategories(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return categories;
    return categories
        .where((c) => c.name.en.toLowerCase().contains(q) || c.name.ur.contains(q))
        .toList();
  }

  ServiceCategory? get selectedCategory {
    for (final c in categories) {
      if (c.id == draft.categoryId) return c;
    }
    return null;
  }

  Future<void> selectCategory(String id) async {
    draft.categoryId = id;
    // A budget from the old category might not exist in the new one.
    final cat = selectedCategory;
    final b = draft.budget;
    if (b != null && cat != null && !cat.budgetPresets.any((p) => p.amount == b.amount)) {
      draft.budget = null;
    }
    notifyListeners();
    await loadOptions(id);
  }

  Future<void> loadOptions(String categoryId) async {
    optionsStatus = LoadStatus.loading;
    notifyListeners();
    try {
      final o = await _repo.fetchJobFormOptions(categoryId);
      options = o;
      if (!o.urgencies.any((u) => u.id == draft.urgencyId)) {
        draft.urgencyId = o.urgencies.isNotEmpty ? o.urgencies.first.id : null;
      }
      if (!o.zones.any((z) => z.id == draft.zoneId)) {
        draft.zoneId = o.zones.isNotEmpty ? o.zones.first.id : null;
      }
      optionsStatus = LoadStatus.ready;
    } catch (_) {
      optionsStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ the form
  /// Change draft fields. Pass `rebuild: false` for typing so the screen
  /// doesn't rebuild on every key press.
  void updateDraft(void Function(JobDraft d) change, {bool rebuild = true}) {
    change(draft);
    if (rebuild) notifyListeners();
  }

  Future<void> togglePhoto() async {
    if (photoBusy) return;
    if (draft.photoName != null) {
      draft.photoName = null;
      notifyListeners();
      return;
    }
    photoBusy = true;
    notifyListeners();
    try {
      draft.photoName = await _repo.pickAndUploadPhoto(folder: 'job_photos');
    } catch (_) {}
    photoBusy = false;
    notifyListeners();
  }

  // ------------------------------------------------------------ preview + publish
  ChoiceOption? get selectedZone {
    final o = options;
    if (o == null) return null;
    for (final z in o.zones) {
      if (z.id == draft.zoneId) return z;
    }
    return null;
  }

  Future<bool> publish() async {
    if (publishing || draft.firstIssue != DraftIssue.none) return false;
    publishing = true;
    publishError = null;
    notifyListeners();
    try {
      final r = await _repo.publishJob(draft);
      published = PublishedJob(
        id: r.id,
        reference: r.reference,
        title: draft.title.trim(),
        budgetLabel: draft.budget?.label ?? '',
        zone: selectedZone?.label ?? const LocalizedText(en: ''),
      );
      publishing = false;
      notifyListeners();
      return true;
    } catch (e) {
      publishError = e.toString();
      publishing = false;
      notifyListeners();
      return false;
    }
  }

  /// Start a fresh job (after publishing, or "Post Another Job").
  void resetDraft() {
    draft.clear();
    published = null;
    publishError = null;
    notifyListeners();
  }
}
