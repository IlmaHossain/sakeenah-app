/// The signed-in user as the app sees it (prompt §6).
///
/// Layer: data/models. Built from the Firebase user today
/// ([AppUser.fromFirebase]); from Step 4 the backend's `POST /auth/google`
/// response also returns one ([AppUser.fromJson]).
library;

import 'package:firebase_auth/firebase_auth.dart' as fb;

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;

  /// First name, for the "Assalamu Alaikum, {name}" greeting.
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// Falls back to the email's local part when Google gives no display name.
  factory AppUser.fromFirebase(fb.User user) {
    final email = user.email ?? '';
    final displayName = user.displayName?.trim();
    return AppUser(
      id: user.uid,
      name: (displayName == null || displayName.isEmpty)
          ? email.split('@').first
          : displayName,
      email: email,
      photoUrl: user.photoURL,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    photoUrl: json['photoUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
  };
}
