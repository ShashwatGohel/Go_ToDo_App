import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/assignment_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    debugPrint("Initializing Firebase...");
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBFSRA6jOGJuA_Yy7M09NFcxoMf0ZFRCiA",
        authDomain: "go-todo-6c6d5.firebaseapp.com",
        projectId: "go-todo-6c6d5",
        storageBucket: "go-todo-6c6d5.firebasestorage.app",
        messagingSenderId: "130468400877",
        appId: "1:130468400877:web:dbed0c07a2ebd32868c6e4",
        measurementId: "G-1221KP3NZ7",
      ),
    );
    debugPrint("Firebase Initialized Successfully.");
    
    final assignmentProvider = AssignmentProvider();
    assignmentProvider.listenToAssignments();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: assignmentProvider),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    debugPrint("FIREBASE ERROR: $e");
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SelectableText("Firebase Error: $e\n\nTip: Make sure you created the 'Firestore Database' in the Firebase Console!"),
        ),
      ),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Go ToDo App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
