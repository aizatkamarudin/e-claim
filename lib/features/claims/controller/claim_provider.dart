import 'dart:io';
import 'dart:typed_data';
import 'package:e_claim/features/auth/controller/auth.dart';
import 'package:e_claim/features/claims/model/claims.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

final userClaimsProvider = FutureProvider.family<List<ExpenseClaim>, String>((ref, userId) async {
  final supabase = ref.watch(supabaseClientProvider);

  final response = await supabase.from('expense_claims').select('''
        *,
        employees!expense_claims_employee_id_fkey(full_name),
        approver:employees!expense_claims_approver_id_fkey(full_name)
      ''').eq('employee_id', userId).order('created_at', ascending: false);

  return response.map<ExpenseClaim>((json) {
    final claim = ExpenseClaim.fromJson(json);
    return ExpenseClaim(
      id: claim.id,
      employeeId: claim.employeeId,
      title: claim.title,
      description: claim.description,
      amount: claim.amount,
      expenseDate: claim.expenseDate,
      category: claim.category,
      status: claim.status,
      approverId: claim.approverId,
      approvedAt: claim.approvedAt,
      approvalNotes: claim.approvalNotes,
      createdAt: claim.createdAt,
      updatedAt: claim.updatedAt,
      employeeName: json['employees']?['full_name'],
      approverName: json['approver']?['full_name'],
    );
  }).toList();
});

final allClaimsProvider = FutureProvider<List<ExpenseClaim>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);

  final response = await supabase.from('expense_claims').select('''
        *,
        employees!expense_claims_employee_id_fkey(full_name),
        approver:employees!expense_claims_approver_id_fkey(full_name)
      ''').order('created_at', ascending: false);

  return response.map<ExpenseClaim>((json) {
    final claim = ExpenseClaim.fromJson(json);
    return ExpenseClaim(
      id: claim.id,
      employeeId: claim.employeeId,
      title: claim.title,
      description: claim.description,
      amount: claim.amount,
      expenseDate: claim.expenseDate,
      category: claim.category,
      status: claim.status,
      approverId: claim.approverId,
      approvedAt: claim.approvedAt,
      approvalNotes: claim.approvalNotes,
      createdAt: claim.createdAt,
      updatedAt: claim.updatedAt,
      employeeName: json['employees']?['full_name'],
      approverName: json['approver']?['full_name'],
    );
  }).toList();
});

final pendingClaimsProvider = FutureProvider<List<ExpenseClaim>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);

  final response = await supabase.from('expense_claims').select('''
        *,
        employees!expense_claims_employee_id_fkey(full_name),
        approver:employees!expense_claims_approver_id_fkey(full_name)
      ''').eq('status', 'pending').order('created_at', ascending: false);

  return response.map<ExpenseClaim>((json) {
    final claim = ExpenseClaim.fromJson(json);
    return ExpenseClaim(
      id: claim.id,
      employeeId: claim.employeeId,
      title: claim.title,
      description: claim.description,
      amount: claim.amount,
      expenseDate: claim.expenseDate,
      category: claim.category,
      status: claim.status,
      approverId: claim.approverId,
      approvedAt: claim.approvedAt,
      approvalNotes: claim.approvalNotes,
      createdAt: claim.createdAt,
      updatedAt: claim.updatedAt,
      employeeName: json['employees']?['full_name'],
      approverName: json['approver']?['full_name'],
    );
  }).toList();
});

final claimAttachmentsProvider = FutureProvider.family<List<ClaimAttachment>, String>((ref, claimId) async {
  final supabase = ref.watch(supabaseClientProvider);

  final response = await supabase.from('claim_attachments').select().eq('claim_id', claimId);

  return response.map<ClaimAttachment>((json) => ClaimAttachment.fromJson(json)).toList();
});
// final claimAttachmentsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, claimId) async {
//   final supabase = Supabase.instance.client;

//   final response = await supabase
//       .from('claim_attachments') // <- replace with your actual table name
//       .select();

//   print("Raw response from Supabase: $response");

//   return List<Map<String, dynamic>>.from(response);
// });

class ClaimsService {
  final SupabaseClient _supabase;

  ClaimsService(this._supabase);

  Future<ExpenseClaim> createClaim(ExpenseClaim claim) async {
    final response = await _supabase.from('expense_claims').insert(claim.toJson()).select().single();

    return ExpenseClaim.fromJson(response);
  }

  Future<ExpenseClaim> updateClaim(String claimId, Map<String, dynamic> updates) async {
    final response = await _supabase.from('expense_claims').update(updates).eq('id', claimId).select().single();

    return ExpenseClaim.fromJson(response);
  }

  Future<void> approveClaim(String claimId, String approverId, String? notes) async {
    await _supabase.from('expense_claims').update({
      'status': 'approved',
      'approver_id': approverId,
      'approved_at': DateTime.now().toIso8601String(),
      'approval_notes': notes,
    }).eq('id', claimId);
  }

  Future<void> rejectClaim(String claimId, String approverId, String? notes) async {
    await _supabase.from('expense_claims').update({
      'status': 'rejected',
      'approver_id': approverId,
      'approved_at': DateTime.now().toIso8601String(),
      'approval_notes': notes,
    }).eq('id', claimId);
  }

  // Future<String> uploadAttachment(String claimId, File file, String fileName) async {
  //   final fileExt = fileName.split('.').last;
  //   final filePath = '$claimId/${uuid.v4()}.$fileExt';

  //   await _supabase.storage.from('claim-attachments').upload(filePath, file);

  //   // Save attachment record
  //   await _supabase.from('claim_attachments').insert({
  //     'claim_id': claimId,
  //     'file_name': fileName,
  //     'file_path': filePath,
  //     'file_size': await file.length(),
  //     'content_type': _getContentType(fileExt),
  //   });

  //   return filePath;
  // }

  Future<void> uploadAttachment(
    String claimId,
    dynamic file, // can be File (mobile/desktop) or Uint8List (web)
    String fileName,
  ) async {
    final path = 'claims/$claimId/$fileName';

    try {
      // 1. Upload to Supabase Storage
      if (file is Uint8List) {
        await _supabase.storage.from('claim-attachments').uploadBinary(
              path,
              file,
              fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
            );
      } else if (file is File) {
        await _supabase.storage.from('claim-attachments').upload(
              path,
              file,
              fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
            );
      } else {
        throw Exception("Unsupported file type: ${file.runtimeType}");
      }

      // 2. Insert metadata into DB
      await _supabase.from('claim_attachments').insert({
        'claim_id': claimId,
        'file_name': fileName,
        'file_path': path,
        'uploaded_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  Future<String> getAttachmentUrl(String filePath) async {
    return await _supabase.storage.from('claim-attachments').createSignedUrl(filePath, 3600); // 1 hour expiry
  }

  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return 'application/octet-stream';
    }
  }
}

final claimsServiceProvider = Provider<ClaimsService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return ClaimsService(supabase);
});
