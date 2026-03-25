import 'app_user.dart';

class AppSession {
  const AppSession({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final AppUser user;
  final String accessToken;
  final String refreshToken;

  Map<String, dynamic> toMap() {
    return {
      'user': user.toMap(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  factory AppSession.fromMap(Map<String, dynamic> map) {
    return AppSession(
      user: AppUser.fromMap(Map<String, dynamic>.from(map['user'] as Map)),
      accessToken: map['accessToken'] as String,
      refreshToken: map['refreshToken'] as String,
    );
  }
}
