import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common/calculator_provider.dart';
import '../widget/engineer_button.dart';

/// 공학용 계산기 화면.
///
/// 상업용 화면과 레이아웃/버튼 위젯을 공유하지 않는다.
/// - 버튼: [EngineerButton] 전용 (상업용 CalculatorButton 사용 금지)
/// - 5열 x 6행 = 30개 버튼
/// - 스크롤 없음: 남은 높이를 6등분해 셀 크기를 직접 계산한다
class EngineeringCalculatorScreen extends StatelessWidget {
  const EngineeringCalculatorScreen({super.key});

  static const int _columns = 5;
  static const double _spacing = 6;
  static const int _clearButtonIndex = 0;

  /// 오른쪽 끝 열이 연산자 열, 왼쪽 3열이 숫자, 가운데가 함수.
  /// 괄호는 계산 엔진이 지원하지 않아 빼고, 대신 실제로 동작하는
  /// 공학 함수만 배치했다.
  static const List<List<String>> _rows = [
    ['C', '⌫', '%', '±', '÷'],
    ['sin', 'cos', 'tan', 'π', '×'],
    ['x²', 'xʸ', '√', '1/x', '-'],
    ['7', '8', '9', 'ln', '+'],
    ['4', '5', '6', 'log', '.'],
    ['1', '2', '3', '0', '='],
  ];

  static const Set<String> _operators = {'+', '-', '×', '÷'};
  static const Set<String> _functions = {'sin', 'cos', 'tan', 'π', 'x²', 'xʸ', '√', '1/x', 'ln', 'log', '%', '±'};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();

    return Column(
      children: [
        _EngineeringDisplay(value: provider.display, expressionPreview: provider.expressionPreview),
        const SizedBox(height: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rowCount = _rows.length;

              // 남은 공간을 정확히 나눠 셀 비율을 정하므로
              // 어떤 화면 크기에서도 넘치거나 스크롤이 생기지 않는다.
              final cellWidth = (constraints.maxWidth - _spacing * (_columns - 1)) / _columns;
              final cellHeight = (constraints.maxHeight - _spacing * (rowCount - 1)) / rowCount;
              final safeWidth = cellWidth > 0 ? cellWidth : 1.0;
              final safeHeight = cellHeight > 0 ? cellHeight : 1.0;

              return GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rowCount * _columns,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _columns,
                  crossAxisSpacing: _spacing,
                  mainAxisSpacing: _spacing,
                  childAspectRatio: safeWidth / safeHeight,
                ),
                itemBuilder: (context, index) {
                  final label = _labelAt(provider, index);

                  return EngineerButton(label: label, kind: _kindOf(label), onPressed: () => _handleTap(provider, label));
                },
              );
            },
          ),
        ),
      ],
    );
  }

  EngineerButtonKind _kindOf(String label) {
    if (label == '=') return EngineerButtonKind.equals;
    if (label == 'C' || label == 'CE' || label == '⌫') return EngineerButtonKind.clear;
    if (_operators.contains(label)) return EngineerButtonKind.operator;
    if (_functions.contains(label)) return EngineerButtonKind.function;
    return EngineerButtonKind.number;
  }

  String _labelAt(CalculatorProvider provider, int index) {
    if (index == _clearButtonIndex) {
      return provider.clearButtonLabel;
    }

    return _rows[index ~/ _columns][index % _columns];
  }

  void _handleTap(CalculatorProvider provider, String label) {
    switch (label) {
      case 'C':
        provider.clear();
        return;
      case 'CE':
        provider.clearEntry();
        return;
      case '⌫':
        provider.backspace();
        return;
      case '+':
      case '-':
      case '×':
      case '÷':
        provider.inputOperator(label);
        return;
      case 'xʸ':
        provider.inputOperator('^');
        return;
      case '=':
        provider.calculateResult();
        return;
      case '%':
        provider.percentage();
        return;
      case '±':
        provider.toggleSign();
        return;
      case '√':
        provider.squareRoot();
        return;
      case 'x²':
        provider.square();
        return;
      case '1/x':
        provider.reciprocal();
        return;
      case 'sin':
        provider.sin();
        return;
      case 'cos':
        provider.cos();
        return;
      case 'tan':
        provider.tan();
        return;
      case 'ln':
        provider.naturalLog();
        return;
      case 'log':
        provider.log10();
        return;
      case 'π':
        provider.inputPi();
        return;
      default:
        provider.appendDigit(label);
    }
  }
}

class _EngineeringDisplay extends StatelessWidget {
  const _EngineeringDisplay({required this.value, required this.expressionPreview});

  final String value;
  final String? expressionPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: 18,
            child:
                expressionPreview != null
                    ? Text(
                      expressionPreview!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    )
                    : null,
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
