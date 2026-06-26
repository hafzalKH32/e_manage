import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/mock_data_repository.dart';
import 'allocation_event.dart';
import 'allocation_state.dart';

class AllocationBloc extends Bloc<AllocationEvent, AllocationState> {
  final MockDataRepository _repository;

  AllocationBloc({required MockDataRepository repository})
      : _repository = repository,
        super(const AllocationInitial()) {
    on<LoadAllocations>(_onLoadAllocations);
    on<AllocateResource>(_onAllocateResource);
    on<DeallocateResource>(_onDeallocateResource);
    on<FilterAllocations>(_onFilterAllocations);
  }

  Future<void> _onLoadAllocations(
      LoadAllocations event, Emitter<AllocationState> emit) async {
    emit(const AllocationLoading());
    try {
      final allocations = await _repository.getAllocations();
      emit(AllocationLoaded(
        allAllocations: allocations,
        filteredAllocations: allocations,
      ));
    } catch (e) {
      emit(AllocationError(e.toString()));
    }
  }

  Future<void> _onAllocateResource(
      AllocateResource event, Emitter<AllocationState> emit) async {
    emit(const AllocationLoading());
    try {
      final success = await _repository.allocateResource(
        resourceId: event.resourceId,
        projectId: event.projectId,
        percentage: event.percentage,
        role: event.role,
        isRemote: event.isRemote,
        startDate: event.startDate,
        endDate: event.endDate,
      );

      if (success) {
        final allocations = await _repository.getAllocations();
        emit(AllocationOperationSuccess(
          message: 'Resource successfully allocated!',
          allAllocations: allocations,
        ));
        emit(AllocationLoaded(
          allAllocations: allocations,
          filteredAllocations: allocations,
        ));
      } else {
        emit(const AllocationError('Failed to allocate resource'));
      }
    } catch (e) {
      emit(AllocationError(e.toString()));
    }
  }

  Future<void> _onDeallocateResource(
      DeallocateResource event, Emitter<AllocationState> emit) async {
    try {
      final success = await _repository.deallocateResource(event.allocationId);
      if (success) {
        final allocations = await _repository.getAllocations();
        emit(AllocationOperationSuccess(
          message: 'Resource successfully deallocated!',
          allAllocations: allocations,
        ));
        emit(AllocationLoaded(
          allAllocations: allocations,
          filteredAllocations: allocations,
        ));
      }
    } catch (e) {
      emit(AllocationError(e.toString()));
    }
  }

  Future<void> _onFilterAllocations(
      FilterAllocations event, Emitter<AllocationState> emit) async {
    if (state is AllocationLoaded) {
      final currentState = state as AllocationLoaded;
      final filtered = currentState.allAllocations.where((allocation) {
        final matchesProject =
            event.projectId == null || allocation.projectId == event.projectId;
        final matchesResource = event.resourceId == null ||
            allocation.resourceId == event.resourceId;
        final matchesRemote =
            event.isRemote == null || allocation.isRemote == event.isRemote;
        return matchesProject && matchesResource && matchesRemote;
      }).toList();

      emit(AllocationLoaded(
        allAllocations: currentState.allAllocations,
        filteredAllocations: filtered,
      ));
    }
  }
}
