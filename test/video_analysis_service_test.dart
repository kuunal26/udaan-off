import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:udaan/services/video_analysis_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import 'video_analysis_service_test.mocks.dart';

@GenerateMocks([PoseDetectionService])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VideoAnalysisService', () {
    late VideoAnalysisService videoAnalysisService;
    late MockPoseDetectionService mockPoseDetectionService;

    // Mock for path_provider
    const String kTemporaryPath = 'temporaryPath';
    final mockPathProviderPlatform = MockPathProviderPlatform();

    // Mock for video_thumbnail
    final mockVideoThumbnailPlatform = MockVideoThumbnailPlatform();

    setUp(() {
      // Set up the mock for path_provider
      PathProviderPlatform.instance = mockPathProviderPlatform;
      when(mockPathProviderPlatform.getTemporaryPath())
          .thenAnswer((_) async => kTemporaryPath);
      when(mockPathProviderPlatform.getApplicationSupportPath())
          .thenAnswer((_) async => 'applicationSupportPath');
      when(mockPathProviderPlatform.getLibraryPath())
          .thenAnswer((_) async => 'libraryPath');
      when(mockPathProviderPlatform.getApplicationDocumentsPath())
          .thenAnswer((_) async => 'applicationDocumentsPath');
      when(mockPathProviderPlatform.getExternalStoragePath())
          .thenAnswer((_) async => 'externalStoragePath');
      when(mockPathProviderPlatform.getExternalCachePaths())
          .thenAnswer((_) async => ['externalCachePath']);
      when(mockPathProviderPlatform.getExternalStoragePaths(
        type: anyNamed('type'),
      )).thenAnswer((_) async => ['externalStoragePath']);
      when(mockPathProviderPlatform.getDownloadsPath())
          .thenAnswer((_) async => 'downloadsPath');

      // Set up the mock for video_thumbnail
      VideoThumbnailPlatform.instance = mockVideoThumbnailPlatform;

      mockPoseDetectionService = MockPoseDetectionService();
      videoAnalysisService = VideoAnalysisService();
    });

    test('analyzeVideo returns a dummy score and feedback', () async {
      final videoPath = 'test/test_video.mp4';
      final thumbnailPath = '$kTemporaryPath/thumbnail.jpg';

      // Create a dummy file for the thumbnail
      final thumbnailFile = File(thumbnailPath);
      if (!thumbnailFile.existsSync()) {
        thumbnailFile.createSync(recursive: true);
      }

      // Mock the video_thumbnail plugin to return the dummy thumbnail path
      when(mockVideoThumbnailPlatform.thumbnailFile(
        video: videoPath,
        thumbnailPath: kTemporaryPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 128,
        quality: 25,
      )).thenAnswer((_) async => thumbnailPath);

      // Mock the pose detection service to return an empty list of poses
      when(mockPoseDetectionService.processImage(any))
          .thenAnswer((_) async => []);

      final result = await videoAnalysisService.analyzeVideo(videoPath);

      expect(result, isA<Map<String, dynamic>>());
      expect(result['score'], isA<int>());
      expect(result['feedback'], isA<String>());

      // Verify that the thumbnail file was deleted
      expect(thumbnailFile.existsSync(), isFalse);
    });
  });
}

class MockPathProviderPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {}

class MockVideoThumbnailPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements VideoThumbnailPlatform {}
