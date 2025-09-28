import 'package:flutter/material.dart';
import 'package:dreamflow_app/models/donation.dart';
import 'package:dreamflow_app/models/care_home.dart';
import 'package:dreamflow_app/services/storage_service.dart';

class DonationsScreen extends StatefulWidget {
  const DonationsScreen({super.key});

  @override
  State<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends State<DonationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التبرع والتطوع'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // رسالة ترحيبية
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.green.withValues(alpha: 0.1),
                    Colors.green.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.volunteer_activism,
                    size: 48,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ساهم في صنع الفرق',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'تبرعك أو تطوعك يمكن أن يغير حياة شخص محتاج',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.green[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Text(
              'أنواع التبرع',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // بطاقات أنواع التبرع
            GridView.count(
              crossAxisCount: 1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3.5,
              mainAxisSpacing: 12,
              children: [
                _DonationTypeCard(
                  icon: Icons.monetization_on,
                  title: 'التبرع المالي',
                  subtitle: 'ساعد بتبرع مالي لدعم دور الرعاية',
                  color: Colors.green,
                  onTap: () => _showDonationForm(context, 'مالي'),
                ),
                _DonationTypeCard(
                  icon: Icons.inventory,
                  title: 'التبرع العيني',
                  subtitle: 'تبرع بالطعام، الملابس، أو الأدوات المفيدة',
                  color: Colors.blue,
                  onTap: () => _showDonationForm(context, 'عيني'),
                ),
                _DonationTypeCard(
                  icon: Icons.volunteer_activism,
                  title: 'التطوع',
                  subtitle: 'تطوع بوقتك لمساعدة دور الرعاية',
                  color: Colors.purple,
                  onTap: () => _showDonationForm(context, 'تطوع'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // إحصائيات التبرعات
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Column(
                children: [
                  Text(
                    'إحصائيات هذا الشهر',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatisticItem(
                          icon: Icons.monetization_on,
                          label: 'تبرعات مالية',
                          value: '25',
                          color: Colors.green,
                        ),
                      ),
                      Expanded(
                        child: _StatisticItem(
                          icon: Icons.inventory,
                          label: 'تبرعات عينية',
                          value: '18',
                          color: Colors.blue,
                        ),
                      ),
                      Expanded(
                        child: _StatisticItem(
                          icon: Icons.people,
                          label: 'متطوعين',
                          value: '12',
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // معلومات إضافية
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[100]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info,
                        color: Colors.orange[700],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'معلومات مهمة',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoPoint(text: 'جميع التبرعات تذهب مباشرة لدور الرعاية المحتاجة'),
                  _InfoPoint(text: 'يمكنك متابعة حالة تبرعك من خلال التطبيق'),
                  _InfoPoint(text: 'للتطوع، سنتواصل معك لتحديد الأوقات المناسبة'),
                  _InfoPoint(text: 'جميع المعاملات آمنة ومحمية'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDonationForm(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DonationFormSheet(donationType: type),
    );
  }
}

class _DonationTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DonationTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatisticItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(
            icon,
            color: color,
            size: 25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _InfoPoint extends StatelessWidget {
  final String text;

  const _InfoPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8, left: 8),
            decoration: BoxDecoration(
              color: Colors.orange[600],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.orange[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DonationFormSheet extends StatefulWidget {
  final String donationType;

  const DonationFormSheet({super.key, required this.donationType});

  @override
  State<DonationFormSheet> createState() => _DonationFormSheetState();
}

class _DonationFormSheetState extends State<DonationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _amountController = TextEditingController();
  
  List<CareHome> _careHomes = [];
  String? _selectedCareHomeId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCareHomes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _nameController.dispose();
    _contactController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadCareHomes() async {
    final homes = await StorageService.getCareHomes();
    setState(() {
      _careHomes = homes;
      if (homes.isNotEmpty) {
        _selectedCareHomeId = homes.first.id;
      }
    });
  }

  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final donation = Donation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: widget.donationType,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        amount: widget.donationType == 'مالي' 
            ? double.tryParse(_amountController.text.trim()) 
            : null,
        itemType: widget.donationType == 'عيني' 
            ? _titleController.text.trim() 
            : null,
        volunteerType: widget.donationType == 'تطوع' 
            ? _titleController.text.trim() 
            : null,
        donationDate: DateTime.now(),
        donorName: _nameController.text.trim(),
        donorContact: _contactController.text.trim(),
        careHomeId: _selectedCareHomeId!,
      );

      await StorageService.addDonation(donation);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تسجيل ${widget.donationType == 'مالي' ? 'التبرع' : widget.donationType == 'عيني' ? 'التبرع' : 'طلب التطوع'} بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // مؤشر السحب
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // العنوان
              Text(
                'نموذج ${widget.donationType == 'مالي' ? 'التبرع المالي' : widget.donationType == 'عيني' ? 'التبرع العيني' : 'التطوع'}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              // اختيار دار الرعاية
              Text(
                'دار الرعاية المستفيدة',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCareHomeId,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                items: _careHomes.map((home) => DropdownMenuItem(
                  value: home.id,
                  child: Text(home.name),
                )).toList(),
                onChanged: (value) => setState(() => _selectedCareHomeId = value),
                validator: (value) {
                  if (value == null) {
                    return 'يرجى اختيار دار الرعاية';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // العنوان/النوع
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: widget.donationType == 'مالي' 
                      ? 'عنوان التبرع' 
                      : widget.donationType == 'عيني' 
                          ? 'نوع المواد' 
                          : 'مجال التطوع',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(
                    widget.donationType == 'مالي' 
                        ? Icons.title 
                        : widget.donationType == 'عيني' 
                            ? Icons.inventory 
                            : Icons.work,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال هذا الحقل';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // المبلغ (للتبرع المالي فقط)
              if (widget.donationType == 'مالي') ...[
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monetization_on),
                    suffixText: 'ريال',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال المبلغ';
                    }
                    final amount = double.tryParse(value.trim());
                    if (amount == null || amount <= 0) {
                      return 'يرجى إدخال مبلغ صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              
              // الوصف
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: widget.donationType == 'مالي' 
                      ? 'ملاحظات إضافية' 
                      : widget.donationType == 'عيني' 
                          ? 'تفاصيل المواد المتبرع بها' 
                          : 'خبراتك ومهاراتك',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال الوصف';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // اسم المتبرع
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسمك الكريم',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال اسمك';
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
              
              const SizedBox(height: 32),
              
              // زر الإرسال
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitDonation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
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
                    : Text(
                        widget.donationType == 'مالي' 
                            ? 'تأكيد التبرع' 
                            : widget.donationType == 'عيني' 
                                ? 'تسجيل التبرع' 
                                : 'تسجيل طلب التطوع',
                        style: const TextStyle(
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
}