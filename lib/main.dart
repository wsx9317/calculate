import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'common/calculator_provider.dart';
import 'screen/calculator_home_screen.dart';

export 'common/calculator_provider.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CalculatorProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Pretendard', useMaterial3: true, colorSchemeSeed: const Color(0xFF2F6FED)),
        home: const CalculatorHomeScreen(),
      ),
    );
  }
}
