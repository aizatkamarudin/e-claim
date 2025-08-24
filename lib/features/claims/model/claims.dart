import 'package:flutter/material.dart';

enum ClaimStatus {
  pending,
  approved,
  rejected,
}

class ExpenseClaim {
  final String? id;
  final String employeeId;
  final String title;
  final String? description;
  final double amount;
  final DateTime expenseDate;
  final String category;
  final ClaimStatus status;
  final String? approverId;
  final DateTime? approvedAt;
  final String? approvalNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Additional fields for display
  final String? employeeName;
  final String? approverName;
  final List<ClaimAttachment>? attachments;

  ExpenseClaim({
    this.id,
    required this.employeeId,
    required this.title,
    this.description,
    required this.amount,
    required this.expenseDate,
    required this.category,
    required this.status,
    this.approverId,
    this.approvedAt,
    this.approvalNotes,
    required this.createdAt,
    required this.updatedAt,
    this.employeeName,
    this.approverName,
    this.attachments,
  });

  factory ExpenseClaim.fromJson(Map<String, dynamic> json) {
    return ExpenseClaim(
      id: json['id'],
      employeeId: json['employee_id'],
      title: json['title'],
      description: json['description'],
      amount: double.parse(json['amount'].toString()),
      expenseDate: DateTime.parse(json['expense_date']),
      category: json['category'],
      status: _parseClaimStatus(json['status']),
      approverId: json['approver_id'],
      approvedAt: json['approved_at'] != null ? DateTime.parse(json['approved_at']) : null,
      approvalNotes: json['approval_notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      employeeName: json['employee_name'],
      approverName: json['approver_name'],
    );
  }

  Map<String, dynamic> toJson() {
    // return {
    //   'id': id,
    //   'employee_id': employeeId,
    //   'title': title,
    //   'description': description,
    //   'amount': amount,
    //   'expense_date': expenseDate.toIso8601String().split('T')[0],
    //   'category': category,
    //   'status': status.toString().split('.').last,
    //   'approver_id': approverId,
    //   'approved_at': approvedAt?.toIso8601String(),
    //   'approval_notes': approvalNotes,
    // };
    final map = {
      'employee_id': employeeId,
      'title': title,
      'description': description,
      'amount': amount,
      'expense_date': expenseDate.toIso8601String(),
      'category': category,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  static ClaimStatus _parseClaimStatus(String status) {
    switch (status) {
      case 'approved':
        return ClaimStatus.approved;
      case 'rejected':
        return ClaimStatus.rejected;
      default:
        return ClaimStatus.pending;
    }
  }

  String get statusText {
    switch (status) {
      case ClaimStatus.pending:
        return 'Pending';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
    }
  }

  Color get statusColor {
    switch (status) {
      case ClaimStatus.pending:
        return Colors.orange;
      case ClaimStatus.approved:
        return Colors.green;
      case ClaimStatus.rejected:
        return Colors.red;
    }
  }
}

class ClaimAttachment {
  final String id;
  final String claimId;
  final String fileName;
  final String filePath;
  final int? fileSize;
  final String? contentType;
  final DateTime uploadedAt;

  ClaimAttachment({
    required this.id,
    required this.claimId,
    required this.fileName,
    required this.filePath,
    this.fileSize,
    this.contentType,
    required this.uploadedAt,
  });

  factory ClaimAttachment.fromJson(Map<String, dynamic> json) {
    return ClaimAttachment(
      id: json['id'],
      claimId: json['claim_id'],
      fileName: json['file_name'],
      filePath: json['file_path'],
      fileSize: json['file_size'],
      contentType: json['content_type'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'claim_id': claimId,
      'file_name': fileName,
      'file_path': filePath,
      'file_size': fileSize,
      'content_type': contentType,
    };
  }
}
