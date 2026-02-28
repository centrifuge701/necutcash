// lib/core/utils/date_utils.dart
/// KST(한국 표준시 UTC+9) 기준 날짜/시간 유틸리티
/// 서버 시간 기준으로 동작하는 게 원칙이지만,
/// UI 표시 목적으로는 이 유틸을 사용합니다.
abstract class KstDateUtils {
  static const int _kstOffsetHours = 9;

  /// 현재 KST 시각 반환
  static DateTime nowKst() {
    final utcNow = DateTime.now().toUtc();
    return utcNow.add(const Duration(hours: _kstOffsetHours));
  }

  /// UTC DateTime → KST DateTime
  static DateTime toKst(DateTime utcTime) {
    return utcTime.toUtc().add(const Duration(hours: _kstOffsetHours));
  }

  /// KST 기준 오늘 날짜 문자열 'YYYY-MM-DD'
  static String todayString() {
    final kst = nowKst();
    return '${kst.year}-${kst.month.toString().padLeft(2, '0')}-${kst.day.toString().padLeft(2, '0')}';
  }

  /// DateTime → 'YYYY-MM-DD' 문자열 (KST 변환 후)
  static String toDateString(DateTime dt) {
    final kst = toKst(dt);
    return '${kst.year}-${kst.month.toString().padLeft(2, '0')}-${kst.day.toString().padLeft(2, '0')}';
  }

  /// KST 기준 오늘 자정 (00:00:00) UTC 반환
  static DateTime todayMidnightUtc() {
    final kst = nowKst();
    final kstMidnight = DateTime(kst.year, kst.month, kst.day, 0, 0, 0);
    return kstMidnight.subtract(const Duration(hours: _kstOffsetHours));
  }

  /// 내일 자정까지 남은 시간
  static Duration untilTomorrowMidnight() {
    final kst = nowKst();
    final tomorrow = DateTime(kst.year, kst.month, kst.day + 1, 0, 0, 0);
    return tomorrow.difference(kst);
  }

  /// Duration → 'MM:SS' 표시 포맷
  static String formatCountdown(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Duration → '59분 59초' 한국어 포맷
  static String formatCountdownKo(Duration d) {
    if (d <= Duration.zero) return '0초';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '$h시간 ${m.toString().padLeft(2, '0')}분';
    if (m > 0) return '$m분 ${s.toString().padLeft(2, '0')}초';
    return '$s초';
  }

  /// 날짜 표시 포맷 'M월 D일 (요일)'
  static String formatDisplayDate(DateTime dt) {
    final kst = toKst(dt);
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final weekday = weekdays[kst.weekday - 1];
    return '${kst.month}월 ${kst.day}일 ($weekday)';
  }

  /// 'YYYY-MM-DD' 문자열 → DateTime (KST 00:00)
  static DateTime parseDateString(String dateStr) {
    final parts = dateStr.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
