import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/starlit_background.dart';
import '../home/home_screen.dart';

/// SCREEN 01~03
/// 탭하면 즉시 Home으로 넘어간다. 탭하지 않아도 자동으로 다음 화면(Welcome → Philosophy → Home)으로 넘어가며,
/// 전체 자동 진행 시간은 7.8초다.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _introDuration = Duration(milliseconds: 2600);
  static const Duration _cardReadDuration = Duration(milliseconds: 2600);

  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleAutoAdvance();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scheduleAutoAdvance() {
    _timer?.cancel();
    _timer = Timer(_step == 0 ? _introDuration : _cardReadDuration, _advance);
  }

  void _advance() {
    _timer?.cancel();
    if (!mounted) return;
    if (_step >= 2) {
      _goHome();
      return;
    }
    setState(() => _step += 1);
    _scheduleAutoAdvance();
  }

  void _goHome() {
    _timer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarlitBackground(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _goHome,
          child: AnimatedSwitcher(
            duration: AppTheme.transitionDuration,
            child: _buildStep(_step),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int step) {
    switch (step) {
      case 0:
        return const SizedBox.expand(key: ValueKey('star'));
      case 1:
        return _CenteredMessage(
          key: const ValueKey('welcome'),
          title: '북극성',
          body: '하루의 끝에 잠시 들러보세요.',
        );
      default:
        return _CenteredMessage(
          key: const ValueKey('philosophy'),
          body: '특별한 하루가 아니어도 괜찮습니다.\n\n기억하고 싶은 순간을\n천천히 남겨보세요.',
        );
    }
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({super.key, this.title, required this.body});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Text(title!, style: AppTextStyles.title.copyWith(color: AppColors.accent)),
              const SizedBox(height: 16),
            ],
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ],
        ),
      ),
    );
  }
}
