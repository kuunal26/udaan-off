# Project Blueprint

## Overview

This document outlines the project structure and features of the Udaan app. The app is designed to help users improve their yoga poses by providing real-time feedback and analysis.

## Features

- **User Authentication:** Users can sign up and log in using Firebase Authentication.
- **Pose Recorder:** Users can record a video of themselves performing a yoga pose.
- **Pose Analysis:** The app analyzes the recorded video and provides a score and feedback on the user's pose.
- **Visual Feedback:** The app displays the detected pose on top of the video, highlighting the areas where the user needs to improve.
- **Leaderboard:** Users can see how they rank against other users based on their scores.
- **Profile:** Users can view their profile and track their progress.

## Project Structure

- `lib/main.dart`: The main entry point of the application.
- `lib/screens`: Contains the different screens of the application.
  - `home_screen.dart`: The main dashboard of the app.
  - `leaderboard_screen.dart`: Displays the leaderboard.
  - `profile_screen.dart`: Displays the user's profile.
  - `pose_recorder_screen.dart`: Allows the user to record a video of their pose.
  - `pose_analysis_screen.dart`: Displays the analysis of the recorded video.
- `lib/services`: Contains the services used by the application.
  - `auth_service.dart`: Handles user authentication.
  - `video_analysis_service.dart`: Analyzes the recorded video and provides a score and feedback.
  - `pose_detection_service.dart`: Detects the user's pose in an image.
  - `background_service.dart`: Manages background tasks.
- `lib/widgets`: Contains the reusable widgets used in the application.
  - `home_screen_widgets.dart`: Contains the widgets used in the home screen.
  - `pose_painter.dart`: Draws the detected pose on the video.
- `test`: Contains the tests for the application.

## Current Task: Implement Pose Analysis Feature

- [x] Create a new screen to record a video of the user's pose.
- [x] Implement camera preview and video recording functionality.
- [x] Create a new screen to display the analysis of the recorded video.
- [x] Analyze the video and provide a score and feedback.
- [x] Draw the detected pose on top of the video to provide visual feedback.
