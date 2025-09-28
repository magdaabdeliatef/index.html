class Donation {
  final String id;
  final String type; // مالي، عيني، تطوع
  final String title;
  final String description;
  final double? amount; // للتبرعات المالية
  final String? itemType; // للتبرعات العينية
  final String? volunteerType; // للتطوع
  final DateTime donationDate;
  final String donorName;
  final String donorContact;
  final String careHomeId;
  final String status; // معلق، تم التسليم، مكتمل

  Donation({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.amount,
    this.itemType,
    this.volunteerType,
    required this.donationDate,
    required this.donorName,
    required this.donorContact,
    required this.careHomeId,
    this.status = 'معلق',
  });

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
    id: json['id'],
    type: json['type'],
    title: json['title'],
    description: json['description'],
    amount: json['amount']?.toDouble(),
    itemType: json['itemType'],
    volunteerType: json['volunteerType'],
    donationDate: DateTime.parse(json['donationDate']),
    donorName: json['donorName'],
    donorContact: json['donorContact'],
    careHomeId: json['careHomeId'],
    status: json['status'] ?? 'معلق',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'description': description,
    'amount': amount,
    'itemType': itemType,
    'volunteerType': volunteerType,
    'donationDate': donationDate.toIso8601String(),
    'donorName': donorName,
    'donorContact': donorContact,
    'careHomeId': careHomeId,
    'status': status,
  };
}