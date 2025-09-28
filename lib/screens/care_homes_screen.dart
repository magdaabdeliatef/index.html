import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dreamflow_app/models/care_home.dart';
import 'package:dreamflow_app/services/storage_service.dart';

class CareHomesScreen extends StatefulWidget {
  const CareHomesScreen({super.key});

  @override
  State<CareHomesScreen> createState() => _CareHomesScreenState();
}

class _CareHomesScreenState extends State<CareHomesScreen> {
  List<CareHome> _careHomes = [];
  String _selectedType = 'الكل';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCareHomes();
  }

  Future<void> _loadCareHomes() async {
    final homes = await StorageService.getCareHomes();
    if (mounted) {
      setState(() {
        _careHomes = homes;
        _isLoading = false;
      });
    }
  }

  List<CareHome> get _filteredHomes {
    if (_selectedType == 'الكل') {
      return _careHomes;
    }
    return _careHomes.where((home) => home.type == _selectedType).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('دور الرعاية'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // خريطة تفاعلية مبسطة
                Container(
                  height: 200,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blue[50],
                    border: Border.all(color: Colors.blue[100]!),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.map,
                              size: 64,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'خريطة دور الرعاية',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'اضغط على البطاقات أدناه لمعرفة التفاصيل',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      // مؤشرات مواقع دور الرعاية
                      ...List.generate(_careHomes.length, (index) {
                        final positions = [
                          const Offset(50, 50),
                          const Offset(200, 80),
                          const Offset(120, 140),
                        ];
                        if (index < positions.length) {
                          return Positioned(
                            left: positions[index].dx,
                            top: positions[index].dy,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                    ],
                  ),
                ),
                
                // فلتر أنواع دور الرعاية
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['الكل', 'دار أيتام', 'دار مسنين', 'دار رعاية']
                          .map((type) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: FilterChip(
                                  label: Text(type),
                                  selected: _selectedType == type,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedType = type);
                                    }
                                  },
                                  selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                                  checkmarkColor: Theme.of(context).colorScheme.primary,
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // قائمة دور الرعاية
                Expanded(
                  child: _filteredHomes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_off,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد دور رعاية في هذه الفئة',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredHomes.length,
                          itemBuilder: (context, index) {
                            final home = _filteredHomes[index];
                            return _CareHomeCard(
                              home: home,
                              onTap: () => _showHomeDetails(home),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  void _showHomeDetails(CareHome home) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                
                // رأس البطاقة
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _getTypeColor(home.type),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Icon(
                        _getTypeIcon(home.type),
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            home.name,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getTypeColor(home.type).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              home.type,
                              style: TextStyle(
                                color: _getTypeColor(home.type),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // معلومات التواصل
                _InfoSection(
                  title: 'معلومات التواصل',
                  icon: Icons.contact_phone,
                  children: [
                    _InfoRow(
                      icon: Icons.location_on,
                      label: 'العنوان',
                      value: home.address,
                    ),
                    _InfoRow(
                      icon: Icons.phone,
                      label: 'الهاتف',
                      value: home.phoneNumber,
                      onTap: () => _launchPhone(home.phoneNumber),
                    ),
                    _InfoRow(
                      icon: Icons.email,
                      label: 'البريد الإلكتروني',
                      value: home.email,
                      onTap: () => _launchEmail(home.email),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // الوصف
                _InfoSection(
                  title: 'حول دار الرعاية',
                  icon: Icons.info,
                  children: [
                    Text(
                      home.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // الخدمات
                _InfoSection(
                  title: 'الخدمات المتوفرة',
                  icon: Icons.medical_services,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: home.services
                          .map((service) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  service,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    fontSize: 12,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // أزرار العمل
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _launchPhone(home.phoneNumber),
                        icon: const Icon(Icons.phone),
                        label: const Text('اتصال مباشر'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.secondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _launchEmail(home.email),
                        icon: const Icon(Icons.email),
                        label: const Text('إرسال إيميل'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'دار أيتام':
        return Colors.blue;
      case 'دار مسنين':
        return Colors.orange;
      case 'دار رعاية':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'دار أيتام':
        return Icons.child_care;
      case 'دار مسنين':
        return Icons.elderly;
      case 'دار رعاية':
        return Icons.home;
      default:
        return Icons.home;
    }
  }
}

class _CareHomeCard extends StatelessWidget {
  final CareHome home;
  final VoidCallback onTap;

  const _CareHomeCard({
    required this.home,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getTypeColor(home.type),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      _getTypeIcon(home.type),
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          home.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getTypeColor(home.type).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            home.type,
                            style: TextStyle(
                              color: _getTypeColor(home.type),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      home.address,
                      style: TextStyle(color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    home.phoneNumber,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  Text(
                    'اضغط للمزيد',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'دار أيتام':
        return Colors.blue;
      case 'دار مسنين':
        return Colors.orange;
      case 'دار رعاية':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'دار أيتام':
        return Icons.child_care;
      case 'دار مسنين':
        return Icons.elderly;
      case 'دار رعاية':
        return Icons.home;
      default:
        return Icons.home;
    }
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: onTap != null ? Theme.of(context).colorScheme.primary : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
            ],
          ),
        ),
      ),
    );
  }
}