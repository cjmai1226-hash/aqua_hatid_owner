import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'core/themes/app_theme.dart';
import 'screens/login_screen.dart';
import 'navigation_layout_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaHatid Owner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.backgroundWhite,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatelessWidget {
  const _SessionGate();

  Future<({bool canAccess, String? denialMessage})> _canAccessPortal(
    User user,
  ) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('station_applications')
        .doc(user.uid)
        .get(const GetOptions(source: Source.server));

    if (!snapshot.exists) {
      return (
        canAccess: false,
        denialMessage: 'This account is not registered as a station owner.',
      );
    }

    final data = snapshot.data();
    final role = data?['role'] as String?;
    final status = data?['status'] as String?;
    final normalizedRole = role?.trim().toLowerCase();
    final normalizedStatus = status?.trim().toLowerCase();

    if (normalizedRole == 'customer' || normalizedRole == 'user') {
      return (
        canAccess: false,
        denialMessage:
            'This is a customer account. Please use the customer app.',
      );
    }

    if (normalizedRole != 'owner') {
      return (
        canAccess: false,
        denialMessage: 'This app is for station owner accounts only.',
      );
    }

    if (normalizedStatus != 'approved') {
      return (
        canAccess: false,
        denialMessage: 'Your application is still in review.',
      );
    }

    return (canAccess: true, denialMessage: null);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.backgroundWhite,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),
          );
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const LoginScreen();
        }

        return FutureBuilder<({bool canAccess, String? denialMessage})>(
          future: _canAccessPortal(user),
          builder: (context, accessSnapshot) {
            if (accessSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: AppColors.backgroundWhite,
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryBlue,
                  ),
                ),
              );
            }

            final access = accessSnapshot.data;
            final canAccess = access?.canAccess ?? false;
            if (!canAccess) {
              final denialMessage = access?.denialMessage;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await FirebaseAuth.instance.signOut();
              });

              return LoginScreen(initialMessage: denialMessage);
            }

            return const NavigationLayoutScreen();
          },
        );
      },
    );
  }
}
