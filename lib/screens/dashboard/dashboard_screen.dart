import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/resource/resource_bloc.dart';
import '../../blocs/resource/resource_state.dart';
import '../../blocs/project/project_bloc.dart';
import '../../blocs/project/project_state.dart';
import '../../blocs/allocation/allocation_bloc.dart';
import '../../blocs/allocation/allocation_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/project_model.dart';
import '../../data/models/resource_model.dart';
import '../../data/models/allocation_model.dart';
import '../../widgets/emanage_loader.dart';
import '../app_shell.dart';
import '../search/search_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openSearch(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const SearchScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildSearchBar(context)),
            SliverToBoxAdapter(child: _buildInitiatives(context)),
            SliverToBoxAdapter(child: _buildDepartments(context)),
            SliverToBoxAdapter(child: _buildRecentAllocations(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              'Welcome,',
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              GestureDetector(
                onTap: () {},
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_outlined,
                      size: 26,
                      color: AppColors.textPrimary,
                    ),
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.bgPrimary, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1.5),
                  color: AppColors.bgCard,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Tappable search bar that opens SearchScreen ──────────────────────────

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: GestureDetector(
        onTap: () => _openSearch(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded,
                  color: AppColors.textMuted, size: 20),
              const SizedBox(width: 10),
              Text(
                'Search by name or job title',
                style: GoogleFonts.outfit(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Initiatives section → navigates to Projects tab ─────────────────────

  Widget _buildInitiatives(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Initiatives',
            onSeeAll: () => AppShellController.of(context)?.switchTab(2),
          ),
          const SizedBox(height: 14),
          BlocBuilder<ProjectBloc, ProjectState>(
            builder: (context, state) {
              if (state is ProjectLoading) return const _LoadingCard();
              if (state is ProjectLoaded) {
                final active = state.allProjects
                    .where((p) => p.status == ProjectStatus.active)
                    .take(2)
                    .toList();

                final p1 = active.isNotEmpty ? active[0] : null;
                final p2 = active.length > 1 ? active[1] : null;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _InitiativeCard(
                        title: p1?.name ?? 'E-Commerce Platform',
                        percentage: p1?.completionPercentage ?? 58,
                        avatarColors: const [
                          AppColors.devColor,
                          AppColors.designColor,
                          AppColors.qaColor,
                          AppColors.pmColor,
                        ],
                        extraCount:
                            ((p1?.teamSize ?? 4) - 3).clamp(0, 999),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InitiativeCard(
                        title: p2?.name ?? 'Current Interview',
                        percentage: p2?.completionPercentage ?? 31,
                        avatarColors: const [
                          AppColors.pmColor,
                          AppColors.devOpsColor,
                          AppColors.designColor,
                        ],
                        extraCount: 0,
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  // ── Departments section → navigates to Resources tab ─────────────────────

  Widget _buildDepartments(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Departments',
            onSeeAll: () => AppShellController.of(context)?.switchTab(1),
          ),
          const SizedBox(height: 14),
          BlocBuilder<ResourceBloc, ResourceState>(
            builder: (context, state) {
              if (state is ResourceLoaded) {
                final devCount = state.allResources
                    .where((r) => r.type == ResourceType.developer)
                    .length;
                final designCount = state.allResources
                    .where((r) => r.type == ResourceType.designer)
                    .length;
                final qaCount = state.allResources
                    .where((r) => r.type == ResourceType.qa)
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: _DepartmentCard(
                        icon: Icons.code_rounded,
                        name: 'Development',
                        subtitle: '$devCount techies',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DepartmentCard(
                        icon: Icons.draw_outlined,
                        name: 'UI/UX Design',
                        subtitle: '$designCount creatives',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DepartmentCard(
                        icon: Icons.bug_report_outlined,
                        name: 'QA Testing',
                        subtitle: '$qaCount checkers',
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  // ── Recent Allocations → navigates to Allocations tab ───────────────────

  Widget _buildRecentAllocations(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Recent Allocations',
            onSeeAll: () => AppShellController.of(context)?.switchTab(3),
          ),
          const SizedBox(height: 14),
          BlocBuilder<AllocationBloc, AllocationState>(
            builder: (context, state) {
              if (state is AllocationLoaded) {
                if (state.allAllocations.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'No allocations yet',
                        style: GoogleFonts.outfit(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: state.allAllocations
                      .take(4)
                      .map((a) => _AllocationRow(allocation: a))
                      .toList(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

// ─── Reusable sub-widgets ──────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'see all',
              style: GoogleFonts.outfit(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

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

class _InitiativeCard extends StatelessWidget {
  final String title;
  final int percentage;
  final List<Color> avatarColors;
  final int extraCount;

  const _InitiativeCard({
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
          _buildAvatarStack(),
        ],
      ),
    );
  }

  Widget _buildAvatarStack() {
    final shown = avatarColors.take(3).toList();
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

class _DepartmentCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final String subtitle;

  const _DepartmentCard({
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

class _AllocationRow extends StatelessWidget {
  final ResourceAllocation allocation;

  const _AllocationRow({required this.allocation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: Text(
              allocation.resourceName
                  .split(' ')
                  .map((w) => w[0])
                  .take(2)
                  .join(),
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allocation.resourceName,
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${allocation.role} · ${allocation.projectName}',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              allocation.isRemote ? 'Remote' : 'Onsite',
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
