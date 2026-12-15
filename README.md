# ToneVault

## Project Members

Owen Wolfe

## Android installation for CSCI 567

Download `ToneVault.apk` from the root of the final submission repository and open it on an Android device. If Android prompts you to allow installs from the app you used to open the APK, allow the install. With an Android emulator or USB-connected device, you can also run `adb install -r ToneVault.apk` from the repository root.

Open ToneVault with an internet connection and create an account using **Sign Up**. The included Firebase configuration connects to the ToneVault backend. The library starts with eight starter tones. To try the main workflow, open a starter tone, select **Use as Template**, change its name, and save the copy. The original stays in the library and the copy appears under **Custom tones**.

## Run from source

Install the Flutter SDK with Dart 3.13.3 or newer and add Flutter's `bin` directory to your PATH. Clone the repository and install its dependencies. [Flutter installation](https://docs.flutter.dev/install/manual)

```sh
git clone https://github.com/owenwolfe/ToneVault.git
cd ToneVault
flutter --version
flutter pub get
```

### Android

Install the Android SDK through Android Studio. Start an emulator from **Tools → Device Manager**, or connect an Android phone with USB debugging enabled and accept the authorization prompt on the phone. [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup)

```sh
flutter doctor -v
flutter devices
flutter run -d emulator-5554
```

Replace `emulator-5554` with the Android device ID shown by `flutter devices`. If Flutter reports missing Android licenses, run `flutter doctor --android-licenses`, accept them, then check `flutter doctor -v` again. If no Android device appears, wait for the emulator to finish booting or check the phone's USB debugging connection, then rerun `flutter devices`.

Once ToneVault opens, sign up and try the starter-tone workflow above. While `flutter run` is active, press `r` in the terminal to hot reload or `q` to quit.

### Chrome preview

