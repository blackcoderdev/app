import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/remote_config_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // 1️⃣ تهيئة Remote Config
    try {
      await RemoteConfigService.init();
    } catch (_) {}

    // 2️⃣ Kill Switch — هل الأبلكيشن شغال؟
    if (!RemoteConfigService.isAppEnabled) {
      _showMaintenanceDialog();
      return;
    }

    // 3️⃣ Force Update — في تحديث إجباري؟
    final needsUpdate = await RemoteConfigService.needsUpdate();
    if (needsUpdate) {
      _showUpdateDialog();
      return;
    }

    // 4️⃣ هل في جلسة محفوظة؟
    final loggedIn = await AuthService.isLoggedIn();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => loggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }

  void _showMaintenanceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Text('🔧 '),
          Text('صيانة مؤقتة', style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        content: Text(RemoteConfigService.maintenanceMessage),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('حسناً'),
          )
        ],
      ),
    );
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Text('🚀 '),
          Text('تحديث مطلوب', style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        content: Text(RemoteConfigService.forceUpdateMessage),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: AppTheme.primary,
            ),
            onPressed: () async {
              final url = RemoteConfigService.updateUrl;
              if (url.isNotEmpty) await launchUrl(Uri.parse(url));
            },
            child: const Text('حدّث دلوقتي'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sim_card, size: 72, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'فكة ومارد',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'كروت فودافون مصر',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              const SizedBox(height: 60),
              const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
