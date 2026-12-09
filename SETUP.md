# Sony Camera Viewer — Setup & Run Instructions (Windows)

You have 0 Flutter experience, so here is a step-by-step guide. All the Dart code is already written for you — you just need to install the toolchain and run it.

## What you'll get
- **Android:** Full support — build and install the APK on your Android phone.
- **iPhone (iOS):** The code is written for iOS too, but **building iOS apps requires a Mac with Xcode** (Apple's restriction, not ours). On Windows you can only build Android. To put this on your wife's iPhone, you'd need access to a Mac to compile and sign it, or use a CI service like Codemagic.

---

## Step 1: Install the Flutter SDK

1. Download the Flutter SDK for Windows:
   https://docs.flutter.dev/get-started/install/windows

2. Extract the zip to a folder like `C:\flutter` (avoid spaces in the path).

3. Add Flutter to your PATH:
   - Open **Start → search "env" → "Edit the system environment variables"**
   - Click **Environment Variables**
   - Under **User variables**, find `Path`, click **Edit → New**
   - Add: `C:\flutter\bin` (adjust if you extracted elsewhere)
   - Click OK on all dialogs

4. Open a **new PowerShell window** and run:
   ```powershell
   flutter --version
   ```
   You should see the Flutter version. If not, restart your terminal.

5. Run Flutter Doctor to check what's missing:
   ```powershell
   flutter doctor
   ```
   It will report missing pieces (Android Studio, Java, etc.). We'll fix those next.

---

## Step 2: Install Android Studio + Android SDK + Java

1. Download and install **Android Studio**:
   https://developer.android.com/studio

2. During install, make sure to install:
   - Android SDK
   - Android SDK Command-line Tools
   - Android SDK Build-Tools
   - Android Emulator (optional — you can use your physical phone instead)

3. Install **Java JDK 17 or 21** if Flutter Doctor says it's missing:
   https://adoptium.net/

4. In Android Studio, go to **Tools → SDK Manager → SDK Tools** tab, and check:
   - Android SDK Command-line Tools (latest)
   - Android SDK Build-Tools
   - Click Apply to install.

5. Run `flutter doctor` again. The Android section should show no more issues (or just warnings about Chrome/Visual Studio, which you can ignore).

---

## Step 3: Create the Flutter project

1. Decide where to put the project, e.g. `C:\Users\Ariel\Documents\sony_camera_viewer`

2. Open PowerShell in that folder and run:
   ```powershell
   flutter create sony_camera_viewer
   cd sony_camera_viewer
   ```

   This generates all the Android/iOS boilerplate (Gradle files, Xcode project, etc.) that would be painful to write by hand.

3. **Replace the generated files with mine:**

   Delete the generated `lib/` folder contents and copy in my files:
   - `lib/main.dart`
   - `lib/models/photo.dart`
   - `lib/services/sony_camera_service.dart`
   - `lib/screens/connect_screen.dart`
   - `lib/screens/home_screen.dart`
   - `lib/screens/photo_viewer_screen.dart`

   Replace `pubspec.yaml` with mine.

   Replace platform config:
   - `android/app/src/main/AndroidManifest.xml` ← mine
   - `android/app/src/main/res/xml/network_security_config.xml` ← mine (create the `res/xml/` folder if needed)
   - `ios/Runner/Info.plist` ← mine (iOS only, needed when building on a Mac)

4. Get dependencies:
   ```powershell
   flutter pub get
   ```

---

## Step 4: Connect your Android phone and run

1. On your Android phone:
   - Go to **Settings → About Phone** and tap **Build Number** 7 times to enable Developer Options.
   - Go to **Settings → Developer Options** and turn on **USB Debugging**.

2. Plug your phone into your PC via USB. Allow the debugging prompt on the phone.

3. In PowerShell, verify the phone is detected:
   ```powershell
   flutter devices
   ```
   You should see your Android device listed.

4. Run the app:
   ```powershell
   flutter run
   ```

   Flutter will build and install the app on your phone. Use **hot reload** (`r` in the terminal) to see code changes instantly.

---

## Step 5: Using the app with your Sony a6000

1. Turn on the camera.
2. On the camera: **Menu → Wi-Fi → Send to Smartphone** (this creates the camera's Wi-Fi hotspot).
3. On your phone: open **Settings → Wi-Fi** and join the camera's network (SSID looks like `DIRECT-XXXX:ILCE-6000`).
4. Open the app and tap **Check Camera**.
5. Once connected, you'll see a grid of JPEG thumbnails. Tap one to view full-screen.
6. Tap **Save JPEG** to save to your phone's Photos gallery.
7. Tap **Download RAW** (only on RAW-capable photos) to save the `.arw` file to your Downloads folder.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `flutter` not recognized | Add `C:\flutter\bin` to your PATH and restart PowerShell |
| `flutter doctor` shows Android issues | Install Android Studio SDK components; run `flutter doctor --android-licenses` |
| Camera not found | Make sure phone is on the camera's Wi-Fi (not your home Wi-Fi). Camera IP is `192.168.122.1`. |
| Download fails / 403 | Make sure camera is in playback mode and you tapped "Check Camera" (this does auth). |
| Save to gallery denied | Grant Photos permission when prompted. |
| iOS build | Not possible on Windows. Needs macOS + Xcode. |

---

## Files I wrote for you

```
lib/main.dart                  # App entry + routing
lib/models/photo.dart          # Photo data model
lib/services/sony_camera_service.dart  # Sony HTTP API client (auth, list, download)
lib/screens/connect_screen.dart  # Wi-Fi connect instruction screen
lib/screens/home_screen.dart     # Photo thumbnail grid
lib/screens/photo_viewer_screen.dart # Fullscreen viewer + save/download
pubspec.yaml                   # Dependencies
android/app/src/main/AndroidManifest.xml
android/app/src/main/res/xml/network_security_config.xml
ios/Runner/Info.plist          # iOS permissions (Mac build only)
```

If you get stuck at any step, paste the error message here and I'll help you fix it.
