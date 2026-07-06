import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quiet_card.dart';
import '../../core/widgets/starlit_background.dart';
import '../../data/ai_summary_service.dart';
import '../../data/models/record_entry.dart';
import '../loving_kindness/loving_kindness_screen.dart';

/// SCREEN 06 AI Summary
/// AI는 제목과 태그만 생성한다. 원본 내용은 수정하지 않는다.
class AiSummaryScreen extends StatefulWidget {
  const AiSummaryScreen({super.key, required this.draft});

  final RecordEntry draft;

  @override
  State<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends State<AiSummaryScreen> {
  final AiSummaryService _service = AiSummaryService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  RecordEntry? _summarized;
  bool _isLoading = true;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.draft.createdAt;
    _summarize();
  }

  String _formatDate(DateTime date) => '${date.year}년 ${date.month}월 ${date.day}일';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              surface: AppColors.background,
              primary: AppColors.accent,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _summarize() async {
    final result = await _service.summarize(widget.draft);
    if (!mounted) return;
    setState(() {
      _summarized = result;
      _titleController.text = result.title ?? '';
      _tagsController.text = result.tags.join(' ');
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _proceed() {
    final tags = _tagsController.text
        .split(RegExp(r'\s+'))
        .where((t) => t.trim().isNotEmpty)
        .toList();

    final finalEntry = _summarized!.copyWith(
      createdAt: _selectedDate,
      title: _titleController.text.trim(),
      tags: tags,
    );

    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => LovingKindnessScreen(entry: finalEntry),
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
          child: _isLoading ? _buildLoading() : _buildSummary(),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.accent,
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(),
          QuietCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: _pickDate,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatDate(_selectedDate),
                          style: AppTextStyles.caption,
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _titleController,
                        style: AppTextStyles.title,
                        decoration: const InputDecoration(border: InputBorder.none),
                      ),
                    ),
                    const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagsController,
                        style: AppTextStyles.caption.copyWith(color: AppColors.accent),
                        decoration: const InputDecoration(border: InputBorder.none),
                      ),
                    ),
                    const Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _proceed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                ),
              ),
              child: const Text('다음', style: AppTextStyles.button),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
