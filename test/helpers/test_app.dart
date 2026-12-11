import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/main.dart';

import 'fake_services.dart';

/// Pumps the full [RooveyLearnApp] wired with in-memory fake services.
///
/// Uses fixed-duration pumps (instead of [WidgetTester.pumpAndSettle]) because
/// the welcome/explore scenes run a continuously repeating animation.
Future<void> pumpRooveyLearnApp(
  WidgetTester tester, {
  FakeAuthService? authService,
  FakeProgressService? progressService,
  FakeLearningRepository? learningRepository,
  Size size = const Size(1080, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    RooveyLearnApp(
      authService: authService ?? FakeAuthService(),
      progressService: progressService ?? FakeProgressService(),
      learningRepository: learningRepository ?? FakeLearningRepository(),
    ),
  );
  await settleFrames(tester);
}

/// Pumps a handful of frames to let fake async futures resolve and transitions
/// advance without waiting for infinite animations to settle.
Future<void> settleFrames(WidgetTester tester, {int frames = 4}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}
