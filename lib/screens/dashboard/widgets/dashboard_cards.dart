import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../widgets/emanage_loader.dart';

/// Skeleton card shown while data is loading on the dashboard.
class DashboardLoadingCard extends StatelessWidget {
  const DashboardLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 160,
      child: Center(
        child: EManageLoader(fontSize: 24),
      ),
    );
  }
}

/// Project / initiative card showing a title, completion percentage
/// and a stack of avatar circles.
class DashboardInitiativeCard extends StatelessWidget {
  final String title;
  final int percentage;
  final List<Color> avatarColors;
  final int extraCount;

  const DashboardInitiativeCard({
    super.key,
    required this.title,
    required this.percentage,
    required this.avatarColors,
    required this.extraCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percentage%',
                style: GoogleFonts.outfit(
                  color: AppColors.textSecondary,
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _AvatarStack(colors: avatarColors, extraCount: extraCount),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  final List<Color> colors;
  final int extraCount;

  const _AvatarStack({required this.colors, required this.extraCount});

  @override
  Widget build(BuildContext context) {
    final shown = colors.take(3).toList();
    return SizedBox(
      height: 32,
      child: Stack(
        children: [
          ...shown.asMap().entries.map((e) {
            return Positioned(
              left: e.key * 22.0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: e.value,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bgCard, width: 2),
                ),
              ),
            );
          }),
          if (extraCount > 0)
            Positioned(
              left: shown.length * 22.0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bgCard, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extraCount',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small card showing a department icon, name, and member count subtitle.
class DashboardDepartmentCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final String subtitle;

  const DashboardDepartmentCard({
    super.key,
    required this.icon,
    required this.name,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 28),
          const SizedBox(height: 20),
          Text(
            name,
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.outfit(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
