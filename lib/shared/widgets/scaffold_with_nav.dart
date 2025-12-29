import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/create_issue/screens/create_issue_screen.dart';
import 'package:cityconnect/features/department/profile/department_profile_screen.dart';
import 'package:cityconnect/features/department/screens/department_dashboard.dart';
import 'package:cityconnect/features/feed/screens/department_directory_screen.dart';
import 'package:cityconnect/features/feed/screens/feed_screen.dart';
import 'package:cityconnect/features/feed/screens/leaderboard_screen.dart';
import 'package:cityconnect/features/feed/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ScaffoldWithNav extends StatefulWidget {
  final String role; // 'citizen' or 'department'

  const ScaffoldWithNav({super.key, required this.role});

  @override
  State<ScaffoldWithNav> createState() => _ScaffoldWithNavState();
}

class _ScaffoldWithNavState extends State<ScaffoldWithNav> {
  int _currentIndex = 0;

  late final List<Widget> _citizenPages;
  late final List<Widget> _departmentPages;

  @override
  void initState() {
    super.initState();
    _citizenPages = [
      const FeedScreen(), // Home (Feed + Explore)
      const DepartmentDirectoryScreen(), // Departments
      const CreateIssueScreen(), // Placeholder for FAB
      const LeaderboardScreen(), // Rankings
      const ProfileScreen(), // Profile
    ];
    _departmentPages = [
      const DepartmentDashboard(),
      const LeaderboardScreen(),
      const DepartmentProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    if (widget.role == 'citizen' && index == 2) {
      // Handle FAB click for Report
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreateIssueScreen()),
      );
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCitizen = widget.role == 'citizen';
    final pages = isCitizen ? _citizenPages : _departmentPages;

    Widget body = pages[_currentIndex];
    if (isCitizen && _currentIndex == 2) {
      body = pages[0]; // Fallback
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primary.withOpacity(0.1),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: isCitizen
            ? const [
                NavigationDestination(
                  icon: Icon(LucideIcons.home),
                  selectedIcon: Icon(
                    LucideIcons.home,
                    color: AppColors.primary,
                  ),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.building),
                  selectedIcon: Icon(
                    LucideIcons.building,
                    color: AppColors.primary,
                  ),
                  label: 'Depts',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.plusCircle, color: AppColors.primary),
                  label: 'Report',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.trophy),
                  selectedIcon: Icon(
                    LucideIcons.trophy,
                    color: AppColors.primary,
                  ),
                  label: 'Rankings',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.user),
                  selectedIcon: Icon(
                    LucideIcons.user,
                    color: AppColors.primary,
                  ),
                  label: 'Profile',
                ),
              ]
            : const [
                NavigationDestination(
                  icon: Icon(LucideIcons.layoutDashboard),
                  selectedIcon: Icon(
                    LucideIcons.layoutDashboard,
                    color: AppColors.primary,
                  ),
                  label: 'Work',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.trophy),
                  selectedIcon: Icon(
                    LucideIcons.trophy,
                    color: AppColors.primary,
                  ),
                  label: 'Rankings',
                ),
                NavigationDestination(
                  icon: Icon(LucideIcons.building),
                  selectedIcon: Icon(
                    LucideIcons.building,
                    color: AppColors.primary,
                  ),
                  label: 'Profile',
                ),
              ],
      ),
    );
  }
}
