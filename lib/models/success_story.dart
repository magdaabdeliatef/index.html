class SuccessStory {
  final String id;
  final String title;
  final String story;
  final String? imagePath;
  final DateTime createdDate;
  final String category; // تم العثور على مفقود، حالة تبني ناجحة، قصة تطوع
  final bool isApproved;

  SuccessStory({
    required this.id,
    required this.title,
    required this.story,
    this.imagePath,
    required this.createdDate,
    required this.category,
    this.isApproved = false,
  });

  factory SuccessStory.fromJson(Map<String, dynamic> json) => SuccessStory(
    id: json['id'],
    title: json['title'],
    story: json['story'],
    imagePath: json['imagePath'],
    createdDate: DateTime.parse(json['createdDate']),
    category: json['category'],
    isApproved: json['isApproved'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'story': story,
    'imagePath': imagePath,
    'createdDate': createdDate.toIso8601String(),
    'category': category,
    'isApproved': isApproved,
  };
}