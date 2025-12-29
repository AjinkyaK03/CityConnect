import 'package:cached_network_image/cached_network_image.dart';
import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/auth/repository/auth_repository.dart';
import 'package:cityconnect/features/department/screens/resolve_issue_screen.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/models/issue_model.dart';
import 'package:cityconnect/shared/widgets/before_after_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class IssueDetailScreen extends ConsumerWidget {
  final IssueModel issue;

  const IssueDetailScreen({super.key, required this.issue});

  Future<void> _launchMaps() async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=${issue.location['lat']},${issue.location['lng']}';
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  void _showStatusUpdateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Update Issue Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(LucideIcons.hammer, color: Colors.orange),
              title: const Text('Mark In Progress'),
              onTap: () {
                Navigator.pop(context);
                ref
                    .read(issueRepositoryProvider)
                    .updateStatus(issue.id, 'in_progress');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Status updated to In Progress'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.checkCircle, color: Colors.green),
              title: const Text('Mark Resolved'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ResolveIssueScreen(issue: issue),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.xCircle, color: Colors.red),
              title: const Text('Reject Issue'),
              onTap: () {
                Navigator.pop(context);
                _showRejectDialog(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, WidgetRef ref) {
    final remarkController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Issue'),
        content: TextField(
          controller: remarkController,
          decoration: const InputDecoration(
            labelText: 'Reason for Rejection',
            hintText: 'e.g., Duplicate issue, Not actionable',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (remarkController.text.trim().isEmpty) return;
              ref
                  .read(issueRepositoryProvider)
                  .updateStatus(
                    issue.id,
                    'rejected',
                    remark: remarkController.text.trim(),
                  );
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Issue Rejected')));
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isResolved = issue.status == 'resolved';
    final user = FirebaseAuth.instance.currentUser;
    final userDetailsAsync = ref.watch(userDetailsProvider(user?.uid ?? ''));

    return Scaffold(
      appBar: AppBar(title: const Text('Issue Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Image
            if (isResolved && issue.resolvedImageUrl != null)
              BeforeAfterSlider(
                beforeImage: issue.imageUrl,
                afterImage: issue.resolvedImageUrl!,
              )
            else
              CachedNetworkImage(
                imageUrl: issue.imageUrl,
                height: 300,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 300,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 300,
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Category
                  Text(
                    issue.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(issue.category),
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        labelStyle: const TextStyle(color: AppColors.primary),
                      ),
                      const Spacer(),
                      if (issue.status == 'in_progress')
                        const Chip(
                          label: Text('In Progress'),
                          backgroundColor: Colors.orangeAccent,
                          labelStyle: TextStyle(color: Colors.white),
                        )
                      else if (issue.status == 'rejected')
                        const Chip(
                          label: Text('Rejected'),
                          backgroundColor: Colors.redAccent,
                          labelStyle: TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Location Section
                  Text(
                    'Location',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(
                                issue.location['lat']!,
                                issue.location['lng']!,
                              ),
                              initialZoom: 15.0,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.none,
                              ), // Static
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.cityconnect',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(
                                      issue.location['lat']!,
                                      issue.location['lng']!,
                                    ),
                                    width: 40,
                                    height: 40,
                                    child: const Icon(
                                      Icons.location_on,
                                      color: AppColors.primary,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: ElevatedButton.icon(
                              onPressed: _launchMaps,
                              icon: const Icon(
                                LucideIcons.navigation,
                                size: 16,
                              ),
                              label: const Text('Navigate'),
                              style: ElevatedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          issue.address,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  Text(
                    issue.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),

                  // Department Remark
                  if (issue.departmentRemark != null &&
                      issue.departmentRemark!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: issue.status == 'rejected'
                            ? Colors.red.withOpacity(0.1)
                            : AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: issue.status == 'rejected'
                              ? Colors.red.withOpacity(0.3)
                              : AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.building,
                                size: 20,
                                color: issue.status == 'rejected'
                                    ? Colors.red
                                    : AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Official Response',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: issue.status == 'rejected'
                                          ? Colors.red
                                          : AppColors.primary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            issue.departmentRemark!,
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 32),

                  // Timeline
                  Text(
                    'Status Timeline',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildTimelineStep(
                    context,
                    title: 'Reported',
                    date: issue.createdAt,
                    isActive: true,
                    isLast: false,
                  ),
                  _buildTimelineStep(
                    context,
                    title: 'In Progress',
                    date: null,
                    isActive:
                        issue.status == 'in_progress' ||
                        issue.status == 'resolved',
                    isLast: false,
                  ),
                  _buildTimelineStep(
                    context,
                    title: issue.status == 'rejected' ? 'Rejected' : 'Resolved',
                    date: isResolved ? DateTime.now() : null,
                    isActive: isResolved || issue.status == 'rejected',
                    isLast: true,
                    isRejected: issue.status == 'rejected',
                  ),

                  const SizedBox(height: 40),

                  // Department Actions
                  userDetailsAsync.when(
                    data: (currentUserModel) {
                      final isAuthorized =
                          currentUserModel != null &&
                          currentUserModel.role == 'department' &&
                          currentUserModel.deptId == issue.category;

                      if (isAuthorized &&
                          issue.status != 'resolved' &&
                          issue.status != 'rejected') {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                _showStatusUpdateSheet(context, ref),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Update Status'),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(
    BuildContext context, {
    required String title,
    required DateTime? date,
    required bool isActive,
    required bool isLast,
    bool isRejected = false,
  }) {
    final color = isRejected ? Colors.red : AppColors.primary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? color : Colors.grey[300],
                border: Border.all(
                  color: isActive ? color : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: isActive
                  ? Icon(
                      isRejected ? Icons.close : Icons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isActive ? color : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.black87 : Colors.grey,
                ),
              ),
              if (date != null)
                Text(
                  DateFormat.yMMMd().add_jm().format(date),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}
