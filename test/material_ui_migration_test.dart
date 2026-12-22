import 'package:flutter_test/flutter_test.dart';
import 'package:kartal/kartal.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'context.general.colorScheme reads primary from material_ui MaterialApp',
    (tester) async {
      const customPrimary = Color(0xFF123456);
      late Color resolvedPrimary;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: customPrimary)
                .copyWith(
                  primary: customPrimary,
                ),
          ),
          home: Builder(
            builder: (context) {
              resolvedPrimary = context.general.colorScheme.primary;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedPrimary, customPrimary);
    },
  );

  testWidgets(
    'context.overlay.showSnack displays SnackBar in material_ui MaterialApp',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => context.overlay.showSnack('Hello Kartal 6'),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();

      expect(find.text('Hello Kartal 6'), findsOneWidget);
    },
  );
}
