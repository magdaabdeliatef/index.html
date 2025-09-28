import 'package:flutter/material.dart';
import 'package:dreamflow_app/models/success_story.dart';
import 'package:dreamflow_app/services/storage_service.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  List<SuccessStory> _stories = [];
  List<SuccessStory> _approvedStories = [];
  String _selectedCategory = 'الكل';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStories() async {
    final stories = await StorageService.getSuccessStories();
    if (mounted) {
      setState(() {
        _stories = stories;
        _approvedStories = stories.where((story) => story.isApproved).toList();
        _isLoading = false;
      });
    }
  }

  List<SuccessStory> get _filteredStories {
    List<SuccessStory> storiesData = _tabController.index == 0 ? _approvedStories : _stories;
    if (_selectedCategory == 'الكل') {
      return storiesData;
    }
    return storiesData.where((story) => story.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مجتمع دار الرعاية'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(
              icon: Icon(Icons.star),
              text: 'قصص النجاح',
            ),
            Tab(
              icon: Icon(Icons.forum),
              text: 'رسائل الدعم',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // فلتر الفئات
                Container(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['الكل', 'تم العثور على مفقود', 'حالة تبني ناجحة', 'قصة تطوع']
                          .map((category) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: FilterChip(
                                  label: Text(
                                    category,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  selected: _selectedCategory == category,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedCategory = category);
                                    }
                                  },
                                  selectedColor: Colors.purple.withValues(alpha: 0.2),
                                  checkmarkColor: Colors.purple,
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                
                // محتوى التبويبات
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSuccessStoriesTab(),
                      _buildSupportMessagesTab(),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStoryDialog(),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('شارك قصتك'),
      ),
    );
  }

  Widget _buildSuccessStoriesTab() {
    final filteredStories = _filteredStories;
    
    if (filteredStories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد قصص في هذه الفئة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'كن أول من يشارك قصة نجاح ملهمة',
              style: TextStyle(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredStories.length,
      itemBuilder: (context, index) {
        final story = filteredStories[index];
        return _StoryCard(
          story: story,
          onTap: () => _showStoryDetails(story),
        );
      },
    );
  }

  Widget _buildSupportMessagesTab() {
    // رسائل دعم تجريبية
    final supportMessages = [
      {
        'author': 'أم محمد',
        'message': 'جزاكم الله خيراً على هذا العمل الرائع. لقد ساعدتموني في العثور على ابني بعد 3 أيام من القلق الشديد.',
        'date': 'منذ يومين',
      },
      {
        'author': 'عبدالله أحمد',
        'message': 'أتطوع مع دار الرعاية منذ سنتين، وأشعر بسعادة كبيرة عندما أرى الابتسامة على وجوه الأطفال.',
        'date': 'منذ أسبوع',
      },
      {
        'author': 'فاطمة سالم',
        'message': 'التطبيق سهل الاستخدام وفعال جداً. أنصح الجميع بتحميله للمساعدة في خدمة المجتمع.',
        'date': 'منذ 3 أيام',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: supportMessages.length,
      itemBuilder: (context, index) {
        final message = supportMessages[index];
        return _SupportMessageCard(
          author: message['author']!,
          message: message['message']!,
          date: message['date']!,
        );
      },
    );
  }

  void _showStoryDetails(SuccessStory story) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(story.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCategoryColor(story.category).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  story.category,
                  style: TextStyle(
                    color: _getCategoryColor(story.category),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(story.story),
              const SizedBox(height: 16),
              Text(
                _formatDate(story.createdDate),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _showAddStoryDialog() {
    final titleController = TextEditingController();
    final storyController = TextEditingController();
    String selectedCategory = 'تم العثور على مفقود';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('شارك قصة نجاح'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'عنوان القصة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'فئة القصة',
                    border: OutlineInputBorder(),
                  ),
                  items: ['تم العثور على مفقود', 'حالة تبني ناجحة', 'قصة تطوع']
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: storyController,
                  decoration: const InputDecoration(
                    labelText: 'نص القصة',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty && storyController.text.isNotEmpty) {
                  final story = SuccessStory(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    story: storyController.text,
                    createdDate: DateTime.now(),
                    category: selectedCategory,
                    isApproved: false, // تحتاج موافقة
                  );
                  
                  await StorageService.addSuccessStory(story);
                  _loadStories();
                  
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إرسال قصتك للمراجعة'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              },
              child: const Text('مشاركة'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'تم العثور على مفقود':
        return Colors.green;
      case 'حالة تبني ناجحة':
        return Colors.blue;
      case 'قصة تطوع':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'اليوم';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else if (difference.inDays < 30) {
      return 'منذ ${(difference.inDays / 7).round()} أسابيع';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class _StoryCard extends StatelessWidget {
  final SuccessStory story;
  final VoidCallback onTap;

  const _StoryCard({
    required this.story,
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
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(story.category),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      _getCategoryIcon(story.category),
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
                          story.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(story.category).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            story.category,
                            style: TextStyle(
                              color: _getCategoryColor(story.category),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (story.isApproved)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: Colors.green,
                        size: 16,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                story.story,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(story.createdDate),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'اقرأ المزيد',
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

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'تم العثور على مفقود':
        return Colors.green;
      case 'حالة تبني ناجحة':
        return Colors.blue;
      case 'قصة تطوع':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'تم العثور على مفقود':
        return Icons.search;
      case 'حالة تبني ناجحة':
        return Icons.family_restroom;
      case 'قصة تطوع':
        return Icons.volunteer_activism;
      default:
        return Icons.star;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'اليوم';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}

class _SupportMessageCard extends StatelessWidget {
  final String author;
  final String message;
  final String date;

  const _SupportMessageCard({
    required this.author,
    required this.message,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.person,
                    color: Colors.purple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        author,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        date,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}