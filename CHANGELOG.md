# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a5a9e5e] - 2026-12-31 14:48:00 IST

- **Progression**: `e3a0cff` --> `d3ddf63` --> `a5a9e5e`
- **Old Commit Hash**: `e3a0cff`
- **New Commit Hash**: `a5a9e5e`
- **Timestamp (IST)**: `2026-12-31 14:48:00 IST`
- **Commit Message**: `feat(search): add donations search across dashboard, food, and medicine screens`

### Progression Summary
Added search bars with clear buttons to `FoodDonationManagementScreen` and `MedicineDonationManagementScreen`.
Added `initialQuery` support and a clear button to `AvailableDonationsScreen`.
Added a global donation search bar on `DashboardScreen` that navigates directly to `AvailableDonationsScreen` with the query.
Updated `widget_test.dart` to verify the Search Donations control on the dashboard.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 16 requesting donations search functionality.
Commit `a5a9e5e` adds instant search filtering across food, medicine, available donations, and the main dashboard.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [e3a0cff] - 2026-12-31 14:47:00 IST

- **Progression**: `c5bbe37` --> `afca36d` --> `e3a0cff`
- **Old Commit Hash**: `c5bbe37`
- **New Commit Hash**: `e3a0cff`
- **Timestamp (IST)**: `2026-12-31 14:47:00 IST`
- **Commit Message**: `feat(donations): add available donations list with search, filters, and claim`

### Progression Summary
Created `AvailableDonationsScreen` combining active food and medicine donations with FreshAid hub stock.
Added search input, category filter chips (All, Food & Water, Medicine & Kits), and Request / Claim actions.
Wired the Available Aid quick-action card on `DashboardScreen` to open `AvailableDonationsScreen`.
Updated `widget_test.dart` to verify navigating to Available Donations.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 15 requesting a list of available donations.
Commit `e3a0cff` implements the unified available donations list, search/filtering, and claim workflow.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [c5bbe37] - 2026-12-31 14:46:00 IST

- **Progression**: `6a27b77` --> `b7e8617` --> `c5bbe37`
- **Old Commit Hash**: `6a27b77`
- **New Commit Hash**: `c5bbe37`
- **Timestamp (IST)**: `2026-12-31 14:46:00 IST`
- **Commit Message**: `feat(emergency): add emergency donation request page and service`

### Progression Summary
Added `EmergencyRequestService` and `EmergencyRequestRecord` to persist urgent aid requests in `SharedPreferences`.
Created `EmergencyRequestScreen` with urgency/status filter chips, Mark Fulfilled and Remove actions, and a Post Emergency Request form sheet.
Added an Emergency Request button to the `DashboardScreen` hero banner.
Updated `widget_test.dart` to verify navigating to Emergency Requests.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 14 requesting an emergency donation request page.
Commit `c5bbe37` implements emergency request creation, urgency filtering, fulfillment tracking, and dashboard integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [6a27b77] - 2026-12-31 14:44:30 IST

- **Progression**: `5a6d832` --> `6a5a938` --> `6a27b77`
- **Old Commit Hash**: `5a6d832`
- **New Commit Hash**: `6a27b77`
- **Timestamp (IST)**: `2026-12-31 14:44:30 IST`
- **Commit Message**: `feat(expiry): add dedicated expired donations screen`

### Progression Summary
Created `ExpiredDonationsScreen` to isolate and display expired donation batches separately from active stock.
Added a Quarantine & Safe Disposal banner, individual Remove buttons, and a Clear All action.
Linked `ExpiryTrackerScreen` to `ExpiredDonationsScreen` via an Expired action button in the app bar.
Updated `widget_test.dart` to verify navigating to Expired Donations.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 13 requesting expired donations to be displayed separately.
Commit `6a27b77` isolates expired items into their own dedicated view with disposal actions.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [5a6d832] - 2026-12-31 14:43:30 IST

- **Progression**: `cf893e8` --> `412885d` --> `5a6d832`
- **Old Commit Hash**: `cf893e8`
- **New Commit Hash**: `5a6d832`
- **Timestamp (IST)**: `2026-12-31 14:43:30 IST`
- **Commit Message**: `feat(notifications): add expiring donation alerts and notification badge`

### Progression Summary
Added `ExpiryNotificationService` to detect expired and soon-to-expire donations and persist dismissed alert IDs in `SharedPreferences`.
Created `NotificationsScreen` displaying active expiry alerts with View Tracker and Dismiss/Clear All actions.
Added a notification bell button with a live alert count `Badge` to the `DashboardScreen` header.
Updated `widget_test.dart` to verify navigating to the Expiry Alerts screen.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 12 requesting notifications for expiring donations.
Commit `5a6d832` delivers local expiry alert detection, notification list UI, and dashboard badge integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [cf893e8] - 2026-12-31 14:42:00 IST

