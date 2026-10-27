import 'package:dan_z_i_n_g/components/media_download_button.dart';
import 'package:dan_z_i_n_g/backend/media_download/media_download_types.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview MediaDownloadButton', (tester) async {
    await pumpWidgetPreview(
      tester,
      MediaDownloadButton(
        sourceUrl: 'https://example.com/preview.mp3',
        fileName: 'Preview Dance Event',
        kind: MediaDownloadKind.audio,
        color: const Color(0xFF1800AD),
      ),
    );

    expect(find.byType(MediaDownloadButton), findsOneWidget);
  });
}
