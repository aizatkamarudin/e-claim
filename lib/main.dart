import 'package:e_claim/features/auth/controller/auth.dart';
import 'package:e_claim/features/auth/view/auth_screen.dart';
import 'package:e_claim/features/claims/view/claim_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://fwbicfdsxtxsebcpkhkv.supabase.co', // Replace with your Supabase URL
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ3YmljZmRzeHR4c2ViY3BraGt2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU5NjI2NjUsImV4cCI6MjA3MTUzODY2NX0.EHrvGMDy1LeNOC1Oo9QMIgxSoyLCLFLbkC8ZAFUSuKY', // Replace with your Supabase Anon Key
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Expense Claims',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      home: authState.when(
        data: (session) => session != null ? const HomeScreen() : const AuthScreen(),
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Scaffold(
          body: Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
