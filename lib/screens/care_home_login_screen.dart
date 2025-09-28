import 'package:flutter/material.dart';
import 'package:dreamflow_app/screens/care_homes_screen.dart';

class CareHomeLoginScreen extends StatefulWidget {
  const CareHomeLoginScreen({super.key});

  @override
  State<CareHomeLoginScreen> createState() => _CareHomeLoginScreenState();
}

class _CareHomeLoginScreenState extends State<CareHomeLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _isLoading = false);
      // تنقل إلى شاشة دور الرعاية (لوحة التحكم المصغرة)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CareHomesScreen()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تسجيل الدخول')),
      );
    }
  }

  void _loginWithGoogle() {
    // يتطلب ربط Firebase Google Sign-In من لوحة Firebase في Dreamflow
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الدخول باستخدام جوجل'),
        content: const Text(
          'لتفعيل تسجيل الدخول بجوجل، يرجى فتح لوحة Firebase في Dreamflow وربط مشروعك ثم تفعيل Google Sign-In. سنقوم بعدها بتوصيل الزر تلقائياً.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل دخول دور الرعاية'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                'مرحباً بكم في لوحة دور الرعاية',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'اسم المستخدم / البريد الإلكتروني',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'يرجى إدخال اسم المستخدم أو البريد';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  ),
                  border: const OutlineInputBorder(),
                ),
                obscureText: _obscure,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'يرجى إدخال كلمة المرور';
                  if (v.length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ميزة استعادة كلمة المرور ستتطلب ربط backend')), 
                    );
                  },
                  child: const Text('نسيت كلمة المرور؟'),
                ),
              ),

              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                    : const Text('تسجيل الدخول', style: TextStyle(fontWeight: FontWeight.bold)),
              ),

              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loginWithGoogle,
                icon: const Icon(Icons.login),
                label: const Text('تسجيل الدخول باستخدام جوجل'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),

              const SizedBox(height: 8),
              Text(
                'ملاحظة: تسجيل الدخول بجوجل وخيارات الاستعادة تتطلب ربط مشروع Firebase من لوحة Firebase في Dreamflow.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
