import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../providers/providers.dart';
import 'blocked_screen.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';


class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final profile = ref.watch(profileProvider).valueOrNull;

    return auth.when(
      data: (user) {
        if (user == null) return const OnboardingScreen();
        if (profile?.blocked == true) return const BlockedScreen();
        return const MainShell();
      },
      loading: () => const Scaffold(
        body:
            Center(child: CircularProgressIndicator(color: AppColors.primary)),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text(friendlyError(e)))),
    );
  }
}
