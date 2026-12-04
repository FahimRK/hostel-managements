import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

const _web = FirebaseOptions(
  apiKey: 'AIzaSyBbqBJXqfz9Qpi1Uey-wQp8hKR-fN4PMxY',
  appId: '1:95135457024:web:c418fca26e32a86b84dde5',
  messagingSenderId: '95135457024',
  projectId: 'seu-hostel-7c93d',
  authDomain: 'seu-hostel-7c93d.firebaseapp.com',
  storageBucket: 'seu-hostel-7c93d.firebasestorage.app',
);

const _android = FirebaseOptions(
  apiKey: 'AIzaSyBwQwkA1f7LG8892h5sKzpRBAtcIFyjdjU',
  appId: '1:95135457024:android:a01f3b1b148f268d84dde5',
  messagingSenderId: '95135457024',
  projectId: 'seu-hostel-7c93d',
  storageBucket: 'seu-hostel-7c93d.firebasestorage.app',
);

FirebaseOptions get firebaseOptions => kIsWeb ? _web : _android;
