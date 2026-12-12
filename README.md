# Mahalla Members Form

[![CI](https://github.com/iamafzalhassan/mmf-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/iamafzalhassan/mmf-flutter/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/BLoC-Cubit-13B9FD)
![Supabase](https://img.shields.io/badge/backend-Supabase-3ECF8E?logo=supabase&logoColor=white)
![Firebase Hosting](https://img.shields.io/badge/hosting-Firebase-FFCA28?logo=firebase&logoColor=black)

A household registration form for the Kohilawatta mahalla (local mosque community) in Sri Lanka. Volunteers record each household and everyone living in it; submissions are saved to Supabase, and admins review them in a read-only admin panel at `/admin`. Built with Flutter for the web and hosted on Firebase.

**Live:** [mmf-kohilawatta.web.app](https://mmf-kohilawatta.web.app) · **Admin:** [mmf-kohilawatta.web.app/admin](https://mmf-kohilawatta.web.app/admin)

## Features

### Public form

- **Household details:** an auto-generated read-only reference number, admission (sandapaname) number, address, route from the area's lanes, house ownership and the number of families in the home.
- **Family members** are added, edited and removed from a list, each on its own form page.
- **Member details:** full name, gender, age, relationship to the head, civil status, mobile and WhatsApp numbers, national ID, study or work status and occupation.
- **Education and background** as multi-select pills: school education, madrasa studies, ulama qualifications, professional qualifications and special needs.
- **Conditional fields:** an A/L year only when A/L is ticked, qualification details only when a qualification is chosen, vocational course details only for a vocational course.
- **Gender-aware choices:** the relationship list and ulama titles follow the selected gender, and choices that no longer fit are cleared when it changes.
- **Household rules:** at least one member, exactly one Head of Family, and a second head is refused when adding or editing.
- **Validation:** mobile numbers are ten digits starting with `07`, the head's mobile number is required, and the A/L year falls between 1950 and next year.
- **Responsive layout:** on wide screens sections sit side by side and fields sit up to three to a row; on a phone everything stacks in one column.

### Admin panel (`/admin`)

- Email and password sign-in for allow-listed admins only.
- Household, member, male and female counts that follow the current search and filters.
- Search by name, NIC, phone, reference number or address.
- Filters for route, ownership, gender, relationship, civil status, status, special needs, school education, qualifications, madarasa, ulama and an age range. They apply instantly from a left side panel on wide screens, or a slide-in drawer on phones.
- A Households / Members toggle, cards laid out in up to four columns, and a read-only detail page for each household.

## Architecture

- **Clean Architecture.** `domain` holds the entities, repository contracts and the `SubmitForm` use case; `data` holds the Supabase data sources and repository implementations; `presentation` holds cubits, pages and widgets. Presentation never imports data.
- **Cubits for state.** `MainFormCubit` owns the household and its members; `FamilyMemberCubit` owns one member form with its conditional fields and gender rules; `AdminAuthCubit` follows the admin session; `HouseholdsCubit` loads households and applies search, filters and the view.
- **Dependency injection with get_it**, set up after Supabase starts in `initDependencies()`.
- **Functional error handling.** Repositories return `Either` from `dartz`; cubits fold a failure or a success instead of catching exceptions.
- **Design tokens.** Every colour lives in `AppColors` and every size in `AppSpacing` / `AppRadius`, on a 4pt grid.
- **No code generation.** Entities and their JSON are written by hand.

## How submission works

1. **Values are cleaned as they are serialised.** Names and free text are uppercased with collapsed whitespace and tidy punctuation, addresses get consistent comma spacing, phone numbers and years keep digits only, and national IDs keep only digits, `V` and `X`. Multi-select answers stay lists with blank entries removed.
2. **The household is sent in one call** to the `submit_household` database function, with a 30-second timeout. The function checks the member rules, then saves the household and its members in one transaction, so a failure never leaves half a household.
3. **Errors are readable.** A database rule shows its own message, a repeated reference number shows "already submitted", and anything else shows a generic failure.

## Database and security

| Object | Purpose |
|---|---|
| `households` | One row per submission; `ref_no` is unique. |
| `family_members` | Members of a household in entry order; multi-select answers are `text[]`. |
| `admins` | The allowlist of auth users who may read submissions. |
| `submit_household(payload jsonb)` | The only write path: validates and inserts a household with its members. |
| `is_admin()` | Backs the read policies on both tables. |

- Row-level security is on for every table. The public key can only call `submit_household`; it cannot read anything.
- Only signed-in users listed in `admins` can read households and members. Nothing can be edited or deleted through the app.
- Public sign-up is off; admin accounts are created in the Supabase dashboard.

## Tech stack

| Area | Choice |
|---|---|
| Language | Dart 3.9 |
| UI | Flutter web, Material, SF Pro Display |
| State | flutter_bloc (Cubit), equatable |
| Dependency injection | get_it |
| Error handling | dartz (`Either`) |
| Backend | Supabase (Postgres, Auth) via supabase_flutter |
| Hosting | Firebase Hosting |

## Project structure

```
lib/
    main.dart, app.dart     Start-up, clean URLs, routes for / and /admin
    core/config/            Supabase URL and key from --dart-define
    core/di/                get_it container and Supabase start-up
    core/error/             Failure and exceptions
    core/theme/             Colours, spacing tokens and theme
    core/utils/             DataSanitizer, DateFormatter
    domain/                 Entities, FormOptions, filters, repository contracts, SubmitForm
    data/                   Supabase data sources and repository implementations
    presentation/
        cubits/             Form, member, admin auth and households cubits
        pages/              Form, member form, admin gate, login, dashboard, household detail
        widgets/            Fields, cards, tiles, filter panel, layout helpers, snackbars
test/                       Unit and widget tests, mirroring lib/
supabase/schema.sql         Tables, security rules and database functions
tool/                       PowerShell scripts to run, build and deploy
```

## Getting started

**Requirements:** Flutter 3.35 or later (Dart 3.9) with web support, a Supabase project, and the Firebase CLI to deploy.

### 1. Supabase (once)

1. Create a Supabase project and run `supabase/schema.sql` in its SQL editor. It creates the tables, row-level security, `is_admin()` and `submit_household()`.
2. Under **Authentication → Sign In / Providers**, turn off **Allow new users to sign up**.
3. Create each admin under **Authentication → Users** with **Auto Confirm User**, then add them to the allowlist:
   ```sql
   insert into public.admins (user_id) select id from auth.users where email = 'admin@example.com';
   ```

### 2. Configuration

Create `.env.json` in the project root (it is git-ignored) with the project URL and the **publishable** key. Never use the secret key.

```json
{
  "SUPABASE_URL": "https://<project-id>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

The app stops at start-up with a clear message if either value is missing.

### 3. Run, build and deploy

| Task | Script | Command |
|---|---|---|
| Run | `.\tool\run_web.ps1` | `flutter run -d chrome --dart-define-from-file=.env.json` |
| Build | `.\tool\build_web.ps1` | `flutter build web --dart-define-from-file=.env.json` |
| Deploy | `.\tool\deploy_web.ps1` | build, then `firebase deploy --only hosting` |

In an IDE, add `--dart-define-from-file=.env.json` to the run configuration's additional arguments. Hosting serves `build/web` and rewrites every path to `index.html`, so `/admin` works on the live site.

### Dependency override

`pubspec.yaml` pins `shared_preferences_foundation` below 2.6. From 2.6 it depends on `objective_c`, whose native build step fails when the Flutter SDK path contains a space. The package is only used on iOS and macOS, so the web app is unaffected. Remove the override if the app ever ships to Apple platforms.

## Testing

Tests live in `test/`, mirroring the `lib/` path of the code they cover, and use hand-written fakes.

| Test | Covers |
|---|---|
| `core/utils/data_sanitizer_test.dart` | Text, addresses, phone numbers, national IDs and multi-select answers are cleaned. |
| `data/datasources/form_remote_data_source_test.dart` | The household goes to `submit_household` with snake_case keys and list answers as arrays; database, duplicate, other and network errors read clearly. |
| `data/repositories/form_repository_impl_test.dart` | A submission error becomes a `Failure` carrying its message. |
| `domain/entities/household_test.dart` | Households and embedded members are read from database rows, with gender counts and the head. |
| `domain/entities/household_filter_test.dart` | Search, single and list criteria, household criteria, inclusive age limits, clearing and searching. |
| `presentation/cubits/admin_auth_cubit_test.dart` | Restored sessions, admin sign-in, refused or failed sign-in, empty fields, sign-out. |
| `presentation/cubits/family_member_cubit_test.dart` | Conditional fields clear when unticked; a gender change clears choices that no longer fit. |
| `presentation/cubits/main_form_cubit_test.dart` | Member and Head of Family rules, blocked invalid submissions, reset after success. |
| `presentation/cubits/households_cubit_test.dart` | Loading, search, filters across a reload, clearing, switching views, a failed load. |
| `presentation/pages/family_form_page_test.dart` | Phone number rules, the head's mobile number, and the A/L year range. |

Run them with `flutter test`. CI runs `flutter analyze` and `flutter test` on demand from the Actions tab.

## Roadmap

- Spam protection on the public form (captcha or rate limiting)
- Save an unfinished household on the device so a closed tab loses nothing
