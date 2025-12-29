import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

final leaderboardProvider = StreamProvider<List<UserModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('points', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList(),
      );
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(leaderboardProvider);
    final currentUser = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Leaderboard'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Top Citizens'),
              Tab(text: 'Top Departments'),
            ],
          ),
        ),
        body: usersAsync.when(
          data: (users) {
            final citizens = users.where((u) => u.role == 'citizen').toList();
            final departments = users
                .where((u) => u.role == 'department')
                .toList();

            return TabBarView(
              children: [
                _buildLeaderboardList(context, citizens, currentUser?.uid),
                _buildLeaderboardList(context, departments, currentUser?.uid),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(
    BuildContext context,
    List<UserModel> users,
    String? currentUserId,
  ) {
    if (users.isEmpty) {
      return const Center(child: Text('No rankings yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final rank = index + 1;
        final isMe = user.uid == currentUserId;

        return Card(
          elevation: isMe ? 4 : 1,
          color: isMe ? AppColors.primary.withOpacity(0.05) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isMe
                ? const BorderSide(color: AppColors.primary, width: 1)
                : BorderSide.none,
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: _buildRankBadge(rank),
            title: Text(
              user.name ??
                  (user.role == 'department'
                      ? '${user.deptId} Dept.'
                      : 'Anonymous'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isMe ? AppColors.primary : Colors.black87,
              ),
            ),
            subtitle: Text(
              user.role == 'department' ? 'Department' : 'Citizen',
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${user.points} pts',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRankBadge(int rank) {
    Color color;
    IconData? icon;

    if (rank == 1) {
      color = Colors.amber;
      icon = LucideIcons.trophy;
    } else if (rank == 2) {
      color = Colors.grey[400]!;
      icon = LucideIcons.medal;
    } else if (rank == 3) {
      color = Colors.brown[300]!;
      icon = LucideIcons.medal;
    } else {
      return CircleAvatar(
        backgroundColor: Colors.grey[200],
        radius: 18,
        child: Text(
          '#$rank',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
      );
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.2),
      radius: 20,
      child: Icon(icon, color: color, size: 20),
    );
  }
}
