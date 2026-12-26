# DUEVIA

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-Mobile%20App-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Database](https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite&logoColor=white)
![License](https://img.shields.io/badge/License-Project%20Use-lightgrey)

**Application Name:** **Duevia**

**Tagline:** **"Never Miss a Government Deadline."**

**APK:** `app-release.apk`

[![GitHub Repository](https://img.shields.io/badge/GitHub-MobileAppMock-181717?logo=github)](https://github.com/suwethak30/MobileAppMock)

</div>

---

## Table of Contents

- [Project Title](#project-title)
- [App Name and APK](#app-name-and-apk)
- [Project Overview](#project-overview)
- [Problem Statement](#problem-statement)
- [Proposed Solution](#proposed-solution)
- [Objectives](#objectives)
- [Key Features](#key-features)
- [Target End Users](#target-end-users)
- [User Roles and Use Cases](#user-roles-and-use-cases)
- [Useful UI Layouts](#useful-ui-layouts)
- [Technical Architecture](#technical-architecture)
- [Technical Flow](#technical-flow)
- [Technologies Used](#technologies-used)
- [Project Folder Structure](#project-folder-structure)
- [Installation and Setup](#installation-and-setup)
- [How to Run the Application](#how-to-run-the-application)
- [APK Build and Installation](#apk-build-and-installation)
- [Testing and Validation](#testing-and-validation)
- [Future Enhancements](#future-enhancements)
- [Project Benefits](#project-benefits)
- [Conclusion](#conclusion)

---

## Project Title

# **DUEVIA**

Duevia is an Android mobile application developed to help users manage government-service applications and important filing, renewal and certificate deadlines in one place.

## App Name and APK

| Item | Value |
|---|---|
| Project name | DUEVIA |
| Application name | Duevia |
| Domain | Government Services |
| Application topic | Government Services Deadline Tracker |
| Platform | Android Mobile Application |
| APK file name | `app-release.apk` |
| Android application ID | `com.duevia.app` |
| Package name | `duevia` |
| Version | `1.0.0+1` |

## Project Overview

Duevia is a Flutter-based deadline tracking application for citizens who need to monitor government-service applications and renewals. The application combines a deadline dashboard, searchable deadline list, calendar view, status calculations, document checklist, service guidance and local Android reminders.

The app stores application records locally on the device with SQLite. It also stores profile, theme and notification preferences with `SharedPreferences`. The login and registration screens provide a UI flow, but this version does not connect to a server or maintain authenticated user accounts in a remote database.

## Problem Statement

Government procedures, application dates, renewal periods and required document information are often scattered across official portals, notices, forms and personal records. Citizens may need to:

- remember dates for several different services;
- revisit multiple government websites;
- track application, filing and renewal progress manually;
- identify which deadlines are approaching or overdue;
- keep required documents and submission status organized; and
- follow reminders for dates that may be easy to miss.

Using separate sources and memory for these activities increases the risk of missed deadlines, incomplete applications and repeated searching.

## Proposed Solution

Duevia provides a centralized mobile workspace for government deadline management. It allows a user to:

- add and edit a deadline with category, application date, due date, priority, description and notes;
- view all deadlines on the home dashboard;
- automatically classify deadlines as Upcoming, Due Soon, Overdue or Completed;
- search and filter deadline records;
- view deadlines on a calendar;
- maintain a document checklist for each deadline;
- view progress and status statistics; and
- receive local Android reminders at 7, 3 and 1 days before a due date.

The Explore screen also provides a local catalog of sample government-service guidance and links to official HTTPS portals. It does not verify live deadlines or represent an official government integration.

## Objectives

1. Centralize government deadline records in an Android application.
2. Provide clear deadline status information and due-date visibility.
3. Support editing and completion tracking throughout an application's lifecycle.
4. Help users organize required documents for each deadline.
5. Display useful summary statistics through a home dashboard.
6. Provide calendar-based deadline viewing.
7. Schedule local deadline reminders on supported Android devices.
8. Preserve deadlines and settings on the device using local storage.
9. Present government-service information in an organized, searchable interface.

## Key Features

### Implemented Features

| Feature | Implementation Details |
|---|---|
| Deadline creation | Add a service name, category, description, application date, due date, priority and notes |
| Deadline editing | Update saved deadline fields from the detail or edit form |
| Deadline deletion | Remove a deadline with confirmation; associated document checklist records are deleted |
| Deadline completion | Mark or unmark a deadline as completed |
| Automatic status tracking | Completed, Overdue, Due Soon or Upcoming status is calculated from the deadline and current date |
| Home dashboard | Shows total, completed, upcoming, due-soon and overdue counts |
| All-deadline display | Displays every saved deadline on the Home tab, sorted by due date |
| Dashboard charts | Includes completion progress, status distribution and category bar/count visualizations |
| Search | Search deadlines by service name |
| Category filters | Filter by Education, Identity Documents, Certificates, Employment, Tax, Banking or Other Services |
| Priority filters | Filter by Low, Medium or High priority |
| Status filters | Filter by Upcoming, Due Soon, Overdue or Completed |
| Calendar | Navigate months, select dates and view deadlines for the selected date |
| Document checklist | Add, submit/unsubmit and delete documents for a deadline |
| Document progress | Calculates submitted-document progress for each deadline |
| Android notifications | Schedules local reminders for future deadlines at 7, 3 and 1 days before the due date |
| Notification settings | Enable or disable deadline reminders from the Profile tab |
| Explore government services | View grouped sample guidance and official website links |
| Profile editing | Edit and locally save the displayed profile name |
| Light and dark themes | Switch theme or select the saved system/light/dark preference |
| Local persistence | Deadline and document data are stored in SQLite |
| Splash and onboarding | Animated splash screen and three-page onboarding flow |
| Registration and login UI | Validates name, email and password fields and provides navigation into the app |

### Important Scope Note

Login and registration are demonstration UI flows. The application does **not** currently provide server authentication, account registration, credential verification, cloud synchronization or secure account storage.

## Target End Users

| End User | Typical Use |
|---|---|
| Citizens | Track tax filings, identity renewals and certificate applications |
| Students | Organize scholarship or education-related application deadlines |
| Job seekers | Track employment registration or application deadlines |
| Government-service applicants | Maintain due dates and required documents in one workspace |
| Families or caregivers | Keep multiple renewals and filing dates visible in one application |

## User Roles and Use Cases

The current application uses a single local app user role.

| Use Case | Primary Action | Result |
|---|---|---|
| Add a deadline | Enter deadline details and select application/due dates | Deadline is saved to SQLite and reminders are reconciled |
| Edit a deadline | Open a deadline and update its fields | Updated values are saved locally |
| Complete a deadline | Toggle the completion checkbox | Status becomes Completed and dashboard statistics update |
| Remove a deadline | Confirm deletion | Deadline and linked documents are removed |
| Manage documents | Add or toggle checklist items | Submission progress is recalculated |
| Review due dates | Open Calendar or My Deadlines | Due dates are displayed by date or sorted by urgency |
| Explore services | Open Explore Government Services | View sample guidance and open an official HTTPS portal |
| Manage preferences | Open Profile settings | Update name, notifications or theme |

## Useful UI Layouts

| Screen | Implemented Layout and Purpose |
|---|---|
| Splash Screen | Animated Duevia logo and tagline before onboarding |
| Onboarding | Track deadlines, organize documents and stay updated |
| Login | Email/password form with validation and registration navigation |
| Registration | Name, email and password form with local profile-name storage |
| Home Dashboard | Statistics cards, progress charts, complete deadline list and Add Deadline button |
| Add/Edit Deadline | Service, category, description, application date, due date, priority and notes |
| My Deadlines | Search, category, priority and status filters with a deadline list |
| Deadline Details | Deadline summary, status, priority, notes and document checklist |
| Explore Government Services | Grouped sample service guidance and official portal links |
| Calendar | Monthly calendar with deadline indicators and selected-date details |
| Document Checklist | Document entry, submitted-state checkbox and delete actions |
| Profile | Profile name, deadline notification setting, theme selection and logout |

### Screenshots

No application screenshot files were found in the project at documentation time. The repository contains app icon and web favicon assets, but no captured application UI screenshots under an asset or screenshots directory.

If screenshots are captured later, they can be placed in `assets/screenshots/` and linked with:

```markdown
![Duevia Dashboard](assets/screenshots/dashboard.png)
```

## Technical Architecture

Duevia follows a lightweight Flutter architecture organized by UI, models, data, repositories, services and widgets.

```mermaid
flowchart TB
    U[User] --> UI[Flutter UI<br/>Screens and Navigation]
    UI --> BL[Application Logic<br/>Forms, Filters, Status and Actions]
    BL --> RM[Deadline Repository]
    RM --> DB[(SQLite Database)]
    BL --> SF[SharedPreferences]
    BL --> NS[Notification Service]
    NS --> AN[Android Local Notifications]
    UI --> WC[Reusable Dashboard Widgets]
    BL --> GS[Government Service Catalog]
    GS --> WP[Official Government Website Links]
```

| Layer | Actual Responsibility |
|---|---|
| UI layer | Screens and navigation in `lib/main.dart`, including splash, onboarding, authentication UI, dashboard, deadlines, calendar, explore and profile |
| Reusable widgets | Dashboard progress, donut and category visualizations in `lib/widgets/dashboard_charts.dart` |
| Models | Deadline, document, dashboard statistics and government-service data structures |
| Data layer | Static government-service catalog in `lib/data/government_services.dart` |
| Persistence repository | SQLite CRUD, document CRUD, database upgrades and change notifications |
| Preference storage | Profile name, theme and notification preferences through `SharedPreferences` |
| Notification service | Android notification initialization, permission requests, scheduling and cancellation |
| External navigation | Opening official government portal links through `url_launcher` |

### Database Design

The SQLite database is named `duevia.db`.

```text
deadlines
+----------------+---------------------------+
| id             | INTEGER PRIMARY KEY      |
| title          | TEXT NOT NULL            |
| category       | TEXT NOT NULL            |
| due_date       | TEXT NOT NULL            |
| application_date | TEXT                   |
| description    | TEXT                     |
| priority       | TEXT NOT NULL            |
| notes          | TEXT                     |
| completed      | INTEGER NOT NULL         |
+----------------+---------------------------+

deadline_documents
+----------------+---------------------------+
| id             | INTEGER PRIMARY KEY      |
| deadline_id    | INTEGER NOT NULL         |
| name           | TEXT NOT NULL            |
| submitted      | INTEGER NOT NULL         |
+----------------+---------------------------+
```

The repository creates `deadline_documents` with a foreign key to `deadlines(id)` and deletes linked documents when a deadline is removed.

## Technical Flow

### 1. Application Login Flow

```mermaid
flowchart TD
    A[Launch app] --> B[Splash screen for 2.2 seconds]
    B --> C[Onboarding]
    C --> D[Login or registration screen]
    D --> E{Are form fields valid?}
    E -->|No| F[Show validation message]
    F --> D
    E -->|Yes| G[Open home dashboard]
    G --> H[Load deadlines from SQLite]
    H --> I[Calculate dashboard summaries]
```

### 2. Add Deadline Flow

```mermaid
sequenceDiagram
    participant U as User
    participant F as Add Deadline Screen
    participant R as DeadlineRepository
    participant DB as SQLite
    participant N as Notification Service

    U->>F: Enter deadline details
    F->>F: Validate required fields and date order
    F->>R: create(deadline)
    R->>DB: Insert deadline row
    DB-->>R: Return generated ID
    R-->>F: Saved deadline
    F->>N: scheduleDeadline(savedDeadline)
    N-->>F: Schedule 7, 3 and 1 day reminders
    F-->>U: Update dashboard and deadline list
```

### 3. Deadline Status Calculation

```mermaid
flowchart TD
    A[Deadline record] --> B{completed == true?}
    B -->|Yes| C[Completed]
    B -->|No| D[Compare due date with today's date]
    D --> E{Due date before today?}
    E -->|Yes| F[Overdue]
    E -->|No| G{Difference is 7 days or less?}
    G -->|Yes| H[Due Soon]
    G -->|No| I[Upcoming]
```

### 4. Notification Flow

```mermaid
flowchart TD
    A[Deadline saved or app resumed] --> B[Notification service initializes]
    B --> C{Android notification permission available?}
    C -->|No| D[Continue app without scheduling]
    C -->|Yes| E[Cancel old reminders for this deadline]
    E --> F[Create 7, 3 and 1 day reminder dates at 9:00 AM]
    F --> G{Reminder date is after now and deadline is incomplete?}
    G -->|Yes| H[Schedule exact Android local notification]
    G -->|No| I[Skip reminder]
```

### 5. Dashboard Summary Flow

```mermaid
flowchart LR
    A[Load deadline rows from SQLite] --> B[Build Deadline objects]
    B --> C[DeadlineDashboardStats.fromDeadlines]
    C --> D[Status counts]
    C --> E[Completion percentage]
    C --> F[Category counts]
    D --> G[Summary cards]
    E --> H[Progress and donut widgets]
    F --> I[Category bar chart]
    B --> J[Sort all deadlines by due date]
    J --> K[Render complete home deadline list]
```

## Technologies Used

| Technology | Use in Duevia |
|---|---|
| Flutter | Cross-platform UI framework for the Android application |
| Dart | Application and UI implementation language |
| Material 3 | Theming and modern Android UI components |
| SQLite | Local deadline and document database (`sqflite`) |
| SharedPreferences | Local profile, theme and notification preference storage |
| `flutter_local_notifications` | Local Android deadline notification handling |
| `timezone` | Converting reminder dates to timezone-aware schedules |
| `url_launcher` | Opening official government websites |
| Android SDK | Android build, permissions and notification integration |
| Android Gradle Plugin | Android package and release build configuration |
| Kotlin/Gradle | Android application configuration and build scripts |
| Core library desugaring | Android Java library compatibility required by the notification stack |
| `sqflite_common_ffi` | SQLite FFI support for tests |
| Flutter Test | Unit and widget test runner |
| Mermaid | README architecture and technical flow diagrams |

## Project Folder Structure

```text
MobileAppMock/
├── README.md
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── data/
│   │   └── government_services.dart
│   ├── models/
│   │   ├── deadline.dart
│   │   ├── deadline_document.dart
│   │   ├── deadline_stats.dart
│   │   └── government_service.dart
│   ├── repositories/
│   │   └── deadline_repository.dart
│   ├── services/
│   │   └── deadline_notification_service.dart
│   └── widgets/
│       └── dashboard_charts.dart
├── test/
│   └── widget_test.dart
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       ├── kotlin/
│   │       └── res/
│   ├── build.gradle.kts
│   ├── gradle.properties
│   ├── settings.gradle.kts
│   └── gradlew.bat
├── web/
│   ├── index.html
│   └── icons/
├── windows/
├── apk/
└── build/
```

## Installation and Setup

### Prerequisites

Install and configure:

1. **Flutter SDK** compatible with the project Dart SDK constraint.
2. **Android Studio** with the Android SDK.
3. **Android SDK Platform** and Android SDK Build-Tools.
4. **Android SDK Command-line Tools**.
5. A physical Android device with USB debugging enabled or an Android emulator.

Verify the development environment:

```sh
flutter doctor
flutter --version
```

Resolve any Flutter or Android toolchain issues reported by `flutter doctor` before running the application.

### Clone the Repository

```sh
git clone https://github.com/suwethak30/MobileAppMock.git
cd MobileAppMock
```

### Install Dependencies

```sh
flutter pub get
```

The Android Gradle configuration uses Java 17 compatibility and core library desugaring. Android Studio should use a compatible JDK for Gradle builds.

## How to Run the Application

From the repository root:

```sh
flutter pub get
flutter devices
flutter run
```

To select a specific Android device or emulator:

```sh
flutter run -d <device-id>
```

For a release-mode device build:

```sh
flutter run --release
```

## APK Build and Installation

### Generate the Release APK

From the repository root:

```sh
flutter clean
flutter pub get
flutter build apk --release
```

The standard release APK output location is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The APK is named `app-release.apk`.

### Release Signing

The Android Gradle configuration:

- uses `key.properties` for a release signing key when `android/key.properties` exists;
- otherwise falls back to the Android debug signing configuration.

For a distributable release, create and configure a production keystore and `key.properties` without committing secrets or keystore passwords.

### Install on an Android Phone

1. Connect the phone in file-transfer mode or copy `app-release.apk` to the device.
2. Open a file manager and select `app-release.apk`.
3. Approve installing from that source if Android asks for permission.
4. Select **Install**.
5. Open Duevia.
6. Allow notification permission when requested to enable local deadline reminders.

Alternatively, install from a connected device:

```sh
adb install build/app/outputs/flutter-apk/app-release.apk
```

Replace an existing development installation if needed:

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Testing and Validation

The project contains unit and widget tests in `test/widget_test.dart`.

### Verified Test Result

The complete test suite was executed and verified with:

```sh
flutter test test/widget_test.dart
```

**Result:** All **24 tests passed**.

The suite validates repository CRUD behavior, UI rendering, theme configuration, login navigation, profile persistence, dashboard statistics, deadline status calculations, notification offsets and past/completed reminder behavior, official HTTPS service catalog entries, search and sorting, document checklists, calendar behavior and edit/delete flows.

### Additional Commands

```sh
flutter analyze
flutter test
```

These commands can be used for static analysis and the complete test suite.

## Future Enhancements

The following items are proposed improvements and are **not currently implemented**:

- Integration with verified government-service APIs and live deadline feeds.
- Server-based authentication and secure user accounts.
- Cloud backup and synchronization across devices.
- Multilingual support for major Indian languages.
- Custom reminder schedules and multiple notification times.
- Government-portal application status integration.
- Document upload, image capture and secure document storage.
- Data export and PDF deadline reports.
- Department and location-specific government service catalogs.
- Offline synchronization and conflict handling.
- Accessibility improvements and automated UI testing for more device sizes.
- Production keystore management and Play Store publishing automation.

## Project Benefits

- Keeps multiple government deadlines in a single application.
- Shows approaching and overdue deadlines through automatic status labels.
- Helps users track completion and application progress.
- Provides a document checklist for deadline-specific requirements.
- Offers a clear dashboard summary for quick review.
- Supports due-date reminders on Android.
- Reduces reliance on scattered notes and separate browser tabs.
- Works with local SQLite storage without requiring a live backend for the core deadline feature.

## Conclusion

Duevia is a practical Flutter-and-SQLite government deadline management application for Android. It centralizes deadline records, status tracking, application details, document checklists, calendar viewing and local reminders in a single Material 3 interface.

The implementation includes real local persistence and notification handling, but login/registration and government-service data remain demo or catalog functionality rather than connected official authentication or API systems. This scope makes the application suitable for an academic final-year project while providing a clear foundation for future government-service integrations.

---

<div align="center">

**DUEVIA — Never Miss a Government Deadline**

[View the GitHub Repository](https://github.com/suwethak30/MobileAppMock)

</div>
