import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/mock_data_repository.dart';
import 'resource_event.dart';
import 'resource_state.dart';

class ResourceBloc extends Bloc<ResourceEvent, ResourceState> {
  final MockDataRepository _repository;

  ResourceBloc({required MockDataRepository repository})
      : _repository = repository,
        super(const ResourceInitial()) {
    on<LoadResources>(_onLoadResources);
    on<FilterResources>(_onFilterResources);
    on<RefreshResources>(_onRefreshResources);
  }

  Future<void> _onLoadResources(
      LoadResources event, Emitter<ResourceState> emit) async {
    emit(const ResourceLoading());
    try {
      final resources = await _repository.getResources();
      emit(ResourceLoaded(
        allResources: resources,
        filteredResources: resources,
      ));
    } catch (e) {
      emit(ResourceError(e.toString()));
    }
  }

  Future<void> _onFilterResources(
      FilterResources event, Emitter<ResourceState> emit) async {
    if (state is ResourceLoaded) {
      final currentState = state as ResourceLoaded;
      final filtered = currentState.allResources.where((resource) {
        final matchesType =
            event.type == null || resource.type == event.type;
        final matchesStatus =
            event.status == null || resource.status == event.status;
        final matchesSearch = event.searchQuery.isEmpty ||
            resource.name
                .toLowerCase()
                .contains(event.searchQuery.toLowerCase()) ||
            resource.skills.any((s) =>
                s.toLowerCase().contains(event.searchQuery.toLowerCase())) ||
            resource.location
                .toLowerCase()
                .contains(event.searchQuery.toLowerCase());

        return matchesType && matchesStatus && matchesSearch;
      }).toList();

      emit(ResourceLoaded(
        allResources: currentState.allResources,
        filteredResources: filtered,
        selectedType: event.type,
        selectedStatus: event.status,
        searchQuery: event.searchQuery,
      ));
    }
  }

  Future<void> _onRefreshResources(
      RefreshResources event, Emitter<ResourceState> emit) async {
    try {
      final resources = await _repository.getResources();
      emit(ResourceLoaded(
        allResources: resources,
        filteredResources: resources,
      ));
    } catch (e) {
      emit(ResourceError(e.toString()));
    }
  }
}
