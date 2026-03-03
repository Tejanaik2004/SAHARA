import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timezone/data/latest.dart' as tz; // ✅ Import timezone

import 'firebase_options.dart';
import 'onboarding1.dart';
import 'login.dart';
import 'signup.dart';
import 'home.dart';
import 'journal_page.dart';
import 'saved_journals_page.dart';
import 'mood_page_graph.dart';
import 'profile.dart'; // ✅ added import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ✅ Initialize timezone once globally
  tz.initializeTimeZones();

  runApp(const SaharaApp());
}

class SaharaApp extends StatelessWidget {
  const SaharaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sahara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthGate(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignUpPage(),
        '/home': (context) => const HomePage(),
        '/journal': (context) => const JournalPage(),
        '/savedJournals': (context) => const SavedJournalsPage(),
        '/moodGraph': (context) => const MoodGraphPage(),
        '/profile': (context) => const ProfilePage(), // ✅ added route
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.hasData ? const HomePage() : const Onboarding1();
      },
    );
  }
}
