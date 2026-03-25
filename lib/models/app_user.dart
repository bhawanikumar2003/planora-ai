enum AppRole { user, organizer, owner }

enum AuthMethod { email, google, otp }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.uniqueCode,
    required this.city,
    required this.state,
    this.profileImage,
    this.activity = const [],
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final AppRole role;
  final String uniqueCode;
  final String city;
  final String state;
  final String? profileImage;
  final List<String> activity;

  bool get isUser => role == AppRole.user;
  bool get isOrganizer => role == AppRole.organizer;
  bool get isOwner => role == AppRole.owner;

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    AppRole? role,
    String? uniqueCode,
    String? city,
    String? state,
    String? profileImage,
    List<String>? activity,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      uniqueCode: uniqueCode ?? this.uniqueCode,
      city: city ?? this.city,
      state: state ?? this.state,
      profileImage: profileImage ?? this.profileImage,
      activity: activity ?? this.activity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'uniqueCode': uniqueCode,
      'city': city,
      'state': state,
      'profileImage': profileImage,
      'activity': activity,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: (map['id'] ?? map['_id']).toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      role: AppRole.values.firstWhere(
        (item) => item.name == (map['role'] ?? 'user'),
      ),
      uniqueCode: (map['uniqueCode'] ?? '').toString(),
      city: (map['city'] ?? map['district'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      profileImage: map['profileImage'] as String?,
      activity: (map['activity'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