Install Chrome, then run this from the same project directory to try sign-in and the tone library. Use Android to test taking photos and recording or attaching audio. [Flutter web setup](https://docs.flutter.dev/platform-integration/web/setup)

```sh
flutter run -d chrome
```

### Build a fresh APK

With the Flutter SDK and Android toolchain set up, run these commands from the repository root.

```sh
flutter clean
flutter pub get
flutter build apk
cp build/app/outputs/flutter-apk/app-release.apk ToneVault.apk
```

Commit the resulting `ToneVault.apk` at the repository root so it can be downloaded from the final submission branch.

## Project Description

ToneVault is a mobile application for electric guitar players to save, organize, and recreate guitar tones. Guitarists often adjust many different settings across their guitars, amplifiers, and pedals to create a particular tone, but it can be difficult to remember the exact settings later. ToneVault will provide a common place for users to record these configurations and quickly find them again.

Users will be able to create saved tones containing information such as:

* Tone name
* Song or artist associated with the tone
* Guitar and pickup used
* Amplifier settings
* Pedal settings
* Additional notes
* Audio recording of the tone

Users may also use ToneVault to save files for digital presets such as THR and Katana models.

Users will be able to organize, search, and filter their saved tones. When viewing a tone, users can play back its audio recording and use a guided recreation view that displays the saved amp and pedal settings to help recreate the tone.

### Backend and Internet Connectivity

ToneVault will use Firebase as its backend. User accounts will be handled through Firebase Authentication, while tone information will be stored using Cloud Firestore. Users will send and receive data from the backend when creating, editing, deleting, and viewing their saved tones. Each tone will be associated with the user who created it.

Audio recordings, photos, and preset files will be stored online and associated with the corresponding saved tone and user.

### Camera and Microphone Integration

ToneVault will use the device's camera and microphone. Users will be able to take photos of their amplifier, pedalboard, or individual pedals to record knob positions and other settings that may be difficult to describe with only text. Users will also be able to record a short audio sample of their guitar tone to use as a reference when recreating it later.

These photos and recordings will be stored online and associated with the corresponding saved tone and user. This will allow users to use their recorded settings, photos, and audio when trying to recreate a guitar tone.

## Project Implementation Details

ToneVault will be developed as an Android application using Flutter and Dart. Firebase will provide the internet-based services used by the application.

Firebase Authentication will be used to create and manage user accounts. Cloud Firestore will store information about each saved tone. Firebase Storage will be used for larger files such as photos, audio recordings, and digital preset files.

The main Firestore collection will be a `tones` collection. Each tone document will contain fields such as:

* `userId`
* `name`
* `artist`
* `song`
* `guitar`
* `pickup`
* `ampSettings`
* `pedalSettings`
* `notes`
* `category`
* `photoUrl`
* `audioUrl`
* `presetUrl`

The `userId` field will associate each saved tone with the user who created it. URLs stored in the tone document will connect the tone with files stored using Firebase Storage.

## User Interface

ToneVault will contain several views that allow the user to interact with their saved tones.

### Login / Sign Up

Allows users to create an account or log into an existing account.

### Tone Library

Displays the user's saved tones and allows them to search and filter their collection. Users can select an existing tone or create a new one.

New and existing accounts receive eight starter tones the first time they open the library with a connection. Each preset includes guitar and pickup recommendations, amp and pedal settings, and playing notes. Use the filter menu in the library or search to show all tones, starter tones, or custom tones. A deleted starter tone stays deleted.

### Create / Edit Tone

Allows the user to enter information about a tone, including the guitar, amplifier, pedals, and other settings. Users can also take photos and record an audio sample from this view.

### Tone Details

Displays all saved information for a tone, including settings, photos, notes, and audio playback.

Choose **Use as Template** on any tone to open a prefilled Create Tone form. Adjust the settings for your equipment and save a separate custom tone. You can attach a new photo or recording to the copy. The source tone keeps its own media.

### Tone Recreation

Provides a simplified view of the saved amplifier and pedal settings that the user can reference while recreating the tone.

### Search and Filter

Allows users to search for tones and filter their library using information such as artist, song, guitar, or category.

## Project Deliverables

### Expected Deliverables

The expected deliverables represent the features required for the minimum viable version of ToneVault.

* Flutter Android application
* User registration and login using Firebase Authentication
* Create, edit, view, and delete saved tones
* Store and retrieve tone information using Cloud Firestore
* Tone library displaying saved tones
* Camera integration for taking equipment photos
* Audio recording and playback
* Firebase Storage for photos and recordings
* Search and filter saved tones
* Tone recreation view

### Stretch Goals

If the expected functionality is completed, additional features may include:

* Uploading and downloading digital amplifier preset files
* Sharing tones with other ToneVault users
* More advanced tone categories and organization
* Improved visual controls for displaying amplifier and pedal settings

## Optional Firebase setup for your own backend

The submitted app uses the Firebase configuration included in this repository. Follow these steps if you want to build against your own Firebase project.

1. Create or select a project in the [Firebase Console](https://console.firebase.google.com/). Under **Authentication → Sign-in method**, enable **Email/Password**.
2. Under **Firestore Database**, create the default database in **Production mode**. Open the **Rules** tab, paste the contents of [firestore.rules](firestore.rules), and click **Publish**. For an existing project with other collections, merge the rules for `/tones/{toneId}` and `/starterToneLibraries/{userId}` into its existing rules. Keep both collections restricted to the owning account. Starter tone initialization requires the updated rules.
3. Install the [Firebase CLI](https://firebase.google.com/docs/cli) if needed. From the repository root, sign in and run the FlutterFire setup. Select your Firebase project and each platform you plan to run. Select **iOS** for an iPhone simulator and **Android** for an Android emulator. Both the iOS bundle identifier and Android application ID are `com.example.tonevault`.

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure
   ```

   On macOS, if FlutterFire reports `cannot load such file -- xcodeproj`, install the gem with `gem install --user-install xcodeproj --no-document`. If Apple's system Ruby fails to build a dependency and you have Homebrew Ruby 3.4, run `export PATH="/opt/homebrew/opt/ruby@3.4/bin:$PATH"` before installing the gem and rerunning FlutterFire.

   Allow FlutterFire to replace `lib/firebase_options.dart` with the generated project settings. If you already configured Android, select both Android and iOS to keep both platforms in the generated file. See the [FlutterFire setup guide](https://firebase.google.com/docs/flutter/setup) to configure additional platforms.
4. To test photo and audio uploads with your own backend, create the default Cloud Storage bucket and publish [storage.rules](storage.rules). If you create the bucket after configuring FlutterFire, rerun the configuration command so the generated options include the bucket. [Cloud Storage setup](https://firebase.google.com/docs/storage/flutter/start)
5. Follow the [run-from-source instructions](#run-from-source) to launch the app with your new Firebase configuration.
