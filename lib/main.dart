import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:learnease/admin_dashboard.dart';
import 'package:learnease/admin_login.dart';
import 'package:learnease/home_screen.dart';
//import 'package:learnease/auth_screen.dart';
//import 'package:learnease/cources.dart';
//import 'package:learnease/home_screen.dart';
import 'package:learnease/login.dart';
import 'package:learnease/signup_screen.dart';
//import 'package:learnease/admin_dashboard.dart';
//
//import 'package:learnease/course_detail.dart';
//import 'package:learnease/home_screen.dart';
//import 'package:learnease/notes.dart';
//import 'package:learnease/video.dart';
import 'firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; //

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

   // 🔹 Supabase init (ADD this)
  await Supabase.initialize(
    url: 'https://etkpjbzsjkjtgbqkwzou.supabase.co',
    anonKey: 'sb_publishable_akFMAwO5H_6KS0BbXWLpFg_sG01IXnq',
  );

  runApp(const LearnEaseApp());
}

class LearnEaseApp extends StatelessWidget {
  const LearnEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LearnEase',
      theme: ThemeData(
        useMaterial3: true,
      ),

      // 🔹 ALWAYS show AuthScreen
      home: //const AuthScreen(),
           LoginScreen() ,
           //HomeScreen()
           //SignUpScreen()

           //AdminLoginScreen ()
            
           
    );
  }
}
