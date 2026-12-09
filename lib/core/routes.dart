/// Every screen has a name. Navigate with:
///   Navigator.pushNamed(context, AppRoutes.post);
class AppRoutes {
  // Customer
  static const home = '/customer/home'; // 13
  static const categories = '/customer/categories'; // 14
  static const post = '/customer/post'; // 15
  static const preview = '/customer/preview'; // 16
  static const published = '/customer/published'; // 16b
  static const chat = '/chat'; // placeholder, no design yet

  // Worker
  static const requests = '/worker/requests'; // 09
  static const offers = '/worker/offers'; // 10
  static const work = '/worker/work'; // 11
  static const progress = '/worker/progress'; // 12  (argument: work id String)
}

/// Extra info we can pass when opening the category screen.
class CategoryScreenArgs {
  /// Open the keyboard immediately (tapping the search bar on Home).
  final bool autofocusSearch;

  /// After "Continue", go back to the previous screen instead of
  /// opening the Post Job form again (used when editing the category).
  final bool popOnContinue;

  const CategoryScreenArgs({this.autofocusSearch = false, this.popOnContinue = false});
}
