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

![signin](docs/screenshots/signin.png)

### 2) Verify OTP
- Enter 6-digit code
- Verify  

![otp](docs/screenshots/otp.png)

### 3) Home – Upcoming
- See upcoming appointments
- Complete, reschedule, or cancel  

![home_upcoming](docs/screenshots/home_upcoming.png)

### 4) Home – Missed
- Auto when `now > start` and status in pending or approved
- Read-only  

![home_missed](docs/screenshots/home_missed.png)

### 5) Home – Completed
- Completed history  

![home_completed](docs/screenshots/home_completed.png)

### 6) Add Appointment
- Pick doctor
- Pick date and time
- Create  

![add_appointment](docs/screenshots/add_appointment.png)

### 7) Appointment Details
- View status and time
- Reschedule or cancel  

![appointment_details](docs/screenshots/appointment_details.png)

### 8) Reschedule
- Pick any free future slot
- No double-booking  

![reschedule](docs/screenshots/reschedule.png)

### 9) Doctors List
- Browse doctors with photos from assets
- Tap for availability  

![doctors_list](docs/screenshots/doctors_list.png)

### 10) Filters
- Filter by specialty and availability
- Search by name  

![doctor_filters](docs/screenshots/doctor_filters.png)

### 11) Notifications
- Schedule on create or update
- Cancel on complete or delete  

![notification](docs/screenshots/notification.png)

## Data rules

- No double-booking: reject when doctor has another appointment at same start time with status in pending or approved.
- No past bookings: disallow selecting past date and time.
- Reschedule: keep original `createdAt`.
- Missed: when `now > start` and status in pending or approved, classify under Missed.

## Troubleshooting

- Cannot load asset: confirm `assets/images/` in `pubspec.yaml` and file names match exactly.
- NDK mismatch: set `ndkVersion = "27.0.12077973"` in `android/app/build.gradle.kts`.
- Notifications on Android 13+: grant notification permission from system prompt.