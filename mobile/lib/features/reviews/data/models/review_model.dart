class ReviewModel {
  final int id;
  final int bengkelId;
  final int? userId;
  final int rating;
  final String ulasan;
  final DateTime? createdAt;

  // Opsional, dipakai jika nanti data user ikut ditampilkan
  final String? userName;
  final String? userAvatar;

  const ReviewModel({
    required this.id,
    required this.bengkelId,
    this.userId,
    required this.rating,
    required this.ulasan,
    this.createdAt,
    this.userName,
    this.userAvatar,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    final userData = map['users'];

    String? parsedUserName;
    String? parsedUserAvatar;

    if (userData is Map<String, dynamic>) {
      parsedUserName = userData['username']?.toString();
      parsedUserAvatar = userData['avatar']?.toString();
    }

    return ReviewModel(
      id: _parseInt(map['id']),
      bengkelId: _parseInt(map['bengkel_id']),
      userId: map['user_id'] == null ? null : _parseInt(map['user_id']),
      rating: _parseInt(map['rating']),
      ulasan: map['ulasan']?.toString() ?? '',
      createdAt: _parseDateTime(map['created_at']),
      userName: map['user_name']?.toString() ?? parsedUserName,
      userAvatar: map['user_avatar']?.toString() ?? parsedUserAvatar,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bengkel_id': bengkelId,
      'user_id': userId,
      'rating': rating,
      'ulasan': ulasan,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'bengkel_id': bengkelId,
      'user_id': userId,
      'rating': rating,
      'ulasan': ulasan,
    };
  }

  ReviewModel copyWith({
    int? id,
    int? bengkelId,
    int? userId,
    int? rating,
    String? ulasan,
    DateTime? createdAt,
    String? userName,
    String? userAvatar,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      bengkelId: bengkelId ?? this.bengkelId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      ulasan: ulasan ?? this.ulasan,
      createdAt: createdAt ?? this.createdAt,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
    );
  }

  String get displayName {
    final name = userName?.trim();

    if (name == null || name.isEmpty) {
      return 'Pengguna UrBeng';
    }

    return name;
  }

  String get initial {
    final name = displayName.trim();

    if (name.isEmpty) return 'U';

    return name[0].toUpperCase();
  }

  String get tanggalFormat {
    if (createdAt == null) return '-';

    final day = createdAt!.day.toString().padLeft(2, '0');
    final month = createdAt!.month.toString().padLeft(2, '0');
    final year = createdAt!.year.toString();

    return '$day/$month/$year';
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    return DateTime.tryParse(value.toString());
  }
}