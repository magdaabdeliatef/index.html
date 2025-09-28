import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dreamflow_app/models/missing_person.dart';
import 'package:dreamflow_app/services/storage_service.dart';
import 'package:geolocator/geolocator.dart';

class ReportMissingPersonScreen extends StatefulWidget {
  const ReportMissingPersonScreen({super.key});

  @override
  State<ReportMissingPersonScreen> createState() => _ReportMissingPersonScreenState();
}

class _ReportMissingPersonScreenState extends State<ReportMissingPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();
  
  String _selectedCategory = 'طفل';
  File? _selectedImage;
  bool _isSubmitting = false;
  bool _notRobot = false;
  late final int _c1;
  late final int _c2;
  final _captchaController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // بسيط: عملية تحقق أن المستخدم ليس روبوتاً
    _c1 = 2 + DateTime.now().second % 8; // 2..9
    _c2 = 1 + DateTime.now().minute % 5; // 1..5
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل في تحديد الصورة')),
      );
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      // تحقق بدائي: منع الإرسال إن لم يتم التحقق
      final captchaOk = int.tryParse(_captchaController.text.trim()) == (_c1 + _c2);
      if (!_notRobot || !captchaOk) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى تأكيد أنك لست روبوتاً وحل المسألة البسيطة')),
        );
        return;
      }

      final nameValue = _nameController.text.trim().isEmpty
          ? '${_selectedCategory} مجهول'
          : _nameController.text.trim();

      final person = MissingPerson(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameValue,
        age: int.parse(_ageController.text.trim()),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        imagePath: _selectedImage?.path,
        reportDate: DateTime.now(),
        reporterContact: _contactController.text.trim(),
        location: _locationController.text.trim(),
      );

      // فحص بدائي للصحة (تجريبي بدل الذكاء الاصطناعي)
      final looksLegit = person.description.length >= 10 && person.reporterContact.length >= 6;
      if (!looksLegit) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('نحتاج معلومات أوضح للتحقق من البلاغ')), 
        );
        return;
      }

      await StorageService.addMissingPerson(person);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تسجيل البلاغ بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _fillWithCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('خدمة الموقع غير مفعلة على جهازك')), 
        );
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يمكن الوصول للموقع بدون السماح بالصلاحية')),
        );
        return;
      }
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _locationController.text = 'الموقع الحالي: ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحديد الموقع: $e')), 
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إبلاغ عن مفقود'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // رسالة ترحيبية
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ساعدنا في العثور على المفقودين',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'يرجى ملء جميع المعلومات بدقة لتسهيل عملية البحث',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // اختيار الفئة
              Text(
                'فئة المفقود',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['طفل', 'شاب', 'مسن'].map((category) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => setState(() => _selectedCategory = category),
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedCategory == category
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                _getCategoryIcon(category),
                                color: _selectedCategory == category
                                    ? Colors.white
                                    : Colors.grey[600],
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category,
                                style: TextStyle(
                                  color: _selectedCategory == category
                                      ? Colors.white
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // الاسم (اختياري)
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم (إن وُجد، يُترك فارغاً إن لم يُعرف)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // العمر
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'العمر',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                  suffixText: 'سنة',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال العمر';
                  }
                  final age = int.tryParse(value.trim());
                  if (age == null || age <= 0 || age > 120) {
                    return 'يرجى إدخال عمر صحيح';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // الموقع
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'آخر موقع شوهد فيه',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: IconButton(
                    onPressed: _fillWithCurrentLocation,
                    tooltip: 'تحديد موقعي الآن',
                    icon: const Icon(Icons.my_location),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال الموقع';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // رقم التواصل
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(
                  labelText: 'رقم التواصل',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال رقم التواصل';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // الوصف
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'الوصف التفصيلي',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: 'وصف المظهر الخارجي، الملابس، الخصائص المميزة...',
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال وصف تفصيلي';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // رفع صورة
              Text(
                'صورة المفقود (اختيارية)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey[300]!,
                      style: BorderStyle.solid,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[50],
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'اضغط لإضافة صورة',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              
              const SizedBox(height: 24),

              // تحقق أنك لست روبوتاً
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(value: _notRobot, onChanged: (v) => setState(() => _notRobot = v ?? false)),
                        const Text('أنا لست روبوت'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text('حل بسيط للتأكد: كم حاصل ${'$_c1 + $_c2'} ؟'),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _captchaController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'الإجابة',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'التأكد الذكي من صحة البلاغ سيتحسن عند ربط الذكاء الاصطناعي لاحقاً',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              
              // زر الإرسال
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('جارِ الإرسال...'),
                        ],
                      )
                    : const Text(
                        'إرسال البلاغ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'طفل':
        return Icons.child_care;
      case 'شاب':
        return Icons.person;
      case 'مسن':
        return Icons.elderly;
      default:
        return Icons.person;
    }
  }
}