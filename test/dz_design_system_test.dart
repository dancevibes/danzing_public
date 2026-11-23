import 'package:dan_z_i_n_g/components/dz_design_system.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_icon_button.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('page header styling and navigation icon are shared', (
    tester,
  ) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final colors = mode == ThemeMode.light
          ? LightModeTheme()
          : DarkModeTheme();
      final theme = applyDzDesignSystemTheme(
        ThemeData(
          brightness: mode == ThemeMode.light
              ? Brightness.light
              : Brightness.dark,
        ),
        colors,
      );
      expect(theme.appBarTheme.backgroundColor, colors.primary);
      expect(theme.appBarTheme.centerTitle, isTrue);
      expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'Garet');
      expect(theme.appBarTheme.titleTextStyle?.fontSize, 20);
      expect(theme.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w600);
      expect(theme.appBarTheme.titleTextStyle?.color, Colors.white);

      var backPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Page title')),
            body: FlutterFlowIconButton(
              buttonSize: 40,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => backPressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Page title'), findsOneWidget);
      expect(find.byType(DzPageNavigationIcon), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(backPressed, isTrue);
    }
  });

  testWidgets('shared back button preserves route pop behavior', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: applyDzDesignSystemTheme(
          ThemeData(brightness: Brightness.light),
          LightModeTheme(),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (routeContext) => Scaffold(
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      leading: dzPageBackButtonForRoute(routeContext),
                    ),
                    body: const Text('Second page'),
                  ),
                ),
              ),
              child: const Text('Open page'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open page'));
    await tester.pumpAndSettle();
    expect(find.text('Second page'), findsOneWidget);
    expect(find.byType(DzPageNavigationIcon), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(find.text('Open page'), findsOneWidget);
    expect(find.text('Second page'), findsNothing);
  });

  test('official theme variables match the spreadsheet specifications', () {
    final light = LightModeTheme();
    expect(light.primary.toARGB32(), 0xFF8002B4);
    expect(light.secondary.toARGB32(), 0xFF1800AD);
    expect(light.cTAs.toARGB32(), 0xFF2563EB);
    expect(light.success.toARGB32(), 0xFF0091FF);
    expect(light.error.toARGB32(), 0xFFB00020);
    expect(light.disabledState.toARGB32(), 0xFFB4B4B4);
    expect(light.primaryBackground.toARGB32(), 0xFFFFFFFF);
    expect(light.primaryText.toARGB32(), 0xFF000000);
    expect(light.secondaryText.toARGB32(), 0xFF000000);
    expect(light.componentBorder.toARGB32(), 0xFFE8E2F0);
    expect(light.perf.toARGB32(), 0xFF7C13A4);
    expect(light.comp.toARGB32(), 0xFF633B83);
    expect(light.convention.toARGB32(), 0xFF7C134A);
    expect(light.rehearsal.toARGB32(), 0xFF826CED);
    expect(light.dance_class.toARGB32(), 0xFF0B0A4E);
    expect(light.private.toARGB32(), 0xFF0B4784);
    expect(light.other.toARGB32(), 0xFF2AAEB6);

    final dark = DarkModeTheme();
    expect(dark.primary.toARGB32(), 0xFFA78BFA);
    expect(dark.secondary.toARGB32(), 0xFF6366F1);
    expect(dark.cTAs.toARGB32(), 0xFF60A5FA);
    expect(dark.success.toARGB32(), 0xFF06B6D4);
    expect(dark.error.toARGB32(), 0xFFB00020);
    expect(dark.disabledState.toARGB32(), 0xFFB4B4B4);
    expect(dark.primaryBackground.toARGB32(), 0xFF000000);
    expect(dark.primaryText.toARGB32(), 0xFFFFFFFF);
    expect(dark.secondaryText.toARGB32(), 0xFFFFFFFF);
    expect(dark.componentBorder.toARGB32(), 0x00000000);
    expect(dark.perf.toARGB32(), 0xFFA83BD0);
    expect(dark.comp.toARGB32(), 0xFFA77BD1);
    expect(dark.convention.toARGB32(), 0xFFB52C70);
    expect(dark.rehearsal.toARGB32(), 0xFFA08CF7);
    expect(dark.dance_class.toARGB32(), 0xFF7774D8);
    expect(dark.private.toARGB32(), 0xFF347FC4);
    expect(dark.other.toARGB32(), 0xFF43C6CE);
  });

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

  testWidgets(
    'add and delete actions preserve 40 dp visuals with 48 dp targets',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                DzActionIconButton(
                  action: DzActionIcon.add,
                  tooltip: 'Add',
                  onPressed: () {},
                ),
                DzActionIconButton(
                  action: DzActionIcon.delete,
                  tooltip: 'Delete',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is IconButton && widget.tooltip == 'Add',
              ),
            )
            .width,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is IconButton && widget.tooltip == 'Add',
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is IconButton && widget.tooltip == 'Delete',
              ),
            )
            .width,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is IconButton && widget.tooltip == 'Delete',
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
    },
  );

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
