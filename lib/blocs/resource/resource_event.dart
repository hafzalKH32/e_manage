import 'package:equatable/equatable.dart';
import '../../data/models/resource_model.dart';

abstract class ResourceEvent extends Equatable {
  const ResourceEvent();

  @override
  List<Object?> get props => [];
}

class LoadResources extends ResourceEvent {
  const LoadResources();
}

class FilterResources extends ResourceEvent {
  final ResourceType? type;
  final ResourceStatus? status;
  final String searchQuery;

  const FilterResources({
    this.type,
    this.status,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [type, status, searchQuery];
}

class RefreshResources extends ResourceEvent {
  const RefreshResources();
}
