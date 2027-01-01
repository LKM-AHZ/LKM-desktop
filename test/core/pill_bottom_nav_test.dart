import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/navigation/pill_bottom_nav.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/pill_surface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const double _kBarHeight = 72.0;
const double _kSafeArea = 34.0;
const Size _kScreen = Size(400, 800);

Widget _homeIcon(bool selected) => const Icon(Icons.home);
Widget _chatIcon(bool selected) => const Icon(Icons.chat);

Future<ThemeData> _readTheme() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWith((ref) => prefs)],
  );
  final theme = createAppTheme(
    Brightness.light,
    container.read(appSettingsProvider),
  );
  container.dispose();
  return theme;
}

/// Records the bottom inset the shell hands to the page body.
double _bodyInset = -1;

Widget _shell(ThemeData theme) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      extendBody: true,
      body: Builder(
        builder: (context) {
          _bodyInset = MediaQuery.paddingOf(context).bottom;
          return const SizedBox.expand();
        },
      ),
      bottomNavigationBar: PillBottomNav(
        child: PillNavigationBar(
          height: _kBarHeight,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            PillNavigationDestination(label: 'Home', iconBuilder: _homeIcon),
            PillNavigationDestination(label: 'Chats', iconBuilder: _chatIcon),
          ],
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A phone with a home indicator, so the safe-area term is exercised.
  Future<void> pumpShell(
    WidgetTester tester, {
    double bottomInset = _kSafeArea,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = _kScreen;
    final inset = FakeViewPadding(top: 44, bottom: bottomInset);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_shell(await _readTheme()));
    await tester.pumpAndSettle();
  }

  testWidgets('the bottom bar is transparent and paints icons only', (
    tester,
  ) async {
    await pumpShell(tester);

    // No capsule/surface behind the icons.
    expect(
      find.descendant(
        of: find.byType(PillBottomNav),
        matching: find.byType(PillSurface),
      ),
      findsNothing,
    );

    // The selected destination no longer paints its own stadium either.
    expect(
      find.descendant(
        of: find.byType(PillNavigationBar),
        matching: find.byType(AnimatedContainer),
      ),
      findsNothing,
    );

    final band = tester.getRect(find.byType(PillBottomNav));
    final controls = tester.getRect(find.byType(PillNavigationBar));
    expect(controls.left, band.left + kPillSideGutter);
    expect(controls.right, band.right - kPillSideGutter);
    expect(controls.top, band.top);
    expect(controls.height, _kBarHeight);
    // The home indicator is spent outside the icon row.
    expect(_kScreen.height - controls.bottom, kBottomNavGutter + _kSafeArea);
  });

  testWidgets('the slot reserves the bar, and so does the page inset', (
    tester,
  ) async {
    await pumpShell(tester);

    final slot = tester.getRect(find.byType(PillBottomNav));
    expect(slot.height, _kBarHeight + kBottomNavPillInset + _kSafeArea);
    expect(_bodyInset, slot.height);
  });

  testWidgets('a device without a home indicator costs no extra height', (
    tester,
  ) async {
    await pumpShell(tester, bottomInset: 0);

    final slot = tester.getRect(find.byType(PillBottomNav));
    expect(slot.height, _kBarHeight + kBottomNavPillInset);
    expect(_bodyInset, slot.height);
  });
}
