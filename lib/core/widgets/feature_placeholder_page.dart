import 'package:flutter/material.dart';
import 'package:vyra/core/extension/text_style_extension.dart';

class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            subtitle ?? '$title foundation is ready',
            style: context.font16Regular,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
