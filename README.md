# QR Car ID — Flutter starter

This is a first Android UI prototype for QR Car ID.

## What works
- Arabic RTL interface.
- Enter owner and vehicle details.
- Explicit consent before embedding the phone number in the QR.
- Generate a QR code containing a vCard contact record.

## Important limitation
This first prototype creates a contact QR, not a hosted vehicle profile webpage.
To make scanning open a webpage with Call and Message buttons, the next version needs:
1. A hosted backend and database (for example Firebase).
2. A unique public URL per vehicle.
3. A public profile page that only shows fields the owner has chosen to publish.
4. A way for the owner to disable or rotate the QR link.

The phone number is personal information. Keep the consent checkbox and allow the owner to hide or change the number later.

## Run
1. Install Flutter SDK and Android Studio.
2. Create a Flutter project, or use these files as its starter.
3. Replace `pubspec.yaml` and `lib/main.dart` with the supplied files.
4. Run `flutter pub get`.
5. Run `flutter run` with an Android device or emulator connected.

To build an APK: `flutter build apk --release`
