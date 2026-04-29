import 'dart:io';
import 'package:flutter/material.dart';
import '../models/member.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

class MemberCard extends StatelessWidget {
  final MemberModel  member;
  final String?      statusLabel;
  final Color?       statusColor;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MemberCard({
    super.key,
    required this.member,
    this.statusLabel,
    this.statusColor,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            // ── Avatar ──────────────────────────────────────────
            _buildAvatar(),
            const SizedBox(width: 14),

            // ── Info ────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(member.fullName,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (statusLabel != null)
                        _buildStatusBadge(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(member.membershipNumber,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_rounded,
                          size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(member.phone,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      if (member.gender != null) ...[
                        const SizedBox(width: 10),
                        Icon(
                          member.gender == 'male'
                              ? Icons.male_rounded
                              : Icons.female_rounded,
                          size: 13,
                          color: member.gender == 'male'
                              ? AppColors.accent
                              : Colors.pinkAccent,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // ── Actions ─────────────────────────────────────────
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppColors.textHint, size: 20),
                color: AppColors.surfaceLight,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                onSelected: (v) {
                  if (v == 'edit' && onEdit != null) onEdit!();
                  if (v == 'delete' && onDelete != null) onDelete!();
                },
                itemBuilder: (_) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(children: [
                        Icon(Icons.edit_rounded,
                            size: 16, color: AppColors.textSecondary),
                        SizedBox(width: 8),
                        Text('Edit',
                            style: TextStyle(color: AppColors.textPrimary)),
                      ]),
                    ),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete_rounded,
                            size: 16, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Delete',
                            style: TextStyle(color: AppColors.error)),
                      ]),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final initials = AppFormatters.initials(member.fullName);
    if (member.photoPath != null && member.photoPath!.isNotEmpty) {
      return CircleAvatar(
        radius: 26,
        backgroundImage: FileImage(File(member.photoPath!)),
      );
    }
    return CircleAvatar(
      radius: 26,
      backgroundColor: AppColors.primary.withOpacity(0.15),
      child: Text(initials,
          style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 15)),
    );
  }

  Widget _buildStatusBadge() {
    final color = statusColor ?? AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(statusLabel!,
          style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w700)),
    );
  }
}
