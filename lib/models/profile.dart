class Profile {
  final String id;
  final String name;
  final int age;
  final String bio;
  final String avatarUrl;
  final List<String> photos;
  final List<String> aboutMe;
  final List<String> interests;
  final List<String> communities;
  final List<String> values;
  final String location;
  final int distance;
  final bool isNew;

  Profile({
    required this.id,
    required this.name,
    required this.age,
    required this.bio,
    required this.avatarUrl,
    required this.photos,
    required this.aboutMe,
    required this.interests,
    required this.communities,
    required this.values,
    required this.location,
    required this.distance,
    required this.isNew,
  });

  factory Profile.fromFirestore(String id, Map<String, dynamic> data) {
    return Profile(
      id: id,
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      bio: data['bio'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      photos: List<String>.from(data['photos'] ?? []),
      aboutMe: List<String>.from(data['aboutMe'] ?? []),
      interests: List<String>.from(data['interests'] ?? []),
      communities: List<String>.from(data['communities'] ?? []),
      values: List<String>.from(data['values'] ?? []),
      location: data['location'] ?? 'Unknown',
      distance: (data['distance'] ?? 5).toInt(),
      isNew: data['isNew'] ?? false,
    );
  }
}
