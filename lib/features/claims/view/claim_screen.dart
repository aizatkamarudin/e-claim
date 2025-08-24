import 'package:e_claim/features/auth/controller/auth.dart';
import 'package:e_claim/features/auth/model/user.dart';
import 'package:e_claim/features/claims/controller/claim_provider.dart';
import 'package:e_claim/features/claims/view/claim_approval_screen.dart';
import 'package:e_claim/features/claims/view/claim_list_screen.dart';
import 'package:e_claim/features/claims/view/create_claim_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return currentUserAsync.when(
      data: (employee) {
        if (employee == null) {
          return const Scaffold(
            body: Center(
              child: Text('User not found. Please contact your administrator.'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Claims'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'logout') {
                    await ref.read(authServiceProvider).signOut();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        const Icon(Icons.person),
                        const SizedBox(width: 8),
                        Text(employee.fullName),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${employee.fullName}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Employee ID: ${employee.employeeId}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                        Text(
                          'Role: ${employee.role.toString().split('.').last.toUpperCase()}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Stats
                const Text(
                  'Quick Stats',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildQuickStats(ref, employee),
                const SizedBox(height: 24),

                // Action Buttons
                const Text(
                  'Actions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildActionCard(
                        context,
                        'New Claim',
                        Icons.add_circle,
                        Colors.blue,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateClaimScreen(),
                          ),
                        ),
                      ),
                      _buildActionCard(
                        context,
                        'My Claims',
                        Icons.receipt_long,
                        Colors.green,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ClaimsListScreen(),
                          ),
                        ),
                      ),
                      if (employee.canApprove)
                        _buildActionCard(
                          context,
                          'Approve Claims',
                          Icons.approval,
                          Colors.orange,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ApprovalScreen(),
                            ),
                          ),
                        ),
                      if (employee.canViewAll)
                        _buildActionCard(
                          context,
                          'All Claims',
                          Icons.list_alt,
                          Colors.purple,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ClaimsListScreen(showAll: true),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildQuickStats(WidgetRef ref, Employee employee) {
    final claimsAsync = ref.watch(userClaimsProvider(employee.id));

    return claimsAsync.when(
      data: (claims) {
        final pendingCount = claims.where((c) => c.status.name == 'pending').length;
        final approvedCount = claims.where((c) => c.status.name == 'approved').length;
        final totalAmount = claims.fold<double>(0, (sum, claim) => sum + claim.amount);

        return Row(
          children: [
            Expanded(
              child: _buildStatCard('Pending', pendingCount.toString(), Colors.orange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard('Approved', approvedCount.toString(), Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard('Total', 'RM ${totalAmount.toStringAsFixed(2)}', Colors.blue),
            ),
          ],
        );
      },
      loading: () => const Row(
        children: [
          Expanded(child: Card(child: SizedBox(height: 60, child: Center(child: CircularProgressIndicator())))),
          SizedBox(width: 12),
          Expanded(child: Card(child: SizedBox(height: 60, child: Center(child: CircularProgressIndicator())))),
          SizedBox(width: 12),
          Expanded(child: Card(child: SizedBox(height: 60, child: Center(child: CircularProgressIndicator())))),
        ],
      ),
      error: (error, stack) => Container(),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
