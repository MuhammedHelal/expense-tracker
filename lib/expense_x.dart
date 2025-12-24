import 'package:expense_tracker/core/utils/strings.dart';
import 'package:expense_tracker/features/auth/presentation/views/login_view.dart';
import 'package:expense_tracker/features/bottom_navbar.dart';
import 'package:expense_tracker/features/home/presentation/views/home_view.dart';
import 'package:expense_tracker/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseX extends StatelessWidget {
  const ExpenseX({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const InitialRouter(),
      routes: {
        OnboardingView.routeName: (context) => const OnboardingView(),
        LoginView.routeName: (context) => const LoginView(),
        HomeView.routeName: (context) => const HomeView(),
      },
    );
  }
}

class InitialRouter extends StatelessWidget {
  const InitialRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkOnboardingStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final bool onboardingSeen = snapshot.data ?? false;

        if (!onboardingSeen) {
          // If first time (onboarding not seen)
          return const OnboardingView();
        } else {
          // If not first time, check Firebase Auth
          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              if (authSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (authSnapshot.hasData && authSnapshot.data != null) {
                // User is logged in
                return const MainView();
              } else {
                return const MainView();
                //TODO: remove comment here after finished the app
                // User is not logged in
                //    return const LoginView();
              }
            },
          );
        }
      },
    );
  }

  Future<bool> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppStrings.onBoardingSeen) ?? false;
  }
}
