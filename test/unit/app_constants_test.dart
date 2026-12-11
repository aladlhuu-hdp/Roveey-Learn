import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('uses an 80% quiz passing threshold', () {
      expect(AppConstants.quizPassingScore, 80);
    });

    test('exposes stable, non-empty preference keys', () {
      expect(AppConstants.welcomeCompletedKey, isNotEmpty);
      expect(AppConstants.exploredTopicsKey, isNotEmpty);
      expect(
        AppConstants.welcomeCompletedKey,
        isNot(AppConstants.exploredTopicsKey),
      );
    });

    test('uses the documented responsive layout widths', () {
      expect(AppConstants.maxContentWidth, 780);
      expect(AppConstants.maxAuthCardWidth, 520);
    });
  });
}
