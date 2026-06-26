import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../blocs/resource/resource_bloc.dart';
import '../blocs/resource/resource_event.dart';
import '../blocs/project/project_bloc.dart';
import '../blocs/project/project_event.dart';
import '../blocs/allocation/allocation_bloc.dart';
import '../blocs/allocation/allocation_event.dart';
import '../core/theme/app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'resources/resource_list_screen.dart';
import 'projects/project_list_screen.dart';
import 'allocations/allocation_screen.dart';

// ── InheritedWidget to let child screens switch tabs ─────────────────────────

class AppShellController extends InheritedWidget {
  final ValueChanged<int> switchTab;

  const AppShellController({
    super.key,
    required this.switchTab,
    required super.child,
  });

  static AppShellController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellController>();

  @override
  bool updateShouldNotify(AppShellController old) =>
      old.switchTab != switchTab;
}

// ─────────────────────────────────────────────────────────────────────────────

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    ResourceListScreen(),
    ProjectListScreen(),
    AllocationScreen(),
  ];

  void _onTabTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 1:
        context.read<ResourceBloc>().add(const LoadResources());
        break;
      case 2:
        context.read<ProjectBloc>().add(const LoadProjects());
        break;
      case 3:
        context.read<AllocationBloc>().add(const LoadAllocations());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShellController(
      switchTab: _onTabTap,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.bgWhite,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),
          bottomNavigationBar: _buildBottomNav(),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgWhite,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.grid_view_rounded,
                isSelected: _selectedIndex == 0,
                onTap: () => _onTabTap(0),
              ),
              _NavItem(
                icon: Icons.donut_large_outlined,
                isSelected: _selectedIndex == 1,
                onTap: () => _onTabTap(1),
              ),
              _NavItem(
                icon: Icons.chat_bubble_outline_rounded,
                isSelected: _selectedIndex == 2,
                onTap: () => _onTabTap(2),
              ),
              _NavItem(
                icon: Icons.settings_outlined,
                isSelected: _selectedIndex == 3,
                onTap: () => _onTabTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.bgCard : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
          size: 24,
        ),
      ),
    );
  }
}

TextStyle outfitStyle({
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.textPrimary,
}) {
  return GoogleFonts.outfit(fontSize: size, fontWeight: weight, color: color);
}
