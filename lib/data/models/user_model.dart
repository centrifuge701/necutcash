// lib/data/models/user_model.dart

/// 네컷캐시 사용자 모델 (Firebase stub 버전)
class UserModel {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String loginProvider;
  final int currentPoints;
  final int totalAccumulatedPoints;
  final DateTime createdAt;
  final String status;

  const UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.loginProvider,
    required this.currentPoints,
    required this.totalAccumulatedPoints,
    required this.createdAt,
    required this.status,
  });

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? loginProvider,
    int? currentPoints,
    int? totalAccumulatedPoints,
    DateTime? createdAt,
    String? status,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      loginProvider: loginProvider ?? this.loginProvider,
      currentPoints: currentPoints ?? this.currentPoints,
      totalAccumulatedPoints:
          totalAccumulatedPoints ?? this.totalAccumulatedPoints,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  String get formattedPoints {
    final n = currentPoints;
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}kP';
    }
    return '${n}P';
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'display_name': displayName,
      'photo_url': photoUrl,
      'login_provider': loginProvider,
      'current_points': currentPoints,
      'total_accumulated_points': totalAccumulatedPoints,
      'created_at': createdAt.toIso8601String(),
      'status': status,
    };
  }
}
