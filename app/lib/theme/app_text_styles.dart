import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const pageTitle = TextStyle(
    color: AppColors.text,
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );
  static const sectionTitle = TextStyle(
    color: AppColors.text,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static const cardTitle = TextStyle(
    color: AppColors.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    color: AppColors.text,
    fontSize: 14,
    height: 1.45,
  );
  static const secondary = TextStyle(
    color: AppColors.secondaryText,
    fontSize: 13,
    height: 1.4,
  );
}
