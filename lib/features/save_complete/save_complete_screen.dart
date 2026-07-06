import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/starlit_background.dart';
import '../../data/models/record_entry.dart';
import '../../data/record_store.dart';
import '../home/home_screen.dart';

/// SCREEN 08 Save Complete
/// 저장은 끝이 아니라 마무리다. 사용자가 오늘을 조용히 내려놓을 수 있도록 돕는다.
class SaveCompleteScreen extends StatefulWidget {
  const SaveCompleteScreen({super.key, required this.entry});

  final RecordEntry entry;

  @override
  State<SaveCompleteScreen> createState() => _SaveCompleteScreenState();
}

class _SaveCompleteScreenState extends State<SaveCompleteScreen> {
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    RecordStore.instance.save(widget.entry);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showActions = true);
    });
  }

  void _returnHome() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarlitBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.eco_outlined, color: AppColors.accent, size: 32),
                const SizedBox(height: 20),
                const Text(
                  '오늘을 잘 보관했습니다.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 48),
                AnimatedOpacity(
                  duration: AppTheme.transitionDuration,
                  opacity: _showActions ? 1 : 0,
                  child: _showActions
                      ? Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _returnHome,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textPrimary,
                                  side: BorderSide(color: AppColors.card.withValues(alpha: 0.5)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                                  ),
                                ),
                                child: const Text('다른 북극성에게 남기기', style: AppTextStyles.button),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _returnHome,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF2D3006),
                                  foregroundColor: AppColors.textPrimary,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                                  ),
                                ),
                                child: const Text('오늘은 여기까지', style: AppTextStyles.button),
                              ),
                            ),
                          ],
                        )
                      : const SizedBox(height: 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
