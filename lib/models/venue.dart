/// Modèle d'une salle de fête.
class Venue {
  final String id;
  final String name;
  final String district; // quartier de Sousse
  final int capacity; // nombre maximum d'invités
  final double price; // prix en dinars
  final String description;
  final String phone; // téléphone de la salle
  final List<String> photos; // URLs Cloudinary

  Venue({
    required this.id,
    required this.name,
    required this.district,
    required this.capacity,
    required this.price,
    required this.description,
    required this.phone,
    required this.photos,
  });

  factory Venue.fromMap(String id, Map<String, dynamic> map) {
    return Venue(
      id: id,
      name: map['name'] ?? '',
      district: map['district'] ?? '',
      capacity: (map['capacity'] ?? 0).toInt(),
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      phone: (map['phone'] ?? '').toString(),
      // accepte "photos" ou "photo" comme nom de champ
      photos: List<String>.from(map['photos'] ?? map['photo'] ?? []),
    );
  }

  /// Première photo (utilisée dans la liste).
  String? get coverPhoto => photos.isNotEmpty ? photos.first : null;
}