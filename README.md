# Mahalla Members Form

[![CI](https://github.com/iamafzalhassan/mmf-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/iamafzalhassan/mmf-flutter/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/BLoC-Cubit-13B9FD)
![Supabase](https://img.shields.io/badge/Supabase-Postgres_%2B_RLS-3FCF8E?logo=supabase&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Web-3DDC84)

A household registration form for the Kohilawatta mahalla (local mosque community) in Sri Lanka, built with Flutter for the web and hosted on Firebase at [mmf-kohilawatta.web.app](https://mmf-kohilawatta.web.app). Volunteers record each household and everyone living in it, capturing education, religious studies, qualifications and special needs while keeping entry fast on a phone browser.

Every submission is saved to Supabase through a single database function, and row-level security keeps the records private. Allow-listed admins sign in at [`/admin`](https://mmf-kohilawatta.web.app/admin) to search, filter and read them; nothing can be edited or deleted from the app.

## Features

### Public form

- **Household details**: an auto-generated read-only reference number, admission (sandapaname) number, address, route chosen from the area's lanes, house ownership and the number of families in the home.
- **Family members** added, edited and removed from a list, each on its own form page.
- **Member details**: full name, gender, age, relationship to the head, civil status, mobile and WhatsApp numbers, national ID, study or work status and occupation.
- **Education and background** as multi-select pills: school education, madrasa studies, ulama qualifications, professional qualifications and special needs.
- **Conditional fields**: an A/L year appears only when A/L is ticked, qualification details only when a qualification is chosen, and vocational course details only for a vocational course.
- **Gender-aware choices**: the relationship list and ulama titles adapt to the selected gender, and choices that no longer fit are cleared when the gender changes.
- **Household rules**: at least one member is required, exactly one member must be the Head of Family, and a second head is refused when adding or editing.
- **Validation**: Sri Lankan mobile numbers must be ten digits starting with `07`, the head's mobile number is required, and the A/L year must fall between 1950 and next year.
- **Clear feedback**: a loading state while submitting, a success message, and a fresh form with a new reference number after a successful submission.

### Admin panel

- **Sign-in** with email and password, for accounts on the admin allowlist only.
- **Counts** of households, members, males and females that follow the current search and filters.
- **Search** by name, NIC, phone, reference number or address.
- **Filters** for route, ownership, gender, relationship, civil status, status, special needs, school education, qualifications, madarasa, ulama and an age range. They apply instantly from a side panel on wide screens and a slide-in drawer on phones.
- **Households / Members toggle**, with results in a grid of up to four columns, and a read-only detail page for each household.

## Architecture

- **Clean Architecture.** `domain` holds the entities, `FormOptions`, the household filter, repository contracts and the `SubmitForm` use case; `data` holds the Supabase data sources and repository implementations; `presentation` holds cubits, pages and widgets. Presentation never imports data, and the domain never imports Material.
- **Cubits for state.** `MainFormCubit` owns the household and its member list; `FamilyMemberCubit` owns a single member form, including its conditional fields and gender rules; `AdminAuthCubit` follows the admin session; `HouseholdsCubit` loads households and applies search, filters and the chosen view. Pages own the form keys, field validators and snackbars.
- **Dependency injection with GetIt**, registered after Supabase starts, with the client, data sources, repositories, use case and cubits.
- **Functional error handling.** Repositories return `Either` from `dartz`, so cubits fold a failure or a success instead of catching exceptions.
- **No code generation.** Entities and their JSON are written by hand.

## How submission works

1. **Values are sanitised as they are serialised.** Names and free text are uppercased with collapsed whitespace and tidy punctuation, addresses get consistent comma spacing, phone numbers and years keep digits only, and national IDs keep only digits, `V` and `X`. Multi-select answers are sent as lists with blank entries removed.
2. **The household is sent in one call** to the `submit_household` database function, with a 30-second timeout. The function checks there is at least one member and exactly one Head of Family, then saves the household and its members in one transaction, so a failure never leaves half a household.
3. **Errors are readable.** A rule the database enforces shows its own message, a repeated reference number shows "already submitted", and anything else shows a generic failure.

## Security

- **Row-level security** is on for every table. The publishable key can only call `submit_household`; it cannot read any table.
- **Admins** are signed-in users listed in the `admins` table. Only they can read households and members, through policies backed by `is_admin()`.
- **Read-only.** There are no insert, update or delete policies, so nothing can be changed through the app.
- **No public sign-up.** Admin accounts are created in the Supabase dashboard.
- **Keys.** Only the publishable key ships in the app, from a git-ignored config file; the secret key never does.

## Tech stack

| Area | Choice |
|---|---|
| Language | Dart 3.9 |
| UI | Flutter web, Material, SF Pro Display |
| State | flutter_bloc (Cubit), equatable |
| Dependency injection | get_it |
| Error handling | dartz (`Either`) |
| Backend | Supabase (Postgres, Auth, RPC) via supabase_flutter |
| Hosting | Firebase Hosting |

## Design system

Calm and spacious: a soft grey canvas, white cards with large rounded corners and a soft shadow, black pill buttons and a single green accent for section numbers, selected states and the cursor. Sections are numbered `01`, `02` and so on. Pages stretch to the full window: on wide screens sections sit side by side and form fields sit up to three to a row, and on a phone everything stacks in one column. Colours are tokens in `AppColors` and every size comes from `AppSpacing` or `AppRadius` on a 4pt grid. Scroll bars are hidden and fields have no focus border.

## Code conventions

- A strict member ordering convention for every class: fields sorted by type tier, then type, then name; methods ordered by call order.
- No comments in source. Names, types and ordering carry the meaning.
- `dart format` at a 240-column page width.

## Project structure

```
lib/
    main.dart, app.dart     Clean URLs, routes for / and /admin
    core/config/            Supabase URL and key from --dart-define
    core/di/                GetIt container and Supabase start-up
    core/error/             Failure, SubmissionException, ServerException
    core/theme/             Colours, spacing tokens, theme
    core/utils/             DataSanitizer, DateFormatter
    domain/                 MainForm, FamilyMember, Household, HouseholdFilter, FormOptions, repository contracts, SubmitForm
    data/                   Supabase data sources and repository implementations
    presentation/
        cubits/             MainFormCubit, FamilyMemberCubit, AdminAuthCubit, HouseholdsCubit
        pages/              MahallaForm, FamilyForm, Admin (gate), AdminLogin, AdminDashboard, HouseholdDetail
        widgets/            Form fields, cards, tiles, filter panel, FieldGrid, TwoPane, snackbars
supabase/schema.sql         Tables, row-level security and database functions
tool/                       PowerShell scripts to run, build and deploy
```

## Building

**Requirements:** Flutter 3.35 or later (Dart 3.9), a Supabase project, and the Firebase CLI to deploy. CI runs on Flutter 3.47.2.

1. **Create the backend.** Make a Supabase project and run [`supabase/schema.sql`](supabase/schema.sql) in the SQL Editor. Under Authentication → Sign In / Providers, turn off **Allow new users to sign up**.
2. **Add an admin.** Create the user in Authentication → Users with **Auto Confirm User**, then add them to the allowlist:

   ```sql
   insert into public.admins (user_id) select id from auth.users where email = 'admin@example.com';
   ```

3. **Add the config.** Create `.env.json` in the project root with the project URL and the publishable key, never the secret key. The file is gitignored, and the app stops at start-up if either value is missing.

   ```json
   { "SUPABASE_URL": "https://your-project.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..." }
   ```

4. **Run** with `.\tool\run_web.ps1`, or `flutter run -d chrome --dart-define-from-file=.env.json`.
5. **Deploy** with `.\tool\deploy_web.ps1`, which runs `flutter build web --dart-define-from-file=.env.json` and then `firebase deploy --only hosting`. Hosting serves `build/web` and rewrites every path to `index.html`, so `/admin` works on the live site.

`pubspec.yaml` pins `shared_preferences_foundation` below 2.6. From 2.6 it depends on `objective_c`, whose native build step fails when the Flutter SDK path contains a space. The package is only used on iOS and macOS, so the web app is unaffected.

## Testing

Unit tests live in `test/`, mirroring the `lib/` path of the code they cover, with hand-written fakes:

- **`test/core/utils/data_sanitizer_test.dart`**: text, addresses, phone numbers, national IDs and multi-select answers are cleaned as described above.
- **`test/data/datasources/form_remote_data_source_test.dart`**: the household is sent to `submit_household` with snake_case keys and list answers as arrays; database rule messages are shown, a duplicate reference number reads as already submitted, and other errors and network failures give readable messages.
- **`test/data/repositories/form_repository_impl_test.dart`**: a submission error becomes a `Failure` carrying its message without an exception prefix.
- **`test/domain/entities/household_test.dart`**: households and their embedded members are read from database rows, with gender counts and the Head of Family.
- **`test/domain/entities/household_filter_test.dart`**: search across members and household fields, single and list criteria, household criteria, one member meeting every criterion, inclusive age limits, and clearing or searching without losing the rest.
- **`test/presentation/cubits/admin_auth_cubit_test.dart`**: restored sessions, admin sign-in, a refused or failed sign-in with its reason, empty fields, sign-out and a session ending elsewhere.
- **`test/presentation/cubits/family_member_cubit_test.dart`**: the A/L year, qualification details and vocational course details are cleared when their choices are unticked, and a gender change clears a relationship or ulama titles that no longer fit.
- **`test/presentation/cubits/households_cubit_test.dart`**: loading, search, filters kept across a reload, clearing filters, switching views and a failed load.
- **`test/presentation/cubits/main_form_cubit_test.dart`**: a household without members or without a Head of Family is refused, invalid fields block submission, a valid household is submitted and the form resets with a new reference number, and a second Head of Family is refused when adding or editing.
- **`test/presentation/pages/family_form_page_test.dart`**: mobile and WhatsApp numbers must be ten digits starting with `07`, the head needs a mobile number, and the A/L year is required and must fall between 1950 and next year.

Run them with `flutter test`.

## Roadmap

- Spam protection on the public form (captcha or rate limiting)
- Save an unfinished household on the device so a closed tab loses nothing
- Export filtered households to CSV from the admin panel
