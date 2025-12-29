import 'package:cityconnect/features/auth/repository/auth_repository.dart';
import 'package:cityconnect/features/department/screens/resolve_issue_screen.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/features/feed/widgets/issue_card.dart';
import 'package:cityconnect/models/issue_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DepartmentDashboard extends ConsumerWidget {
  const DepartmentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null)
      return const Scaffold(body: Center(child: Text('Not logged in')));

    final userDetailsAsync = ref.watch(userDetailsProvider(user.uid));

    return userDetailsAsync.when(
      data: (userModel) {
        if (userModel == null || userModel.deptId == null) {
          return const Scaffold(
            body: Center(child: Text('Department details not found')),
          );
        }

        final deptIssuesAsync = ref.watch(
          departmentIssuesProvider(userModel.deptId!),
        );

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text('${userModel.deptId} Dashboard'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Pending'),
                  Tab(text: 'Resolved'),
                ],
                labelColor: Colors.black,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.white,
              ),
            ),
            body: deptIssuesAsync.when(
              data: (issues) {
                final pendingIssues = issues
                    .where((i) => i.status != 'resolved')
                    .toList();
                final resolvedIssues = issues
                    .where((i) => i.status == 'resolved')
                    .toList();

                return TabBarView(
                  children: [
                    _buildIssueList(context, pendingIssues, isPending: true),
                    _buildIssueList(context, resolvedIssues, isPending: false),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildIssueList(
    BuildContext context,
    List<IssueModel> issues, {
    required bool isPending,
  }) {
    if (issues.isEmpty) {
      return const Center(child: Text('No issues found.'));
    }
    return ListView.builder(
      itemCount: issues.length,
      itemBuilder: (context, index) {
        final issue = issues[index];
        return GestureDetector(
          onTap: isPending
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ResolveIssueScreen(issue: issue),
                    ),
                  );
                }
              : null,
          child: IssueCard(issue: issue),
        );
      },
    );
  }
}
