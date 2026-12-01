import 'package:cloud_firestore/cloud_firestore.dart';

/// A user saved in Firestore: users/{uid}
/// role is "player" (customer) or "owner" (facility owner).
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final DateTime? birthDate;
  final String role;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.birthDate,
    this.role = rolePlayer,
  });

  static const rolePlayer = 'player';
  static const roleOwner = 'owner';

  bool get isOwner => role == roleOwner;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      phone: d['phone'] ?? '',
      birthDate: (d['birthDate'] as Timestamp?)?.toDate(),
      role: d['role'] ?? rolePlayer,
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
