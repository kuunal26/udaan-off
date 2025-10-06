
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:udaan/features/auth/presentation/screens/signin_screen.dart';
import 'package:udaan/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:udaan/screens/video_gallery_screen.dart';
import 'package:udaan/screens/analysis_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/gallery',
      builder: (context, state) => const VideoGalleryScreen(),
    ),
    GoRoute(
      path: '/analysis',
      builder: (context, state) {
        final String videoPath = state.extra as String;
        return AnalysisScreen(
          videoPath: videoPath,
        );
      },
    ),
  ],
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggingIn = state.matchedLocation == '/';

    // If the user is not logged in and not on the sign-in screen, redirect to the sign-in screen
    if (user == null && !isLoggingIn) {
      return '/';
    }

    // If the user is logged in and on the sign-in screen, redirect to the dashboard
    if (user != null && isLoggingIn) {
      return '/dashboard';
    }

    return null; // No redirect
  },
);
