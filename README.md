# Expiry Minder App

Flutter application for Expiry Minder.

## Setup

1.  **Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Configuration**:
    Update `lib/services/auth_service.dart` if your backend URL differs from `http://10.0.2.2:3000` (default for Android Emulator).

3.  **Run**:
    ```bash
    flutter run
    ```

## Features implemented

- Login / Signup screens.
- Dashboard with Tabs (Due Soon, Active, Expired).
- Upload Flow (Camera/Gallery/File Picker) -> Backend Analysis -> Confirm Details.
- Settings Screen.