- **Progression**: `2012c02` --> `195b08e` --> `cf893e8`
- **Old Commit Hash**: `2012c02`
- **New Commit Hash**: `cf893e8`
- **Timestamp (IST)**: `2026-12-31 14:42:00 IST`
- **Commit Message**: `feat(expiry): add donation expiry data tracker screen`

### Progression Summary
Created `ExpiryTrackerScreen` to parse and classify donation expiry dates into Expired, Expiring Soon, and Safe buckets.
Added summary counters, expiry filter chips, item removal, and a quick Track New Item Expiry dialog.
Added a Donation Expiry Tracker card on `DashboardScreen` linking directly to `ExpiryTrackerScreen`.
Updated `widget_test.dart` to verify navigating to the Donation Expiry Tracker.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 11 requesting a donation expiry data tracker.
Commit `cf893e8` implements expiry classification, filtering, quick item tracking, and dashboard integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [2012c02] - 2026-12-31 14:40:30 IST

- **Progression**: `da95210` --> `c978148` --> `2012c02`
- **Old Commit Hash**: `da95210`
- **New Commit Hash**: `2012c02`
- **Timestamp (IST)**: `2026-12-31 14:40:30 IST`
- **Commit Message**: `feat(medicine): add medicine donation management page with expiry tracking`

### Progression Summary
Added `MedicineDonationService` and `MedicineDonationRecord` to store medicine donations with dosage form, expiry date, and storage type in `SharedPreferences`.
Created `MedicineDonationManagementScreen` with Pending/Verified/Dispatched summary counters, status filter chips, and an Add Medicine bottom sheet.
Connected the Medicine Aid quick-action card on `DashboardScreen` to `MedicineDonationManagementScreen`.
Updated `widget_test.dart` to verify navigating to Medicine Donation Management.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 10 requesting a medicine donation management page.
Commit `2012c02` delivers medicine-specific expiry/storage tracking, verification status progression, and dashboard integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [da95210] - 2026-12-31 14:38:30 IST

- **Progression**: `f3b148e` --> `4c9192e` --> `da95210`
- **Old Commit Hash**: `f3b148e`
- **New Commit Hash**: `da95210`
- **Timestamp (IST)**: `2026-12-31 14:38:30 IST`
- **Commit Message**: `feat(donations): add food donation management page with status tracking`

### Progression Summary
Created `FoodDonationManagementScreen` with summary counters, status filter chips, and donation management cards.
Extended `DonationService` with `updateDonationStatus` and `deleteDonation` to manage stored donation records.
Connected the Food Donations quick-action card on `DashboardScreen` to `FoodDonationManagementScreen`.
Updated `widget_test.dart` to verify navigating to Food Donation Management.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 9 requesting a food donation management page.
Commit `da95210` adds full local status tracking, removal, and creation triggers for food donations.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [f3b148e] - 2026-12-31 14:37:30 IST

- **Progression**: `b4d7067` --> `0ecd343` --> `f3b148e`
- **Old Commit Hash**: `b4d7067`
- **New Commit Hash**: `f3b148e`
- **Timestamp (IST)**: `2026-12-31 14:37:30 IST`
- **Commit Message**: `feat(donations): add new donation form and local persistence`

### Progression Summary
Added `DonationService` and `DonationRecord` to persist submitted donations in `SharedPreferences`.
Created `NewDonationScreen` with category selection, item name, quantity/unit, pickup address, contact phone, and notes validation.
Connected `NewDonationScreen` to `DonationCategoriesScreen` via the New Donation FAB and category detail sheet.
Updated `widget_test.dart` to verify navigating to the New Donation form.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 8 requesting a new donation form.
Commit `f3b148e` implements the donation submission form, local JSON persistence, and navigation from donation categories.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [b4d7067] - 2026-12-31 14:36:30 IST

- **Progression**: `4ecaebf` --> `a8fba1c` --> `b4d7067`
- **Old Commit Hash**: `4ecaebf`
- **New Commit Hash**: `b4d7067`
- **Timestamp (IST)**: `2026-12-31 14:36:30 IST`
- **Commit Message**: `feat(donations): add FreshAid donation categories page with filtering and pledge sheet`

### Progression Summary
Created `DonationCategoriesScreen` with search, category/urgency filter chips, and six FreshAid donation categories.
Added an interactive bottom sheet showing accepted items and a Pledge to This Category action with confirmation state.
Linked the Donate Aid button on `DashboardScreen` to open `DonationCategoriesScreen`.
Updated `widget_test.dart` to verify navigating from the dashboard to Donation Categories.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 7 requesting a donation category page.
Commit `b4d7067` delivers the donation categories UI, search/filter controls, and dashboard integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [da95210] - 2026-12-31 14:38:30 IST

