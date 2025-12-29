import 'package:cityconnect/core/constants/firebase_constants.dart';
import 'package:cityconnect/models/issue_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final issueRepositoryProvider = Provider(
  (ref) => IssueRepository(FirebaseFirestore.instance),
);

final feedIssuesProvider = StreamProvider((ref) {
  return ref.watch(issueRepositoryProvider).getIssues();
});

final userIssuesProvider = StreamProvider.family<List<IssueModel>, String>((
  ref,
  userId,
) {
  return ref.watch(issueRepositoryProvider).getUserIssues(userId);
});

final departmentIssuesProvider =
    StreamProvider.family<List<IssueModel>, String>((ref, category) {
      return ref.watch(issueRepositoryProvider).getDepartmentIssues(category);
    });

class IssueRepository {
  final FirebaseFirestore _firestore;

  IssueRepository(this._firestore);

  Stream<List<IssueModel>> getIssues() {
    return _firestore
        .collection(FirebaseConstants.issuesCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => IssueModel.fromMap(doc.data()))
              .toList();
        });
  }

  Stream<List<IssueModel>> getUserIssues(String userId) {
    return _firestore
        .collection(FirebaseConstants.issuesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => IssueModel.fromMap(doc.data()))
              .toList();
        });
  }

  Stream<List<IssueModel>> getDepartmentIssues(String category) {
    return _firestore
        .collection(FirebaseConstants.issuesCollection)
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => IssueModel.fromMap(doc.data()))
              .toList();
        });
  }

  Future<void> addIssue(IssueModel issue) async {
    final userRef = _firestore.collection('users').doc(issue.userId);
    final issueRef = _firestore
        .collection(FirebaseConstants.issuesCollection)
        .doc(issue.id);

    await _firestore.runTransaction((transaction) async {
      transaction.set(issueRef, issue.toMap());
      // Increment user points by 10
      transaction.update(userRef, {'points': FieldValue.increment(10)});
    });
  }

  Future<void> upvoteIssue(String issueId, String userId) async {
    final docRef = _firestore
        .collection(FirebaseConstants.issuesCollection)
        .doc(issueId);
    final doc = await docRef.get();
    if (doc.exists) {
      List<String> upvotes = List<String>.from(doc.data()!['upvotes'] ?? []);
      if (upvotes.contains(userId)) {
        upvotes.remove(userId);
      } else {
        upvotes.add(userId);
      }
      await docRef.update({'upvotes': upvotes});
    }
  }

  Future<void> resolveIssue(
    String issueId,
    String resolvedImageUrl,
    String? remark,
  ) async {
    final issueRef = _firestore.collection('issues').doc(issueId);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    final deptRef = _firestore.collection('users').doc(currentUser.uid);

    await _firestore.runTransaction((transaction) async {
      final issueSnapshot = await transaction.get(issueRef);
      if (!issueSnapshot.exists) return;

      final issueData = issueSnapshot.data()!;
      final creatorId = issueData['userId'];

      // Update issue status
      transaction.update(issueRef, {
        'status': 'resolved',
        'resolvedImageUrl': resolvedImageUrl,
        'departmentRemark': remark,
      });

      // Increment Department points by 50
      transaction.update(deptRef, {'points': FieldValue.increment(50)});

      // Increment Creator points by 20
      if (creatorId != null) {
        final creatorRef = _firestore.collection('users').doc(creatorId);
        transaction.update(creatorRef, {'points': FieldValue.increment(20)});
      }
    });
  }

  Future<void> updateStatus(
    String issueId,
    String status, {
    String? remark,
  }) async {
    final Map<String, dynamic> data = {'status': status};
    if (remark != null) {
      data['departmentRemark'] = remark;
    }
    await _firestore.collection('issues').doc(issueId).update(data);
  }
}
