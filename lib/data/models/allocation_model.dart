import 'package:equatable/equatable.dart';

class ResourceAllocation extends Equatable {
  final String id;
  final String resourceId;
  final String resourceName;
  final String projectId;
  final String projectName;
  final double allocationPercentage;
  final DateTime startDate;
  final DateTime endDate;
  final String role;
  final String location;
  final bool isRemote;
  final String notes;

  const ResourceAllocation({
    required this.id,
    required this.resourceId,
    required this.resourceName,
    required this.projectId,
    required this.projectName,
    required this.allocationPercentage,
    required this.startDate,
    required this.endDate,
    required this.role,
    required this.location,
    required this.isRemote,
    this.notes = '',
  });

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  ResourceAllocation copyWith({
    String? id,
    String? resourceId,
    String? resourceName,
    String? projectId,
    String? projectName,
    double? allocationPercentage,
    DateTime? startDate,
    DateTime? endDate,
    String? role,
    String? location,
    bool? isRemote,
    String? notes,
  }) {
    return ResourceAllocation(
      id: id ?? this.id,
      resourceId: resourceId ?? this.resourceId,
      resourceName: resourceName ?? this.resourceName,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      allocationPercentage: allocationPercentage ?? this.allocationPercentage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      role: role ?? this.role,
      location: location ?? this.location,
      isRemote: isRemote ?? this.isRemote,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        resourceId,
        projectId,
        allocationPercentage,
        startDate,
        endDate,
        role,
        location,
        isRemote,
      ];
}
