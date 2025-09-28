class CareHome {
  final String id;
  final String name;
  final String address;
  final String phoneNumber;
  final String email;
  final double latitude;
  final double longitude;
  final String type; // دار أيتام، دار مسنين، دار رعاية
  final String description;
  final List<String> services;

  CareHome({
    required this.id,
    required this.name,
    required this.address,
    required this.phoneNumber,
    required this.email,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.description,
    required this.services,
  });

  factory CareHome.fromJson(Map<String, dynamic> json) => CareHome(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    phoneNumber: json['phoneNumber'],
    email: json['email'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    type: json['type'],
    description: json['description'],
    services: List<String>.from(json['services']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'phoneNumber': phoneNumber,
    'email': email,
    'latitude': latitude,
    'longitude': longitude,
    'type': type,
    'description': description,
    'services': services,
  };
}