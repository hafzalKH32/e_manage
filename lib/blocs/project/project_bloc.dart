import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/mock_data_repository.dart';
import 'project_event.dart';
import 'project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  final MockDataRepository _repository;

  ProjectBloc({required MockDataRepository repository})
      : _repository = repository,
        super(const ProjectInitial()) {
    on<LoadProjects>(_onLoadProjects);
    on<FilterProjects>(_onFilterProjects);
    on<RefreshProjects>(_onRefreshProjects);
  }

  Future<void> _onLoadProjects(
      LoadProjects event, Emitter<ProjectState> emit) async {
    emit(const ProjectLoading());
    try {
      final projects = await _repository.getProjects();
      emit(ProjectLoaded(
        allProjects: projects,
        filteredProjects: projects,
      ));
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onFilterProjects(
      FilterProjects event, Emitter<ProjectState> emit) async {
    if (state is ProjectLoaded) {
      final currentState = state as ProjectLoaded;
      final filtered = currentState.allProjects.where((project) {
        final matchesStatus =
            event.status == null || project.status == event.status;
        final matchesPriority =
            event.priority == null || project.priority == event.priority;
        final matchesSearch = event.searchQuery.isEmpty ||
            project.name
                .toLowerCase()
                .contains(event.searchQuery.toLowerCase()) ||
            project.clientName
                .toLowerCase()
                .contains(event.searchQuery.toLowerCase()) ||
            project.category
                .toLowerCase()
                .contains(event.searchQuery.toLowerCase());

        return matchesStatus && matchesPriority && matchesSearch;
      }).toList();

      emit(ProjectLoaded(
        allProjects: currentState.allProjects,
        filteredProjects: filtered,
        selectedStatus: event.status,
        selectedPriority: event.priority,
        searchQuery: event.searchQuery,
      ));
    }
  }

  Future<void> _onRefreshProjects(
      RefreshProjects event, Emitter<ProjectState> emit) async {
    try {
      final projects = await _repository.getProjects();
      emit(ProjectLoaded(
        allProjects: projects,
        filteredProjects: projects,
      ));
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }
}
