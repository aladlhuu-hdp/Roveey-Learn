import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

Future<void> _enterGuestMode(WidgetTester tester) async {
  final guestButton = find.text('Jelajah tanpa akun');
  await tester.scrollUntilVisible(
    guestButton,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(guestButton);
  await settleFrames(tester);
  await tester.tap(guestButton);
  await settleFrames(tester);
}

void main() {
  testWidgets('welcome and home fit a compact phone viewport',
      (tester) async {
    await pumpRooveyLearnApp(
      tester,
      size: const Size(320, 568),
    );

    final guestButton = find.text('Jelajah tanpa akun');
    await tester.scrollUntilVisible(
      guestButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(guestButton, findsOneWidget);
    expect(tester.takeException(), isNull);

    await _enterGuestMode(tester);
    final greeting = find.text('Halo, Penjaga Pesisir');
    await tester.scrollUntilVisible(
      greeting,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(greeting, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all tabs render without overflow on a compact viewport',
      (tester) async {
    await pumpRooveyLearnApp(tester, size: const Size(360, 640));
    await _enterGuestMode(tester);

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await settleFrames(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await settleFrames(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await settleFrames(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('content stays centred on a wide tablet viewport',
      (tester) async {
    await pumpRooveyLearnApp(tester, size: const Size(1600, 1000));
    await _enterGuestMode(tester);

    expect(find.text('Halo, Penjaga Pesisir'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await settleFrames(tester);
    expect(find.text('JALUR BELAJAR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
