import 'package:dan_z_i_n_g/components/dz_design_system.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shared controls render and respond in both themes', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var changedQuery = '';
    var selectedPeriod = DzPeriod.daily;

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: applyDzDesignSystemTheme(
            ThemeData(brightness: Brightness.light),
            LightModeTheme(),
          ),
          darkTheme: applyDzDesignSystemTheme(
            ThemeData(brightness: Brightness.dark),
            DarkModeTheme(),
          ),
          themeMode: mode,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  DzSearchField(
                    controller: controller,
                    hintText: 'Search items...',
                    onChanged: (value) {
                      changedQuery = value;
                      setState(() {});
                    },
                  ),
                  DzOptionButton(
                    label: const Text('Selected'),
                    selected: true,
                    onPressed: () {},
                  ),
                  DzPeriodSelector(
                    value: selectedPeriod,
                    onChanged: (value) =>
                        setState(() => selectedPeriod = value),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Search items...'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.text(selectedPeriod.label), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'routines');
      expect(changedQuery, 'routines');
      await tester.pump();
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(changedQuery, isEmpty);

      await tester.tap(find.byType(PopupMenuButton<DzPeriod>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('monthly').last);
      await tester.pumpAndSettle();
      expect(selectedPeriod, DzPeriod.monthly);
    }
  });

  testWidgets('shared dialogs validate, save, and return confirmation', (
    tester,
  ) async {
    Future<bool?>? confirmation;
    Future<String?>? formResult;

    await tester.pumpWidget(
      MaterialApp(
        theme: applyDzDesignSystemTheme(
          ThemeData(brightness: Brightness.light),
          LightModeTheme(),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    confirmation = showDzConfirmationDialog(
                      context,
                      heading: 'Confirm change',
                      message: 'Continue?',
                    );
                  },
                  child: const Text('Open confirmation'),
                ),
                ElevatedButton(
                  onPressed: () {
                    formResult = showDzTextFormDialog(
                      context,
                      heading: 'Edit name',
                      message: 'Enter a name',
                      hintText: 'Name',
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    );
                  },
                  child: const Text('Open form'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open confirmation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(await confirmation, isTrue);

    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Stage name');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await formResult, 'Stage name');
  });

  testWidgets('deletion snackbar calls its undo callback', (tester) async {
    var undone = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: applyDzDesignSystemTheme(
          ThemeData(brightness: Brightness.dark),
          DarkModeTheme(),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showDzDeletionSnackBar(
                  context,
                  message: 'Deleted',
                  onUndo: () => undone = true,
                  duration: const Duration(minutes: 1),
                );
              },
              child: const Text('Delete'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Undo'));
    await tester.pump();
    expect(undone, isTrue);
  });

  testWidgets('success snackbar renders its success message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: applyDzDesignSystemTheme(
          ThemeData(brightness: Brightness.light),
          LightModeTheme(),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDzSuccessSnackBar(
                context,
                message: 'Saved',
                duration: const Duration(minutes: 1),
              ),
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saved'), findsOneWidget);
  });
}