- **Progression**: `f3b148e` --> `4c9192e` --> `da95210`
- **Old Commit Hash**: `f3b148e`
- **New Commit Hash**: `da95210`
- **Timestamp (IST)**: `2026-12-31 14:38:30 IST`
- **Commit Message**: `feat(donations): add food donation management page with status tracking`

### Progression Summary
Created `FoodDonationManagementScreen` with summary counters, status filter chips, and donation management cards.
Extended `DonationService` with `updateDonationStatus` and `deleteDonation` to manage stored donation records.
Connected the Food Donations quick-action card on `DashboardScreen` to `FoodDonationManagementScreen`.
Updated `widget_test.dart` to verify navigating to Food Donation Management.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 9 requesting a food donation management page.
Commit `da95210` adds full local status tracking, removal, and creation triggers for food donations.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [f3b148e] - 2026-12-31 14:37:30 IST

- **Progression**: `b4d7067` --> `0ecd343` --> `f3b148e`
- **Old Commit Hash**: `b4d7067`
- **New Commit Hash**: `f3b148e`
- **Timestamp (IST)**: `2026-12-31 14:37:30 IST`
- **Commit Message**: `feat(donations): add new donation form and local persistence`

### Progression Summary
Added `DonationService` and `DonationRecord` to persist submitted donations in `SharedPreferences`.
Created `NewDonationScreen` with category selection, item name, quantity/unit, pickup address, contact phone, and notes validation.
Connected `NewDonationScreen` to `DonationCategoriesScreen` via the New Donation FAB and category detail sheet.
Updated `widget_test.dart` to verify navigating to the New Donation form.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 8 requesting a new donation form.
Commit `f3b148e` implements the donation submission form, local JSON persistence, and navigation from donation categories.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [b4d7067] - 2026-12-31 14:36:30 IST

- **Progression**: `4ecaebf` --> `a8fba1c` --> `b4d7067`
- **Old Commit Hash**: `4ecaebf`
- **New Commit Hash**: `b4d7067`
- **Timestamp (IST)**: `2026-12-31 14:36:30 IST`
- **Commit Message**: `feat(donations): add FreshAid donation categories page with filtering and pledge sheet`

### Progression Summary
Created `DonationCategoriesScreen` with search, category/urgency filter chips, and six FreshAid donation categories.
Added an interactive bottom sheet showing accepted items and a Pledge to This Category action with confirmation state.
Linked the Donate Aid button on `DashboardScreen` to open `DonationCategoriesScreen`.
Updated `widget_test.dart` to verify navigating from the dashboard to Donation Categories.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 7 requesting a donation category page.
Commit `b4d7067` delivers the donation categories UI, search/filter controls, and dashboard integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [4ecaebf] - 2026-12-31 14:35:30 IST

- **Progression**: `c664110` --> `4421c7d` --> `4ecaebf`
- **Old Commit Hash**: `c664110`
- **New Commit Hash**: `4ecaebf`
- **Timestamp (IST)**: `2026-12-31 14:35:30 IST`
- **Commit Message**: `feat(dashboard): design FreshAid main application dashboard`

### Progression Summary
Redesigned `DashboardScreen` into the FreshAid main application dashboard with personalized user greeting and profile shortcut.
Added the Emergency Ready hero banner with direct buttons to open First Aid Guide and Care Calculator.
Built a 2x2 Quick Actions grid, an Emergency Readiness status card linked to `AuthService`, and Common Care Topics chips.
Wired all dashboard navigation callbacks in `app.dart` and updated `widget_test.dart` to verify dashboard rendering.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 6 requesting the main application dashboard design.
Commit `4ecaebf` replaces the template placeholder with the FreshAid dashboard and connects all navigation tabs.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [c664110] - 2026-12-31 14:34:00 IST

- **Progression**: `c797aba` --> `83abf25` --> `c664110`
- **Old Commit Hash**: `c797aba`
- **New Commit Hash**: `c664110`
- **Timestamp (IST)**: `2026-12-31 14:34:00 IST`
- **Commit Message**: `feat(profile): add FreshAid user profile page and navigation tab`

### Progression Summary
Added `ProfileScreen` displaying the user's initials avatar, name, email, and editable personal/emergency details.
Extended `AuthService` with `UserProfile`, `getUserProfile`, and `updateUserProfile` backed by `SharedPreferences`.
Added a Profile tab to the `NavigationBar` in `app.dart` and wired Sign Out back to `LoginScreen`.
Updated `widget_test.dart` to verify navigating to the Profile tab and rendering Save Changes and Sign Out.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 5 requesting a user profile page.
Commit `c664110` implements the profile UI, local persistence updates, and bottom navigation integration.
Local keylogger logs remain untracked while Source-Code changes are cleanly committed.

