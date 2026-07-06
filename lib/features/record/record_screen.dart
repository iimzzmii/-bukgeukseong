import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quiet_card.dart';
import '../../core/widgets/starlit_background.dart';
import '../../data/models/record_entry.dart';
import '../ai_summary/ai_summary_screen.dart';

/// SCREEN 05 Record
/// 음성 녹음이 중심이며, 사진과 메모는 선택이다.
/// 기록을 시작하기까지 복잡한 선택지를 보여주지 않는다.
/// 음성/메모/사진 중 하나만 있어도 보관할 수 있다 (셋 다 비어있을 때만 막는다).
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _memoController = TextEditingController();

  bool _isRecording = false;
  bool _hasRecording = false;
  bool _showMemoField = false;
  bool _hasMemo = false;
  String? _audioPath;
  String? _photoPath;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _memoController.addListener(_onMemoChanged);
  }

  void _onMemoChanged() {
    final hasMemo = _memoController.text.trim().isNotEmpty;
    if (hasMemo != _hasMemo) {
      setState(() => _hasMemo = hasMemo);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    _memoController.removeListener(_onMemoChanged);
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      _ticker?.cancel();
      setState(() {
        _isRecording = false;
        _hasRecording = path != null;
        _audioPath = path;
      });
      return;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/${const Uuid().v4()}.m4a';

    await _recorder.start(const RecordConfig(), path: path);
    setState(() {
      _isRecording = true;
      _hasRecording = false;
      _elapsed = Duration.zero;
    });

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  Future<void> _pickPhoto() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _photoPath = picked.path);
    }
  }

  void _proceed() {
    final entry = RecordEntry(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      audioPath: _audioPath,
      photoPath: _photoPath,
      memo: _memoController.text.trim().isEmpty ? null : _memoController.text.trim(),
    );

    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => AiSummaryScreen(draft: entry),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  String _formatElapsed(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarlitBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const Text(
                        '지금 떠오르는\n기억에 남는 순간을\n이야기해 주세요.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 48),
                      if (_photoPath != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                            child: Image.file(
                              File(_photoPath!),
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      _RecordButton(
                        isRecording: _isRecording,
                        hasRecording: _hasRecording,
                        elapsedLabel: _formatElapsed(_elapsed),
                        onTap: _toggleRecording,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SecondaryAction(
                            icon: Icons.image_outlined,
                            label: '사진 첨부',
                            onTap: _pickPhoto,
                          ),
                          const SizedBox(width: 24),
                          _SecondaryAction(
                            icon: Icons.edit_outlined,
                            label: '짧은 메모',
                            onTap: () => setState(() => _showMemoField = !_showMemoField),
                          ),
                        ],
                      ),
                      if (_showMemoField) ...[
                        const SizedBox(height: 24),
                        QuietCard(
                          child: TextField(
                            controller: _memoController,
                            maxLines: 3,
                            style: AppTextStyles.body,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '짧게 남겨도 괜찮습니다.',
                              hintStyle: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: (_hasRecording || _hasMemo || _photoPath != null) ? _proceed : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor: AppColors.card.withValues(alpha: 0.2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                      ),
                    ),
                    child: const Text('보관하기', style: AppTextStyles.button),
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

class _RecordButton extends StatelessWidget {
  const _RecordButton({
    required this.isRecording,
    required this.hasRecording,
    required this.elapsedLabel,
    required this.onTap,
  });

  final bool isRecording;
  final bool hasRecording;
  final String elapsedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppTheme.transitionDuration,
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecording
                  ? AppColors.accent.withValues(alpha: 0.85)
                  : AppColors.card.withValues(alpha: 0.25),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: isRecording ? 1 : 0.6),
                width: 1.5,
              ),
            ),
            child: Icon(
              isRecording ? Icons.stop_rounded : Icons.mic_none_rounded,
              color: isRecording ? AppColors.background : AppColors.textPrimary,
              size: 36,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          isRecording
              ? elapsedLabel
              : (hasRecording ? '녹음이 담겼습니다.' : ''),
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 22),
            const SizedBox(height: 6),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
