# ToneVault

## Project Members

Owen Wolfe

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

### Create / Edit Tone

Allows the user to enter information about a tone, including the guitar, amplifier, pedals, and other settings. Users can also take photos and record an audio sample from this view.

### Tone Details

Displays all saved information for a tone, including settings, photos, notes, and audio playback.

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

## Firebase setup for Android and iOS

1. Create or select a project in the [Firebase Console](https://console.firebase.google.com/). Under **Authentication → Sign-in method**, enable **Email/Password**.
2. Under **Firestore Database**, create the default database in **Production mode**. Open the **Rules** tab, paste the contents of [firestore.rules](firestore.rules), and click **Publish**. For an existing project with other collections, merge the `/tones/{toneId}` rule into its existing rules and make sure no broad rule also grants access to tones.
3. Install the [Firebase CLI](https://firebase.google.com/docs/cli) if needed. From the repository root, sign in and run the FlutterFire setup. Select your Firebase project and each platform you plan to run. Select **iOS** for an iPhone simulator and **Android** for an Android emulator. Both the iOS bundle identifier and Android application ID are `com.example.tonevault`.

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure
   ```

   On macOS, if FlutterFire reports `cannot load such file -- xcodeproj`, install the gem with `gem install --user-install xcodeproj --no-document`. If Apple's system Ruby fails to build a dependency and you have Homebrew Ruby 3.4, run `export PATH="/opt/homebrew/opt/ruby@3.4/bin:$PATH"` before installing the gem and rerunning FlutterFire.

   Allow FlutterFire to replace `lib/firebase_options.dart` with the generated project settings. If you already configured Android, select both Android and iOS to keep both platforms in the generated file. See the [FlutterFire setup guide](https://firebase.google.com/docs/flutter/setup) to configure additional platforms.
4. If `flutter run` is still active, press `q` to stop it. Start a fresh run with `flutter run -d "iPhone 16e"` for that simulator, or use `flutter devices` to find another device name or ID. Create an account, save a tone, and fully close and reopen the app to check that the session and tone are restored. Edit the tone, sign out, and create a second account to check that its library is empty. Sign back into the first account and delete the tone.

New accounts start with an empty library. The previous demo only stored tones in memory, so there is no saved local data to import. Firestore stores tones in `tones/{toneId}`. Each query filters by the signed-in user's UID, and the rules enforce ownership for reads, writes, and deletes.

## Progress 5 Android demo

- The checked-in Android configuration points to `tonevault-c1ea6`. Confirm Email/Password and Firestore are enabled in that project. For photo and audio uploads, open **Storage** and provision or verify the configured `tonevault-c1ea6.firebasestorage.app` bucket. Firebase requires the Blaze plan for Cloud Storage access. Once the bucket is available, publish [storage.rules](storage.rules) from the Storage Rules tab or run `firebase deploy --only storage --project tonevault-c1ea6`. Update the FlutterFire configuration if the console reports a different bucket.
- In Android Studio **Device Manager**, create and boot a Pixel AVD with an ARM64 image on Apple Silicon or an x86_64 image on Intel. In the AVD's advanced settings, set **Back Camera** to **VirtualScene** or **Webcam0** and cold boot after changing it. The gallery picker uses Android's system picker. Add a real photo to the emulator before the demo if you plan to use the gallery.
- In the running emulator's **Extended controls → Microphone**, enable **Enable Host Microphone Access**. Grant the emulator microphone access in macOS **Privacy & Security** if prompted, then allow ToneVault to record in Android.
- Run `flutter pub get`, `flutter devices`, and `flutter run -d <emulator-id>` from the repository root. To build a standalone debug APK, run `flutter build apk --debug`.
- Sign in, create a tone with a song and category, and enter settings such as `Gain: 7, Bass: 6, Mid: 4` and `Drive: 3, Level: 8`. Attach a photo and record and preview a short sample when Storage is configured. Save, search by song or category, and open **Recreate Tone** to check off settings. Edit it, close and reopen the app to demonstrate persistence, then delete the demo tone. If the bucket is unavailable, the same workflow works with text fields alone.
