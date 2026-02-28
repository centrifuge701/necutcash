// lib/data/models/scratch_ticket_model.dart
import 'dart:math';

/// 스크래치 복권 모델
class ScratchTicketModel {
  final String uid;
  final int availableTickets;
  final int dailyAdWatched;
  final DateTime? lastResetDate;

  const ScratchTicketModel({
    required this.uid,
    required this.availableTickets,
    required this.dailyAdWatched,
    this.lastResetDate,
  });

  static const int dailyMaxTickets = 5;
  bool get canReceiveTicketToday => dailyAdWatched < dailyMaxTickets;
  int get remainingDailyTickets => dailyMaxTickets - dailyAdWatched;

  ScratchTicketModel copyWith({
    String? uid,
    int? availableTickets,
    int? dailyAdWatched,
    DateTime? lastResetDate,
  }) {
    return ScratchTicketModel(
      uid: uid ?? this.uid,
      availableTickets: availableTickets ?? this.availableTickets,
      dailyAdWatched: dailyAdWatched ?? this.dailyAdWatched,
      lastResetDate: lastResetDate ?? this.lastResetDate,
    );
  }

  factory ScratchTicketModel.empty({required String uid}) {
    return ScratchTicketModel(
      uid: uid,
      availableTickets: 0,
      dailyAdWatched: 0,
      lastResetDate: null,
    );
  }
}

/// 스크래치 결과 모델
class ScratchResult {
  final int points;
  final ScratchPrizeLevel prizeLevel;
  final String message;

  const ScratchResult({
    required this.points,
    required this.prizeLevel,
    required this.message,
  });

  factory ScratchResult.generate() {
    // 확률 가중치 테이블 (총 가중치: 1000)
    const probabilityTable = [
      [1, 300],
      [2, 250],
      [3, 180],
      [5, 120],
      [10, 80],
      [20, 40],
      [30, 18],
      [50, 8],
      [100, 4],
    ];

    final random = Random().nextInt(1000);
    int cumulative = 0;
    int selectedPoints = 1;

    for (final entry in probabilityTable) {
      cumulative += entry[1];
      if (random < cumulative) {
        selectedPoints = entry[0];
        break;
      }
    }

    return ScratchResult(
      points: selectedPoints,
      prizeLevel: ScratchPrizeLevel.fromPoints(selectedPoints),
      message: _getMessage(selectedPoints),
    );
  }

  static String _getMessage(int points) {
    if (points >= 100) return '🎉 대박! 100P 당첨!';
    if (points >= 50) return '🎊 행운이네요! ${points}P 당첨!';
    if (points >= 20) return '✨ 좋아요! ${points}P 당첨!';
    if (points >= 10) return '😊 ${points}P 당첨!';
    return '💜 ${points}P 획득!';
  }
}

enum ScratchPrizeLevel {
  bronze,
  silver,
  gold,
  diamond;

  static ScratchPrizeLevel fromPoints(int points) {
    if (points >= 51) return ScratchPrizeLevel.diamond;
    if (points >= 21) return ScratchPrizeLevel.gold;
    if (points >= 6) return ScratchPrizeLevel.silver;
    return ScratchPrizeLevel.bronze;
  }
}
