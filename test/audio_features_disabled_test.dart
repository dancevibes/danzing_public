import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dan_z_i_n_g/flutter_flow/audio_features.dart';

void main() {
  testWidgets('audio route renders the disabled placeholder', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: audioPageOrUnavailable(const Text('audio content'))),
    );

    expect(audioFeaturesEnabled, isFalse);
    expect(find.text('audio content'), findsNothing);
    expect(
      find.text('Audio features are temporarily disabled.'),
      findsOneWidget,
    );
  });

  testWidgets('disabled audio page displays a back-navigation app bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AudioTemporarilyDisabledPage()),
    );

    expect(find.text('Audio temporarily unavailable'), findsOneWidget);
    expect(
      find.text('Audio features are temporarily disabled.'),
      findsOneWidget,
    );
  });
}
