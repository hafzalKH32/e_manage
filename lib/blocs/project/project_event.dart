import 'package:equatable/equatable.dart';
import '../../data/models/project_model.dart';

abstract class ProjectEvent extends Equatable {
  const ProjectEvent();

  @override
  List<Object?> get props => [];
}

class LoadProjects extends ProjectEvent {
  const LoadProjects();
}

class FilterProjects extends ProjectEvent {
  final ProjectStatus? status;
  final ProjectPriority? priority;
  final String searchQuery;

  const FilterProjects({
    this.status,
    this.priority,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [status, priority, searchQuery];
}

class RefreshProjects extends ProjectEvent {
  const RefreshProjects();
}
