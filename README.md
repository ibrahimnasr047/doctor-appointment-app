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

<img width="1905" height="874" alt="signin in" src="https://github.com/user-attachments/assets/208c2ef8-0f80-4d31-8548-be6c52dbce6e" />



### 2) Verify OTP
- Enter 6-digit code
- Verify  

<img width="1896" height="923" alt="otp" src="https://github.com/user-attachments/assets/b6f0a16e-9564-4f3d-975f-257da4292a65" />


### 3) Home – Upcoming
- See upcoming appointments
- Complete, reschedule, or cancel  

<img width="1864" height="857" alt="home screen" src="https://github.com/user-attachments/assets/2cb8fc22-df84-444b-a3fe-059f6426f397" />


### 4) Home – Missed
- Auto when `now > start` and status in pending or approved
- Read-only  

<img width="1855" height="831" alt="missed screen" src="https://github.com/user-attachments/assets/f8ef9c99-e64b-42ed-96e4-8122c557523b" />


### 5) Home – Completed
- Completed history  

<img width="1845" height="841" alt="completed screen" src="https://github.com/user-attachments/assets/cbdc0769-904b-4e48-a6bb-aea8d53920ce" />


### 6) Add Appointment
- Pick doctor
- Pick date and time
- Create  

<img width="1856" height="874" alt="add appointment" src="https://github.com/user-attachments/assets/da2b7b7f-0aad-4b67-acac-627b6c6468d1" />


### 7) Appointment Details
- View status and time
- Reschedule or cancel  

<img width="920" height="827" alt="appointment details" src="https://github.com/user-attachments/assets/f7170fa5-eaef-412d-a485-dde569a5f209" />


### 8) Reschedule
- Pick any free future slot
- No double-booking  

<img width="581" height="402" alt="reschedule" src="https://github.com/user-attachments/assets/6ee29bac-4d57-4d63-8bba-c28fe337c91e" />


### 9) Doctors List
- Browse doctors with photos from assets
- Tap for availability  

<img width="888" height="781" alt="doctors list" src="https://github.com/user-attachments/assets/e1539047-d2e0-4ecc-857f-39fcc5d67eb0" />


### 10) Filters
- Filter by specialty and availability
- Search by name  


<img width="883" height="806" alt="FILTERS" src="https://github.com/user-attachments/assets/9f9fb72e-0012-453f-805b-d2193f77391f" />



## Data rules

- No double-booking: reject when doctor has another appointment at same start time with status in pending or approved.
- No past bookings: disallow selecting past date and time.
- Reschedule: keep original `createdAt`.
- Missed: when `now > start` and status in pending or approved, classify under Missed.

## Troubleshooting

- Cannot load asset: confirm `assets/images/` in `pubspec.yaml` and file names match exactly.
- NDK mismatch: set `ndkVersion = "27.0.12077973"` in `android/app/build.gradle.kts`.
- Notifications on Android 13+: grant notification permission from system prompt.
