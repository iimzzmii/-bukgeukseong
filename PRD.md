# PRD

## 기록 보관 (Record Screen)

'보관' 버튼은 아래 4가지 조합 중 어느 하나만 있어도 저장이 가능해야 한다.
비어있지 않은 조합이 하나도 없을 때만(음성/메모/사진이 모두 없을 때) 막는다.

- 음성 + 메모 + 사진
- 음성만
- 메모만
- 사진만

어떤 조합이든 기록이 누락되지 않고 저장되어야 한다.

관련 코드: [lib/features/record/record_screen.dart](lib/features/record/record_screen.dart)

## 스플래시 화면 (Splash)

- 자동으로 Home까지 진행되는 전체 시간은 7.8초다.
- 화면을 탭하면 남은 단계를 건너뛰고 즉시 Home으로 이동한다 (단계별로 한 번씩 넘어가는 것이 아니다).

관련 코드: [lib/features/splash/splash_screen.dart](lib/features/splash/splash_screen.dart)

## AI 요약 화면 (AI Summary) — 날짜 기능

- 제목/태그 카드에 날짜(예: 2026년 7월 6일)를 표시하고, 탭하면 날짜를 수정할 수 있다.
- 기본값은 기록이 생성된 시각(createdAt)이다.

관련 코드: [lib/features/ai_summary/ai_summary_screen.dart](lib/features/ai_summary/ai_summary_screen.dart)
