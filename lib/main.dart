import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tugas_85_app/firebase_options.dart';
import 'package:tugas_85_app/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tugas 85 App',
      theme: ThemeData(
        fontFamily: 'Poppins', // kalau tidak ada di pubspec, boleh dihapus
      ),
      home: const LoginScreen(),
    );
  }
}











