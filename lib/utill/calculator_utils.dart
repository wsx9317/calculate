import 'dart:math' as math;

double applyCalculatorOperator(double left, double right, String operatorSymbol) {
  switch (operatorSymbol) {
    case '+':
      return left + right;
    case '-':
      return left - right;
    case '×':
      return left * right;
    case '÷':
      return right == 0 ? double.nan : left / right;
    case '^':
      return math.pow(left, right).toDouble();
    default:
      return right;
  }
}

String formatCalculatorNumber(double value) {
  if (value.isNaN || value.isInfinite) {
    return 'Error';
  }

  if (value == 0) {
    return '0';
  }

  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }

  return value.toString();
}
