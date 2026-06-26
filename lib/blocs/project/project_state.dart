import 'package:equatable/equatable.dart';
import '../../data/models/project_model.dart';

abstract class ProjectState extends Equatable {
  const ProjectState();

  @override
  List<Object?> get props => [];
}

class ProjectInitial extends ProjectState {
  const ProjectInitial();
}

class ProjectLoading extends ProjectState {
  const ProjectLoading();
}

class ProjectLoaded extends ProjectState {
  final List<Project> allProjects;
  final List<Project> filteredProjects;
  final ProjectStatus? selectedStatus;
  final ProjectPriority? selectedPriority;
  final String searchQuery;

  const ProjectLoaded({
    required this.allProjects,
    required this.filteredProjects,
    this.selectedStatus,
    this.selectedPriority,
    this.searchQuery = '',
  });

  int get activeCount =>
      allProjects.where((p) => p.status == ProjectStatus.active).length;
  int get planningCount =>
      allProjects.where((p) => p.status == ProjectStatus.planning).length;
  int get completedCount =>
      allProjects.where((p) => p.status == ProjectStatus.completed).length;
  int get onHoldCount =>
      allProjects.where((p) => p.status == ProjectStatus.onHold).length;

  double get totalBudget =>
      allProjects.fold(0.0, (sum, p) => sum + p.budget);
  double get totalSpent =>
      allProjects.fold(0.0, (sum, p) => sum + p.spent);

  @override
  List<Object?> get props => [
        allProjects,
        filteredProjects,
        selectedStatus,
        selectedPriority,
        searchQuery,
      ];
}

class ProjectError extends ProjectState {
  final String message;

  const ProjectError(this.message);

  @override
  List<Object?> get props => [message];
}
