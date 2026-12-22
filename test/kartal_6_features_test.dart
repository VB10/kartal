import 'package:flutter_test/flutter_test.dart';
import 'package:kartal/kartal.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DateCalendarExtension', () {
    test('isToday, isYesterday, isTomorrow, isSameDay', () {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final tomorrow = now.add(const Duration(days: 1));

      expect(now.isToday, isTrue);
      expect(yesterday.isYesterday, isTrue);
      expect(tomorrow.isTomorrow, isTrue);
      expect(
        now.isSameDay(DateTime(now.year, now.month, now.day, 23, 59)),
        isTrue,
      );
      expect(now.isSameDay(yesterday), isFalse);
    });

    test('startOfDay and endOfDay', () {
      final dt = DateTime(2026, 12, 23, 14, 30, 15);
      expect(dt.startOfDay, DateTime(2026, 12, 23));
      expect(dt.endOfDay, DateTime(2026, 12, 23, 23, 59, 59, 999));
    });
  });

  group('FutureGuardExtension', () {
    test('returns value on success and null on error', () async {
      final ok = await Future.value(42).guard();
      final err = await Future<int>.error(Exception('boom')).guard();

      expect(ok, 42);
      expect(err, isNull);
    });
  });

  group('Form & Controller extensions', () {
    test('TextEditingController.ext trimmedText and isNullOrEmpty', () {
      final controller = TextEditingController(text: '  hello  ');
      expect(controller.ext.trimmedText, 'hello');
      expect(controller.ext.isNullOrEmpty, isFalse);

      controller.text = '   ';
      expect(controller.ext.isNullOrEmpty, isTrue);
      controller.dispose();
    });

    testWidgets('GlobalKey<FormState>.ext.validateAndSave', (tester) async {
      final formKey = GlobalKey<FormState>();
      var savedValue = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                initialValue: 'kartal',
                validator: (v) => (v == null || v.isEmpty) ? 'err' : null,
                onSaved: (v) => savedValue = v ?? '',
              ),
            ),
          ),
        ),
      );

      expect(formKey.ext.validateAndSave(), isTrue);
      expect(savedValue, 'kartal');
    });
  });

  group('Widget sliver extensions', () {
    testWidgets('sliver and sliverPadding wrap widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CustomScrollView(
            slivers: [
              const Text('item').ext.sliver,
              const Text('padded').ext.sliverPadding(const EdgeInsets.all(8)),
            ],
          ),
        ),
      );

      expect(find.byType(SliverToBoxAdapter), findsNWidgets(2));
      expect(find.byType(SliverPadding), findsOneWidget);
      expect(find.text('item'), findsOneWidget);
      expect(find.text('padded'), findsOneWidget);
    });
  });
}
