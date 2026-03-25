import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../widgets/organizer_card.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/surface_card.dart';
import 'organizer_details_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider)!;
    final organizers = ref.watch(filteredOrganizersProvider);
    final categories = ref.watch(categoriesProvider);
    final locations = ref.watch(locationsProvider);
    final selectedState = ref.watch(selectedStateProvider);
    final districts = locations[selectedState] ?? const ['All Districts'];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Namaste ${user.name.split(' ').first}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Search, compare, aur premium organizers ko smart filters ke saath shortlist karo.',
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perfect event partner',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Birthday, shaadi, tent, decor, catering, photography sab ek jagah curated format me.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Wrap(
                        key: ValueKey(organizers.length),
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _metricChip('${organizers.length} organizers'),
                          _metricChip(selectedState),
                          _metricChip(ref.watch(selectedCategoryProvider)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SurfaceCard(
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) =>
                          ref.read(searchQueryProvider.notifier).state = value,
                      decoration: const InputDecoration(
                        labelText:
                            'Search by organizer name, service, facility',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: ref.watch(selectedCategoryProvider),
                            items: categories
                                .map(
                                  (item) => DropdownMenuItem(
                                    value: item,
                                    child: Text(
                                      item,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                ref
                                        .read(selectedCategoryProvider.notifier)
                                        .state =
                                    value ?? 'All',
                            decoration: const InputDecoration(
                              labelText: 'Event type',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: selectedState,
                            items: locations.keys
                                .map(
                                  (item) => DropdownMenuItem(
                                    value: item,
                                    child: Text(
                                      item,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              ref.read(selectedStateProvider.notifier).state =
                                  value ?? 'All States';
                              ref
                                      .read(selectedDistrictProvider.notifier)
                                      .state =
                                  'All Districts';
                            },
                            decoration: const InputDecoration(
                              labelText: 'State',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: ref.watch(selectedDistrictProvider),
                      items: districts
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(
                                item,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          ref.read(selectedDistrictProvider.notifier).state =
                              value ?? 'All Districts',
                      decoration: const InputDecoration(
                        labelText: 'District / Location',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Popular categories',
                subtitle: 'Fast entry points for common celebrations',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final category in categories.skip(1).take(8))
                    Chip(label: Text(category)),
                ],
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Top organizers',
                subtitle:
                    'Rating, facilities, photos, aur booking amount ek hi jagah',
              ),
              const SizedBox(height: 14),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: organizers.length,
            itemBuilder: (context, index) {
              final organizer = organizers[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: OrganizerCard(
                  index: index,
                  organizer: organizer,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OrganizerDetailsScreen(organizerId: organizer.id),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _metricChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
