import 'package:dan_z_i_n_g/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:dan_z_i_n_g/backend/schema/users_record.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_icon_button.dart';
import 'package:dan_z_i_n_g/pages/home_page/home_page_data.dart';
import 'package:dan_z_i_n_g/pages/home_page/home_page_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview HomePageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    setPreviewAuthenticatedUser();
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData({
      'display_name': 'Preview User',
    }, previewFirestoreReference('users', 'preview-user'));

    await pumpWidgetPreview(tester, HomePageWidget());

    expect(find.byType(HomePageWidget), findsOneWidget);
    expect(find.text('COMP MODE'), findsOneWidget);
    expect(
      find.text("it's comp szn, Preview User!", findRichText: true),
      findsNothing,
    );
  });

  testWidgets('Comp Mode shows the comp greeting from the user preference', (
    tester,
  ) async {
    await initializeWidgetPreviewFirebase();
    setPreviewAuthenticatedUser();
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData({
      'display_name': 'Preview User',
      'isCompMode': true,
    }, previewFirestoreReference('users', 'preview-user'));

    await pumpWidgetPreview(tester, HomePageWidget());

    expect(
      find.text("it's comp szn, Preview User!", findRichText: true),
      findsOneWidget,
    );
    final quoteStrings = parseCompQuotes(
      await rootBundle.loadString('assets/jsons/comp_quotes.json'),
    ).map((quote) => quote.quote).toSet();
    String visibleCompQuote() => tester
        .widgetList<RichText>(
          find.byWidgetPredicate((widget) => widget is RichText),
        )
        .map((richText) => richText.text.toPlainText())
        .firstWhere(quoteStrings.contains);

    expect(find.byType(FlutterFlowIconButton), findsOneWidget);
    expect(
      tester
          .widget<FlutterFlowIconButton>(find.byType(FlutterFlowIconButton))
          .buttonSize,
      44,
    );
    var previousQuote = visibleCompQuote();
    tester.view.physicalSize = const Size(390, 844);
    for (var index = 0; index < 2; index++) {
      await tester.tap(find.byType(FlutterFlowIconButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final nextQuote = visibleCompQuote();
      expect(nextQuote, isNot(previousQuote));
      previousQuote = nextQuote;
      expect(tester.takeException(), isNull);
    }
  });
}
