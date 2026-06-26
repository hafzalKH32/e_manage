import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/resource/resource_bloc.dart';
import '../../blocs/resource/resource_state.dart';
import '../../blocs/project/project_bloc.dart';
import '../../blocs/project/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/resource_model.dart';
import '../../data/models/project_model.dart';
import '../resources/resource_detail_screen.dart';
import '../projects/project_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(context),
            const Divider(color: AppColors.divider, height: 1),
            Expanded(
              child: _query.isEmpty ? _buildEmptyState() : _buildResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                        hintText: 'Search employees, projects…',
                        hintStyle: GoogleFonts.outfit(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.textMuted, size: 18),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_rounded, color: AppColors.border, size: 64),
          const SizedBox(height: 16),
          Text(
            'Search anything',
            style: GoogleFonts.outfit(
              color: AppColors.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try searching for employees, projects\nor departments',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: AppColors.textMuted,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final q = _query.toLowerCase();
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Resources ──────────────────────────────────────────
        BlocBuilder<ResourceBloc, ResourceState>(
          builder: (context, state) {
            if (state is! ResourceLoaded) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }
            final results = state.allResources.where((r) {
              return r.name.toLowerCase().contains(q) ||
                  r.type.label.toLowerCase().contains(q) ||
                  r.location.toLowerCase().contains(q) ||
                  r.skills.any((s) => s.toLowerCase().contains(q)) ||
                  (r.currentProjectName?.toLowerCase().contains(q) ?? false);
            }).toList();

            if (results.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }

            return SliverList(
              delegate: SliverChildListDelegate([
                _sectionHeader('Employees', results.length),
                ...results.map((r) => _ResourceResultTile(
                      resource: r,
                      query: q,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResourceDetailScreen(resource: r),
                        ),
                      ),
                    )),
                const SizedBox(height: 8),
              ]),
            );
          },
        ),

        // ── Projects ───────────────────────────────────────────
        BlocBuilder<ProjectBloc, ProjectState>(
          builder: (context, state) {
            if (state is! ProjectLoaded) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }
            final results = state.allProjects.where((p) {
              return p.name.toLowerCase().contains(q) ||
                  p.clientName.toLowerCase().contains(q) ||
                  p.category.toLowerCase().contains(q) ||
                  p.status.label.toLowerCase().contains(q) ||
                  p.teamLead.toLowerCase().contains(q);
            }).toList();

            if (results.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }

            return SliverList(
              delegate: SliverChildListDelegate([
                _sectionHeader('Projects', results.length),
                ...results.map((p) => _ProjectResultTile(
                      project: p,
                      query: q,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProjectDetailScreen(project: p),
                        ),
                      ),
                    )),
                const SizedBox(height: 8),
              ]),
            );
          },
        ),

        // ── No results fallback ────────────────────────────────
        Builder(builder: (context) {
          final rState = context.read<ResourceBloc>().state;
          final pState = context.read<ProjectBloc>().state;

          bool hasResources = rState is ResourceLoaded &&
              rState.allResources.any((r) =>
                  r.name.toLowerCase().contains(q) ||
                  r.type.label.toLowerCase().contains(q) ||
                  r.location.toLowerCase().contains(q) ||
                  r.skills.any((s) => s.toLowerCase().contains(q)));
          bool hasProjects = pState is ProjectLoaded &&
              pState.allProjects.any((p) =>
                  p.name.toLowerCase().contains(q) ||
                  p.clientName.toLowerCase().contains(q) ||
                  p.category.toLowerCase().contains(q));

          if (!hasResources && !hasProjects) {
            return SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_off_rounded,
                        color: AppColors.border, size: 56),
                    const SizedBox(height: 12),
                    Text(
                      'No results for "$_query"',
                      style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try a different keyword',
                      style: GoogleFonts.outfit(
                          color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _sectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Resource result tile ─────────────────────────────────────────────────────

class _ResourceResultTile extends StatelessWidget {
  final Resource resource;
  final String query;
  final VoidCallback onTap;

  const _ResourceResultTile({
    required this.resource,
    required this.query,
    required this.onTap,
  });

  Color get _typeColor {
    switch (resource.type) {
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _typeColor.withAlpha(25),
                shape: BoxShape.circle,
                border: Border.all(color: _typeColor.withAlpha(60), width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                resource.avatarInitials,
                style: GoogleFonts.outfit(
                  color: _typeColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(
                    text: resource.name,
                    query: query,
                    baseStyle: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${resource.type.icon} ${resource.type.label} · ${resource.location}',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.border, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Project result tile ──────────────────────────────────────────────────────

class _ProjectResultTile extends StatelessWidget {
  final Project project;
  final String query;
  final VoidCallback onTap;

  const _ProjectResultTile({
    required this.project,
    required this.query,
    required this.onTap,
  });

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.folder_open_rounded,
                  color: AppColors.textSecondary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(
                    text: project.name,
                    query: query,
                    baseStyle: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _statusColor,
                          shape: BoxShape.circle,
                        ),
                        margin: const EdgeInsets.only(right: 5),
                      ),
                      Text(
                        '${project.status.label} · ${project.clientName}',
                        style: GoogleFonts.outfit(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.border, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Highlighted text widget ──────────────────────────────────────────────────

class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle baseStyle;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.baseStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: baseStyle);

    final lower = text.toLowerCase();
    final qLower = query.toLowerCase();
    final index = lower.indexOf(qLower);

    if (index == -1) return Text(text, style: baseStyle);

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: text.substring(0, index), style: baseStyle),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: baseStyle.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: text.substring(index + query.length),
            style: baseStyle,
          ),
        ],
      ),
    );
  }
}
