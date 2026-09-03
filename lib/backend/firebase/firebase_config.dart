import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyBfQcsH3QX1gbfYo13TYz6_WinAm_sCITM",
            authDomain: "danzing-4ee46.firebaseapp.com",
            projectId: "danzing-4ee46",
            storageBucket: "danzing-4ee46.firebasestorage.app",
            messagingSenderId: "103598002455",
            appId: "1:103598002455:web:63983313902f0dab732752",
            measurementId: "G-BLKVSJCEQS"));
  } else {
    await Firebase.initializeApp();
  }
}
