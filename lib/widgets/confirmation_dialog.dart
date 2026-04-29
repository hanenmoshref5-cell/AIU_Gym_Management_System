import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';

class ConfirmationDialog extends StatelessWidget {
  final String     title;
  final String     message;
  final String     confirmLabel;
  final String     cancelLabel;
  final Color      confirmColor;
  final IconData?  icon;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel  = 'Cancel',
    this.confirmColor = AppColors.error,
    this.icon,
  });

  // ── Static helper ─────────────────────────────────────────────
  static Future<bool> show({
    required String title,
    required String message,
    String confirmLabel = 'Delete',
    String cancelLabel  = 'Cancel',
    Color  confirmColor = AppColors.error,
    IconData? icon      = Icons.warning_rounded,
  }) async {
    final result = await Get.dialog<bool>(
      ConfirmationDialog(
        title:        title,
        message:      message,
        confirmLabel: confirmLabel,
        cancelLabel:  cancelLabel,
        confirmColor: confirmColor,
        icon:         icon,
      ),
      barrierDismissible: false,
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: confirmColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: confirmColor, size: 28),
            ),
            const SizedBox(height: 16),
          ],
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
              textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(message,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textSecondary),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(result: false),
                  child: Text(cancelLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: confirmColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
