import 'package:cloud_firestore/cloud_firestore.dart';

class IssueModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String? resolvedImageUrl;
  final String status; // 'open', 'in_progress', 'resolved'
  final String category;
  final Map<String, double> location; // {'lat': ..., 'lng': ...}
  final String address;
  final String userId;
  final DateTime createdAt;
  final List<String> upvotes;
  // New fields for Phase 3
  final bool isAnonymous;
  final String? userName;
  final String? userProfilePic;
  final String? departmentRemark;

  IssueModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.resolvedImageUrl,
    required this.status,
    required this.category,
    required this.location,
    required this.address,
    required this.userId,
    required this.createdAt,
    required this.upvotes,
    this.isAnonymous = false,
    this.userName,
    this.userProfilePic,
    this.departmentRemark,
  });

  factory IssueModel.fromMap(Map<String, dynamic> map) {
    return IssueModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      resolvedImageUrl: map['resolvedImageUrl'],
      status: map['status'] ?? 'open',
      category: map['category'] ?? 'Other',
      location: Map<String, double>.from(
        map['location'] ?? {'lat': 0.0, 'lng': 0.0},
      ),
      address: map['address'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      upvotes: List<String>.from(map['upvotes'] ?? []),
      isAnonymous: map['isAnonymous'] ?? false,
      userName: map['userName'],
      userProfilePic: map['userProfilePic'],
      departmentRemark: map['departmentRemark'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'resolvedImageUrl': resolvedImageUrl,
      'status': status,
      'category': category,
      'location': location,
      'address': address,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'upvotes': upvotes,
      'isAnonymous': isAnonymous,
      'userName': userName,
      'userProfilePic': userProfilePic,
      'departmentRemark': departmentRemark,
    };
  }
}
