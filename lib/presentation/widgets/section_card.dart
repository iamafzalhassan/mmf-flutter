import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/presentation/widgets/section_header.dart';
import 'package:mmf/presentation/widgets/surface_card.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.number, required this.title, required this.children});

  final String number;
  final String title;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SectionHeader(number: number, title: title), const SizedBox(height: AppSpacing.xxl), ...children]));
}
