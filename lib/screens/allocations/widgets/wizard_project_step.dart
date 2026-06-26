import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/project/project_bloc.dart';
import '../../../blocs/project/project_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/project_model.dart';
import '../../../widgets/emanage_loader.dart';

/// Wizard Step 2 — list of active/planning projects to allocate to.
class WizardProjectStep extends StatelessWidget {
  final Project? selected;
  final Function(Project) onSelect;

  const WizardProjectStep({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  Color _statusColor(Project p) {
    switch (p.status) {
      case ProjectStatus.active:
        return AppColors.success;
      case ProjectStatus.planning:
        return AppColors.info;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProjectBloc, ProjectState>(
      builder: (context, state) {
        if (state is! ProjectLoaded) {
          return const EManagePageLoader(message: 'Loading projects…');
        }

        final available = state.allProjects
            .where((p) =>
                p.status == ProjectStatus.active ||
                p.status == ProjectStatus.planning)
            .toList();

        if (available.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.folder_off_outlined,
                    color: AppColors.border, size: 56),
                const SizedBox(height: 12),
                Text('No active projects',
                    style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          itemCount: available.length,
          itemBuilder: (context, i) {
            final p = available[i];
            final isSelected = selected?.id == p.id;
            final sc = _statusColor(p);

            return GestureDetector(
              onTap: () => onSelect(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFF5F3F0)
                      : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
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
                          Text(
                            p.name,
                            style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                    color: sc, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${p.status.label} · ${p.clientName}',
                                style: GoogleFonts.outfit(
                                    color: AppColors.textSecondary,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: p.completionPercentage / 100,
                                    backgroundColor: AppColors.bgSurface,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            AppColors.primary),
                                    minHeight: 3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('${p.completionPercentage}%',
                                  style: GoogleFonts.outfit(
                                      color: AppColors.textMuted,
                                      fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isSelected)
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 13),
                      )
                    else
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.border, size: 20),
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
