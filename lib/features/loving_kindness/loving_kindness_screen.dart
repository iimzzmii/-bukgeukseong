import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/starlit_background.dart';
import '../../data/loving_kindness_repository.dart';
import '../../data/models/record_entry.dart';
import '../save_complete/save_complete_screen.dart';

/// SCREEN 07 Loving Kindness
/// 자애의 말은 조언이 아니라, 사용자가 스스로를 바라볼 수 있는 문장이다.
/// 녹음하지 않고 넘어갈 수 있으며, 어느 쪽이든 평가하지 않는다.
class LovingKindnessScreen extends StatefulWidget {
  const LovingKindnessScreen({super.key, required this.entry});

  final RecordEntry entry;

  @override
  State<LovingKindnessScreen> createState() => _LovingKindnessScreenState();
}

class _LovingKindnessScreenState extends State<LovingKindnessScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  late final String _message;

  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _message = LovingKindnessRepository.random();
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/${const Uuid().v4()}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    setState(() => _isRecording = true);
  }

  Future<void> _finishRecording() async {
    final path = await _recorder.stop();
    _proceed(readingPath: path);
  }

  Future<void> _skip({bool discardRecording = false}) async {
    if (discardRecording) {
      await _recorder.cancel();
    }
    _proceed(readingPath: null);
  }

  void _proceed({String? readingPath}) {
    final finalEntry = widget.entry.copyWith(lovingKindnessMessage: _message);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: AppTheme.transitionDuration,
        pageBuilder: (_, _, _) => SaveCompleteScreen(entry: finalEntry),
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
          child: Stack(
            children: [
              if (_isRecording)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => _skip(discardRecording: true),
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 56),
                    Text(
                      _isRecording ? '3번 반복해 읽어보세요.' : '원한다면 천천히 읽어보세요.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: _isRecording ? _finishRecording : _startRecording,
                      child: AnimatedContainer(
                        duration: AppTheme.transitionDuration,
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRecording
                              ? AppColors.accent.withValues(alpha: 0.85)
                              : AppColors.card.withValues(alpha: 0.25),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: _isRecording ? 1 : 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          _isRecording ? Icons.stop_rounded : Icons.mic_none_rounded,
                          color: _isRecording ? AppColors.background : AppColors.textPrimary,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
