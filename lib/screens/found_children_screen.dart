import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class FoundChildrenScreen extends StatefulWidget {
  const FoundChildrenScreen({super.key});

  @override
  State<FoundChildrenScreen> createState() => _FoundChildrenScreenState();
}

class _FoundChildrenScreenState extends State<FoundChildrenScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _queryImage;
  bool _searching = false;

  static const _samples = [
    'https://pixabay.com/get/g43bb16ad28c5fd0062ee89053aca0b7cf2e91b9685b0fac9b6102627067d4101c20d1f9508ca694e1ee3cc1ccd1b9718553ed3e6d1c8701a9aecbce36fb42b50_1280.jpg',
    'https://pixabay.com/get/g5693b5bf31a984813309abd97cfa704d3cc3eebdff408259dbf8772b7d1e6d56761cbbb5c2a962e8a859f0fc9603da2100966ad9c027125145dc95ffcf379edd_1280.jpg',
    'https://pixabay.com/get/ge8e38dce59dca7f5ca0f87f48d322d746b6479e47fac63d71aa1a40851af7545a3ac2bc04af19e8e7583ecbfc4c19bb906326d1552a05b280e8b7397bf1748c5_1280.jpg',
    'https://pixabay.com/get/g6c30177f7ff4b216f4abee62f2574a56de708823f5bd94ca852179c7bb06d227cd052c54dba061b882a717cad789c063b92c9cb5e65ee649fa1c4d120d80d401_1280.jpg',
    'https://pixabay.com/get/g31a6f78239e3d7d08c787913707d16c8bbe3887b618c6312a5922f8923bca77b69561ca6513a1298534931f9ab3dc39f80225de8cdda9c7f8c7ab511f533e926_1280.jpg',
    'https://pixabay.com/get/g7fc96ff7f626b4c584c97ffd00ac669e853ef490e2a7f4d29830ce800085dbb8183264925a4a3569958a2d39c3cfb1f2f35d0c103d2fb6832419061ecc07952a_1280.jpg',
  ];

  Future<void> _pickImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (img != null) setState(() => _queryImage = img);
  }

  Future<void> _fakeSearch() async {
    if (_queryImage == null) return;
    setState(() => _searching = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _searching = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('نتائج تقريبية تجريبية فقط – للبحث الحقيقي يرجى ربط الذكاء الاصطناعي لاحقاً')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأطفال الموجودون في الدور'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.image_search, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'ارفع صورة وسنبحث عن أقرب تطابق (تجريبي)',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      _CategoryPill(text: 'طفل'),
                      SizedBox(width: 6),
                      _CategoryPill(text: 'شاب'),
                      SizedBox(width: 6),
                      _CategoryPill(text: 'مسن'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.upload),
                          label: const Text('رفع صورة'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _searching ? null : _fakeSearch,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          icon: _searching
                              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                              : const Icon(Icons.search),
                          label: const Text('بحث ذكي (تجريبي)'),
                        ),
                      ),
                    ],
                  ),
                  if (_queryImage != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        // For web security, showing a placeholder since local file preview for web may be limited.
                        'https://picsum.photos/seed/query/400/200',
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),
            Text('نتائج متشابهة (تقريبية):', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              itemCount: _samples.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (context, index) => _ResultCard(imageUrl: _samples[index]),
            ),

            const SizedBox(height: 8),
            Text(
              'لتمكين مطابقة الوجوه الحقيقية، يرجى لاحقاً ربط مشروع الذكاء الاصطناعي عبر Dreamflow (OpenAI أو Firebase ML) وسنفعّل المطابقة تلقائياً.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String imageUrl;
  const _ResultCard({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16/10,
            child: Image.network(imageUrl, fit: BoxFit.cover),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: const [
                _CategoryPill(text: 'طفل'),
                SizedBox(width: 6),
                Text('تشابه ~ 72%', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[700]),
                const SizedBox(width: 4),
                Expanded(child: Text('إحدى الدور (تجريبي)', style: TextStyle(color: Colors.grey[700]))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String text;
  const _CategoryPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
