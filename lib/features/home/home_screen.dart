import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/starlit_background.dart';
import '../record/record_screen.dart';

/// SCREEN 04 Home
/// 날짜, 통계, 감정 그래프, 연속 기록 수를 표시하지 않는다.
/// 한 화면에는 하나의 목적만 가진다 — 지금 기록하기로 이어주는 것.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openRecord(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => const RecordScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarlitBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _TopIcon(icon: Icons.wb_sunny_outlined, onTap: () {}),
                    const SizedBox(width: 16),
                    _TopIcon(icon: Icons.settings_outlined, onTap: () {}),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MenuItem(
                          icon: Icons.star_outline,
                          label: '지금을 기록하기',
                          highlighted: true,
                          onTap: () => _openRecord(context),
                        ),
                        const SizedBox(height: 20),
                        _MenuItem(
                          icon: Icons.calendar_today_outlined,
                          label: '그때를 회상하기',
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        _MenuItem(
                          icon: Icons.casino_outlined,
                          label: '랜덤에 맡겨보기',
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        _MenuItem(
                          icon: Icons.auto_awesome_outlined,
                          label: '다른 북극성',
                          onTap: () {},
                        ),
                      ],
                    ),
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

class _TopIcon extends StatelessWidget {
  const _TopIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: AppColors.textSecondary, size: 22),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 24),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.card.withValues(alpha: 0.28)
              : AppColors.card.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
          border: Border.all(
            color: AppColors.card.withValues(alpha: highlighted ? 0.5 : 0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: highlighted ? AppColors.accent : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(label, style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }
}
