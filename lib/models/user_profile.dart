class UserProfile {
  final String uid;
  final String name;
  final String email;
  final bool isAdmin;
  final bool hasUnlockedExclusive;
  final String? imageUrl;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.isAdmin,
    required this.hasUnlockedExclusive,
    this.imageUrl,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfile(
      uid: uid,
      name: map['name'],
      email: map['email'],
      isAdmin: map['isAdmin'] ?? false,
      hasUnlockedExclusive: map['hasUnlockedExclusive'] ?? false,
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'isAdmin': isAdmin,
      'hasUnlockedExclusive': hasUnlockedExclusive,
      'imageUrl': imageUrl,
    };
  }
}
