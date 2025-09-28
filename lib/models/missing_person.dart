class MissingPerson {
  final String id;
  final String name;
  final int age;
  final String category; // طفل، شاب، مسن
  final String description;
  final String? imagePath;
  final DateTime reportDate;
  final String reporterContact;
  final String status; // مفقود، تم العثور عليه، قيد المتابعة
  final String location;

  MissingPerson({
    required this.id,
    required this.name,
    required this.age,
    required this.category,
    required this.description,
    this.imagePath,
    required this.reportDate,
    required this.reporterContact,
    this.status = 'مفقود',
    required this.location,
  });

  factory MissingPerson.fromJson(Map<String, dynamic> json) => MissingPerson(
    id: json['id'],
    name: json['name'],
    age: json['age'],
    category: json['category'],
    description: json['description'],
    imagePath: json['imagePath'],
    reportDate: DateTime.parse(json['reportDate']),
    reporterContact: json['reporterContact'],
    status: json['status'] ?? 'مفقود',
    location: json['location'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'age': age,
    'category': category,
    'description': description,
    'imagePath': imagePath,
    'reportDate': reportDate.toIso8601String(),
    'reporterContact': reporterContact,
    'status': status,
    'location': location,
  };
}