# Scroll behavior audit

## Findings

- The app does not create page-level `ScrollController`s in `build`; the only explicit controller found is the state-owned horizontal tab-bar controller. Recreating page controllers was not the shared cause, but its owner did not dispose it.
- `NavBarPage` previously replaced its active body with `null` on every bottom-navigation tap. That unmounted the page subtree, discarded its scroll positions and form state, and rebuilt it from the top when revisited.
- A static inventory found 151 scrollable widget constructors across 86 Dart source files. It included page forms, checklists, routines, costumes, settings, diaries, calendars, files, archive screens, shared components, and FlutterFlow widgets.
- The nested-scroll review found same-axis vertical nesting in login, archive, correction-session, checklist, home, routine, and settings screens. Lists in fixed-height settings containers and reorderable archives are independent interactions and remain scrollable. Horizontal overflow views are also intentionally independent.
- Shrink-wrapped lists in the correction-session form and Outfit 2 did not declare that their enclosing vertical scroll view owns the gesture, leaving nested scrollables to compete during interaction. A nested vertical scroll view in the login form had the same ambiguity.

## Changes

- Added a lazy retained indexed stack for bottom-navigation pages. A tab is built when first visited and remains mounted afterward, while inactive tab animations are paused.
- Disposed the custom horizontal tab-bar scroll controller with its owning state.
- Set nested checklist, summary, correction-session, and Outfit 2 lists to defer vertical scrolling to their surrounding scroll view. The login form's nested vertical scroll view now defers scrolling to the page.
- Kept fixed-height settings lists, reorderable archive lists, tab-contained lists, text inputs, and horizontal overflow views independent where their local scrolling is needed.

## Verification

- `flutter test` passes all 166 tests, including the app's per-screen preview tests and the retained-tab, detail-route return, rebuild, and expanded-last-item regressions.
- The previous `flutter_flow_theme.dart` syntax blocker was resolved by restoring the affected code blocks from their valid earlier version while preserving the newer palette changes.
- A proposed preview-harness probe that resized every screen to a narrow viewport and jumped every nested `ScrollPosition` caused unrelated narrow-layout overflows and false extent failures. That instrumentation was removed; it did not identify an app regression.
- `dart analyze` over all touched Dart files reports no errors, but exits nonzero for existing warnings and informational lints. Run analyzer on the retained-stack and regression-test files for a clean targeted result.
- The source inventory covers 151 scrollable widget constructors across 86 Dart files. Automated previews verify that screen widgets mount, while focused interaction tests verify the shared scroll-retention behaviors. The previews do not supply production data or independently exercise every screen's populated, asynchronous, or device-specific bottom-most state; those conditions are not certified by this test suite.
