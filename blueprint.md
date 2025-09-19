# Udaan - AI-Powered Sports Analysis App

## Overview

Udaan is a mobile application designed to help athletes analyze their performance through AI-powered video analysis. Users can upload videos of their gameplay, receive an AI-generated score, and compare their performance with others on a public leaderboard. The app supports user authentication via email, Google, and anonymous sign-in.

## Features

### Implemented:

*   **User Authentication**:
    *   Email/Password sign-up and sign-in.
    *   Google Sign-In.
    *   Anonymous Sign-In.
*   **Home Screen/Dashboard**: A central screen for authenticated users.

### Current Plan:

1.  **Dashboard UI**: Enhance the home screen to be a functional dashboard with options to analyze videos and view the leaderboard.
2.  **Video Analysis**:
    *   Allow users to select videos from their device.
    *   Upload selected videos to Firebase Storage for record-keeping.
    *   Integrate a placeholder AI analysis service that returns a score. (This can be replaced with a real TFLite model later).
3.  **Leaderboard**:
    *   Store user scores in a Firestore database.
    *   Create a new screen to display a ranked list of users and their scores.

## Architecture & Design

*   **State Management**: `provider` for managing theme and user authentication state.
*   **Backend**: Firebase for authentication, storage, and database.
*   **UI**: Material Design 3 with a custom theme, including light and dark modes.
*   **Navigation**: `MaterialPageRoute` for basic navigation.

## Development Plan

1.  **Add Dependencies**:
    *   `image_picker`
    *   `cloud_firestore`
    *   `firebase_storage`
2.  **Create AI Service**:
    *   `lib/services/ai_analysis_service.dart`: Create a service that simulates video analysis and returns a score.
3.  **Update UI**:
    *   `lib/screens/home_screen.dart`: Transform into a dashboard with "Analyze Video" and "Leaderboard" buttons.
    *   `lib/screens/leaderboard_screen.dart`: New screen to display the leaderboard.
4.  **Implement Core Logic**:
    *   Update `AuthService` to handle interactions with Firebase Storage and Firestore.
    *   Connect the UI to the backend services.
5.  **Test**:
    *   Run the app on an emulator to ensure all features are working correctly.
