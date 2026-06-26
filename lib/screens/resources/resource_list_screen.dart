import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/resource/resource_bloc.dart';
import '../../blocs/resource/resource_event.dart';
import '../../blocs/resource/resource_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/resource_model.dart';
import '../../widgets/emanage_loader.dart';
import 'resource_detail_screen.dart';

class ResourceListScreen extends StatefulWidget {
  const ResourceListScreen({super.key});

  @override
  State<ResourceListScreen> createState() => _ResourceListScreenState();
}

class _ResourceListScreenState extends State<ResourceListScreen> {
  final TextEditingController _searchController = TextEditingController();
  ResourceType? _selectedType;
  ResourceStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    context.read<ResourceBloc>().add(FilterResources(
          type: _selectedType,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Employees',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
          Text(
            'Employee list',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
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
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search employee',
                  hintStyle: GoogleFonts.outfit(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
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
          _buildTypeChip(null, 'All'),
          _buildTypeChip(ResourceType.designer, 'Design'),
          _buildTypeChip(ResourceType.projectManager, 'Marketing'),
          _buildTypeChip(ResourceType.developer, 'Development'),
          _buildTypeChip(ResourceType.qa, 'QA'),
          _buildTypeChip(ResourceType.devOps, 'DevOps'),
        ],
      ),
    );
  }

  Widget _buildTypeChip(ResourceType? type, String label) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedType = type);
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
    return BlocBuilder<ResourceBloc, ResourceState>(
      builder: (context, state) {
        if (state is ResourceLoading) {
          return const EManagePageLoader(message: 'Loading employees…');
        }
        if (state is ResourceLoaded) {
          if (state.filteredResources.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off_rounded, color: AppColors.border, size: 56),
                  const SizedBox(height: 12),
                  Text('No employees found',
                      style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w600)),
                  Text('Try adjusting filters',
                      style: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 13)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.bgCard,
            onRefresh: () async =>
                context.read<ResourceBloc>().add(const RefreshResources()),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: state.filteredResources.length,
              itemBuilder: (context, index) => _EmployeeRow(
                resource: state.filteredResources[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResourceDetailScreen(
                        resource: state.filteredResources[index]),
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

class _EmployeeRow extends StatelessWidget {
  final Resource resource;
  final VoidCallback onTap;

  const _EmployeeRow({required this.resource, required this.onTap});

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

  Color get _statusColor {
    switch (resource.status) {
      case ResourceStatus.available:
        return AppColors.success;
      case ResourceStatus.allocated:
        return AppColors.info;
      case ResourceStatus.partiallyAllocated:
        return AppColors.warning;
      case ResourceStatus.onLeave:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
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
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.name,
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${resource.type.icon} ${resource.type.label}',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _statusColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
