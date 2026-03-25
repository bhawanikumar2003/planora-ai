import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../models/app_session.dart';
import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/organizer_profile.dart';
import '../models/review_item.dart';

class PlanoraApiService {
  PlanoraApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? query]) => Uri.parse(
    '${AppConfig.defaultApiBaseUrl}$path',
  ).replace(queryParameters: query);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw Exception(
        'Server connect nahi ho pa raha. Backend start karo aur phone/laptop same Wi-Fi par rakho. Current server: ${AppConfig.defaultApiBaseUrl}',
      );
    } on HandshakeException {
      throw Exception(
        'Network/TLS mismatch aa raha hai. HTTP server use ho raha hai, isliye backend URL aur device network dobara check karo. Current server: ${AppConfig.defaultApiBaseUrl}',
      );
    } on HttpException {
      throw Exception(
        'HTTP connection fail hua. Backend URL ya server state check karo. Current server: ${AppConfig.defaultApiBaseUrl}',
      );
    } on http.ClientException {
      throw Exception(
        'API reach nahi ho rahi. Backend run ho aur Wi-Fi same ho. Current server: ${AppConfig.defaultApiBaseUrl}',
      );
    }
  }

  Future<AppSession> signIn({
    required AppRole role,
    required String email,
    required String password,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'role': role.name,
        'email': email,
        'password': password,
      }),
    );
    final data = _decode(response);
    return AppSession(
      user: AppUser.fromMap(Map<String, dynamic>.from(data['user'] as Map)),
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
  });

  Future<AppSession> signUp({
    required AppRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
    required String state,
    required String district,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'role': role.name,
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'state': state,
        'district': district,
      }),
    );
    final data = _decode(response);
    return AppSession(
      user: AppUser.fromMap(Map<String, dynamic>.from(data['user'] as Map)),
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
  });

  Future<AppSession> ownerLogin(String passcode) => _guard(() async {
    final response = await _client.post(
      _uri('/auth/owner-login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'passcode': passcode}),
    );
    final data = _decode(response);
    return AppSession(
      user: AppUser.fromMap(Map<String, dynamic>.from(data['user'] as Map)),
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
  });

  Future<AppUser> fetchCurrentUser({required String token}) => _guard(() async {
    final response = await _client.get(
      _uri('/users/me'),
      headers: _headers(token),
    );
    return AppUser.fromMap(Map<String, dynamic>.from(_decode(response) as Map));
  });

  Future<AppUser> updateCurrentUser({
    required String token,
    required Map<String, dynamic> body,
  }) => _guard(() async {
    final response = await _client.patch(
      _uri('/users/me'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
    return AppUser.fromMap(Map<String, dynamic>.from(_decode(response) as Map));
  });

  Future<String> sendAiChat({
    required String token,
    required Map<String, dynamic> profile,
    required List<Map<String, String>> messages,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/ai/chat'),
      headers: _headers(token),
      body: jsonEncode({'profile': profile, 'messages': messages}),
    );
    final data = _decode(response);
    return (data['message'] ?? '').toString();
  });

  Future<List<OrganizerProfile>> fetchOrganizers({
    String? q,
    String? category,
    String? state,
    String? district,
  }) => _guard(() async {
    final response = await _client.get(
      _uri('/organizers', {
        if (q != null && q.isNotEmpty) 'q': q,
        if (category != null && category.isNotEmpty) 'category': category,
        if (state != null && state.isNotEmpty) 'state': state,
        if (district != null && district.isNotEmpty) 'district': district,
      }),
    );
    final data = _decode(response) as List<dynamic>;
    return data
        .map(
          (item) =>
              OrganizerProfile.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  });

  Future<OrganizerProfile> upsertOrganizer({
    required String token,
    required Map<String, dynamic> body,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/organizers'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
    return OrganizerProfile.fromMap(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  });

  Future<List<BookingItem>> fetchMyBookings({
    required String token,
    required AppRole role,
  }) => _guard(() async {
    final path = role == AppRole.organizer
        ? '/bookings/organizer'
        : '/bookings/me';
    final response = await _client.get(_uri(path), headers: _headers(token));
    final data = _decode(response) as List<dynamic>;
    return data
        .map(
          (item) => BookingItem.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  });

  Future<BookingItem> createBooking({
    required String token,
    required Map<String, dynamic> body,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/bookings'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
    return BookingItem.fromMap(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  });

  Future<BookingItem> updateBookingStatus({
    required String token,
    required String bookingId,
    required Map<String, dynamic> body,
  }) => _guard(() async {
    final response = await _client.patch(
      _uri('/bookings/$bookingId/status'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
    return BookingItem.fromMap(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  });

  Future<ReviewItem> submitReview({
    required String token,
    required Map<String, dynamic> body,
  }) => _guard(() async {
    final response = await _client.post(
      _uri('/reviews'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
    return ReviewItem.fromMap(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  });

  Future<Map<String, dynamic>> fetchOwnerDashboard({required String token}) =>
      _guard(() async {
        final metricsResponse = await _client.get(
          _uri('/owner/dashboard'),
          headers: _headers(token),
        );
        final usersResponse = await _client.get(
          _uri('/owner/users'),
          headers: _headers(token),
        );
        final organizersResponse = await _client.get(
          _uri('/owner/organizers'),
          headers: _headers(token),
        );
        final bookingsResponse = await _client.get(
          _uri('/owner/bookings'),
          headers: _headers(token),
        );
        return {
          'metrics': _decode(metricsResponse)['metrics'],
          'users': (_decode(usersResponse) as List<dynamic>)
              .map((item) => item)
              .toList(),
          'organizers': (_decode(organizersResponse) as List<dynamic>)
              .map((item) => item)
              .toList(),
          'bookings': (_decode(bookingsResponse) as List<dynamic>)
              .map((item) => item)
              .toList(),
        };
      });

  Future<Map<String, dynamic>> toggleUserBlock({
    required String token,
    required String userId,
  }) => _guard(() async {
    final response = await _client.patch(
      _uri('/owner/users/$userId/block'),
      headers: _headers(token),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  });

  Future<OrganizerProfile> toggleVerifyOrganizer({
    required String token,
    required String organizerId,
  }) => _guard(() async {
    final response = await _client.patch(
      _uri('/organizers/$organizerId/verify'),
      headers: _headers(token),
    );
    return OrganizerProfile.fromMap(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  });

  Future<void> removeOrganizer({
    required String token,
    required String organizerId,
  }) => _guard(() async {
    final response = await _client.delete(
      _uri('/organizers/$organizerId'),
      headers: _headers(token),
    );
    _decode(response);
  });

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  dynamic _decode(http.Response response) {
    final data = response.body.isEmpty ? {} : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw Exception(
        (data is Map<String, dynamic> ? data['message'] : null) ??
            'Request failed',
      );
    }
    return data;
  }
}
