import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../blocs/project/project_bloc.dart';
import '../../blocs/project/project_event.dart';
import '../../blocs/project/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/project_model.dart';
import '../../widgets/emanage_loader.dart';
import 'project_detail_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final TextEditingController _searchController = TextEditingController();
  ProjectStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    context.read<ProjectBloc>().add(FilterProjects(
          status: _selectedStatus,
          searchQuery: _searchController.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildFilterChips(),
            const SizedBox(height: 8),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {},
            child: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Projects',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              BlocBuilder<ProjectBloc, ProjectState>(
                builder: (context, state) {
                  final count = state is ProjectLoaded
                      ? state.filteredProjects.length
                      : 0;
                  return Text(
                    '$count total',
                    style: GoogleFonts.outfit(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => _applyFilter(),
                style: GoogleFonts.outfit(
                    color: AppColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search by project or client…',
                  hintStyle: GoogleFonts.outfit(
                      color: AppColors.textMuted, fontSize: 14),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(
        children: [
          _chip(null, 'All'),
          _chip(ProjectStatus.active, 'Active'),
          _chip(ProjectStatus.planning, 'Planning'),
          _chip(ProjectStatus.onHold, 'On Hold'),
          _chip(ProjectStatus.completed, 'Completed'),
        ],
      ),
    );
  }

  Widget _chip(ProjectStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedStatus = status);
        _applyFilter();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return BlocBuilder<ProjectBloc, ProjectState>(
      builder: (context, state) {
        if (state is ProjectLoading) {
          return const EManagePageLoader(message: 'Loading projects…');
        }
        if (state is ProjectLoaded) {
          if (state.filteredProjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder_off_outlined,
                      color: AppColors.border, size: 56),
                  const SizedBox(height: 12),
                  Text('No projects found',
                      style: GoogleFonts.outfit(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.bgCard,
            onRefresh: () async =>
                context.read<ProjectBloc>().add(const RefreshProjects()),
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              itemCount: state.filteredProjects.length,
              itemBuilder: (context, index) => _ProjectCard(
                project: state.filteredProjects[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProjectDetailScreen(
                        project: state.filteredProjects[index]),
                  ),
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onTap;

  const _ProjectCard({required this.project, required this.onTap});

  Color get _statusColor {
    switch (project.status) {
      case ProjectStatus.active:
        return AppColors.success;
      case ProjectStatus.planning:
        return AppColors.info;
      case ProjectStatus.onHold:
        return AppColors.warning;
      case ProjectStatus.completed:
        return AppColors.textSecondary;
      case ProjectStatus.cancelled:
        return AppColors.danger;
    }
  }

  Color get _priorityColor {
    switch (project.priority) {
      case ProjectPriority.critical:
        return AppColors.danger;
      case ProjectPriority.high:
        return AppColors.warning;
      case ProjectPriority.medium:
        return AppColors.info;
      case ProjectPriority.low:
        return AppColors.success;
    }
  }

  String get _emoji {
    switch (project.category) {
      case 'E-Commerce':
        return '🛒';
      case 'Healthcare':
        return '🏥';
      case 'Infrastructure':
        return '☁️';
      case 'FinTech':
        return '💰';
      case 'AI/ML':
        return '🤖';
      case 'Modernization':
        return '🔄';
      default:
        return '📁';
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = NumberFormat.compact();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        style: GoogleFonts.outfit(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        project.clientName,
                        style: GoogleFonts.outfit(
                            color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor.withAlpha(60)),
                  ),
                  child: Text(
                    project.status.label,
                    style: GoogleFonts.outfit(
                      color: _statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              project.description,
              style: GoogleFonts.outfit(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${project.completionPercentage}% complete',
                  style: GoogleFonts.outfit(
                      color: AppColors.textMuted, fontSize: 12),
                ),
                Text(
                  project.daysRemaining > 0
                      ? '${project.daysRemaining}d left'
                      : project.status == ProjectStatus.completed
                          ? 'Completed'
                          : 'Overdue',
                  style: GoogleFonts.outfit(
                    color: project.daysRemaining > 0 || project.status == ProjectStatus.completed
                        ? AppColors.textMuted
                        : AppColors.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: project.completionPercentage / 100,
                backgroundColor: AppColors.bgSurface,
                valueColor: AlwaysStoppedAnimation<Color>(
                  project.completionPercentage >= 100
                      ? AppColors.success
                      : AppColors.primary,
                ),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.people_outline_rounded,
                    color: AppColors.textMuted, size: 14),
                const SizedBox(width: 4),
                Text('${project.teamSize} members',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(width: 16),
                const Icon(Icons.attach_money_rounded,
                    color: AppColors.textMuted, size: 14),
                Text('\$${compact.format(project.budget)}',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 12)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _priorityColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    project.priority.label,
                    style: GoogleFonts.outfit(
                      color: _priorityColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
