import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/language.dart';

class LanguageSelectorButton extends StatelessWidget {
  final Language language;
  final bool isSource;
  final VoidCallback onTap;

  const LanguageSelectorButton({
    super.key,
    required this.language,
    required this.isSource,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSource ? AppColors.primary : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              language.nativeName,
              style: TextStyle(
                color: isSource ? Colors.white : AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              color: isSource ? Colors.white : AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
