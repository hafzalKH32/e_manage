import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../blocs/allocation/allocation_bloc.dart';
import '../../blocs/allocation/allocation_event.dart';
import '../../blocs/allocation/allocation_state.dart';
import '../../blocs/resource/resource_bloc.dart';
import '../../blocs/resource/resource_event.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/allocation_model.dart';
import '../../widgets/emanage_loader.dart';
import 'new_allocation_wizard.dart';

class AllocationScreen extends StatelessWidget {
  const AllocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildSummaryRow(),
            Expanded(child: _buildList(context)),
          ],
        ),
      ),
    );
  }

  // ── Header with "New" button ────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resource Locations',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 3),
                BlocBuilder<AllocationBloc, AllocationState>(
                  builder: (context, state) {
                    final count = state is AllocationLoaded
                        ? state.allAllocations.length
                        : 0;
                    return Text(
                      '$count active allocations',
                      style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const NewAllocationWizard(),
                transitionsBuilder: (_, animation, __, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: child,
                  );
                },
                transitionDuration: const Duration(milliseconds: 380),
              ),
            ),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 17),
                  const SizedBox(width: 6),
                  Text(
                    'New',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Summary pills ─────────────────────────────────────────────────────────

  Widget _buildSummaryRow() {
    return BlocBuilder<AllocationBloc, AllocationState>(
      builder: (context, state) {
        final active = state is AllocationLoaded ? state.activeCount : 0;
        final remote = state is AllocationLoaded ? state.remoteCount : 0;
        final onsite = state is AllocationLoaded ? state.onsiteCount : 0;

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              _SummaryPill(label: '$active active', color: AppColors.success),
              const SizedBox(width: 8),
              _SummaryPill(label: '$remote remote', color: AppColors.info),
              const SizedBox(width: 8),
              _SummaryPill(label: '$onsite onsite', color: AppColors.warning),
            ],
          ),
        );
      },
    );
  }

  // ── Allocation list ───────────────────────────────────────────────────────

  Widget _buildList(BuildContext context) {
    return BlocConsumer<AllocationBloc, AllocationState>(
      listener: (context, state) {
        if (state is AllocationOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: GoogleFonts.outfit(color: Colors.white)),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AllocationLoading) {
          return const EManagePageLoader(message: 'Loading allocations…');
        }

        final List<ResourceAllocation> allocations;
        if (state is AllocationLoaded) {
          allocations = state.allAllocations;
        } else if (state is AllocationOperationSuccess) {
          allocations = state.allAllocations;
        } else {
          allocations = [];
        }

        if (allocations.isEmpty) {
          return _buildEmptyState(context);
        }

        return RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.bgCard,
          onRefresh: () async =>
              context.read<AllocationBloc>().add(const LoadAllocations()),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            itemCount: allocations.length,
            itemBuilder: (context, index) => _AllocationCard(
              allocation: allocations[index],
              onDeallocate: () =>
                  _showDeallocateDialog(context, allocations[index]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.hub_outlined, color: AppColors.border, size: 64),
          const SizedBox(height: 16),
          Text(
            'No allocations yet',
            style: GoogleFonts.outfit(
              color: AppColors.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "New" to allocate your first resource',
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const NewAllocationWizard(),
                transitionsBuilder: (_, animation, __, child) =>
                    SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                      parent: animation, curve: Curves.easeOutCubic)),
                  child: child,
                ),
                transitionDuration: const Duration(milliseconds: 380),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '+ Create Allocation',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeallocateDialog(
      BuildContext context, ResourceAllocation allocation) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgWhite,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove Allocation',
          style: GoogleFonts.outfit(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Remove ${allocation.resourceName} from ${allocation.projectName}?',
          style: GoogleFonts.outfit(
              color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.outfit(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger),
            onPressed: () {
              context
                  .read<AllocationBloc>()
                  .add(DeallocateResource(allocation.id));
              context
                  .read<ResourceBloc>()
                  .add(const RefreshResources());
              Navigator.pop(ctx);
            },
            child: Text('Remove',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Allocation Card ──────────────────────────────────────────────────────────

class _AllocationCard extends StatelessWidget {
  final ResourceAllocation allocation;
  final VoidCallback onDeallocate;

  const _AllocationCard({
    required this.allocation,
    required this.onDeallocate,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: avatar, name, remove button ─────────────────────────
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.bgSurface,
                  shape: BoxShape.circle,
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
              GestureDetector(
                onTap: onDeallocate,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.remove_rounded,
                      color: AppColors.danger, size: 16),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Location + remote badge ────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: AppColors.textMuted, size: 13),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  allocation.location,
                  style: GoogleFonts.outfit(
                      color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  allocation.isRemote ? '🌐 Remote' : '🏢 Onsite',
                  style: GoogleFonts.outfit(
                      color: AppColors.textSecondary, fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Progress bar + percentage ──────────────────────────────────
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: allocation.allocationPercentage / 100,
                    backgroundColor: AppColors.bgSurface,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary),
                    minHeight: 5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${allocation.allocationPercentage.toInt()}%',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ── Date range ────────────────────────────────────────────────
          Text(
            '${dateFormat.format(allocation.startDate)} – ${dateFormat.format(allocation.endDate)}',
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Pill ─────────────────────────────────────────────────────────────

class _SummaryPill extends StatelessWidget {
  final String label;
  final Color color;

  const _SummaryPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
