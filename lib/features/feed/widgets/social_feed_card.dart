import 'package:cached_network_image/cached_network_image.dart';
import 'package:cityconnect/core/constants/app_colors.dart';
import 'package:cityconnect/features/feed/repository/issue_repository.dart';
import 'package:cityconnect/features/feed/screens/issue_detail_screen.dart';
import 'package:cityconnect/models/issue_model.dart';
import 'package:cityconnect/shared/widgets/before_after_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class SocialFeedCard extends ConsumerStatefulWidget {
  final IssueModel issue;

  const SocialFeedCard({super.key, required this.issue});

  @override
  ConsumerState<SocialFeedCard> createState() => _SocialFeedCardState();
}

class _SocialFeedCardState extends ConsumerState<SocialFeedCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final isUpvoted = userId != null && widget.issue.upvotes.contains(userId);
    final isResolved = widget.issue.status == 'resolved';

    // Identity Logic
    final String displayName = widget.issue.isAnonymous
        ? 'Concerned Citizen'
        : (widget.issue.userName ?? 'Citizen');
    final Widget avatar = widget.issue.isAnonymous
        ? const CircleAvatar(
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          )
        : CircleAvatar(
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: widget.issue.userProfilePic != null
                ? NetworkImage(widget.issue.userProfilePic!)
                : null,
            child: widget.issue.userProfilePic == null
                ? Text(
                    displayName[0].toUpperCase(),
                    style: const TextStyle(color: AppColors.primary),
                  )
                : null,
          );

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IssueDetailScreen(issue: widget.issue),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  avatar,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          timeago.format(widget.issue.createdAt),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isResolved
                          ? AppColors.statusResolved.withOpacity(0.1)
                          : AppColors.statusOpen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isResolved
                            ? AppColors.statusResolved
                            : AppColors.statusOpen,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      widget.issue.status.toUpperCase(),
                      style: TextStyle(
                        color: isResolved
                            ? AppColors.statusResolved
                            : AppColors.statusOpen,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Image Section
            if (isResolved && widget.issue.resolvedImageUrl != null)
              BeforeAfterSlider(
                beforeImage: widget.issue.imageUrl,
                afterImage: widget.issue.resolvedImageUrl!,
              )
            else
              CachedNetworkImage(
                imageUrl: widget.issue.imageUrl,
                height: 300,
                width: double.infinity,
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

            // Actions & Description
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isUpvoted ? Icons.favorite : Icons.favorite_border,
                          color: isUpvoted ? Colors.red : Colors.black87,
                          size: 28,
                        ),
                        onPressed: () {
                          if (userId != null) {
                            ref
                                .read(issueRepositoryProvider)
                                .upvoteIssue(widget.issue.id, userId);
                          }
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.issue.upvotes.length} likes',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          widget.issue.address,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: '${widget.issue.title} ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        // Expandable Text Logic
                        if (widget.issue.description.length > 100 &&
                            !_isExpanded) ...[
                          TextSpan(
                            text:
                                '${widget.issue.description.substring(0, 100)}... ',
                          ),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = true;
                                });
                              },
                              child: Text(
                                'more',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          TextSpan(text: widget.issue.description),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${widget.issue.category}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
