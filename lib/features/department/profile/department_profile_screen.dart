import 'package:cached_network_image/cached_network_image.dart';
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

class DepartmentProfileScreen extends ConsumerWidget {
  final String? departmentId; // Optional: if null, shows current user's profile

  const DepartmentProfileScreen({super.key, this.departmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final targetUserId = departmentId ?? currentUser?.uid;

    if (targetUserId == null) {
      return const Scaffold(body: Center(child: Text('User not found')));
    }

    final userDetailsAsync = ref.watch(userDetailsProvider(targetUserId));

    return userDetailsAsync.when(
      data: (userModel) {
        if (userModel == null || userModel.deptId == null) {
          return const Scaffold(
            body: Center(child: Text('Department details not found')),
          );
        }

        final isCurrentUser = currentUser?.uid == targetUserId;
        final deptIssuesAsync = ref.watch(
          departmentIssuesProvider(userModel.deptId!),
        );

        return deptIssuesAsync.when(
          data: (issues) {
            final pendingIssues = issues
                .where((i) => i.status != 'resolved')
                .toList();
            final resolvedIssues = issues
                .where((i) => i.status == 'resolved')
                .toList();

            return DefaultTabController(
              length: 2,
              child: Scaffold(
                body: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverAppBar(
                        expandedHeight:
                            320.0, // Reduced height as buttons are removed
                        floating: false,
                        pinned: true,
                        flexibleSpace: FlexibleSpaceBar(
                          background: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.8),
                                ],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                40,
                                16,
                                16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 40,
                                        backgroundColor: Colors.white,
                                        backgroundImage:
                                            userModel.profilePic != null
                                            ? NetworkImage(
                                                userModel.profilePic!,
                                              )
                                            : null,
                                        child: userModel.profilePic == null
                                            ? const Icon(
                                                LucideIcons.building,
                                                size: 40,
                                                color: AppColors.primary,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              userModel.name ??
                                                  '${userModel.deptId} Dept.',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  if (userModel.description != null &&
                                      userModel.description!.isNotEmpty)
                                    Text(
                                      userModel.description!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 16),
                                  // Removed Contact Buttons (Helpline, Website)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildStatItem(
                                        context,
                                        'Total',
                                        issues.length.toString(),
                                        Colors.white,
                                      ),
                                      _buildStatItem(
                                        context,
                                        'Resolved',
                                        resolvedIssues.length.toString(),
                                        Colors.white,
                                      ),
                                      _buildStatItem(
                                        context,
                                        'Pending',
                                        pendingIssues.length.toString(),
                                        Colors.white,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        actions: [
                          if (isCurrentUser) ...[
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        EditProfileScreen(user: userModel),
                                  ),
                                );
                              },
                              icon: const Icon(LucideIcons.edit, size: 16),
                              label: const Text('Edit'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.2),
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                                elevation: 0,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.logout, color: Colors.red),
                              onPressed: () {
                                ref.read(authRepositoryProvider).signOut();
                              },
                            ),
                          ],
                        ],
                      ),
                      SliverPersistentHeader(
                        delegate: _SliverAppBarDelegate(
                          const TabBar(
                            labelColor: Colors.black87,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: AppColors.primary,
                            tabs: [
                              Tab(
                                icon: Icon(LucideIcons.grid),
                                text: 'Gallery',
                              ),
                              Tab(
                                icon: Icon(LucideIcons.list),
                                text: 'Pending',
                              ),
                            ],
                          ),
                        ),
                        pinned: true,
                      ),
                    ];
                  },
                  body: TabBarView(
                    children: [
                      _buildGalleryTab(resolvedIssues),
                      _buildListTab(pendingIssues),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, st) =>
              Scaffold(body: ErrorStateWidget(errorMessage: e.toString())),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) =>
          Scaffold(body: ErrorStateWidget(errorMessage: e.toString())),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: color.withOpacity(0.8)),
        ),
      ],
    );
  }

  Widget _buildGalleryTab(List<dynamic> issues) {
    if (issues.isEmpty) {
      return const EmptyStateWidget(
        message: 'No resolved issues yet.\nGet to work!',
        icon: LucideIcons.trophy,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: issues.length,
      itemBuilder: (context, index) {
        final issue = issues[index];
        return CachedNetworkImage(
          imageUrl: issue.resolvedImageUrl ?? issue.imageUrl,
          fit: BoxFit.cover,
        );
      },
    );
  }

  Widget _buildListTab(List<dynamic> issues) {
    if (issues.isEmpty) {
      return const EmptyStateWidget(
        message: 'No pending issues.\nGreat job!',
        icon: LucideIcons.checkCircle,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: issues.length,
      itemBuilder: (context, index) {
        return SocialFeedCard(issue: issues[index]);
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
