
# Udaan Mobile App Blueprint

## 1. Overview

Udaan is a mobile-first web app for athletes to record their batting/bowling videos, get instant AI-powered feedback on their technique, and track their performance on a leaderboard. The app is designed to work offline, with data syncing to Firebase when an internet connection is available.

## 2. Core Features

*   **User Authentication:** Google Sign-in and Email/Password authentication.
*   **Offline-First Video Analysis:** Athletes can record videos and get immediate feedback on their performance without an internet connection.
*   **Cloud Sync:** When online, the app syncs performance data, scores, and video URLs to Firebase.
*   **Performance Tracking:** Users can view their past performances and track their progress.
*   **Leaderboard:** A global leaderboard to rank athletes based on their scores for different activities.
*   **Multi-Sport Support:** The app is designed to be extensible to other sports and exercises.

## 3. Architecture & Tech Stack

*   **Platform:** Flutter
*   **Backend:** Firebase (Authentication, Firestore, Storage)
*   **On-Device AI:** TensorFlow Lite + Google ML Kit Pose Detection
*   **Local Storage:** sqflite (or a similar solution)
*   **State Management:** Provider (or Riverpod)

## 4. Project Phases

### Phase 1: Setup & Authentication (Completed)

*   **Firebase Project Setup:**
    *   Initialize Firebase in the Flutter project.
    *   Configure Firebase for Android, iOS, and Web.
*   **Authentication:**
    *   Implement Email/Password sign-up and sign-in.
    *   Implement Google Sign-in.
    *   Create an authentication service to handle user sessions.
*   **User Profile:**
    *   Create a Firestore collection `users` to store user data (`name`, `sport`, `role`).
    *   Create a profile screen to display and edit user information.

### Phase 2: Core Functionality (Completed)

*   **Camera Integration:** Implement video recording functionality.
*   **On-Device AI:**
    *   Integrate a pose detection model with Google ML Kit.
    *   Create a service to analyze video frames and provide a score and feedback.
*   **Local Storage & Sync:**
    *   Implement a background service (`Workmanager`) to handle video analysis and Firebase sync.
    *   Upload videos to Firebase Storage.
    *   Sync scores and video metadata to Firestore.

### Phase 3: Social and Competitive Features (Completed)

*   **Leaderboard:**
    *   Create a leaderboard screen to display top athletes.
    *   Display the current user's rank.
*   **Gamification (Future):**
    *   Implement a system for awarding badges for streaks and improvements.
*   **UI/UX Polish:**
    *   Enhanced the UI of the leaderboard.

### Phase 4: Testing & Deployment

*   **Unit & Widget Tests:** Write tests for services and widgets.
*   **Integration Tests:** Test the full offline-to-online sync workflow.
*   **Deployment:**
    *   Deploy the web app to Firebase Hosting.
    *   Prepare builds for Android and iOS.
