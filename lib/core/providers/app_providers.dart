import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/ai_chat_message.dart';
import '../../models/ai_chat_thread.dart';
import '../../models/ai_companion_profile.dart';
import '../../models/app_session.dart';
import '../../models/app_user.dart';
import '../../models/booking.dart';
import '../../models/notification_item.dart';
import '../../models/organizer_profile.dart';
import '../../models/review_item.dart';
import '../../services/ai_companion_storage_service.dart';
import '../../services/ai_memory_storage_service.dart';
import '../../services/local_auth_storage_service.dart';
import '../../services/planora_api_service.dart';
import '../../services/seed_data_service.dart';

final seedDataServiceProvider = Provider<SeedDataService>(
  (ref) => SeedDataService(),
);
final authStorageProvider = Provider<LocalAuthStorageService>(
  (ref) => LocalAuthStorageService(),
);
final aiMemoryStorageProvider = Provider<AiMemoryStorageService>(
  (ref) => AiMemoryStorageService(),
);
final aiCompanionStorageProvider = Provider<AiCompanionStorageService>(
  (ref) => AiCompanionStorageService(),
);
final apiServiceProvider = Provider<PlanoraApiService>(
  (ref) => PlanoraApiService(),
);
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final selectedStateProvider = StateProvider<String>((ref) => 'All States');
final selectedDistrictProvider = StateProvider<String>(
  (ref) => 'All Districts',
);
final selectedServiceIndexProvider = StateProvider<int>((ref) => 0);
final navigationIndexProvider = StateProvider<int>((ref) => 0);

class AuthController extends StateNotifier<AppUser?> {
  AuthController(this.ref, this._storage, this._api) : super(null);

  final Ref ref;
  final LocalAuthStorageService _storage;
  final PlanoraApiService _api;
  AppSession? _session;

  String? get accessToken => _session?.accessToken;
  AppSession? get session => _session;

  Future<void> signIn({
    required AppRole role,
    required String email,
    required String password,
  }) async {
    final session = await _api.signIn(
      role: role,
      email: email,
      password: password,
    );
    _session = session;
    state = session.user;
    await _storage.saveSession(session);
    ref.invalidate(organizerControllerProvider);
    ref.invalidate(bookingControllerProvider);
    ref.invalidate(ownerDashboardProvider);
  }

  Future<void> signUp({
    required AppRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
    required String stateName,
    required String city,
  }) async {
    final session = await _api.signUp(
      role: role,
      name: name,
      email: email,
      phone: phone,
      password: password,
      state: stateName,
      district: city,
    );
    _session = session;
    state = session.user;
    await _storage.saveSession(session);
    ref.invalidate(organizerControllerProvider);
    ref.invalidate(bookingControllerProvider);
    ref.invalidate(ownerDashboardProvider);
  }

  Future<bool> ownerLogin(String passcode) async {
    final session = await _api.ownerLogin(passcode);
    _session = session;
    state = session.user;
    await _storage.saveSession(session);
    ref.invalidate(organizerControllerProvider);
    ref.invalidate(bookingControllerProvider);
    ref.invalidate(ownerDashboardProvider);
    return true;
  }

  Future<void> syncCurrentUser() async {
    final token = _session?.accessToken;
    final current = state;
    if (token == null || current == null || current.isOwner) {
      return;
    }
    final remoteUser = await _api.fetchCurrentUser(token: token);
    final next = remoteUser.copyWith(activity: current.activity);
    state = next;
    _session = AppSession(
      user: next,
      accessToken: _session!.accessToken,
      refreshToken: _session!.refreshToken,
    );
    await _storage.saveSession(_session!);
  }

  Future<void> updateProfileImage(String imagePath) async {
    final current = state;
    final token = _session?.accessToken;
    if (current == null || token == null) return;
    final updated = await _api.updateCurrentUser(
      token: token,
      body: {'profileImage': imagePath},
    );
    final next = updated.copyWith(
      activity: ['Profile picture updated', ...current.activity],
    );
    state = next;
    _session = AppSession(
      user: next,
      accessToken: _session!.accessToken,
      refreshToken: _session!.refreshToken,
    );
    await _storage.saveSession(_session!);
    ref.invalidate(ownerDashboardProvider);
  }

  void restoreSession(AppSession session) {
    _session = session;
    state = session.user;
  }

