import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common/calculator_provider.dart';
import '../utill/calculator_utils.dart';
import '../widget/calculator_button.dart';
import '../widget/memory_button.dart';

/// 상업용 계산기 화면.
///
/// 공학용 화면과 레이아웃/버튼 위젯을 공유하지 않는다.
/// - 버튼: [CalculatorButton] 전용 (공학용 EngineerButton 사용 금지)
/// - 4열 x 5행 = 20개 버튼, 공학용보다 크고 여유롭게
/// - 메모리 기능(MR/M+/M-/MC)은 상업용에만 있다
/// - 스크롤 없음: 남은 높이를 5등분해 셀 크기를 직접 계산한다
class BusinessCalculatorScreen extends StatelessWidget {
  const BusinessCalculatorScreen({super.key});

  static const int _columns = 4;
  static const double _spacing = 8;
  static const int _clearButtonIndex = 0;

  static const List<List<String>> _rows = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  static const Set<String> _operators = {'+', '-', '×', '÷', '%', '±'};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();

    return Column(
      children: [
        _BusinessDisplay(value: provider.display, memory: provider.memory, expressionPreview: provider.expressionPreview),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: MemoryButton(label: 'MR', onPressed: provider.memoryRecall)),
            Expanded(child: MemoryButton(label: 'M+', onPressed: provider.memoryAdd)),
            Expanded(child: MemoryButton(label: 'M-', onPressed: provider.memorySubtract)),
            Expanded(child: MemoryButton(label: 'MC', onPressed: provider.memoryClear)),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rowCount = _rows.length;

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

                  return CalculatorButton(label: label, kind: _kindOf(label), onPressed: () => _handleTap(provider, label));
                },
              );
            },
          ),
        ),
      ],
    );
  }

  CalculatorButtonKind _kindOf(String label) {
    if (label == '=') return CalculatorButtonKind.equals;
    if (label == 'C' || label == 'CE' || label == '⌫') return CalculatorButtonKind.clear;
    if (_operators.contains(label)) return CalculatorButtonKind.operator;
    return CalculatorButtonKind.number;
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
      case '=':
        provider.calculateResult();
        return;
      case '%':
        provider.percentage();
        return;
      case '±':
        provider.toggleSign();
        return;
      default:
        provider.appendDigit(label);
    }
  }
}

class _BusinessDisplay extends StatelessWidget {
  const _BusinessDisplay({required this.value, required this.memory, required this.expressionPreview});

  final String value;
  final double memory;
  final String? expressionPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 124,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          SizedBox(
            height: 18,
            child:
                memory != 0 ? Text('M ${formatCalculatorNumber(memory)}', style: const TextStyle(fontSize: 13, color: Colors.grey)) : null,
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
                  style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
