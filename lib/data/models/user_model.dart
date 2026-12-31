class AppUser {
  final String id;
  final String name;
  final String email;
  final String role; // client | lawyer | admin
  final String? photoUrl;
  final String? phone;
  final String? bio;
  final String? city;
  final String? birthDate;
  final String provider; // email | google

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'client',
    this.photoUrl,
    this.phone,
    this.bio,
    this.city,
    this.birthDate,
    required this.provider,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        email: '${j['email'] ?? ''}',
        role: '${j['role'] ?? 'client'}',
        photoUrl: j['photoUrl']?.toString(),
        phone: j['phone']?.toString(),
        bio: j['bio']?.toString(),
        city: j['city']?.toString(),
        birthDate: j['birthDate']?.toString(),
        provider: '${j['provider'] ?? 'email'}',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'role': role, 'provider': provider, 'photoUrl': photoUrl, 'phone': phone, 'bio': bio, 'city': city, 'birthDate': birthDate};
}
