import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Paste your own values from the Firebase console (see README.md).
// Web app:     Project settings > General > Your apps > Web app > SDK setup and configuration
// Android app: Project settings > General > Your apps > Android app (or google-services.json)

const _web = FirebaseOptions(
  apiKey: 'AIzaSyBbqBJXqfz9Qpi1Uey-wQp8hKR-fN4PMxY',
  appId: '1:95135457024:web:c418fca26e32a86b84dde5',
  messagingSenderId: '95135457024',
  projectId: 'seu-hostel-7c93d',
  authDomain: 'seu-hostel-7c93d.firebaseapp.com',
  storageBucket: 'seu-hostel-7c93d.firebasestorage.app',
);

const _android = FirebaseOptions(
  apiKey: 'AIzaSyBwQwkA1f7LG8892h5sKzpRBAtcIFyjdjU', // google-services.json > current_key
  appId: '1:95135457024:android:a01f3b1b148f268d84dde5', // google-services.json > mobilesdk_app_id (1:1234567890:android:abcdef)
  messagingSenderId: '95135457024', // google-services.json > project_number
  projectId: 'seu-hostel-7c93d',
  storageBucket: 'seu-hostel-7c93d.firebasestorage.app',
);

FirebaseOptions get firebaseOptions => kIsWeb ? _web : _android;
