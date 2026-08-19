import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common/calculator_provider.dart';
import 'business_calculator_screen.dart';
import 'engineering_calculator_screen.dart';

class CalculatorHomeScreen extends StatelessWidget {
  const CalculatorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  Switch.adaptive(
                    activeTrackColor: const Color(0xFF2F6FED),
                    value: provider.isEngineeringMode,
                    onChanged: (_) => provider.toggleMode(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(child: provider.isEngineeringMode ? const EngineeringCalculatorScreen() : const BusinessCalculatorScreen()),
            ],
          ),
        ),
      ),
    );
  }
}
