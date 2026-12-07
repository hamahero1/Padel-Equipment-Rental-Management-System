import 'package:cloud_firestore/cloud_firestore.dart';

/// A user in Firestore: users/{uid}. role is "player" or "owner".
class AppUser {
  final String uid, name, email, phone, role;
  final DateTime? birthDate;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.birthDate,
    this.role = 'player',
  });

  bool get isOwner => role == 'owner';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      phone: d['phone'] ?? '',
      birthDate: (d['birthDate'] as Timestamp?)?.toDate(),
      role: d['role'] ?? 'player',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
    'birthDate': birthDate == null ? null : Timestamp.fromDate(birthDate!),
    'role': role,
  };
}
