import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/features/feed/screens/department_directory_screen.dart';
import 'package:cityconnect/features/feed/screens/issue_map_screen.dart';
import 'package:cityconnect/features/feed/widgets/social_feed_card.dart';
import 'package:cityconnect/shared/widgets/empty_state_widget.dart';
import 'package:cityconnect/shared/widgets/error_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'Roads',
    'Water',
    'Electricity',
    'Waste',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final issuesAsyncValue = ref.watch(feedIssuesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CityConnect',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const IssueMapScreen()),
              );
            },
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search issues, locations...',
                        prefixIcon: const Icon(LucideIcons.search),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Category Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((category) {
                          final isSelected = _selectedCategory == category;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = category;
                                });
                              },
                              backgroundColor: Colors.white,
                              selectedColor: AppColors.primary.withOpacity(0.1),
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              checkmarkColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey[300]!,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.primary,
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Pending'),
                    Tab(text: 'Resolved'),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: issuesAsyncValue.when(
          data: (issues) {
            // Filter Logic
            final filteredIssues = issues.where((issue) {
              final matchesCategory =
                  _selectedCategory == 'All' ||
                  issue.category == _selectedCategory;
              final matchesSearch =
                  issue.title.toLowerCase().contains(_searchQuery) ||
                  issue.description.toLowerCase().contains(_searchQuery) ||
                  issue.address.toLowerCase().contains(_searchQuery);
              return matchesCategory && matchesSearch;
            }).toList();

            return TabBarView(
              controller: _tabController,
              children: [
                _buildIssueList(filteredIssues), // All
                _buildIssueList(
                  filteredIssues.where((i) => i.status != 'resolved').toList(),
                ), // Pending
                _buildIssueList(
                  filteredIssues.where((i) => i.status == 'resolved').toList(),
                ), // Resolved
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => ErrorStateWidget(
            errorMessage: e.toString(),
            onRetry: () => ref.refresh(feedIssuesProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildIssueList(List<dynamic> issues) {
    if (issues.isEmpty) {
      return const EmptyStateWidget(
        message: 'No issues found matching your criteria.',
        icon: LucideIcons.fileSearch,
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
