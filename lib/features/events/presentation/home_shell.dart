import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../models/app_user.dart';
import '../../../widgets/app_shell.dart';
import '../../ai/presentation/ai_assistant_screen.dart';
import '../../booking/presentation/bookings_screen.dart';
import '../../owner/presentation/owner_dashboard_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'home_screen.dart';
import 'organizer_dashboard_screen.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider)!;
    final index = ref.watch(navigationIndexProvider);

    if (user.isOwner) {
      return const OwnerDashboardScreen();
    }

    final destinations = user.role == AppRole.organizer
        ? const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.book_online_outlined),
              selectedIcon: Icon(Icons.book_online),
              label: 'Bookings',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.book_online_outlined),
              selectedIcon: Icon(Icons.book_online),
              label: 'Bookings',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ];

    final pages = user.role == AppRole.organizer
        ? const [
            OrganizerDashboardScreen(),
            AiAssistantScreen(),
            BookingsScreen(),
            ProfileScreen(),
          ]
        : const [
            HomeScreen(),
            AiAssistantScreen(),
            BookingsScreen(),
            ProfileScreen(),
          ];

    return AppShell(
      index: index,
      onDestinationSelected: (value) =>
          ref.read(navigationIndexProvider.notifier).state = value,
      destinations: destinations,
      body: IndexedStack(index: index, children: pages),
    );
  }
}
