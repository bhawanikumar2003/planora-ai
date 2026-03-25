import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/surface_card.dart';

class OrganizerDashboardScreen extends ConsumerStatefulWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  ConsumerState<OrganizerDashboardScreen> createState() =>
      _OrganizerDashboardScreenState();
}

class _OrganizerDashboardScreenState
    extends ConsumerState<OrganizerDashboardScreen> {
  final _businessName = TextEditingController(text: 'Royal Shaadi Planners');
  final _about = TextEditingController(
    text:
        'Wedding, birthday, tent, decor aur full event coordination services.',
  );
  final _address = TextEditingController(
    text: 'Gomti Nagar Extension, Lucknow',
  );
  final _facilities = TextEditingController(
    text: 'Tent,Flower decor,DJ coordination,Catering,Lighting',
  );
  final _gallery = TextEditingController(
    text:
        'https://images.pexels.com/photos/169198/pexels-photo-169198.jpeg?auto=compress&cs=tinysrgb&w=1200,https://images.pexels.com/photos/587741/pexels-photo-587741.jpeg?auto=compress&cs=tinysrgb&w=1200',
  );
  final _profileImage = TextEditingController(
    text:
        'https://images.pexels.com/photos/1058277/pexels-photo-1058277.jpeg?auto=compress&cs=tinysrgb&w=800',
  );
  final _serviceTitle = TextEditingController(text: 'Wedding Full Setup');
  final _serviceDescription = TextEditingController(
    text: 'Stage, tent, decor, entry, dining, light aur full management.',
  );
  final _fullPrice = TextEditingController(text: '125000');
  final _advancePrice = TextEditingController(text: '25000');
  String _state = 'Uttar Pradesh';
  String _district = 'Lucknow';
  final Set<String> _categories = {'Wedding', 'Decoration', 'Tent'};

  @override
  void dispose() {
    _businessName.dispose();
    _about.dispose();
    _address.dispose();
    _facilities.dispose();
    _gallery.dispose();
    _profileImage.dispose();
    _serviceTitle.dispose();
    _serviceDescription.dispose();
    _fullPrice.dispose();
    _advancePrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider)!;
    final currentOrganizer = ref.watch(currentOrganizerProvider);
    final bookings = ref.watch(myBookingsProvider);
    final locations = ref.watch(locationsProvider);
    final districts = locations[_state] ?? const ['All Districts'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Text(
          'Organizer Studio',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Yahin se apni listing, price, facility, photos, aur booking amount manage karo.',
        ),
        const SizedBox(height: 20),
        SurfaceCard(
          child: Row(
            children: [
              _metric(
                context,
                currentOrganizer?.uniqueCode ?? user.uniqueCode,
                'Unique ID',
              ),
              _metric(context, bookings.length.toString(), 'Bookings'),
              _metric(
                context,
                currentOrganizer == null
                    ? '0'
                    : currentOrganizer.rating.toStringAsFixed(1),
                'Rating',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Organizer Listing',
                subtitle: 'Public profile jo users ko dikhega',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _businessName,
                decoration: const InputDecoration(
                  labelText: 'Business / organizer name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _about,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'About / service summary',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _state,
                      items: locations.keys
                          .where((item) => item != 'All States')
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() {
                        _state = value ?? _state;
                        _district =
                            (locations[_state] ?? const ['All Districts'])[1];
                      }),
                      decoration: const InputDecoration(labelText: 'State'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _district,
                      items: districts
                          .where((item) => item != 'All Districts')
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _district = value ?? _district),
                      decoration: const InputDecoration(labelText: 'District'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Complete address',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Event categories',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final category in [
                    'Birthday',
                    'Wedding',
                    'Anniversary',
                    'Baby Shower',
                    'Tent',
                    'Decoration',
                    'Catering',
                    'Photography',
                    'Corporate',
                  ])
                    FilterChip(
                      label: Text(category),
                      selected: _categories.contains(category),
                      onSelected: (selected) {
                        setState(() {
                          selected
                              ? _categories.add(category)
                              : _categories.remove(category);
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _facilities,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Facilities comma separated',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _profileImage,
                decoration: const InputDecoration(
                  labelText: 'Profile image URL',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _gallery,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Work photos URLs comma separated',
                ),
              ),
              const SizedBox(height: 16),
              const SectionHeader(
                title: 'Primary Package',
                subtitle: 'Booking amount and service pricing',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _serviceTitle,
                decoration: const InputDecoration(labelText: 'Service title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _serviceDescription,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Service description',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fullPrice,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Full price',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _advancePrice,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Booking amount',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    ref
                        .read(organizerControllerProvider.notifier)
                        .upsertOrganizer(
                          user: user,
                          businessName: _businessName.text.trim(),
                          about: _about.text.trim(),
                          stateName: _state,
                          district: _district,
                          address: _address.text.trim(),
                          categories: _categories.toList(),
                          facilities: _facilities.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList(),
                          profileImage: _profileImage.text.trim(),
                          gallery: _gallery.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList(),
                          primaryServiceTitle: _serviceTitle.text.trim(),
                          primaryServiceDescription: _serviceDescription.text
                              .trim(),
                          fullPrice:
                              double.tryParse(_fullPrice.text.trim()) ?? 0,
                          advancePrice:
                              double.tryParse(_advancePrice.text.trim()) ?? 0,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Organizer profile save ho gaya.'),
                      ),
                    );
                  },
                  child: const Text('Save organizer profile'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (currentOrganizer != null)
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Public Preview',
                  subtitle: 'User ko aapki listing kaise dikhegi',
                ),
                const SizedBox(height: 14),
                Text(
                  currentOrganizer.businessName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  '${currentOrganizer.district}, ${currentOrganizer.state} • ${currentOrganizer.phone}',
                ),
                const SizedBox(height: 10),
                Text(currentOrganizer.about),
                const SizedBox(height: 12),
                Text(
                  'Booking amount: ${AppFormatters.currency(currentOrganizer.services.first.advancePrice)}',
                ),
              ],
            ),
          ),
      ],
    );
  }

  Expanded _metric(BuildContext context, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
