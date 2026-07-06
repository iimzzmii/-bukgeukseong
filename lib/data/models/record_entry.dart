/// 사용자가 남긴 하나의 기록.
/// 원본 음성/텍스트는 AI가 수정하지 않으며, 제목과 태그만 AI가 생성한다.
class RecordEntry {
  RecordEntry({
    required this.id,
    required this.createdAt,
    this.audioPath,
    this.photoPath,
    this.memo,
    this.transcript,
    this.title,
    this.tags = const [],
    this.lovingKindnessMessage,
  });

  final String id;
  final DateTime createdAt;
  final String? audioPath;
  final String? photoPath;
  final String? memo;
  final String? transcript;
  final String? title;
  final List<String> tags;
  final String? lovingKindnessMessage;

  RecordEntry copyWith({
    DateTime? createdAt,
    String? title,
    List<String>? tags,
    String? transcript,
    String? lovingKindnessMessage,
  }) {
    return RecordEntry(
      id: id,
      createdAt: createdAt ?? this.createdAt,
      audioPath: audioPath,
      photoPath: photoPath,
      memo: memo,
      transcript: transcript ?? this.transcript,
      title: title ?? this.title,
      tags: tags ?? this.tags,
      lovingKindnessMessage: lovingKindnessMessage ?? this.lovingKindnessMessage,
    );
  }
}
