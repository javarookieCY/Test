import 'package:flutter/material.dart';
import 'package:flutter_application_1/survey/survey_screen.dart';
import 'package:flutter_application_1/utils/constants.dart';

class BlankPage extends StatelessWidget {
  const BlankPage({super.key});

  void _openSurvey(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) {
          return const Survey();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ElementColors.background,
      child: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            _openSurvey(context);
          },
          label: const Text('重新填寫問卷'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ElementColors.calorieRing,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
