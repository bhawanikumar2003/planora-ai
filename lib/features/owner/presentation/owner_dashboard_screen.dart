import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/surface_card.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(ownerDashboardProvider);
    final token = ref.watch(authTokenProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Control'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(ownerDashboardProvider),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: dashboard.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (data) {
          final metrics = Map<String, dynamic>.from(
            data['metrics'] as Map? ?? {},
          );
          final users = (data['users'] as List<dynamic>? ?? const [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
          final organizers = (data['organizers'] as List<dynamic>? ?? const [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
          final bookings = (data['bookings'] as List<dynamic>? ?? const [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(ownerDashboardProvider),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SurfaceCard(
                  child: Row(
                    children: [
                      _metric(context, '${metrics['users'] ?? 0}', 'Users'),
                      _metric(
                        context,
                        '${metrics['organizers'] ?? 0}',
                        'Organizers',
                      ),
                      _metric(
                        context,
                        '${metrics['bookings'] ?? 0}',
                        'Bookings',
                      ),
                      _metric(
                        context,
                        '${metrics['verifiedOrganizers'] ?? 0}',
                        'Verified',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  title: 'Manage Users',
                  subtitle:
                      'Block ya unblock karke platform access control rakho',
                ),
                const SizedBox(height: 14),
                ...users.map(
                  (user) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${user['name']} (${user['role']})',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  (user['isBlocked'] ?? false)
                                      ? 'Blocked'
                                      : 'Active',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${user['phone']} • ${user['email']}'),
                          const SizedBox(height: 4),
                          Text('${user['state']} • ${user['district']}'),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton(
                              onPressed: token == null
                                  ? null
                                  : () async {
                                      try {
                                        await ref
                                            .read(apiServiceProvider)
                                            .toggleUserBlock(
                                              token: token,
                                              userId: user['id'].toString(),
                                            );
                                        ref.invalidate(ownerDashboardProvider);
                                      } catch (error) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(error.toString()),
                                          ),
                                        );
                                      }
                                    },
                              child: Text(
                                (user['isBlocked'] ?? false)
                                    ? 'Unblock user'
                                    : 'Block user',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  title: 'Manage Organizers',
                  subtitle:
                      'Verify, remove, and review public listings from app itself',
                ),
                const SizedBox(height: 14),
                ...organizers.map(
                  (organizer) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${organizer['businessName']}',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  (organizer['isVerified'] ?? false)
                                      ? 'Verified'
                                      : 'Pending',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${organizer['state']} • ${organizer['district']}',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              OutlinedButton(
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(
                                          organizerControllerProvider.notifier,
                                        )
                                        .toggleVerification(
                                          (organizer['id'] ?? organizer['_id'])
                                              .toString(),
                                        );
                                    ref.invalidate(ownerDashboardProvider);
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error.toString())),
                                    );
                                  }
                                },
                                child: Text(
                                  (organizer['isVerified'] ?? false)
                                      ? 'Unverify'
                                      : 'Verify',
                                ),
                              ),
                              FilledButton.tonal(
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(
                                          organizerControllerProvider.notifier,
                                        )
                                        .removeOrganizer(
                                          (organizer['id'] ?? organizer['_id'])
                                              .toString(),
                                        );
                                    ref.invalidate(ownerDashboardProvider);
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error.toString())),
                                    );
                                  }
                                },
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  title: 'All Bookings',
                  subtitle:
                      'Platform level booking visibility without backend admin login',
                ),
                const SizedBox(height: 14),
                ...bookings.map(
                  (booking) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SurfaceCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${booking['eventType']} • ${booking['bookingStatus']}',
                        ),
                        subtitle: Text(
                          'User: ${booking['userName'] ?? booking['userId']} | Organizer: ${booking['organizerName'] ?? booking['organizerId']}',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Expanded _metric(BuildContext context, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }
}