  Future<void> signOut() async {
    _session = null;
    state = null;
    await _storage.clearSession();
    ref.invalidate(organizerControllerProvider);
    ref.invalidate(bookingControllerProvider);
    ref.invalidate(ownerDashboardProvider);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AppUser?>(
  (ref) => AuthController(
    ref,
    ref.watch(authStorageProvider),
    ref.watch(apiServiceProvider),
  ),
);

final authTokenProvider = Provider<String?>(
  (ref) => ref.watch(authControllerProvider.notifier).accessToken,
);

final authBootstrapProvider = FutureProvider<void>((ref) async {
  final stored = await ref.watch(authStorageProvider).restoreSession();
  if (stored != null) {
    final auth = ref.read(authControllerProvider.notifier);
    auth.restoreSession(stored);
    try {
      await auth.syncCurrentUser();
    } catch (_) {}
  }
});

class OrganizerController extends StateNotifier<List<OrganizerProfile>> {
  OrganizerController(this.ref, this._api) : super(const []) {
    _load();
  }

  final Ref ref;
  final PlanoraApiService _api;

  Future<void> _load() async {
    final items = await _api.fetchOrganizers(
      q: ref.read(searchQueryProvider),
      category: ref.read(selectedCategoryProvider),
      state: ref.read(selectedStateProvider),
      district: ref.read(selectedDistrictProvider),
    );

    if (!mounted) return; // 🔥 IMPORTANT

    state = items;
  }

  Future<void> refresh() => _load();

  Future<void> upsertOrganizer({
    required AppUser user,
    required String businessName,
    required String about,
    required String stateName,
    required String district,
    required String address,
    required List<String> categories,
    required List<String> facilities,
    required String profileImage,
    required List<String> gallery,
    required String primaryServiceTitle,
    required String primaryServiceDescription,
    required double fullPrice,
    required double advancePrice,
  }) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    final profile = await _api.upsertOrganizer(
      token: token,
      body: {
        'businessName': businessName,
        'about': about,
        'address': address,
        'state': stateName,
        'district': district,
        'categories': categories,
        'facilities': facilities,
        'gallery': gallery,
        'profileImage': profileImage,
        'services': [
          {
            'title': primaryServiceTitle,
            'description': primaryServiceDescription,
            'fullPrice': fullPrice,
            'advancePrice': advancePrice,
            'inclusions': facilities,
          },
        ],
      },
    );
    final index = state.indexWhere((item) => item.id == profile.id);
    if (index == -1) {
      state = [profile, ...state];
    } else {
      final next = [...state];
      next[index] = profile;
      state = next;
    }
  }

  Future<void> addReview(
    String organizerId,
    ReviewItem review,
    String bookingId,
  ) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    final created = await _api.submitReview(
      token: token,
      body: {
        'bookingId': bookingId,
        'organizerId': organizerId,
        'rating': review.rating,
        'comment': review.comment,
      },
    );
    final index = state.indexWhere((item) => item.id == organizerId);
    if (index == -1) return;
    final organizer = state[index];
    final nextReviews = [...organizer.reviews, created];
    final average =
        nextReviews.fold<int>(0, (sum, item) => sum + item.rating) /
        nextReviews.length;
    final next = [...state];
    next[index] = organizer.copyWith(
      reviews: nextReviews,
      rating: average.toDouble(),
    );
    state = next;
  }

  Future<void> removeOrganizer(String organizerId) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    await _api.removeOrganizer(token: token, organizerId: organizerId);
    state = state.where((item) => item.id != organizerId).toList();
  }

  Future<void> toggleVerification(String organizerId) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    final updated = await _api.toggleVerifyOrganizer(
      token: token,
      organizerId: organizerId,
    );
    final index = state.indexWhere((item) => item.id == organizerId);
    if (index == -1) return;
    final next = [...state];
    next[index] = updated;
    state = next;
  }
}

final organizerControllerProvider =
    StateNotifierProvider<OrganizerController, List<OrganizerProfile>>(
      (ref) => OrganizerController(ref, ref.watch(apiServiceProvider)),
    );

class BookingController extends StateNotifier<List<BookingItem>> {
  BookingController(this.ref, this._api) : super(const []) {
    _load();
  }

  final Ref ref;
  final PlanoraApiService _api;

  Future<void> _load() async {
    final token = ref.read(authTokenProvider);
    final user = ref.read(authControllerProvider);

    if (token == null || user == null || user.isOwner) {
      state = const [];
      return;
    }

    final data = await _api.fetchMyBookings(token: token, role: user.role);

    if (!mounted) return; // 🔥 IMPORTANT

    state = data;
  }

  Future<void> refresh() => _load();

  Future<String?> completedBookingIdForOrganizer(String organizerId) async {
    for (final booking in state) {
      if (booking.organizerId == organizerId &&
          booking.status == BookingStatus.completed) {
        return booking.id;
      }
    }
    return null;
  }

