// Updated auth_provider.dart with better error handling and logging
import 'package:e_claim/features/auth/model/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authStateProvider = StreamProvider<Session?>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return supabase.auth.onAuthStateChange.map((data) => data.session);
});

final currentUserProvider = FutureProvider<Employee?>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final session = await ref.watch(authStateProvider.future);

  if (session?.user == null) {
    print('DEBUG: No session or user found');
    return null;
  }

  print('DEBUG: User found: ${session!.user.id}, Email: ${session.user.email}');

  try {
    // Add delay to allow trigger to complete
    await Future.delayed(const Duration(seconds: 1));

    final response = await supabase.from('employees').select().eq('id', session.user.id).maybeSingle(); // Use maybeSingle instead of single to handle null

    if (response == null) {
      print('DEBUG: No employee record found for user ${session.user.id}');

      // Try to create employee record manually
      try {
        await supabase.from('employees').insert({
          'id': session.user.id,
          'email': session.user.email!,
          'full_name': session.user.userMetadata?['full_name'] ?? session.user.email!,
          'employee_id': 'EMP${DateTime.now().millisecondsSinceEpoch}',
        });

        // Try to fetch again
        final retryResponse = await supabase.from('employees').select().eq('id', session.user.id).single();

        print('DEBUG: Created employee record manually');
        return Employee.fromJson(retryResponse);
      } catch (createError) {
        print('DEBUG: Failed to create employee record: $createError');
        return null;
      }
    }

    print('DEBUG: Employee record found: ${response['email']}');
    return Employee.fromJson(response);
  } catch (e) {
    print('DEBUG: Error fetching employee: $e');
    return null;
  }
});

class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  Future<AuthResponse> signUpWithEmail(String email, String password, String fullName, String employeeId) async {
    print('DEBUG: Attempting to sign up user: $email');

    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'employee_id': employeeId,
      },
    );

    print('DEBUG: Sign up response: ${response.user?.id}');
    return response;
  }

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    print('DEBUG: Attempting to sign in user: $email');

    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    print('DEBUG: Sign in response: ${response.user?.id}');
    return response;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;
  Session? get currentSession => _supabase.auth.currentSession;
}

final authServiceProvider = Provider<AuthService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthService(supabase);
});
