// ignore_for_file: prefer_const_constructors, prefer_const_constructors_in_immutables
// ui_builder:runtime_text_overrides=true
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(uiBuilderDraftText('IoTDev'),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(uiBuilderDraftText('Simple Todo App')),
              SizedBox(height: 8),
              Text(uiBuilderDraftText('Track your daily tasks with a clean flow.'),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WelcomeScreen(),
                    ),
                  );
                },
                child: Text(uiBuilderDraftText('Get Started')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Auto-generated runtime stubs for missing classes
class WelcomeScreen extends StatelessWidget {
  WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(uiBuilderDraftText('WelcomeScreen (stub)'))));
  }
}



final ValueNotifier<Map<String, String>> uiBuilderDraftTextOverrides =
    ValueNotifier(<String, String>{});

String uiBuilderDraftText(String original) {
  return uiBuilderDraftTextOverrides.value[original] ?? original;
}

void updateUiBuilderDraftTextOverrides(Map<String, String> overrides) {
  uiBuilderDraftTextOverrides.value = Map<String, String>.from(overrides);
}

void clearUiBuilderDraftTextOverrides() {
  uiBuilderDraftTextOverrides.value = <String, String>{};
}

class UiBuilderDraftOverrideScope extends StatelessWidget {
  const UiBuilderDraftOverrideScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, String>>(
      valueListenable: uiBuilderDraftTextOverrides,
      builder: (context, value, child) => child!,
      child: child,
    );
  }
}
