import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../utill/calculator_utils.dart';

enum CalculatorMode { business, engineering }

class CalculatorProvider extends ChangeNotifier {
  CalculatorMode _mode = CalculatorMode.business;
  String _display = '0';
  String? _pendingOperator;
  String? _completedExpressionPreview;
  double _storedValue = 0;
  double _memory = 0;
  bool _isNewInput = true;

  String get display => _display;
  String get clearButtonLabel {
    if (_display == 'Error' || !_isNewInput || _completedExpressionPreview != null) {
      return 'CE';
    }

    return 'C';
  }

  String? get expressionPreview {
    if (_pendingOperator == null) {
      return _completedExpressionPreview;
    }

    final storedText = formatCalculatorNumber(_storedValue);
    final operatorText = _formatOperatorForPreview(_pendingOperator!);
    if (_isNewInput) {
      return '$storedText $operatorText';
    }

    return '$storedText $operatorText $_display';
  }

  double get memory => _memory;
  CalculatorMode get mode => _mode;
  bool get isEngineeringMode => _mode == CalculatorMode.engineering;

  void toggleMode() {
    _mode = _mode == CalculatorMode.business ? CalculatorMode.engineering : CalculatorMode.business;
    _display = '0';
    _pendingOperator = null;
    _completedExpressionPreview = null;
    _storedValue = 0;
    _isNewInput = true;
    notifyListeners();
  }

  void appendDigit(String digit) {
    _completedExpressionPreview = null;

    if (_display == 'Error') {
      _display = '0';
      _isNewInput = true;
    }

    if (_isNewInput) {
      _display = digit == '.' ? '0.' : digit;
      _isNewInput = false;
    } else {
      if (digit == '.' && _display.contains('.')) {
        notifyListeners();
        return;
      }
      _display += digit;
    }

    if (_display.isEmpty) {
      _display = '0';
    }

    notifyListeners();
  }

  /// 마지막 한 글자를 지운다. 잘못 누른 숫자를 통째로 날리지 않고
  /// 한 자리씩 되돌리기 위한 기능(⌫).
  void backspace() {
    _completedExpressionPreview = null;

    if (_display == 'Error') {
      clear();
      return;
    }

    final isSingleDigit = _display.length <= 1;
    final isSingleNegativeDigit = _display.length == 2 && _display.startsWith('-');

    if (isSingleDigit || isSingleNegativeDigit) {
      _display = '0';
      _isNewInput = true;
    } else {
      _display = _display.substring(0, _display.length - 1);
      _isNewInput = false;
    }

    notifyListeners();
  }

  void inputOperator(String operatorSymbol) {
    _completedExpressionPreview = null;

    if (_pendingOperator != null && !_isNewInput) {
      calculateResult();
    }

    _storedValue = parseDisplay();
    _pendingOperator = operatorSymbol;
    _isNewInput = true;
    notifyListeners();
  }

  void calculateResult() {
    if (_pendingOperator == null) {
      return;
    }

    final leftText = formatCalculatorNumber(_storedValue);
    final currentValue = parseDisplay();
    final rightText = _display;
    final operatorText = _formatOperatorForPreview(_pendingOperator!);
    final result = applyCalculatorOperator(_storedValue, currentValue, _pendingOperator!);
    _display = formatCalculatorNumber(result);
    _completedExpressionPreview = '$leftText $operatorText $rightText =';
    _storedValue = result;
    _pendingOperator = null;
    _isNewInput = true;
    notifyListeners();
  }

  void clear() {
    _display = '0';
    _pendingOperator = null;
    _completedExpressionPreview = null;
    _storedValue = 0;
    _isNewInput = true;
    notifyListeners();
  }

  void clearEntry() {
    _display = '0';
    _completedExpressionPreview = null;
    _isNewInput = true;
    notifyListeners();
  }

  void toggleSign() {
    _completedExpressionPreview = null;
    final value = parseDisplay();
    _display = formatCalculatorNumber(-value);
    notifyListeners();
  }

  void percentage() => _applyUnary((value) => value / 100);

  void squareRoot() => _applyUnary(math.sqrt);

  void square() => _applyUnary((value) => value * value);

  void reciprocal() => _applyUnary((value) => value == 0 ? double.nan : 1 / value);

  void sin() => _applyUnary((value) => math.sin(value * math.pi / 180));

  void cos() => _applyUnary((value) => math.cos(value * math.pi / 180));

  void tan() => _applyUnary((value) => math.tan(value * math.pi / 180));

  void naturalLog() => _applyUnary((value) => value <= 0 ? double.nan : math.log(value));

  void log10() => _applyUnary((value) => value <= 0 ? double.nan : math.log(value) / math.ln10);

  void inputPi() {
    _completedExpressionPreview = null;
    _display = formatCalculatorNumber(math.pi);
    _isNewInput = true;
    notifyListeners();
  }

  /// 단항 연산 공통 처리. 결과를 낸 뒤에는 새 입력 상태로 두어
  /// 이어서 누른 숫자가 결과 뒤에 달라붙지 않게 한다.
  void _applyUnary(double Function(double value) operation) {
    _completedExpressionPreview = null;
    final result = operation(parseDisplay());
    _display = formatCalculatorNumber(result);
    _isNewInput = true;
    notifyListeners();
  }

  void memoryAdd() {
    _memory += parseDisplay();
    notifyListeners();
  }

  void memorySubtract() {
    _memory -= parseDisplay();
    notifyListeners();
  }

  void memoryRecall() {
    _completedExpressionPreview = null;
    _display = formatCalculatorNumber(_memory);
    _isNewInput = true;
    notifyListeners();
  }

  void memoryClear() {
    _memory = 0;
    notifyListeners();
  }

  double parseDisplay() {
    return double.tryParse(_display) ?? 0;
  }

  String _formatOperatorForPreview(String operatorSymbol) {
    if (operatorSymbol == '^') {
      return 'xʸ';
    }

    return operatorSymbol;
  }
}
