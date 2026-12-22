import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kartal/kartal.dart';
import 'package:kartal/src/utility/popup_manager/popup_manager.dart';

void main() {
  testWidgets(
    'PopupManager extension test',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: _ContextExtensionView()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show loader'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2500));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Show loader with id'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2500));
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets(
    'context.popupManager still works after the original route is gone',
    (tester) async {
      // Regression guard: the extension used to cache a single instance in a
      // static field, pinning the first BuildContext it ever saw. Once that
      // route was disposed, every later showLoader() pushed onto a dead
      // navigator.
      await tester.pumpWidget(const MaterialApp(home: _ContextExtensionView()));
      await tester.pumpAndSettle();

      // Prime the cache from the first route.
      await tester.tap(find.text('Show loader'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      // Replace the whole tree, disposing the context captured above.
      await tester.pumpWidget(const MaterialApp(home: _SecondRoute()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show loader from second route'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hideLoader without a showing loader does nothing',
    (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const Scaffold()),
      );

      PopupManager(navigatorKey).hideLoader();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hideLoader is safe to call twice for the same loader',
    (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const Scaffold()),
      );
      final manager = PopupManager(navigatorKey)..showLoader();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      manager.hideLoader();
      await tester.pumpAndSettle();
      manager.hideLoader();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hideLoader with an unknown id keeps the current loader',
    (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const Scaffold()),
      );
      final manager = PopupManager(navigatorKey)..showLoader(id: 'upload');
      await tester.pump();

      manager.hideLoader(id: 'download');
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      manager.hideLoader(id: 'upload');
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );
}

/// A second screen that shows a loader from its own [BuildContext].
final class _SecondRoute extends StatelessWidget {
  const _SecondRoute();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () => context.popupManager.showLoader(),
        child: const Text('Show loader from second route'),
      ),
    ),
  );
}

final class _ContextExtensionView extends StatelessWidget {
  const _ContextExtensionView();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SizedBox(
      height: context.sized.height,
      width: context.sized.width,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.general.isKeyBoardOpen
                  ? 'Keyboard is Open'
                  : 'Keyboard is Closed',
              style: context.general.textTheme.titleMedium,
            ),
            const SizedBox(
              height: 12,
            ),
            ElevatedButton(
              onPressed: () {
                context.popupManager.showLoader();
                Future.delayed(const Duration(seconds: 2), () {
                  context.popupManager.hideLoader();
                });
              },
              child: const Text('Show loader'),
            ),
            const SizedBox(
              height: 12,
            ),
            ElevatedButton(
              onPressed: () {
                final id = UniqueKey();
                context.popupManager.showLoader(id: id.toString());
                Future.delayed(const Duration(seconds: 2), () {
                  context.popupManager.hideLoader(id: id.toString());
                });
              },
              child: const Text('Show loader with id'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget mediaQueryWidgets(BuildContext context) => SizedBox(
    height: context.sized.dynamicHeight(0.1),
    width: context.sized.dynamicWidth(0.1),
    child: Text('${context.sized.lowValue}'),
  );

  Widget animatedContainerDuration(BuildContext context) => AnimatedOpacity(
    opacity: context.general.isKeyBoardOpen ? 1 : 0,
    duration: Durations.extralong2,
    child: Text('${Durations.extralong2.inHours}'),
  );

  Widget paddingExtension(BuildContext context) => Padding(
    padding: context.padding.low,
    child: Padding(
      padding: context.padding.horizontalMedium,
      child: Text('${Durations.extralong2.inHours}'),
    ),
  );

  Widget emptySizedBox(BuildContext context) => Column(
    children: [
      Text('${Durations.extralong2.inHours}'),
      context.sized.emptySizedHeightBoxHigh,
      Row(
        children: [
          const Text('Row'),
          context.sized.emptySizedWidthBoxLow,
          const Text('Row'),
        ],
      ),
    ],
  );

  Widget radiusExtension(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: context.border.lowBorderRadius),
  );
}
