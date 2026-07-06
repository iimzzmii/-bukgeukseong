import '../data/models/record_entry.dart';

/// AI는 제목 생성, 태그 생성, 음성→텍스트 변환만 수행한다.
/// 감정을 분석하거나 평가하지 않으며, 원본 기록은 수정하지 않는다.
class AiSummaryService {
  Future<RecordEntry> summarize(RecordEntry entry) async {
    await Future.delayed(const Duration(milliseconds: 900));

    final transcript = entry.transcript ?? entry.memo;
    final title = _generateTitle(transcript);
    final tags = _generateTags(transcript);

    return entry.copyWith(
      transcript: transcript,
      title: title,
      tags: tags,
    );
  }

  String _generateTitle(String? text) {
    if (text == null || text.trim().isEmpty) {
      return '오늘의 목소리';
    }
    final firstLine = text.trim().split(RegExp(r'[\n.!?]')).first.trim();
    if (firstLine.isEmpty) return '오늘의 목소리';
    return firstLine.length > 16 ? '${firstLine.substring(0, 16)}...' : firstLine;
  }

  List<String> _generateTags(String? text) {
    if (text == null || text.trim().isEmpty) {
      return const ['#기록'];
    }
    const keywordTags = {
      '친구': '#친구',
      '가족': '#가족',
      '엄마': '#가족',
      '아빠': '#가족',
      '퇴근': '#퇴근',
      '회사': '#일',
      '운동': '#운동',
      '산책': '#산책',
      '카페': '#휴식',
      '통화': '#대화',
    };
    final tags = <String>{};
    keywordTags.forEach((keyword, tag) {
      if (text.contains(keyword)) tags.add(tag);
    });
    if (tags.isEmpty) tags.add('#기록');
    return tags.toList();
  }
}
