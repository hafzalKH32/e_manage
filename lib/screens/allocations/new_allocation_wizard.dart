import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/allocation/allocation_bloc.dart';
import '../../blocs/allocation/allocation_event.dart';
import '../../blocs/allocation/allocation_state.dart';
import '../../blocs/resource/resource_bloc.dart';
import '../../blocs/resource/resource_event.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/resource_model.dart';
import '../../data/models/project_model.dart';
import 'widgets/wizard_resource_step.dart';
import 'widgets/wizard_project_step.dart';
import 'widgets/wizard_configure_step.dart';
import 'widgets/wizard_review_step.dart';

class NewAllocationWizard extends StatefulWidget {
  const NewAllocationWizard({super.key});

  @override
  State<NewAllocationWizard> createState() => _NewAllocationWizardState();
}

class _NewAllocationWizardState extends State<NewAllocationWizard> {
  final PageController _pages = PageController();
  int _step = 0;

  Resource? _resource;
  Project? _project;
  double _percentage = 100;
  bool _isRemote = false;
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 90));
  final TextEditingController _roleCtrl = TextEditingController();

  static const _titles = [
    'Who are you\nallocating?',
    'Which project?',
    'Set details',
    'Review &\nconfirm',
  ];

  static const _subtitles = [
    'Choose an available team member',
    'Select an active or planning project',
    'Configure the allocation parameters',
    'Double-check before you submit',
  ];

  bool get _canContinue {
    switch (_step) {
      case 0:
        return _resource != null;
      case 1:
        return _project != null;
      case 2:
        return _roleCtrl.text.trim().isNotEmpty;
      default:
        return true;
    }
  }

  @override
  void initState() {
    super.initState();
    _roleCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pages.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (!_canContinue) return;
    if (_step == 3) {
      _submit();
      return;
    }
    setState(() => _step++);
    _pages.animateToPage(
      _step,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() => _step--);
    _pages.animateToPage(
      _step,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  void _submit() {
    context.read<AllocationBloc>().add(AllocateResource(
          resourceId: _resource!.id,
          projectId: _project!.id,
          percentage: _percentage,
          role: _roleCtrl.text.trim(),
          isRemote: _isRemote,
          startDate: _start,
          endDate: _end,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AllocationBloc, AllocationState>(
      listener: (ctx, state) {
        if (state is AllocationOperationSuccess) {
          context.read<ResourceBloc>().add(const RefreshResources());
          Navigator.pop(ctx);
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message,
                style: GoogleFonts.outfit(color: Colors.white)),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        } else if (state is AllocationError) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message,
                style: GoogleFonts.outfit(color: Colors.white)),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              _buildHeader(),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    WizardResourceStep(
                      selected: _resource,
                      onSelect: (r) {
                        setState(() => _resource = r);
                        Future.delayed(
                            const Duration(milliseconds: 200), _next);
                      },
                    ),
                    WizardProjectStep(
                      selected: _project,
                      onSelect: (p) {
                        setState(() => _project = p);
                        Future.delayed(
                            const Duration(milliseconds: 200), _next);
                      },
                    ),
                    WizardConfigureStep(
                      roleCtrl: _roleCtrl,
                      percentage: _percentage,
                      isRemote: _isRemote,
                      startDate: _start,
                      endDate: _end,
                      onPercentage: (v) => setState(() => _percentage = v),
                      onRemote: (v) => setState(() => _isRemote = v),
                      onStart: (d) => setState(() => _start = d),
                      onEnd: (d) => setState(() => _end = d),
                    ),
                    WizardReviewStep(
                      resource: _resource,
                      project: _project,
                      role: _roleCtrl.text,
                      percentage: _percentage,
                      isRemote: _isRemote,
                      startDate: _start,
                      endDate: _end,
                    ),
                  ],
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: _back,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: List.generate(4, (i) {
                final active = i <= _step;
                return Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 3,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.bgSurface,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      if (i < 3) const SizedBox(width: 4),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '${_step + 1} / 4',
            style: GoogleFonts.outfit(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.08),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                    parent: animation, curve: Curves.easeOut)),
                child: child,
              ),
            ),
            child: Text(
              _titles[_step],
              key: ValueKey('title$_step'),
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              _subtitles[_step],
              key: ValueKey('sub$_step'),
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          if (_step >= 1 && _step < 3 && _resource != null) ...[
            const SizedBox(height: 10),
            WizardBreadcrumbChip(
                label: _resource!.name,
                icon: Icons.person_outline_rounded),
          ],
          if (_step == 2 && _project != null) ...[
            const SizedBox(height: 4),
            WizardBreadcrumbChip(
                label: _project!.name,
                icon: Icons.folder_open_rounded),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    if (_step < 2) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: BlocBuilder<AllocationBloc, AllocationState>(
        builder: (context, state) {
          final isLoading = state is AllocationLoading;
          return Row(
            children: [
              GestureDetector(
                onTap: _back,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Back',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: (_canContinue && !isLoading) ? _next : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _canContinue
                          ? AppColors.primary
                          : AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _step == 3 ? 'Allocate Resource' : 'Continue',
                            style: GoogleFonts.outfit(
                              color: _canContinue
                                  ? Colors.white
                                  : AppColors.textMuted,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
