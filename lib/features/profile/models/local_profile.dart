class LocalProfile {
  final String name;
  final String about;
  final String? photoReference;

  const LocalProfile({
    required this.name,
    required this.about,
    this.photoReference,
  });

  LocalProfile copyWith({String? name, String? about, String? photoReference}) {
    return LocalProfile(
      name: name ?? this.name,
      about: about ?? this.about,
      photoReference: photoReference ?? this.photoReference,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'about': about, 'photo_reference': photoReference};
  }

  factory LocalProfile.fromJson(Map<String, dynamic> json) {
    return LocalProfile(
      name: json['name']?.toString() ?? '',
      about: json['about']?.toString() ?? '',
      photoReference: json['photo_reference']?.toString(),
    );
  }
}
