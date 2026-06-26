import 'package:equatable/equatable.dart';

abstract class AllocationEvent extends Equatable {
  const AllocationEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllocations extends AllocationEvent {
  const LoadAllocations();
}

class AllocateResource extends AllocationEvent {
  final String resourceId;
  final String projectId;
  final double percentage;
  final String role;
  final bool isRemote;
  final DateTime startDate;
  final DateTime endDate;

  const AllocateResource({
    required this.resourceId,
    required this.projectId,
    required this.percentage,
    required this.role,
    required this.isRemote,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props =>
      [resourceId, projectId, percentage, role, isRemote, startDate, endDate];
}

class DeallocateResource extends AllocationEvent {
  final String allocationId;

  const DeallocateResource(this.allocationId);

  @override
  List<Object?> get props => [allocationId];
}

class FilterAllocations extends AllocationEvent {
  final String? projectId;
  final String? resourceId;
  final bool? isRemote;

  const FilterAllocations({
    this.projectId,
    this.resourceId,
    this.isRemote,
  });

  @override
  List<Object?> get props => [projectId, resourceId, isRemote];
}
