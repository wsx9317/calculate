import 'package:flutter/material.dart';

/// 상업용 계산기 전용 버튼.
///
/// 공학용 [EngineerButton] 과 완전히 분리된 위젯이다.
/// 상업용은 버튼 수가 적으므로(4열 x 5행) 터치 영역을 크게,
/// 글자도 크게 잡는다. 높이는 그리드 셀이 결정한다.
enum CalculatorButtonKind { number, operator, equals, clear }

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = CalculatorButtonKind.number,
  });

  final String label;
  final VoidCallback onPressed;
  final CalculatorButtonKind kind;

  /// 공학용(10)보다 큰 모서리 — 상업용은 더 여유로운 느낌.
  static const double radius = 16;

  /// 공학용(17)보다 큰 글자.
  static const double fontSize = 26;

  Color get _background {
    switch (kind) {
      case CalculatorButtonKind.number:
        return Colors.white;
      case CalculatorButtonKind.operator:
        return const Color(0xFFEEF3FF);
      case CalculatorButtonKind.equals:
        return const Color(0xFF2F6FED);
      case CalculatorButtonKind.clear:
        return const Color(0xFFFFE6E6);
    }
  }

  Color get _foreground {
    switch (kind) {
      case CalculatorButtonKind.number:
        return const Color(0xFF1A1F2B);
      case CalculatorButtonKind.operator:
        return const Color(0xFF2F6FED);
      case CalculatorButtonKind.equals:
        return Colors.white;
      case CalculatorButtonKind.clear:
        return const Color(0xFFD64545);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return Material(
      color: _background,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: _foreground,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
