import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/department/profile/department_profile_screen.dart';
import 'package:cityconnect/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

final departmentListProvider = StreamProvider<List<UserModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'department')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList(),
      );
});

class DepartmentDirectoryScreen extends ConsumerWidget {
  const DepartmentDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departmentsAsync = ref.watch(departmentListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Department Directory')),
      body: departmentsAsync.when(
        data: (departments) {
          if (departments.isEmpty) {
            return const Center(child: Text('No departments found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: departments.length,
            itemBuilder: (context, index) {
              final dept = departments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: dept.profilePic != null
                        ? NetworkImage(dept.profilePic!)
                        : null,
                    child: dept.profilePic == null
                        ? const Icon(
                            LucideIcons.building,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                  title: Text(
                    dept.name ?? 'Unknown Department',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    dept.email,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: const Icon(
                    LucideIcons.chevronRight,
                    color: Colors.grey,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DepartmentProfileScreen(departmentId: dept.uid),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
