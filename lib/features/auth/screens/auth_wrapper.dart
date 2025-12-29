import 'package:cityconnect/features/auth/repository/auth_repository.dart';
import 'package:cityconnect/features/auth/screens/login_screen.dart';
import 'package:cityconnect/shared/widgets/scaffold_with_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        } else {
          // User is logged in, fetch role
          final userDetails = ref.watch(userDetailsProvider(user.uid));
          
          return userDetails.when(
            data: (userModel) {
              if (userModel == null) {
                // User authenticated but no firestore doc? Should not happen normally.
                // Maybe show error or sign out.
                return const Scaffold(body: Center(child: Text('User data not found')));
              }
              if (userModel.role == 'department') {
                return const ScaffoldWithNav(role: 'department');
              } else {
                return const ScaffoldWithNav(role: 'citizen');
              }
            },
            loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
            error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
          );
        }
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
