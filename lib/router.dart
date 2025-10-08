
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:udaan/features/auth/presentation/screens/signin_screen.dart';
import 'package:udaan/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:udaan/screens/video_gallery_screen.dart';
import 'package:udaan/screens/analysis_screen.dart';
import 'package:udaan/screens/record_video_screen.dart';
import 'package:udaan/screens/video_preview_screen.dart';
import 'package:udaan/screens/pose_analysis_screen.dart';

GoRouter createRouter({FirebaseAuth? auth}) {
  final firebaseAuth = auth ?? FirebaseAuth.instance;
  return GoRouter(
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
        path: '/record',
        builder: (context, state) => const RecordVideoScreen(),
      ),
      GoRoute(
        path: '/preview',
        builder: (context, state) {
          final String videoPath = state.extra as String;
          return VideoPreviewScreen(videoPath: videoPath);
        },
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
      GoRoute(
        path: '/pose-analysis',
        builder: (context, state) {
          final String videoPath = state.extra as String;
          return PoseAnalysisScreen(videoPath: videoPath);
        },
      ),
    ],
    redirect: (context, state) {
      final user = firebaseAuth.currentUser;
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
}

final router = createRouter();
