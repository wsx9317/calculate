import 'package:flutter/material.dart';

/// 공학용 계산기 전용 버튼.
///
/// 상업용 [CalculatorButton] 과 의도적으로 완전히 분리된 위젯이다.
/// 공학 화면은 버튼 수가 많으므로(5열 x 6행) 이 버튼은
/// 고정 높이를 갖지 않고 그리드 셀 크기를 그대로 채운다.
/// 덕분에 화면이 작아져도 넘치거나 스크롤이 생기지 않는다.
enum EngineerButtonKind { number, function, operator, equals, clear }

class EngineerButton extends StatelessWidget {
  const EngineerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = EngineerButtonKind.number,
  });

  final String label;
  final VoidCallback onPressed;
  final EngineerButtonKind kind;

  /// 상업용(16)보다 작은 모서리 — 공학용은 더 촘촘한 느낌.
  static const double radius = 10;

  /// 상업용(26)보다 작은 글자 — 실제 크기는 FittedBox 가 셀에 맞춰 더 줄인다.
  static const double fontSize = 17;

  Color get _background {
    switch (kind) {
      case EngineerButtonKind.number:
        return Colors.white;
      case EngineerButtonKind.function:
        return const Color(0xFFE9EEF8);
      case EngineerButtonKind.operator:
        return const Color(0xFFDBE6FF);
      case EngineerButtonKind.equals:
        return const Color(0xFF2F6FED);
      case EngineerButtonKind.clear:
        return const Color(0xFFFFE6E6);
    }
  }

  Color get _foreground {
    switch (kind) {
      case EngineerButtonKind.number:
        return const Color(0xFF1A1F2B);
      case EngineerButtonKind.function:
        return const Color(0xFF41506E);
      case EngineerButtonKind.operator:
        return const Color(0xFF2F6FED);
      case EngineerButtonKind.equals:
        return Colors.white;
      case EngineerButtonKind.clear:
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
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: _foreground,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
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
