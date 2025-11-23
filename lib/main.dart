import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:temp/pages/ImageGallary.dart';
import 'package:temp/pages/patient_home_page.dart';
import 'package:temp/pages/splash.dart';
import 'package:temp/pages/upload_image.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyC-pJO_CA5JUBw4B7GnXVt0SXogq0z2_0c',
        appId: '1:527847440453:web:a44af869c5563b6928a32c',
        messagingSenderId: '527847440453',
        projectId: 'abcd123-3c620',
        authDomain: 'abcd123-3c620.firebaseapp.com',
        storageBucket: 'abcd123-3c620.firebasestorage.app',
        measurementId: 'G-EJVQRBQZGR',
      ),
    );
  } else {
    await Firebase.initializeApp(); // For Android/iOS (uses firebase_options.dart if generated)
  }

  runApp(const MyApp());
}

var Theme_color = const Color.fromARGB(255, 60, 152, 232);

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:splash(), // Or Splash(), based on logic
    );
  }
}
