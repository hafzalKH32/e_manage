import 'package:equatable/equatable.dart';
import '../../data/models/allocation_model.dart';

abstract class AllocationState extends Equatable {
  const AllocationState();

  @override
  List<Object?> get props => [];
}

class AllocationInitial extends AllocationState {
  const AllocationInitial();
}

class AllocationLoading extends AllocationState {
  const AllocationLoading();
}

class AllocationLoaded extends AllocationState {
  final List<ResourceAllocation> allAllocations;
  final List<ResourceAllocation> filteredAllocations;

  const AllocationLoaded({
    required this.allAllocations,
    required this.filteredAllocations,
  });

  int get totalCount => allAllocations.length;
  int get activeCount => allAllocations.where((a) => a.isActive).length;
  int get remoteCount => allAllocations.where((a) => a.isRemote).length;
  int get onsiteCount => allAllocations.where((a) => !a.isRemote).length;

  @override
  List<Object?> get props => [allAllocations, filteredAllocations];
}

class AllocationOperationSuccess extends AllocationState {
  final String message;
  final List<ResourceAllocation> allAllocations;

  const AllocationOperationSuccess({
    required this.message,
    required this.allAllocations,
  });

  @override
  List<Object?> get props => [message, allAllocations];
}

class AllocationError extends AllocationState {
  final String message;

  const AllocationError(this.message);

  @override
  List<Object?> get props => [message];
}
