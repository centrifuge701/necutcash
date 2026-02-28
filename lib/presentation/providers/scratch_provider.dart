// lib/presentation/providers/scratch_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/scratch_ticket_model.dart';
import '../../core/utils/date_utils.dart';

class ScratchProvider extends ChangeNotifier {
  int _availableTickets = 0;
  int _dailyAdWatched = 0;
  bool _isAdLoading = false;
  bool _isScratching = false;
  bool _isRevealed = false;
  ScratchResult? _currentResult;
  final List<ScratchResult> _todayResults = [];
  String _lastResetDate = '';

  int get availableTickets => _availableTickets;
  int get dailyAdWatched => _dailyAdWatched;
  bool get isAdLoading => _isAdLoading;
  bool get isScratching => _isScratching;
  bool get isRevealed => _isRevealed;
  ScratchResult? get currentResult => _currentResult;
  List<ScratchResult> get todayResults => List.unmodifiable(_todayResults);

  static const int dailyMaxTickets = 5;
  bool get canReceiveTicket => _dailyAdWatched < dailyMaxTickets;
  int get remainingDailyTickets => dailyMaxTickets - _dailyAdWatched;

  void initialize(String uid) {
    final today = KstDateUtils.todayString();
    if (_lastResetDate != today) {
      _dailyAdWatched = 0;
      _todayResults.clear();
      _lastResetDate = today;
    }
    notifyListeners();
  }

  Future<bool> watchAdForTicket() async {
    if (!canReceiveTicket || _isAdLoading) return false;

    _isAdLoading = true;
    notifyListeners();

    // TODO: 실제 AdMob rewarded ad 연동
    await Future.delayed(const Duration(seconds: 2));

    _isAdLoading = false;
    _availableTickets++;
    _dailyAdWatched++;
    _isRevealed = false;
    _currentResult = null;
    notifyListeners();
    return true;
  }

  Future<ScratchResult?> scratchTicket() async {
    if (_availableTickets <= 0 || _isScratching) return null;

    _isScratching = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    // 클라이언트 난수 (서버 검증 후 실제 결과 확정)
    final result = ScratchResult.generate();

    _availableTickets--;
    _currentResult = result;
    _isRevealed = true;
    _isScratching = false;
    _todayResults.add(result);
    notifyListeners();
    return result;
  }

  void resetReveal() {
    _isRevealed = false;
    _currentResult = null;
    notifyListeners();
  }

  int get todayTotalPoints =>
      _todayResults.fold(0, (sum, r) => sum + r.points);
}
