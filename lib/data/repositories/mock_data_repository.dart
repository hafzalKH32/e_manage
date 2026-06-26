import '../models/resource_model.dart';
import '../models/project_model.dart';
import '../models/allocation_model.dart';

class MockDataRepository {
  static final List<Resource> _resources = [
    const Resource(
      id: 'r1',
      name: 'Alex Johnson',
      email: 'alex.j@emanage.io',
      avatarInitials: 'AJ',
      type: ResourceType.developer,
      status: ResourceStatus.allocated,
      skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
      allocationPercentage: 100,
      currentProjectId: 'p1',
      currentProjectName: 'E-Commerce Platform',
      location: 'New York, USA',
      experienceYears: 5,
      hourlyRate: 85,
    ),
    const Resource(
      id: 'r2',
      name: 'Sarah Chen',
      email: 'sarah.c@emanage.io',
      avatarInitials: 'SC',
      type: ResourceType.designer,
      status: ResourceStatus.allocated,
      skills: ['Figma', 'UI/UX', 'Prototyping', 'Adobe XD'],
      allocationPercentage: 80,
      currentProjectId: 'p1',
      currentProjectName: 'E-Commerce Platform',
      location: 'San Francisco, USA',
      experienceYears: 4,
      hourlyRate: 75,
    ),
    const Resource(
      id: 'r3',
      name: 'Mike Rodriguez',
      email: 'mike.r@emanage.io',
      avatarInitials: 'MR',
      type: ResourceType.developer,
      status: ResourceStatus.available,
      skills: ['React', 'Node.js', 'TypeScript', 'AWS'],
      allocationPercentage: 0,
      location: 'Austin, TX',
      experienceYears: 6,
      hourlyRate: 90,
    ),
    const Resource(
      id: 'r4',
      name: 'Emma Wilson',
      email: 'emma.w@emanage.io',
      avatarInitials: 'EW',
      type: ResourceType.qa,
      status: ResourceStatus.allocated,
      skills: ['Selenium', 'Cypress', 'Manual Testing', 'JIRA'],
      allocationPercentage: 100,
      currentProjectId: 'p2',
      currentProjectName: 'Healthcare Dashboard',
      location: 'London, UK',
      experienceYears: 3,
      hourlyRate: 65,
    ),
    const Resource(
      id: 'r5',
      name: 'David Kim',
      email: 'david.k@emanage.io',
      avatarInitials: 'DK',
      type: ResourceType.projectManager,
      status: ResourceStatus.partiallyAllocated,
      skills: ['Agile', 'Scrum', 'Risk Management', 'MS Project'],
      allocationPercentage: 60,
      currentProjectId: 'p2',
      currentProjectName: 'Healthcare Dashboard',
      location: 'Seoul, South Korea',
      experienceYears: 8,
      hourlyRate: 95,
    ),
    const Resource(
      id: 'r6',
      name: 'Lisa Park',
      email: 'lisa.p@emanage.io',
      avatarInitials: 'LP',
      type: ResourceType.devOps,
      status: ResourceStatus.allocated,
      skills: ['Docker', 'Kubernetes', 'CI/CD', 'Terraform'],
      allocationPercentage: 100,
      currentProjectId: 'p3',
      currentProjectName: 'Cloud Migration',
      location: 'Berlin, Germany',
      experienceYears: 7,
      hourlyRate: 100,
    ),
    const Resource(
      id: 'r7',
      name: 'James Thompson',
      email: 'james.t@emanage.io',
      avatarInitials: 'JT',
      type: ResourceType.developer,
      status: ResourceStatus.onLeave,
      skills: ['Python', 'Django', 'Machine Learning', 'SQL'],
      allocationPercentage: 0,
      location: 'Toronto, Canada',
      experienceYears: 9,
      hourlyRate: 110,
    ),
    const Resource(
      id: 'r8',
      name: 'Priya Patel',
      email: 'priya.p@emanage.io',
      avatarInitials: 'PP',
      type: ResourceType.designer,
      status: ResourceStatus.available,
      skills: ['Sketch', 'InVision', 'Motion Design', 'Brand Design'],
      allocationPercentage: 0,
      location: 'Mumbai, India',
      experienceYears: 5,
      hourlyRate: 70,
    ),
    const Resource(
      id: 'r9',
      name: 'Carlos Mendez',
      email: 'carlos.m@emanage.io',
      avatarInitials: 'CM',
      type: ResourceType.developer,
      status: ResourceStatus.partiallyAllocated,
      skills: ['Java', 'Spring Boot', 'Microservices', 'PostgreSQL'],
      allocationPercentage: 50,
      currentProjectId: 'p4',
      currentProjectName: 'FinTech App',
      location: 'Mexico City, Mexico',
      experienceYears: 4,
      hourlyRate: 80,
    ),
    const Resource(
      id: 'r10',
      name: 'Nina Zhang',
      email: 'nina.z@emanage.io',
      avatarInitials: 'NZ',
      type: ResourceType.qa,
      status: ResourceStatus.available,
      skills: ['Appium', 'JMeter', 'Performance Testing', 'API Testing'],
      allocationPercentage: 0,
      location: 'Shanghai, China',
      experienceYears: 3,
      hourlyRate: 60,
    ),
  ];