  Future<void> createBooking({
    required AppUser user,
    required OrganizerProfile organizer,
    required ServicePackage service,
    required String eventType,
    required DateTime eventDate,
    required String eventAddress,
    required String notes,
  }) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    final booking = await _api.createBooking(
      token: token,
      body: {
        'organizerId': organizer.id,
        'serviceId': service.id,
        'eventType': eventType,
        'eventDate': eventDate.toIso8601String(),
        'eventAddress': eventAddress,
        'notes': notes,
      },
    );
    state = [booking, ...state];
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    final token = ref.read(authTokenProvider);
    if (token == null) throw Exception('Missing token');
    final booking = await _api.updateBookingStatus(
      token: token,
      bookingId: bookingId,
      body: {'bookingStatus': status.name},
    );
    final index = state.indexWhere((item) => item.id == bookingId);
    if (index == -1) return;
    final next = [...state];
    next[index] = booking;
    state = next;
  }
}

final bookingControllerProvider =
    StateNotifierProvider<BookingController, List<BookingItem>>(
      (ref) => BookingController(ref, ref.watch(apiServiceProvider)),
    );

class NotificationsController extends StateNotifier<List<NotificationItem>> {
  NotificationsController(SeedDataService seed) : super(seed.notifications());

  void push(String title, String body) {
    state = [
      NotificationItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: DateTime.now(),
      ),
      ...state,
    ];
  }
}

final notificationsControllerProvider =
    StateNotifierProvider<NotificationsController, List<NotificationItem>>(
      (ref) => NotificationsController(ref.watch(seedDataServiceProvider)),
    );

final categoriesProvider = Provider<List<String>>(
  (ref) => ref.watch(seedDataServiceProvider).categories(),
);
final locationsProvider = Provider<Map<String, List<String>>>(
  (ref) => ref.watch(seedDataServiceProvider).locations(),
);

final filteredOrganizersProvider = Provider<List<OrganizerProfile>>((ref) {
  final organizers = ref.watch(organizerControllerProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryProvider);
  final selectedState = ref.watch(selectedStateProvider);
  final selectedDistrict = ref.watch(selectedDistrictProvider);

  return organizers.where((organizer) {
    final matchesQuery =
        query.isEmpty ||
        organizer.businessName.toLowerCase().contains(query) ||
        organizer.ownerName.toLowerCase().contains(query) ||
        organizer.categories.any(
          (item) => item.toLowerCase().contains(query),
        ) ||
        organizer.services.any(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query),
        ) ||
        organizer.facilities.any((item) => item.toLowerCase().contains(query));
    final matchesCategory =
        category == 'All' || organizer.categories.contains(category);
    final matchesState =
        selectedState == 'All States' || organizer.state == selectedState;
    final matchesDistrict =
        selectedDistrict == 'All Districts' ||
        organizer.district == selectedDistrict;
    return matchesQuery && matchesCategory && matchesState && matchesDistrict;
  }).toList();
});

final currentOrganizerProvider = Provider<OrganizerProfile?>((ref) {
  final user = ref.watch(authControllerProvider);
  if (user == null || !user.isOrganizer) return null;
  final organizers = ref.watch(organizerControllerProvider);
  for (final organizer in organizers) {
    if (organizer.ownerUserId == user.id ||
        organizer.email == user.email ||
        organizer.ownerName == user.name) {
      return organizer;
    }
  }
  return null;
});

final myBookingsProvider = Provider<List<BookingItem>>(
  (ref) => ref.watch(bookingControllerProvider),
);

final ownerDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final user = ref.watch(authControllerProvider);
  final token = ref.watch(authTokenProvider);
  if (user == null || !user.isOwner || token == null) {
    return {
      'metrics': {},
      'users': <dynamic>[],
      'organizers': <dynamic>[],
      'bookings': <dynamic>[],
    };
  }
  return ref.watch(apiServiceProvider).fetchOwnerDashboard(token: token);
});

final aiThreadsProvider = FutureProvider<List<AiChatThread>>((ref) async {
  final user = ref.watch(authControllerProvider);
  if (user == null || user.isOwner) return const [];
  return ref.watch(aiMemoryStorageProvider).restoreThreads(user.id);
});

final aiActiveThreadIdProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(authControllerProvider);
  if (user == null || user.isOwner) return null;
  return ref.watch(aiMemoryStorageProvider).restoreActiveThreadId(user.id);
});

final aiMemoryProvider = FutureProvider<List<AiChatMessage>>((ref) async {
  final user = ref.watch(authControllerProvider);
  if (user == null || user.isOwner) return const [];
  final storage = ref.watch(aiMemoryStorageProvider);
  final threads = await storage.restoreThreads(user.id);
  if (threads.isEmpty) return const [];
  final activeId = await storage.restoreActiveThreadId(user.id);
  if (activeId == null) return threads.first.messages;
  return threads
      .firstWhere((item) => item.id == activeId, orElse: () => threads.first)
      .messages;
});

final aiCompanionProfileProvider = FutureProvider<AiCompanionProfile>((
  ref,
) async {
  final user = ref.watch(authControllerProvider);
  if (user == null || user.isOwner) return AiCompanionProfile.initial();
  return ref.watch(aiCompanionStorageProvider).restoreProfile(user.id);
});
