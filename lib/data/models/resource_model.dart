import 'package:equatable/equatable.dart';

enum ResourceType { developer, designer, qa, projectManager, devOps }

enum ResourceStatus { available, allocated, onLeave, partiallyAllocated }

extension ResourceTypeExtension on ResourceType {
  String get label {
    switch (this) {
      case ResourceType.developer:
        return 'Developer';
      case ResourceType.designer:
        return 'Designer';
      case ResourceType.qa:
        return 'QA Engineer';
      case ResourceType.projectManager:
        return 'Project Manager';
      case ResourceType.devOps:
        return 'DevOps';
    }
  }

  String get icon {
    switch (this) {
      case ResourceType.developer:
        return '💻';
      case ResourceType.designer:
        return '🎨';
      case ResourceType.qa:
        return '🔍';
      case ResourceType.projectManager:
        return '📋';
      case ResourceType.devOps:
        return '⚙️';
    }
  }
}

extension ResourceStatusExtension on ResourceStatus {
  String get label {
    switch (this) {
      case ResourceStatus.available:
        return 'Available';
      case ResourceStatus.allocated:
        return 'Allocated';
      case ResourceStatus.onLeave:
        return 'On Leave';
      case ResourceStatus.partiallyAllocated:
        return 'Partial';
    }
  }
}

class Resource extends Equatable {
  final String id;
  final String name;
  final String email;
  final String avatarInitials;
  final ResourceType type;
  final ResourceStatus status;
  final List<String> skills;
  final double allocationPercentage;
  final String? currentProjectId;
  final String? currentProjectName;
  final String location;
  final int experienceYears;
  final double hourlyRate;

  const Resource({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarInitials,
    required this.type,
    required this.status,
    required this.skills,
    required this.allocationPercentage,
    this.currentProjectId,
    this.currentProjectName,
    required this.location,
    required this.experienceYears,
    required this.hourlyRate,
  });

  Resource copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarInitials,
    ResourceType? type,
    ResourceStatus? status,
    List<String>? skills,
    double? allocationPercentage,
    String? currentProjectId,
    String? currentProjectName,
    String? location,
    int? experienceYears,
    double? hourlyRate,
  }) {
    return Resource(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      type: type ?? this.type,
      status: status ?? this.status,
      skills: skills ?? this.skills,
      allocationPercentage: allocationPercentage ?? this.allocationPercentage,
      currentProjectId: currentProjectId ?? this.currentProjectId,
      currentProjectName: currentProjectName ?? this.currentProjectName,
      location: location ?? this.location,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        type,
        status,
        skills,
        allocationPercentage,
        currentProjectId,
        location,
        experienceYears,
        hourlyRate,
      ];
}
