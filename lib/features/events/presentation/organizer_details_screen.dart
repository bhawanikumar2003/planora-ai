import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/providers/app_providers.dart';
import '../../../models/organizer_profile.dart';
import '../../../models/review_item.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/surface_card.dart';

class OrganizerDetailsScreen extends ConsumerStatefulWidget {
  const OrganizerDetailsScreen({super.key, required this.organizerId});

  final String organizerId;

  @override
  ConsumerState<OrganizerDetailsScreen> createState() =>
      _OrganizerDetailsScreenState();
}

class _OrganizerDetailsScreenState
    extends ConsumerState<OrganizerDetailsScreen> {
  final _addressController = TextEditingController(text: 'My home address');
  final _notesController = TextEditingController(
    text: 'Please share full planning support.',
  );
  final _reviewController = TextEditingController();
  DateTime _eventDate = DateTime.now().add(const Duration(days: 15));
  int _rating = 5;

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final organizer = ref
        .watch(organizerControllerProvider)
        .firstWhere((item) => item.id == widget.organizerId);
    final user = ref.watch(authControllerProvider)!;
    final selectedServiceIndex = ref.watch(selectedServiceIndexProvider);
    final service = organizer
        .services[selectedServiceIndex.clamp(0, organizer.services.length - 1)];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                organizer.gallery.first,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        organizer.businessName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                    if (organizer.isVerified)
                      const Chip(label: Text('Verified')),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${organizer.ownerName} • ${organizer.district}, ${organizer.state}',
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Row(
                    children: [
                      _stat(
                        context,
                        '${organizer.rating.toStringAsFixed(1)}★',
                        'Rating',
                      ),
                      _stat(
                        context,
                        '${organizer.completedEvents}',
                        'Completed',
                      ),
                      _stat(context, organizer.uniqueCode, 'Organizer ID'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'About & Facilities',
                        subtitle:
                            'Organizer profile, photos, aur service details',
                      ),
                      const SizedBox(height: 14),
                      Text(organizer.about),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final item in organizer.facilities)
                            Chip(label: Text(item)),
                        ],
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
                        title: 'Service Packages',
                        subtitle: 'Price, booking amount, aur inclusions',
                      ),
                      const SizedBox(height: 14),
                      for (
                        var index = 0;
                        index < organizer.services.length;
                        index++
                      )
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            selected: index == selectedServiceIndex,
                            onTap: () =>
                                ref
                                        .read(
                                          selectedServiceIndexProvider.notifier,
                                        )
                                        .state =
                                    index,
                            title: Text(organizer.services[index].title),
                            subtitle: Text(
                              organizer.services[index].description,
                            ),
                            trailing: Text(
                              AppFormatters.currency(
                                organizer.services[index].advancePrice,
                              ),
                            ),
                          ),
                        ),
                      const Divider(),
                      Text(
                        'Selected: ${service.title}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${AppFormatters.currency(service.advancePrice)} booking amount • ${AppFormatters.currency(service.fullPrice)} total budget',
                      ),
                      const SizedBox(height: 8),
                      ...service.inclusions.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: user.isOrganizer || user.isOwner
                              ? null
                              : () => _openBookingSheet(
                                  context,
                                  organizer,
                                  service,
                                ),
                          child: const Text('Book this organizer'),
                        ),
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
                        title: 'Feedback & Rating',
                        subtitle: 'Sabko visible public reviews',
                      ),
                      const SizedBox(height: 14),
                      ...organizer.reviews.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.userName),
                          subtitle: Text(item.comment),
                          trailing: Text('${item.rating}/5'),
                        ),
                      ),
                      const Divider(),
                      DropdownButtonFormField<int>(
                        initialValue: _rating,
                        items: [1, 2, 3, 4, 5]
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text('$item stars'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _rating = value ?? 5),
                        decoration: const InputDecoration(
                          labelText: 'Your rating',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reviewController,
                        decoration: const InputDecoration(
                          labelText: 'Write feedback',
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          onPressed: user.isOrganizer || user.isOwner
                              ? null
                              : () async {
                                  final bookingId = await ref
                                      .read(bookingControllerProvider.notifier)
                                      .completedBookingIdForOrganizer(
                                        organizer.id,
                                      );
                                  if (bookingId == null) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(
                                      this.context,
                                    ).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Review dene ke liye completed booking hona chahiye.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  await ref
                                      .read(
                                        organizerControllerProvider.notifier,
                                      )
                                      .addReview(
                                        organizer.id,
                                        ReviewItem(
                                          userName: user.name,
                                          rating: _rating,
                                          comment:
                                              _reviewController.text
                                                  .trim()
                                                  .isEmpty
                                              ? 'Service achhi thi.'
                                              : _reviewController.text.trim(),
                                        ),
                                        bookingId,
                                      );
                                  _reviewController.clear();
                                },
                          child: const Text('Submit review'),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Expanded _stat(BuildContext context, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Future<void> _openBookingSheet(
    BuildContext context,
    OrganizerProfile organizer,
    ServicePackage service,
  ) async {
    final user = ref.read(authControllerProvider)!;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking Payment',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Advance amount pay karke booking confirm hogi aur organizer se direct connection mil jayega.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Event address'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Event date'),
                subtitle: Text(AppFormatters.longDate.format(_eventDate)),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDate: _eventDate,
                  );
                  if (date != null) {
                    setState(() => _eventDate = date);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Requirement note',
                ),
              ),
              const SizedBox(height: 16),
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Booking amount: ${AppFormatters.currency(service.advancePrice)}',
                    ),
                    Text(
                      'Total package: ${AppFormatters.currency(service.fullPrice)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    await ref
                        .read(bookingControllerProvider.notifier)
                        .createBooking(
                          user: user,
                          organizer: organizer,
                          service: service,
                          eventType: organizer.categories.first,
                          eventDate: _eventDate,
                          eventAddress: _addressController.text.trim(),
                          notes: _notesController.text.trim(),
                        );
                    ref
                        .read(notificationsControllerProvider.notifier)
                        .push(
                          'Booking locked',
                          '${organizer.businessName} ke saath aapki booking amount receive ho gayi hai.',
                        );
                    if (!mounted) return;
                    Navigator.of(this.context).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Booking confirm ho gayi. Organizer ab aapse connect hoga.',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'Pay ${AppFormatters.currency(service.advancePrice)} and book',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