  static final List<Project> _projects = [
    Project(
      id: 'p1',
      name: 'E-Commerce Platform',
      description:
          'Building a scalable e-commerce platform with real-time inventory management and AI-powered recommendations.',
      status: ProjectStatus.active,
      priority: ProjectPriority.high,
      startDate: DateTime(2026, 1, 15),
      endDate: DateTime(2026, 9, 30),
      resourceIds: ['r1', 'r2', 'r5'],
      budget: 250000,
      spent: 142000,
      completionPercentage: 58,
      clientName: 'RetailCorp Inc.',
      teamLead: 'Alex Johnson',
      category: 'E-Commerce',
    ),
    Project(
      id: 'p2',
      name: 'Healthcare Dashboard',
      description:
          'HIPAA-compliant healthcare analytics dashboard for monitoring patient outcomes and resource utilization.',
      status: ProjectStatus.active,
      priority: ProjectPriority.critical,
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 11, 15),
      resourceIds: ['r4', 'r5', 'r7'],
      budget: 380000,
      spent: 98000,
      completionPercentage: 31,
      clientName: 'MedTech Solutions',
      teamLead: 'David Kim',
      category: 'Healthcare',
    ),
    Project(
      id: 'p3',
      name: 'Cloud Migration',
      description:
          'Migrating legacy on-premise infrastructure to AWS with zero-downtime deployment and cost optimization.',
      status: ProjectStatus.active,
      priority: ProjectPriority.high,
      startDate: DateTime(2026, 2, 1),
      endDate: DateTime(2026, 8, 31),
      resourceIds: ['r6', 'r9'],
      budget: 180000,
      spent: 95000,
      completionPercentage: 62,
      clientName: 'GlobalBank Corp',
      teamLead: 'Lisa Park',
      category: 'Infrastructure',
    ),
    Project(
      id: 'p4',
      name: 'FinTech App',
      description:
          'Mobile-first financial application with cryptocurrency support, real-time trading and portfolio analytics.',
      status: ProjectStatus.planning,
      priority: ProjectPriority.medium,
      startDate: DateTime(2026, 7, 1),
      endDate: DateTime(2027, 2, 28),
      resourceIds: ['r9'],
      budget: 320000,
      spent: 15000,
      completionPercentage: 8,
      clientName: 'FinPulse Ltd.',
      teamLead: 'Carlos Mendez',
      category: 'FinTech',
    ),
    Project(
      id: 'p5',
      name: 'AI Chatbot Integration',
      description:
          'Developing an enterprise-grade AI chatbot with NLP capabilities for customer support automation.',
      status: ProjectStatus.onHold,
      priority: ProjectPriority.low,
      startDate: DateTime(2026, 4, 1),
      endDate: DateTime(2026, 12, 31),
      resourceIds: [],
      budget: 200000,
      spent: 12000,
      completionPercentage: 15,
      clientName: 'TechStart Inc.',
      teamLead: 'TBD',
      category: 'AI/ML',
    ),
    Project(
      id: 'p6',
      name: 'Legacy System Modernization',
      description:
          'Complete overhaul of a 15-year-old enterprise system with microservices architecture.',
      status: ProjectStatus.completed,
      priority: ProjectPriority.high,
      startDate: DateTime(2025, 6, 1),
      endDate: DateTime(2026, 5, 31),
      resourceIds: [],
      budget: 450000,
      spent: 448000,
      completionPercentage: 100,
      clientName: 'Enterprise Corp',
      teamLead: 'James Thompson',
      category: 'Modernization',
    ),
  ];

  static final List<ResourceAllocation> _allocations = [
    ResourceAllocation(
      id: 'a1',
      resourceId: 'r1',
      resourceName: 'Alex Johnson',
      projectId: 'p1',
      projectName: 'E-Commerce Platform',
      allocationPercentage: 100,
      startDate: DateTime(2026, 1, 15),
      endDate: DateTime(2026, 9, 30),
      role: 'Lead Developer',
      location: 'New York, USA',
      isRemote: false,
    ),
    ResourceAllocation(
      id: 'a2',
      resourceId: 'r2',
      resourceName: 'Sarah Chen',
      projectId: 'p1',
      projectName: 'E-Commerce Platform',
      allocationPercentage: 80,
      startDate: DateTime(2026, 1, 15),
      endDate: DateTime(2026, 9, 30),
      role: 'UI/UX Designer',
      location: 'San Francisco, USA',
      isRemote: true,
    ),
    ResourceAllocation(
      id: 'a3',
      resourceId: 'r4',
      resourceName: 'Emma Wilson',
      projectId: 'p2',
      projectName: 'Healthcare Dashboard',
      allocationPercentage: 100,
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 11, 15),
      role: 'QA Lead',
      location: 'London, UK',
      isRemote: true,
    ),
    ResourceAllocation(
      id: 'a4',
      resourceId: 'r5',
      resourceName: 'David Kim',
      projectId: 'p2',
      projectName: 'Healthcare Dashboard',
      allocationPercentage: 60,
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 11, 15),
      role: 'Project Manager',
      location: 'Seoul, South Korea',
      isRemote: true,
    ),
    ResourceAllocation(
      id: 'a5',
      resourceId: 'r6',
      resourceName: 'Lisa Park',
      projectId: 'p3',
      projectName: 'Cloud Migration',
      allocationPercentage: 100,
      startDate: DateTime(2026, 2, 1),
      endDate: DateTime(2026, 8, 31),
      role: 'DevOps Lead',
      location: 'Berlin, Germany',
      isRemote: false,
    ),
    ResourceAllocation(
      id: 'a6',
      resourceId: 'r9',
      resourceName: 'Carlos Mendez',
      projectId: 'p4',
      projectName: 'FinTech App',
      allocationPercentage: 50,
      startDate: DateTime(2026, 7, 1),
      endDate: DateTime(2027, 2, 28),
      role: 'Backend Developer',
      location: 'Mexico City, Mexico',
      isRemote: true,
    ),
  ];

  Future<List<Resource>> getResources() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_resources);
  }

  Future<List<Project>> getProjects() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_projects);
  }

  Future<List<ResourceAllocation>> getAllocations() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_allocations);
  }

  Future<Resource?> getResourceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Project?> getProjectById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> allocateResource({
    required String resourceId,
    required String projectId,
    required double percentage,
    required String role,
    required bool isRemote,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final resourceIdx = _resources.indexWhere((r) => r.id == resourceId);
    final project = _projects.firstWhere((p) => p.id == projectId);

    if (resourceIdx != -1) {
      final resource = _resources[resourceIdx];
      final newStatus = percentage >= 100
          ? ResourceStatus.allocated
          : ResourceStatus.partiallyAllocated;
      _resources[resourceIdx] = resource.copyWith(
        status: newStatus,
        allocationPercentage: percentage,
        currentProjectId: projectId,
        currentProjectName: project.name,
      );

      final allocation = ResourceAllocation(
        id: 'a${DateTime.now().millisecondsSinceEpoch}',
        resourceId: resourceId,
        resourceName: resource.name,
        projectId: projectId,
        projectName: project.name,
        allocationPercentage: percentage,
        startDate: startDate,
        endDate: endDate,
        role: role,
        location: resource.location,
        isRemote: isRemote,
      );
      _allocations.add(allocation);
    }
    return true;
  }

  Future<bool> deallocateResource(String allocationId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _allocations.indexWhere((a) => a.id == allocationId);
    if (idx != -1) {
      final allocation = _allocations[idx];
      final resourceIdx =
          _resources.indexWhere((r) => r.id == allocation.resourceId);
      if (resourceIdx != -1) {
        _resources[resourceIdx] = _resources[resourceIdx].copyWith(
          status: ResourceStatus.available,
          allocationPercentage: 0.0,
          currentProjectId: null,
          currentProjectName: null,
        );
      }
      _allocations.removeAt(idx);
    }
    return true;
  }
}
