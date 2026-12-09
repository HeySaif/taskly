import 'package:flutter/foundation.dart';

import '../data/taskly_repository.dart';
import '../models/models.dart';
import 'load_status.dart';

/// Everything for the worker screens 09 - 12.
class WorkerController extends ChangeNotifier {
  WorkerController(this._repo);
  final TasklyRepository _repo;

  // --- 09 My Requests ---
  LoadStatus requestsStatus = LoadStatus.idle;
  List<JobRequest> requests = [];
  RequestStatus? requestFilter; // null = All

  // --- 10 Hiring Requests ---
  LoadStatus hiringStatus = LoadStatus.idle;
  List<HiringRequest> hiring = [];
  final Set<String> busyIds = {}; // ids currently being accepted/declined

  // --- 11 + 12 Active Work ---
  LoadStatus workStatus = LoadStatus.idle;
  List<ActiveWork> work = [];
  final Set<String> busyWorkIds = {};

  String? lastError;

  // ------------------------------------------------------------ getters
  List<JobRequest> get filteredRequests => requestFilter == null
      ? requests
      : requests.where((r) => r.status == requestFilter).toList();

  List<HiringRequest> get openOffers =>
      hiring.where((h) => h.status == HiringStatus.open).toList();

  int get openOffersCount => openOffers.length;

  int countRequests(RequestStatus s) => requests.where((r) => r.status == s).length;

  ActiveWork? workById(String id) {
    for (final w in work) {
      if (w.id == id) return w;
    }
    return null;
  }

  // ------------------------------------------------------------ loading
  /// Each worker screen calls this once when it opens.
  Future<void> ensureAll() async {
    await Future.wait([
      if (requestsStatus == LoadStatus.idle || requestsStatus == LoadStatus.error) loadRequests(),
      if (hiringStatus == LoadStatus.idle || hiringStatus == LoadStatus.error) loadHiring(),
      if (workStatus == LoadStatus.idle || workStatus == LoadStatus.error) loadWork(),
    ]);
  }

  Future<void> loadRequests({bool silent = false}) async {
    if (!silent) {
      requestsStatus = LoadStatus.loading;
      notifyListeners();
    }
    try {
      requests = await _repo.fetchMyRequests();
      requestsStatus = LoadStatus.ready;
    } catch (e) {
      lastError = e.toString();
      requestsStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadHiring({bool silent = false}) async {
    if (!silent) {
      hiringStatus = LoadStatus.loading;
      notifyListeners();
    }
    try {
      hiring = await _repo.fetchHiringRequests();
      hiringStatus = LoadStatus.ready;
    } catch (e) {
      lastError = e.toString();
      hiringStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadWork({bool silent = false}) async {
    if (!silent) {
      workStatus = LoadStatus.loading;
      notifyListeners();
    }
    try {
      work = await _repo.fetchActiveWork();
      workStatus = LoadStatus.ready;
    } catch (e) {
      lastError = e.toString();
      workStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ actions
  void setRequestFilter(RequestStatus? status) {
    requestFilter = status;
    notifyListeners();
  }

  /// Accept or decline a hiring offer. Returns true if it worked.
  Future<bool> respond(String id, {required bool accept}) async {
    busyIds.add(id);
    lastError = null;
    notifyListeners();
    try {
      await _repo.respondToHiringRequest(id, accept: accept);
      await Future.wait([
        loadHiring(silent: true),
        if (accept) loadWork(silent: true),
      ]);
      busyIds.remove(id);
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e.toString();
      busyIds.remove(id);
      notifyListeners();
      return false;
    }
  }

  Future<bool> setStep(String workId, WorkStep step) async {
    busyWorkIds.add(workId);
    lastError = null;
    notifyListeners();
    try {
      await _repo.updateWorkStep(workId, step);
      work = work.map((w) => w.id == workId ? w.copyWith(step: step) : w).toList();
      busyWorkIds.remove(workId);
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e.toString();
      busyWorkIds.remove(workId);
      notifyListeners();
      return false;
    }
  }

  Future<void> attachCompletionPhoto(String workId) async {
    busyWorkIds.add(workId);
    notifyListeners();
    try {
      final name = await _repo.pickAndUploadPhoto(folder: 'completion_photos');
      if (name != null) {
        await _repo.attachCompletionPhoto(workId, name);
        work = work.map((w) => w.id == workId ? w.copyWith(completionPhotoName: name) : w).toList();
      }
    } catch (e) {
      lastError = e.toString();
    }
    busyWorkIds.remove(workId);
    notifyListeners();
  }
}
