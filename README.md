# SEU Hostel - Hostel Management System (Flutter + Firebase)

Data is stored in **Cloud Firestore**, so the Android APK and the web app share one live database.

## Setup
1. console.firebase.google.com > Add project (stay on the free Spark plan).
2. Build > Firestore Database > Create database > any location (Singapore/Mumbai is closest) > start in test mode.
3. Firestore > Rules tab > paste the contents of `firestore.rules` > Publish.
4. Project settings > General > Your apps:
   - Add a **Web** app, copy the config values.
   - Add an **Android** app with package name `com.example.hostel_management`, download `google-services.json`.
5. Open `lib/firebase_config.dart` and paste the values.
6. Commit + push. GitHub Actions builds the APK; rebuild/redeploy the web app the same way as before.

The first launch fills the database with demo data automatically.

Demo logins: admin/admin123, warden/warden123, guard/guard123, student 2024100000196/student123
