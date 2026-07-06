import 'dart:math';

/// 앱이 제공하는 기본 자애의 말.
/// 조언이 아니라, 사용자가 스스로를 그대로 바라볼 수 있는 짧은 문장이다.
class LovingKindnessRepository {
  LovingKindnessRepository._();

  static const List<String> messages = [
    '지금의 나도 충분합니다.',
    '그대로의 나를 남겨둡니다.',
    '오늘의 나를 그대로 둡니다.',
    '오늘도 나는 여기에 있었습니다.',
    '애쓰지 않아도 괜찮습니다.',
    '이 마음도 잠시 머물다 갑니다.',
    '오늘 하루도 나답게 지나갔습니다.',
    '나는 나를 있는 그대로 바라봅니다.',
    '지금 이 순간의 나를 안아둡니다.',
    '흔들려도 나는 나입니다.',
    '오늘의 감정도 그저 오늘의 것입니다.',
    '조용히, 오늘을 내려놓습니다.',
    '나는 나에게 조금 더 다정해도 됩니다.',
    '이만하면 충분한 하루였습니다.',
    '나의 하루를 나는 존중합니다.',
  ];

  static String random() {
    final random = Random();
    return messages[random.nextInt(messages.length)];
  }
}
