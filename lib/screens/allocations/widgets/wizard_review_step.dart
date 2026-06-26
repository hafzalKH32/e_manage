import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/resource_model.dart';

/// Wizard Step 4 — summary of all selections before final submission.
class WizardReviewStep extends StatelessWidget {
  final Resource? resource;
  final Project? project;
  final String role;
  final double percentage;
  final bool isRemote;
  final DateTime startDate;
  final DateTime endDate;

  const WizardReviewStep({
    super.key,
    required this.resource,
    required this.project,
    required this.role,
    required this.percentage,
    required this.isRemote,
    required this.startDate,
    required this.endDate,
  });

  Color _typeColor(Resource r) {
    switch (r.type) {
      case ResourceType.developer:
        return AppColors.devColor;
      case ResourceType.designer:
        return AppColors.designColor;
      case ResourceType.qa:
        return AppColors.qaColor;
      case ResourceType.projectManager:
        return AppColors.pmColor;
      case ResourceType.devOps:
        return AppColors.devOpsColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('MMM d, yyyy');
    final tc = _typeColor(resource!);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Team Member
          WizardReviewSection(
            title: 'Team Member',
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tc.withAlpha(25),
                    shape: BoxShape.circle,
                    border: Border.all(color: tc.withAlpha(60)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    resource!.avatarInitials,
                    style: GoogleFonts.outfit(
                        color: tc,
                        fontSize: 15,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(resource!.name,
                        style: GoogleFonts.outfit(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    Text('${resource!.type.icon} ${resource!.type.label}',
                        style: GoogleFonts.outfit(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),

          // Project
          WizardReviewSection(
            title: 'Project',
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.folder_open_rounded,
                      color: AppColors.textSecondary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project!.name,
                          style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      Text(project!.clientName,
                          style: GoogleFonts.outfit(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Details
          WizardReviewSection(
            title: 'Details',
            child: Column(
              children: [
                WizardReviewRow(label: 'Role', value: role),
                WizardReviewRow(
                    label: 'Allocation',
                    value: '${percentage.toInt()}%'),
                WizardReviewRow(
                    label: 'Duration',
                    value:
                        '${dateFmt.format(startDate)} – ${dateFmt.format(endDate)}'),
                WizardReviewRow(
                    label: 'Work Type',
                    value: isRemote ? '🌐 Remote' : '🏢 On-site'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Confirmation note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.textMuted, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The resource\'s status will be updated to allocated once confirmed.',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Review Section ───────────────────────────────────────────────────────────

/// A labelled section card used inside [WizardReviewStep].
class WizardReviewSection extends StatelessWidget {
  final String title;
  final Widget child;

  const WizardReviewSection({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.outfit(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ─── Review Row ───────────────────────────────────────────────────────────────

/// A label/value row inside a [WizardReviewSection].
class WizardReviewRow extends StatelessWidget {
  final String label;
  final String value;

  const WizardReviewRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.outfit(
                  color: AppColors.textMuted, fontSize: 13)),
          Text(value,
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

// ─── Breadcrumb Chip ──────────────────────────────────────────────────────────

/// Small contextual chip shown in the wizard header to display prior selections.
class WizardBreadcrumbChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const WizardBreadcrumbChip({
    super.key,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
