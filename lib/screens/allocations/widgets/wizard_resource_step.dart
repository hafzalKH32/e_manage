import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/resource/resource_bloc.dart';
import '../../../blocs/resource/resource_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/resource_model.dart';
import '../../../widgets/emanage_loader.dart';

/// Wizard Step 1 — grid of available team members to select from.
class WizardResourceStep extends StatelessWidget {
  final Resource? selected;
  final Function(Resource) onSelect;

  const WizardResourceStep({
    super.key,
    required this.selected,
    required this.onSelect,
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
    return BlocBuilder<ResourceBloc, ResourceState>(
      builder: (context, state) {
        if (state is! ResourceLoaded) {
          return const EManagePageLoader(message: 'Finding available members…');
        }

        final available = state.allResources
            .where((r) => r.status == ResourceStatus.available)
            .toList();

        if (available.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.group_off_rounded,
                    color: AppColors.border, size: 56),
                const SizedBox(height: 12),
                Text('No available resources',
                    style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('All team members are currently allocated',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          physics: const BouncingScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemCount: available.length,
          itemBuilder: (context, i) {
            final r = available[i];
            final isSelected = selected?.id == r.id;
            final color = _typeColor(r);

            return GestureDetector(
              onTap: () => onSelect(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFF5F3F0)
                      : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: color.withAlpha(25),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: color.withAlpha(60), width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            r.avatarInitials,
                            style: GoogleFonts.outfit(
                              color: color,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AnimatedScale(
                          duration: const Duration(milliseconds: 180),
                          scale: isSelected ? 1.0 : 0.0,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check,
                                color: Colors.white, size: 13),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      r.name,
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${r.type.icon} ${r.type.label}',
                      style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
