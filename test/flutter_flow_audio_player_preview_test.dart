import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_audio_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowAudioPlayer', (tester) async {
    await pumpWidgetPreview(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FlutterFlowAudioPlayer(
            audio: Audio('https://example.com/preview.mp3'),
            titleTextStyle: const TextStyle(),
            playbackDurationTextStyle: const TextStyle(),
            fillColor: const Color(0xFF1800AD),
            playbackButtonColor: const Color(0xFF1800AD),
            activeTrackColor: const Color(0xFF1800AD),
            elevation: 1.0,
            playInBackground: PlayInBackground.disabledPause,
          ),
          PositionSeekWidget(
            currentPosition: const Duration(minutes: 1),
            duration: const Duration(minutes: 3),
            seekTo: (_) {},
            activeTrackColor: const Color(0xFF1800AD),
          ),
        ],
      ),
    );

    expect(find.byType(FlutterFlowAudioPlayer), findsOneWidget);
    expect(find.byType(PositionSeekWidget), findsOneWidget);
  });
}