---

## [c797aba] - 2026-12-31 14:33:00 IST

- **Progression**: `ce4b166` --> `0f5af22` --> `c797aba`
- **Old Commit Hash**: `ce4b166`
- **New Commit Hash**: `c797aba`
- **Timestamp (IST)**: `2026-12-31 14:33:00 IST`
- **Commit Message**: `feat(login): add FreshAid user login page with remember me and password reset`

### Progression Summary
Created a dedicated `LoginScreen` for FreshAid with email/password validation, password visibility toggle, Remember Me checkbox, and Forgot Password dialog.
Extended `AuthService` with `getRememberMe`, `setRememberMe`, and local `resetPassword` persistence via `SharedPreferences`.
Updated `app.dart` to route from `WelcomeScreen` to `LoginScreen` with links to `RegistrationScreen` and guest access.
Updated `widget_test.dart` to verify `LoginScreen` rendering and navigation.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` reflects Prompt 4 requesting a user login page.
Commit `c797aba` directly implements the requested login screen, remember-me preference, and password reset flow.
All Source-Code files were staged cleanly while local keylogger logs remain untracked.

---

## [ce4b166] - 2026-12-31 14:31:00 IST

- **Progression**: `19be858` --> `7e9c36f` --> `ce4b166`
- **Old Commit Hash**: `19be858`
- **New Commit Hash**: `ce4b166`
- **Timestamp (IST)**: `2026-12-31 14:31:00 IST`
- **Commit Message**: `feat(register): add FreshAid user registration page and profile fields`

### Progression Summary
Created a dedicated `RegistrationScreen` for FreshAid with full name, email, phone, blood group, emergency contact, password confirmation, and terms acceptance.
Extended `AuthService` to persist optional phone, blood group, and emergency contact details in `SharedPreferences`.
Wired `AuthScreen` and `app.dart` so tapping Sign Up opens `RegistrationScreen` and completing registration navigates into the app.
Updated `widget_test.dart` to cover navigation between `AuthScreen` and `RegistrationScreen`.

### Keylogger Report
The latest Windows keylogger session in `setup/keylogger/Windows/logs/` corresponds to Prompt 3 requesting a user registration page.
The staged changes in commit `ce4b166` directly implement the requested registration UI, validation, and profile persistence.
Local keylogger logs remain untracked while all Source-Code updates are cleanly committed.

---

## [19be858] - 2026-12-31 13:17:30 IST

- **Progression**: `55f79bf` --> `08889c5` --> `19be858`
- **Old Commit Hash**: `55f79bf`
- **New Commit Hash**: `19be858`
- **Timestamp (IST)**: `2026-12-31 13:17:30 IST`
- **Commit Message**: `feat(auth): add FreshAid sign-in, sign-up, and auth flow`

### Progression Summary
Added `AuthService` backed by `SharedPreferences` to handle local FreshAid sign-up, sign-in, and sign-out state.
Created `AuthScreen` with Material 3 forms for Sign In, Create Account, password visibility toggle, validation, and Continue as Guest.
Updated `app.dart` to route from `WelcomeScreen` through `AuthScreen` into the main navigation shell.
Updated `widget_test.dart` to verify the welcome-to-auth-to-home navigation flow.

### Keylogger Report
The newest Windows keylogger logs in `setup/keylogger/Windows/logs/` cover the repository setup and Prompt 2 request for adding the authentication process.
The user's prompt aligns directly with commit `19be858`, which introduces local authentication and integrates it into the FreshAid app flow.
Only the Flutter source and test files for authentication were staged, leaving the local keylogger logs untracked.

---

## [55f79bf] - 2026-12-31 11:08:00 IST

- **Progression**: `a95a8d8` --> `55f79bf`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `55f79bf`
- **Timestamp (IST)**: `2026-12-31 11:08:00 IST`
- **Commit Message**: `feat(welcome): add FreshAid welcome screen and navigation flow`

### Progression Summary
Added a Material 3 `WelcomeScreen` for FreshAid with a hero banner, three feature highlights, and a Get Started button.
Updated `app.dart` to launch on the FreshAid welcome screen and transition into the main navigation shell when tapped.
Set the application title to `FreshAid` while preserving existing light and dark theme support.
Updated `widget_test.dart` to verify welcome screen rendering and navigation into the main app shell.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__11-00-22.log` captures the user's prompt requesting a FreshAid welcome screen pushed to GitHub with two commits.
It also records Microsoft Edge sign-in activity and the `continue` instruction in Visual Studio Code.
The log matches the intent of commit `55f79bf`, which implements the requested welcome screen and prepares the two-commit progression.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
