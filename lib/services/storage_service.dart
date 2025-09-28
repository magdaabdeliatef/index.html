import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dreamflow_app/models/missing_person.dart';
import 'package:dreamflow_app/models/care_home.dart';
import 'package:dreamflow_app/models/donation.dart';
import 'package:dreamflow_app/models/success_story.dart';

class StorageService {
  static const String _missingPersonsKey = 'missing_persons';
  static const String _careHomesKey = 'care_homes';
  static const String _donationsKey = 'donations';
  static const String _successStoriesKey = 'success_stories';

  // حفظ واسترجاع بيانات الأشخاص المفقودين
  static Future<List<MissingPerson>> getMissingPersons() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_missingPersonsKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => MissingPerson.fromJson(json)).toList();
    }
    return _getSampleMissingPersons();
  }

  static Future<void> saveMissingPersons(List<MissingPerson> persons) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(persons.map((p) => p.toJson()).toList());
    await prefs.setString(_missingPersonsKey, jsonString);
  }

  static Future<void> addMissingPerson(MissingPerson person) async {
    final persons = await getMissingPersons();
    persons.add(person);
    await saveMissingPersons(persons);
  }

  // حفظ واسترجاع بيانات دور الرعاية
  static Future<List<CareHome>> getCareHomes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_careHomesKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => CareHome.fromJson(json)).toList();
    }
    return _getSampleCareHomes();
  }

  static Future<void> saveCareHomes(List<CareHome> homes) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(homes.map((h) => h.toJson()).toList());
    await prefs.setString(_careHomesKey, jsonString);
  }

  // حفظ واسترجاع بيانات التبرعات
  static Future<List<Donation>> getDonations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_donationsKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Donation.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> addDonation(Donation donation) async {
    final donations = await getDonations();
    donations.add(donation);
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(donations.map((d) => d.toJson()).toList());
    await prefs.setString(_donationsKey, jsonString);
  }

  // حفظ واسترجاع قصص النجاح
  static Future<List<SuccessStory>> getSuccessStories() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_successStoriesKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => SuccessStory.fromJson(json)).toList();
    }
    return _getSampleSuccessStories();
  }

  static Future<void> addSuccessStory(SuccessStory story) async {
    final stories = await getSuccessStories();
    stories.add(story);
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(stories.map((s) => s.toJson()).toList());
    await prefs.setString(_successStoriesKey, jsonString);
  }

  // بيانات تجريبية للأشخاص المفقودين
  static List<MissingPerson> _getSampleMissingPersons() => [
    MissingPerson(
      id: '1',
      name: 'أحمد محمد علي',
      age: 8,
      category: 'طفل',
      description: 'طفل يبلغ من العمر 8 سنوات، شعر أسود، عيون بنية، كان يرتدي قميص أزرق وبنطلون جينز',
      reportDate: DateTime.now().subtract(const Duration(days: 3)),
      reporterContact: '0501234567',
      location: 'الرياض - حي الملز',
    ),
    MissingPerson(
      id: '2',
      name: 'فاطمة عبدالله',
      age: 45,
      category: 'شاب',
      description: 'سيدة في الخامسة والأربعين، ترتدي عباءة سوداء وحجاب أبيض، تعاني من فقدان الذاكرة',
      reportDate: DateTime.now().subtract(const Duration(days: 1)),
      reporterContact: '0559876543',
      location: 'جدة - حي البلد',
    ),
    MissingPerson(
      id: '3',
      name: 'عبدالرحمن إبراهيم',
      age: 72,
      category: 'مسن',
      description: 'رجل مسن يبلغ 72 عاماً، شعر أبيض، يستخدم عكاز، يرتدي ثوب أبيض',
      reportDate: DateTime.now().subtract(const Duration(hours: 12)),
      reporterContact: '0512345678',
      location: 'الدمام - حي الفيصلية',
    ),
  ];

  // بيانات تجريبية لدور الرعاية
  static List<CareHome> _getSampleCareHomes() => [
    CareHome(
      id: '1',
      name: 'دار الرعاية الاجتماعية بالرياض',
      address: 'الرياض، حي العليا، شارع الملك فهد',
      phoneNumber: '0114567890',
      email: 'riyadh@care.gov.sa',
      latitude: 24.7136,
      longitude: 46.6753,
      type: 'دار أيتام',
      description: 'دار رعاية متخصصة في رعاية الأطفال الأيتام وتوفير التعليم والرعاية الصحية',
      services: ['التعليم', 'الرعاية الصحية', 'الأنشطة الترفيهية', 'التدريب المهني'],
    ),
    CareHome(
      id: '2',
      name: 'دار المسنين بجدة',
      address: 'جدة، حي النسيم، طريق المدينة المنورة',
      phoneNumber: '0125678901',
      email: 'jeddah@eldercare.gov.sa',
      latitude: 21.4858,
      longitude: 39.1925,
      type: 'دار مسنين',
      description: 'دار متخصصة في رعاية كبار السن وتوفير الخدمات الطبية والاجتماعية',
      services: ['الرعاية الطبية', 'العلاج الطبيعي', 'الأنشطة الاجتماعية', 'التغذية الصحية'],
    ),
    CareHome(
      id: '3',
      name: 'مركز الرعاية الشامل بالدمام',
      address: 'الدمام، حي الفردوس، شارع الأمير محمد بن فهد',
      phoneNumber: '0138901234',
      email: 'dammam@comprehensive.care.gov.sa',
      latitude: 26.4207,
      longitude: 50.0888,
      type: 'دار رعاية',
      description: 'مركز شامل يقدم خدمات الرعاية للأطفال والمسنين وذوي الاحتياجات الخاصة',
      services: ['الرعاية الشاملة', 'التأهيل', 'الدعم النفسي', 'البرامج التعليمية'],
    ),
  ];

  // بيانات تجريبية لقصص النجاح
  static List<SuccessStory> _getSampleSuccessStories() => [
    SuccessStory(
      id: '1',
      title: 'العثور على الطفل محمد بعد 5 أيام',
      story: 'بفضل جهود المجتمع وتضافر الجهود، تم العثور على الطفل محمد سالماً معافى. شكراً لكل من ساهم في البحث والنشر.',
      createdDate: DateTime.now().subtract(const Duration(days: 7)),
      category: 'تم العثور على مفقود',
      isApproved: true,
    ),
    SuccessStory(
      id: '2',
      title: 'قصة تبني ناجحة لطفلة يتيمة',
      story: 'تمكنت عائلة كريمة من تبني الطفلة سارة وتوفير حياة كريمة لها. اليوم سارة تدرس في الجامعة وتحلم بأن تصبح طبيبة.',
      createdDate: DateTime.now().subtract(const Duration(days: 30)),
      category: 'حالة تبني ناجحة',
      isApproved: true,
    ),
    SuccessStory(
      id: '3',
      title: 'متطوع يقضي 10 سنوات في خدمة دار المسنين',
      story: 'الأستاذ عبدالله يقضي كل عطلة نهاية الأسبوع في دار المسنين، يقرأ لهم القرآن ويؤنسهم. قصة تطوع ملهمة.',
      createdDate: DateTime.now().subtract(const Duration(days: 14)),
      category: 'قصة تطوع',
      isApproved: true,
    ),
  ];
}