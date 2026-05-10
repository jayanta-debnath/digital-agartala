# Digital Agartala
All your daily needs, delivered.

## Apps

| App | Description |
|-----|-------------|
| `digital_agartala` | Digital Agartala - the main app for buyers |
| `digital_agartala_admin` | Digital Agartala Admin - the app for management team|

## Tech Stack

### Frontend
- Flutter / Dart
- Material UI
- Responsive layouts
- Barcode scanning

### Backend & Cloud
- Firebase 
    - Authentication
    - Remote Config
    - Hosting
    - Realtime Database

### Platforms
- Android
- Web

### AI

### Embedded

## Setup

### Pre-requisites
- Flutter SDK (3.6.0 or higher)
- Python 3.x (for scripts)
- Firebase account with configured project
- Firebase CLI (`firebase`)
- FlutterFire CLI (`flutterfire`)


### 1. Clone and Setup the Repository
```bash
git clone https://codeberg.org/digitalagartala/digitalagartala.git
```

**Add the secrets:**
`google-services.json` in each app's `android/app/` folder

**Configure Android signing (release builds)**
Create `key.properties` in each app's `android/` folder:

`<app>/android/key.properties`

```
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=your_key_alias
storeFile=path/to/your/keystore.jks
```

**hint:** Make sure `key.properties` is excluded from git via `.gitignore`.

**Make sure to generate firebase_options.dart using command line tool.**

```
dart pub global activate flutterfire_cli
export PATH="$PATH":"$HOME/.pub-cache/bin"
flutterfire configure
```

--- DO NOT READ FURTHER
2. `garuda-1ba07-firebase-adminsdk-fbsvc-c07e3d6e0a.json` in root folder 

Generate Firebase Dart config files (not committed to git):

```bash
# Install CLI tools once (if not already installed)
sudo npm install -g firebase-tools
dart pub global activate flutterfire_cli

# Garuda
cd vkhgaruda
flutterfire configure --project=garuda-1ba07 --platforms=android,web --out=lib/firebase_options.dart

# SangeetSeva
cd ../vkhsangeetseva
flutterfire configure --project=garuda-1ba07 --platforms=android,web --out=lib/firebase_options.dart
```

If `flutterfire` is not found, ensure Dart pub global binaries are in your PATH.


### 3. Install Dependencies

```bash
cd vkhgaruda && flutter pub get && cd ..
cd vkhsangeetseva && flutter pub get
```

## Run and Build

### Local development

```bash
# Garuda
cd vkhgaruda
flutter run

# SangeetSeva
cd ../vkhsangeetseva
flutter run
```

### Web builds

```bash
# Garuda
cd vkhgaruda
flutter build web

# SangeetSeva
cd ../vkhsangeetseva
flutter build web
```

### Android APK (release)

```bash
# Garuda
cd vkhgaruda
flutter build apk --release

# SangeetSeva
cd ../vkhsangeetseva
flutter build apk --release
```

APK output path:

`build/app/outputs/flutter-apk/app-release.apk`

## Production Release (Using Release Script)

```bash
# From the root directory
python 02_release.py
```

When prompted:
- Enter `1` for Release build
- Enter `2` for Test build

The release script will:
1. ✓ Update changelog from git commits
2. ✓ Build web and Android versions
3. ✓ Deploy to Firebase Hosting (if configured)

## Security Notes

### Protected Files (Never Commit These):
- ✓ `key.properties` (contains signing keys)
- ✓ `.timetracker` (personal time tracking data)

These files are automatically ignored by `.gitignore`

## Firebase Security Checklist

Before going public, ensure:
- [ ] Firebase Realtime Database Rules are configured (not in public read/write mode)
- [ ] Firebase Storage Rules are configured
- [ ] Firebase Authentication is properly set up
- [ ] API keys are restricted in Google Cloud Console
- [ ] Add your website domain to allowed domains
- [ ] Add your Android app SHA-1 fingerprint
- [ ] Enable Firebase App Check for web and mobile
- [ ] Review all Firebase project IAM permissions

## License

See [LICENSE](LICENSE) file for details.

---

## Screenshots

<table><tr><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_203917.jpg" alt="Screen 1" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_203956.jpg" alt="Screen 2" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204048.jpg" alt="Screen 3" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204121.jpg" alt="Screen 4" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204203.jpg" alt="Screen 5" width="280" height="560"/>
</td></tr><tr><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204232.jpg" alt="Screen 6" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204341.jpg" alt="Screen 7" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204415.jpg" alt="Screen 8" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204443.jpg" alt="Screen 9" width="280" height="560"/>
</td><td style="border: 0; padding: 5px;">
<img src="screenshots/Screenshot_20260403_204457.jpg" alt="Screen 10" width="280" height="560"/>
</td></tr></table>

