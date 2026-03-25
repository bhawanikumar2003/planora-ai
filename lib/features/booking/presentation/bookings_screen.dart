import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/app_user.dart';
import '../../../models/booking.dart';
import '../../../widgets/surface_card.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider)!;
    final bookings = ref.watch(myBookingsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Text(
          user.isOrganizer ? 'Booking Requests' : 'My Bookings',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          user.isOrganizer
              ? 'User requests, confirmation, completion sab yahin manage karo.'
              : 'Advance payment, organizer contact, aur status updates yahin milenge.',
        ),
        const SizedBox(height: 20),
        ...bookings.map(
          (booking) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.isOrganizer
                                  ? booking.userName
                                  : booking.organizerName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${booking.serviceTitle} • ${booking.eventType}',
                            ),
                          ],
                        ),
                      ),
                      Chip(label: Text(_label(booking.status))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Event date: ${AppFormatters.longDate.format(booking.eventDate)}',
                  ),
                  Text('Address: ${booking.eventAddress}'),
                  Text(
                    'Booking amount paid: ${AppFormatters.currency(booking.advancePaid)}',
                  ),
                  Text(
                    'Full budget: ${AppFormatters.currency(booking.fullBudget)}',
                  ),
                  const SizedBox(height: 8),
                  Text('Notes: ${booking.notes}'),
                  const SizedBox(height: 12),
                  if (user.role == AppRole.organizer)
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(bookingControllerProvider.notifier)
                              .updateStatus(
                                booking.id,
                                BookingStatus.confirmed,
                              ),
                          child: const Text('Confirm'),
                        ),
                        FilledButton(
                          onPressed: () => ref
                              .read(bookingControllerProvider.notifier)
                              .updateStatus(
                                booking.id,
                                BookingStatus.completed,
                              ),
                          child: const Text('Mark completed'),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Organizer contact: ${booking.organizerName} • booking secured',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _label(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}
