import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String role; // 'citizen' or 'department'
  final String? deptId; // e.g., 'roads', 'water' - null if citizen
  final String? name;
  final String? phoneNumber;
  final String? address;
  final String? profilePic;
  final String? description;
  final int points;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.deptId,
    this.name,
    this.phoneNumber,
    this.address,
    this.profilePic,
    this.description,
    this.points = 0,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'citizen',
      deptId: map['dept_id'],
      name: map['name'],
      phoneNumber: map['phoneNumber'],
      address: map['address'],
      profilePic: map['profilePic'],
      description: map['description'],
      points: map['points'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'dept_id': deptId,
      'name': name,
      'phoneNumber': phoneNumber,
      'address': address,
      'profilePic': profilePic,
      'description': description,
      'points': points,
    };
  }
}
