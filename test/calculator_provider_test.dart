import 'package:calculate/main.dart';
import 'package:calculate/widget/calculator_button.dart';
import 'package:calculate/widget/engineer_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorProvider', () {
    test('starts with zero and appends digits correctly', () {
      final provider = CalculatorProvider();

      expect(provider.display, '0');

      provider.appendDigit('2');
      provider.appendDigit('5');

      expect(provider.display, '25');
    });

    test('supports basic arithmetic and memory functions', () {
      final provider = CalculatorProvider();

      provider.appendDigit('5');
      provider.inputOperator('+');
      provider.appendDigit('3');
      provider.calculateResult();
      expect(provider.display, '8');

      provider.memoryAdd();
      expect(provider.memory, 8.0);

      provider.clear();
      provider.appendDigit('2');
      provider.memoryRecall();
      expect(provider.display, '8');

      provider.memorySubtract();
      expect(provider.memory, 0.0);
    });

    test('switches between business and engineering modes', () {
      final provider = CalculatorProvider();

      expect(provider.mode, CalculatorMode.business);
      provider.toggleMode();
      expect(provider.mode, CalculatorMode.engineering);
    });

    test('backspace removes one character at a time', () {
      final provider = CalculatorProvider();

      provider.appendDigit('1');
      provider.appendDigit('2');
      provider.appendDigit('3');
      expect(provider.display, '123');

      provider.backspace();
      expect(provider.display, '12');

      provider.backspace();
      provider.backspace();
      expect(provider.display, '0');

      // 이미 0이면 더 지워도 0을 유지한다.
      provider.backspace();
      expect(provider.display, '0');
    });

    test('backspace keeps typing usable after deleting', () {
      final provider = CalculatorProvider();

      provider.appendDigit('1');
      provider.appendDigit('9');
      provider.backspace();
      provider.appendDigit('7');

      expect(provider.display, '17');
    });

    test('unary result is replaced by the next digit, not appended to', () {
      final provider = CalculatorProvider();

      provider.appendDigit('9');
      provider.squareRoot();
      expect(provider.display, '3');

      provider.appendDigit('5');
      expect(provider.display, '5');
    });

    test('supports the power operator used by the x-to-the-y button', () {
      final provider = CalculatorProvider();

      provider.appendDigit('2');
      provider.inputOperator('^');
      provider.appendDigit('1');
      provider.appendDigit('0');
      provider.calculateResult();

      expect(provider.display, '1024');
    });
  });

  group('Calculator UI', () {
    testWidgets('business mode shows memory controls and a backspace key', (tester) async {
      await tester.pumpWidget(const CalculatorApp());

      expect(find.byType(Switch), findsOneWidget);
      expect(find.text('MR'), findsOneWidget);
      expect(find.text('M+'), findsOneWidget);
      expect(find.text('⌫'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('engineering mode drops memory controls but keeps backspace', (tester) async {
      await tester.pumpWidget(const CalculatorApp());
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('MR'), findsNothing);
      expect(find.text('M+'), findsNothing);
      expect(find.text('M-'), findsNothing);
      expect(find.text('MC'), findsNothing);
      expect(find.text('⌫'), findsOneWidget);
    });

    testWidgets('each mode uses its own button widget, never the other one', (tester) async {
      await tester.pumpWidget(const CalculatorApp());

      expect(find.byType(CalculatorButton), findsWidgets);
      expect(find.byType(EngineerButton), findsNothing);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.byType(EngineerButton), findsWidgets);
      expect(find.byType(CalculatorButton), findsNothing);
    });

    test('engineering buttons are visibly smaller than business buttons', () {
      expect(EngineerButton.radius, lessThan(CalculatorButton.radius));
      expect(EngineerButton.fontSize, lessThan(CalculatorButton.fontSize));
    });

    testWidgets('neither mode scrolls or overflows on a small phone screen', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CalculatorApp());
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<GridView>(find.byType(GridView)).physics,
        isA<NeverScrollableScrollPhysics>(),
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<GridView>(find.byType(GridView)).physics,
        isA<NeverScrollableScrollPhysics>(),
      );
    });

    testWidgets('tapping digits then backspace updates the display', (tester) async {
      await tester.pumpWidget(const CalculatorApp());

      await tester.tap(find.text('7'));
      await tester.tap(find.text('8'));
      await tester.pump();
      expect(find.text('78'), findsOneWidget);

      await tester.tap(find.text('⌫'));
      await tester.pump();
      expect(find.text('7'), findsWidgets);
      expect(find.text('78'), findsNothing);
    });
  });
}
