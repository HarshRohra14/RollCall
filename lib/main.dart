import 'package:attendance/pages/forgotpassword.dart';
import 'package:attendance/pages/home.dart';
import 'package:attendance/pages/login.dart';
import 'package:attendance/pages/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAIICDATKkV-im3P37Uydblwx57WUY4SK4",
        appId: "1:1099071658085:web:2945d8c8f7b6c71acb4e8c",
        messagingSenderId: "1099071658085",
        projectId: "attend-track-c9c82",
        authDomain: "attend-track-c9c82.firebaseapp.com",
        storageBucket: "attend-track-c9c82.firebasestorage.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Attendance",
      theme: ThemeData(primaryColor: Colors.redAccent),
      routes: <String, WidgetBuilder>{
        'splashscreen': (BuildContext context) =>  SplashScreen(),
        'login': (BuildContext context) =>  LoginPage(),
        'forgotpassword': (BuildContext context) => ForgotPassword(),
        'home': (BuildContext context) => Home(),
      },
      initialRoute: 'splashscreen',
    );
  }
}


