# Taskly: Flutter App (Screens 09 to 16b)

Home services marketplace app. Customers post jobs, workers get requests and manage active work.
Supports **English and Urdu** (with right-to-left layout).

This part covers **screens 09 to 16b**. The backend (Supabase or Firebase) is not connected yet.
The app runs on a fake in-memory backend that is easy to swap out.

---

## 1. What is done

### Worker screens
| # | Screen | Included |
|---|---|---|
| 09 | My Requests | Status filters (All, Pending, Selected, Not Selected, Closed), status badges, details dialog, empty state |
| 10 | Hiring Requests | Live countdown, accept and decline with confirmation, "All caught up" state |
| 11 | My Active Work | Job cards, address and phone shown only when the backend unlocks them, chat button, Update Progress button |
| 12 | Work Progress | 3-step stepper (Accepted, In Progress, Completed), Start Work, Mark Completed, completion photo tile |

### Customer screens
| # | Screen | Included |
|---|---|---|
| 13 | Customer Home | Avatar, greeting, bell with unread dot, search, Post a Job banner, category pills, service grid, bottom nav |
| 14 | Select Category | Search, selection with check badge, Continue button |
| 15 | Post a Job | Title, quick-title chips, description, photo tile, area, budget presets, validation |
| 16 | Job Preview | Category image, rating, When and Area options, heart (save), Edit, Publish |
| 16b | Job Published | Animated check, job reference number, summary, Back to Home, Post Another Job |

### App-wide features
- English and Urdu, with automatic right-to-left layout (change language from the avatar menu)
- Customer mode and worker mode (switch from the avatar menu)
- Notifications dialog, and the bell dot disappears after reading
- Loading, error and retry, empty state and pull-to-refresh on every list
- Real navigation (back stack, tab bars, pre-filled forms)
- Every piece of data comes from a controller. Nothing is typed into the screens.

---

## 2. What is NOT done / missing

| Missing | What it needs |
|---|---|
| Real backend | `SupabaseRepository` or `FirebaseRepository` (see section 5) |
| Voice input (mic on Home and Post Job) | `speech_to_text` package. Currently shows a toast. |
| Read aloud (speaker button on My Requests) | `flutter_tts` package. Currently shows a toast. |
| Real photo upload (job photo, completion photo) | `image_picker` plus Supabase Storage or Firebase Storage. Currently simulated. |
| Chat screen | Needs a design first. Currently a "coming soon" placeholder. |
| Login, signup, onboarding (screens 01 to 08) | Not in the design file given for this part |
| Push notifications | Firebase Cloud Messaging or Supabase realtime |
| Custom fonts | `google_fonts` package (optional) |
| Tests | None written yet |

---

## 3. Setup and commands

```bash
flutter pub get       # download packages (run after editing pubspec.yaml)
flutter run           # run on a connected phone or emulator
flutter analyze       # find errors and warnings in the code
flutter clean         # only if the build acts strange; then run flutter pub get again
```

**Add to `pubspec.yaml`:**
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2

flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

**Try the worker side:** in `lib/main.dart` change `FakeTasklyRepository(startAs: 'customer')` to `startAs: 'worker'`,
or tap your avatar on Home and choose "Switch to Worker mode".

---

## 4. Folder structure

```
lib/
  main.dart                    starts the app; ONE line chooses the backend
  core/
    app_theme.dart             colors, shadows, gradients
    l10n.dart                  English/Urdu helpers + formatters (money, dates)
    localized_text.dart        text that exists in English and Urdu
    routes.dart                screen names
    app_router.dart            screen name -> screen, and the first-screen gate
  models/
    models.dart                data classes (what the backend must give us)
  data/
    taskly_repository.dart     THE BACKEND CONTRACT (list of functions)
    fake_repository.dart       pretend backend (replace later)
  state/
    session_controller.dart    user, language, mode, notifications
    customer_controller.dart   categories, job draft, publish
    worker_controller.dart     requests, offers, active work
    load_status.dart           idle / loading / ready / error
  widgets/
    common.dart                cards, buttons, pills, dialogs, loading/error views
    bottom_navs.dart           customer and worker bottom bars
    bottom_action_bar.dart     bar with one big button
    session_dialogs.dart       notifications dialog + profile sheet
  screens/
    requests_screen.dart             (09)
    hiring_requests_screen.dart      (10)
    active_work_screen.dart          (11)
    work_progress_screen.dart        (12)
    customer_home_screen.dart        (13)
    select_category_screen.dart      (14)
    post_job_screen.dart             (15)
    job_preview_screen.dart          (16)
    job_published_screen.dart        (16b)
    chat_placeholder_screen.dart     (placeholder)
assets/images/                 service pictures and avatar
```

---

## 5. Backend handover (for the Supabase / Firebase teammate)

The UI only talks to `TasklyRepository` (`lib/data/taskly_repository.dart`).

1. Create a class that `implements TasklyRepository` using Supabase or Firebase.
2. In `lib/main.dart`, replace the fake repository with yours:
   ```dart
   final TasklyRepository repo = SupabaseRepository();
   ```
3. No screen needs to change.

**Column names the models expect** are the snake_case keys inside `lib/data/fake_repository.dart`.
Every text that is shown in both languages has two columns, for example `title_en` and `title_ur`.

Main tables and fields:

| Table | Fields |
|---|---|
| users / profiles | id, name, photo_url, city_en, city_ur, role (customer or worker), has_worker_profile, preferred_language |
| notifications | id, text_en, text_ur, is_read, created_at |
| categories | id, name_en/ur, subtitle_en/ur, starting_rate, badge, image_url, avg_rating, is_featured, quick_titles, budget_presets |
| job form options | urgencies (id, label_en/ur), zones (id, label_en/ur) |
| jobs | category_id, title, description, area_text, budget_amount, budget_label, photo_name, urgency_id, zone_id |
| job requests (worker applied) | id, category_id, image_url, title_en/ur, area_en/ur, distance_km, budget, status (pending, selected, declined, closed) |
| hiring requests (offers) | id, category_id, image_url, customer_name, customer_rating, customer_verified, service_en/ur, area_en/ur, budget, expires_at, message_en/ur, status (open, accepted, declined) |
| active work | id, reference, category_id, image_url, title_en/ur, customer_name, area_short, budget, scheduled_at, step (accepted, in_progress, completed), contact_unlocked, address, customer_phone, completion_photo_name |

Rule: the app only shows `address` and `customer_phone` when `contact_unlocked` is true.
Make sure the backend itself also hides them (row-level security), not only the app.
