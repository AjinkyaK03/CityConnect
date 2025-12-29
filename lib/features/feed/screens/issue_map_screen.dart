import 'package:cached_network_image/cached_network_image.dart';
import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/features/feed/screens/issue_detail_screen.dart';
import 'package:cityconnect/models/issue_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';

class IssueMapScreen extends ConsumerStatefulWidget {
  const IssueMapScreen({super.key});

  @override
  ConsumerState<IssueMapScreen> createState() => _IssueMapScreenState();
}

class _IssueMapScreenState extends ConsumerState<IssueMapScreen> {
  final MapController _mapController = MapController();
  IssueModel? _selectedIssue;

  @override
  Widget build(BuildContext context) {
    final issuesAsyncValue = ref.watch(feedIssuesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Issue Map')),
      body: issuesAsyncValue.when(
        data: (issues) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(
                    19.1383,
                    77.3210,
                  ), // Nanded, Maharashtra
                  initialZoom: 13.0,
                  onTap: (_, __) {
                    setState(() {
                      _selectedIssue = null;
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.cityconnect',
                  ),
                  MarkerLayer(
                    markers: issues.map((issue) {
                      final isResolved = issue.status == 'resolved';
                      return Marker(
                        point: LatLng(
                          issue.location['lat']!,
                          issue.location['lng']!,
                        ),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedIssue = issue;
                            });
                          },
                          child: Icon(
                            Icons.location_on,
                            color: isResolved
                                ? AppColors.statusResolved
                                : AppColors.statusOpen,
                            size: 40,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              if (_selectedIssue != null)
                Positioned(
                  bottom: 30,
                  left: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              IssueDetailScreen(issue: _selectedIssue!),
                        ),
                      );
                    },
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: _selectedIssue!.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Container(color: Colors.grey[200]),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedIssue!.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _selectedIssue!.address,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              LucideIcons.chevronRight,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
