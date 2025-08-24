enum UserRole {
  employee,
  approver,
  viewer,
}

class Employee {
  final String id;
  final String email;
  final String fullName;
  final String employeeId;
  final String? department;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;

  Employee({
    required this.id,
    required this.email,
    required this.fullName,
    required this.employeeId,
    this.department,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      employeeId: json['employee_id'],
      department: json['department'],
      role: _parseUserRole(json['role']),
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'employee_id': employeeId,
      'department': department,
      'role': role.toString().split('.').last,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static UserRole _parseUserRole(String role) {
    switch (role) {
      case 'approver':
        return UserRole.approver;
      case 'viewer':
        return UserRole.viewer;
      default:
        return UserRole.employee;
    }
  }

  bool get canApprove => role == UserRole.approver;
  bool get canViewAll => role == UserRole.approver || role == UserRole.viewer;
}
