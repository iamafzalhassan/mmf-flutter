import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(header: true, child: Text(text, style: const TextStyle(color: AppColors.ink, fontSize: 32, fontWeight: FontWeight.w400, height: 1.15, letterSpacing: -0.6)));
}
