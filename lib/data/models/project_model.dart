import 'package:equatable/equatable.dart';

enum ProjectStatus { planning, active, onHold, completed, cancelled }

enum ProjectPriority { low, medium, high, critical }

extension ProjectStatusExtension on ProjectStatus {
  String get label {
    switch (this) {
      case ProjectStatus.planning:
        return 'Planning';
      case ProjectStatus.active:
        return 'Active';
      case ProjectStatus.onHold:
        return 'On Hold';
      case ProjectStatus.completed:
        return 'Completed';
      case ProjectStatus.cancelled:
        return 'Cancelled';
    }
  }
}

extension ProjectPriorityExtension on ProjectPriority {
  String get label {
    switch (this) {
      case ProjectPriority.low:
        return 'Low';
      case ProjectPriority.medium:
        return 'Medium';
      case ProjectPriority.high:
        return 'High';
      case ProjectPriority.critical:
        return 'Critical';
    }
  }
}

class Project extends Equatable {
  final String id;
  final String name;
  final String description;
  final ProjectStatus status;
  final ProjectPriority priority;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> resourceIds;
  final double budget;
  final double spent;
  final int completionPercentage;
  final String clientName;
  final String teamLead;
  final String category;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.priority,
    required this.startDate,
    required this.endDate,
    required this.resourceIds,
    required this.budget,
    required this.spent,
    required this.completionPercentage,
    required this.clientName,
    required this.teamLead,
    required this.category,
  });

  double get budgetUtilization => budget > 0 ? (spent / budget) * 100 : 0;
  int get teamSize => resourceIds.length;

  int get daysRemaining {
    final now = DateTime.now();
    return endDate.difference(now).inDays;
  }

  Project copyWith({
    String? id,
    String? name,
    String? description,
    ProjectStatus? status,
    ProjectPriority? priority,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? resourceIds,
    double? budget,
    double? spent,
    int? completionPercentage,
    String? clientName,
    String? teamLead,
    String? category,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      resourceIds: resourceIds ?? this.resourceIds,
      budget: budget ?? this.budget,
      spent: spent ?? this.spent,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      clientName: clientName ?? this.clientName,
      teamLead: teamLead ?? this.teamLead,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        status,
        priority,
        startDate,
        endDate,
        resourceIds,
        budget,
        spent,
        completionPercentage,
        clientName,
        teamLead,
        category,
      ];
}
