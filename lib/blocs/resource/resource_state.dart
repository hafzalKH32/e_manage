import 'package:equatable/equatable.dart';
import '../../data/models/resource_model.dart';

abstract class ResourceState extends Equatable {
  const ResourceState();

  @override
  List<Object?> get props => [];
}

class ResourceInitial extends ResourceState {
  const ResourceInitial();
}

class ResourceLoading extends ResourceState {
  const ResourceLoading();
}

class ResourceLoaded extends ResourceState {
  final List<Resource> allResources;
  final List<Resource> filteredResources;
  final ResourceType? selectedType;
  final ResourceStatus? selectedStatus;
  final String searchQuery;

  const ResourceLoaded({
    required this.allResources,
    required this.filteredResources,
    this.selectedType,
    this.selectedStatus,
    this.searchQuery = '',
  });

  int get availableCount =>
      allResources.where((r) => r.status == ResourceStatus.available).length;
  int get allocatedCount =>
      allResources.where((r) => r.status == ResourceStatus.allocated).length;
  int get partialCount => allResources
      .where((r) => r.status == ResourceStatus.partiallyAllocated)
      .length;
  int get onLeaveCount =>
      allResources.where((r) => r.status == ResourceStatus.onLeave).length;

  ResourceLoaded copyWith({
    List<Resource>? allResources,
    List<Resource>? filteredResources,
    ResourceType? selectedType,
    ResourceStatus? selectedStatus,
    String? searchQuery,
  }) {
    return ResourceLoaded(
      allResources: allResources ?? this.allResources,
      filteredResources: filteredResources ?? this.filteredResources,
      selectedType: selectedType ?? this.selectedType,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        allResources,
        filteredResources,
        selectedType,
        selectedStatus,
        searchQuery,
      ];
}

class ResourceError extends ResourceState {
  final String message;

  const ResourceError(this.message);

  @override
  List<Object?> get props => [message];
}
