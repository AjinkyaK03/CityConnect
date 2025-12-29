import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/auth/repository/auth_repository.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/features/feed/screens/edit_profile_screen.dart';
import 'package:cityconnect/features/feed/widgets/social_feed_card.dart';
import 'package:cityconnect/shared/widgets/empty_state_widget.dart';
import 'package:cityconnect/shared/widgets/error_state_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }

    final userDetailsAsync = ref.watch(userDetailsProvider(currentUser.uid));
    final myIssuesAsync = ref.watch(userIssuesProvider(currentUser.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authRepositoryProvider).signOut();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
      body: userDetailsAsync.when(
        data: (user) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          backgroundImage: user?.profilePic != null
                              ? NetworkImage(user!.profilePic!)
                              : null,
                          child: user?.profilePic == null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Citizen',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                user!.email,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey[600]),
                              ),
                              if (user.address != null)
                                Text(
                                  user.address!,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.grey[500]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${user.points} Points',
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            LucideIcons.edit,
                            color: AppColors.primary,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditProfileScreen(user: user),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Badges Section
                    myIssuesAsync.when(
                      data: (issues) {
                        final issueCount = issues.length;
                        final points = user.points;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildBadge(
                              context,
                              LucideIcons.eye,
                              'Observer',
                              Colors.blue,
                              isUnlocked: issueCount >= 1,
                            ),
                            _buildBadge(
                              context,
                              LucideIcons.zap,
                              'Activist',
                              Colors.orange,
                              isUnlocked: issueCount >= 5,
                            ),
                            _buildBadge(
                              context,
                              LucideIcons.trophy,
                              'Hero',
                              Colors.purple,
                              isUnlocked: points >= 100,
                            ),
                          ],
                        );
                      },
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                    ),
                  ],
                ),
              ),
              const Divider(thickness: 1, height: 1),
              Expanded(
                child: myIssuesAsync.when(
                  data: (issues) {
                    if (issues.isEmpty) {
                      return const EmptyStateWidget(
                        message: 'You haven\'t reported any issues yet.',
                        icon: LucideIcons.clipboardList,
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: issues.length,
                      itemBuilder: (context, index) {
                        return SocialFeedCard(issue: issues[index]);
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => ErrorStateWidget(
                    errorMessage: e.toString(),
                    onRetry: () =>
                        ref.refresh(userIssuesProvider(currentUser.uid)),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading profile: $e')),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context,
    IconData icon,
    String label,
    Color color, {
    required bool isUnlocked,
  }) {
    final displayColor = isUnlocked ? color : Colors.grey;
    final opacity = isUnlocked ? 0.1 : 0.05;

    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.5,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: displayColor.withOpacity(opacity),
              shape: BoxShape.circle,
              border: Border.all(
                color: isUnlocked
                    ? displayColor.withOpacity(0.5)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(icon, color: displayColor, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: isUnlocked ? Colors.grey[800] : Colors.grey[500],
            ),
          ),
          if (!isUnlocked) const Icon(Icons.lock, size: 12, color: Colors.grey),
        ],
      ),
    );
  }
}
