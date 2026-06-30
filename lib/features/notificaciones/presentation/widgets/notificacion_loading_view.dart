import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class NotificacionLoadingView extends StatelessWidget {
  const NotificacionLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _SkeletonBox(height: 140),
        SizedBox(height: 16),
        _SkeletonBox(height: 48),
        SizedBox(height: 16),
        _SkeletonBox(height: 100),
        SizedBox(height: 16),
        _SkeletonBox(height: 100),
        SizedBox(height: 16),
        _SkeletonBox(height: 100),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
