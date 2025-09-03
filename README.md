# Patient Appointment App

Simple appointments app with phone login, OTP, doctors list, and tabs for Upcoming, Missed, and Completed.
Local notifications fire before start time and cancel on changes.

## Requirements

- Flutter (stable) with Dart >= 3.8.1
- Android Studio with:
  - Android SDK and platform tools
  - Android NDK 27.0.12077973
  - JDK 17
- iOS (optional):
  - Xcode 15+
  - CocoaPods

## Packages

- provider
- hive, hive_flutter
- uuid
- intl
- flutter_local_notifications
- timezone

## Android config

- `android/app/build.gradle.kts`

```kotlin
android { 
    ndkVersion = "27.0.12077973"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }
}
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
```

## Assets

Add to `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

Put your images in `assets/images` and run:

```bash
flutter pub get
```

## Run

```bash
flutter clean
flutter pub get
flutter run
```

iOS first run:

```bash
cd ios
pod install
cd ..
flutter run
```

## Flows

### 1) Sign In
- Enter phone
- Send OTP  



### 2) Verify OTP
- Enter 6-digit code
- Verify  



### 3) Home – Upcoming
- See upcoming appointments
- Complete, reschedule, or cancel  



### 4) Home – Missed
- Auto when `now > start` and status in pending or approved
- Read-only  



### 5) Home – Completed
- Completed history  



### 6) Add Appointment
- Pick doctor
- Pick date and time
- Create  



### 7) Appointment Details
- View status and time
- Reschedule or cancel  



### 8) Reschedule
- Pick any free future slot
- No double-booking  



### 9) Doctors List
- Browse doctors with photos from assets
- Tap for availability  



### 10) Filters
- Filter by specialty and availability
- Search by name  



### 11) Notifications
- Schedule on create or update
- Cancel on complete or delete  



## Data rules

- No double-booking: reject when doctor has another appointment at same start time with status in pending or approved.
- No past bookings: disallow selecting past date and time.
- Reschedule: keep original `createdAt`.
- Missed: when `now > start` and status in pending or approved, classify under Missed.

## Troubleshooting

- Cannot load asset: confirm `assets/images/` in `pubspec.yaml` and file names match exactly.
- NDK mismatch: set `ndkVersion = "27.0.12077973"` in `android/app/build.gradle.kts`.
- Notifications on Android 13+: grant notification permission from system prompt.
