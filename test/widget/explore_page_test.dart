import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/pages/explore/explore_page.dart';

import '../helpers/test_app.dart';

Widget wrapExplore({
  Set<String> explored = const <String>{},
  ValueChanged<String>? onExplored,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ExplorePage(
        exploredTopics: explored,
        onTopicExplored: onExplored ?? (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets('renders the ecosystem introduction and discovery counter',
      (tester) async {
    await tester.pumpWidget(wrapExplore());
    await settleFrames(tester);

    expect(find.text('JELAJAH EKOSISTEM'), findsOneWidget);
    expect(find.text('Dengar alam\nbercerita.'), findsOneWidget);
    expect(find.text('0/5 ditemukan'), findsOneWidget);
  });

  testWidgets('reflects previously explored topics in the counter',
      (tester) async {
    await tester.pumpWidget(
      wrapExplore(explored: <String>{'leaves', 'roots'}),
    );
    await settleFrames(tester);

    expect(find.text('2/5 ditemukan'), findsOneWidget);
  });

  testWidgets('opens topic details and notifies the callback', (tester) async {
    String? exploredId;
    await tester.pumpWidget(
      wrapExplore(onExplored: (id) => exploredId = id),
    );
    await settleFrames(tester);

    final topicTile = find.text('Daun Mangrove');
    await tester.scrollUntilVisible(
      topicTile,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(topicTile);
    await settleFrames(tester);

    expect(exploredId, 'leaves');
    expect(
      find.textContaining('berbagai jenis mangrove memiliki adaptasi'),
      findsOneWidget,
    );
    expect(find.text('Lanjut menjelajah'), findsOneWidget);

    await tester.tap(find.text('Lanjut menjelajah'));
    await settleFrames(tester);
    expect(find.text('Lanjut menjelajah'), findsNothing);
  });

  testWidgets('opens a different topic from its tile', (tester) async {
    String? exploredId;
    await tester.pumpWidget(
      wrapExplore(onExplored: (id) => exploredId = id),
    );
    await settleFrames(tester);

    final rootsTile = find.text('Akar Mangrove');
    await tester.scrollUntilVisible(
      rootsTile,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(rootsTile);
    await settleFrames(tester);

    expect(exploredId, 'roots');
    expect(find.text('Struktur penopang kehidupan'), findsWidgets);
  });
}
