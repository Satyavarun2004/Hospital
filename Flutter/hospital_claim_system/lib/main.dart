import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/claim_form_screen.dart';
import 'presentation/screens/claim_detail_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: InsuranceClaimApp(),
    ),
  );
}

class InsuranceClaimApp extends StatelessWidget {
  const InsuranceClaimApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/create',
          builder: (context, state) => const ClaimFormScreen(),
        ),
        GoRoute(
          path: '/edit/:id',
          builder: (context, state) => ClaimFormScreen(
            claimId: state.pathParameters['id'],
          ),
        ),
        GoRoute(
          path: '/details/:id',
          builder: (context, state) => ClaimDetailScreen(
            claimId: state.pathParameters['id']!,
          ),
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Hospital Claim System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
