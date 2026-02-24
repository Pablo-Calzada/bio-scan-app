class PetProfile {
  final int id;
  final int userId;
  final String name;
  final String species;
  final String breed;
  final int age;
  final double weight;
  final String? notes;

  const PetProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.weight,
    this.notes,
  });

factory PetProfile.fromJson(Map<String, dynamic> json) {
  int asInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
  double asDouble(dynamic v) => (v is num) ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  return PetProfile(
    id: asInt(json['id'] ?? json['id_animal']),
    userId: asInt(json['userId'] ?? json['id_user']),
    name: (json['name'] ?? json['nombre'] ?? '').toString(),
    species: (json['species'] ?? json['especie'] ?? '').toString(),
    breed: (json['breed'] ?? json['raza'] ?? '').toString(),
    age: asInt(json['age'] ?? 0), // si quieres, luego lo calculamos desde nacimiento_ano/mes
    weight: asDouble(json['weight'] ?? json['peso_kg']),
    notes: (json['notes'] ?? json['heces'] ?? json['alergias_detalle'])?.toString(),
  );
}

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'weight': weight,
      'notes': notes,
    };
  }
}