import 'user_model.dart';

class AuthResponse {
  final int status;
  final String message;
  final String? token;
  final UserModel? user;

  /// Field praktis agar LoginPage bisa langsung menyimpan user login
  /// tanpa tergantung struktur UserModel.
  final int? userId;
  final String? userName;
  final String? userEmail;
  final String? userRole;

  AuthResponse({
    required this.status,
    required this.message,
    this.token,
    this.user,
    this.userId,
    this.userName,
    this.userEmail,
    this.userRole,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final dataNode = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : null;

    final rawUser = _extractUser(json, dataNode);

    return AuthResponse(
      status: _parseStatus(json),
      message: _parseMessage(json),
      token: dataNode?['token']?.toString() ??
          dataNode?['access_token']?.toString() ??
          json['token']?.toString() ??
          json['access_token']?.toString(),
      user: _parseUser(rawUser),
      userId: _parseInt(
        rawUser?['id'] ??
            rawUser?['user_id'] ??
            rawUser?['userId'],
      ),
      userName: (rawUser?['username'] ??
              rawUser?['nama'] ??
              rawUser?['name'] ??
              rawUser?['full_name'])
          ?.toString(),
      userEmail: rawUser?['email']?.toString(),
      userRole: rawUser?['role']?.toString(),
    );
  }

  bool get isSuccess => status >= 200 && status < 300;

  static Map<String, dynamic>? _extractUser(
    Map<String, dynamic> json,
    Map<String, dynamic>? dataNode,
  ) {
    final possibleUser = dataNode?['user'] ??
        json['user'] ??
        dataNode?['data'] ??
        json['data_user'];

    if (possibleUser is Map<String, dynamic>) {
      return possibleUser;
    }

    /// Beberapa API mengirim user langsung di root JSON.
    if (json.containsKey('id') && json.containsKey('email')) {
      return json;
    }

    /// Beberapa API mengirim user langsung di data.
    if (dataNode != null &&
        dataNode.containsKey('id') &&
        dataNode.containsKey('email')) {
      return dataNode;
    }

    return null;
  }

  static UserModel? _parseUser(Map<String, dynamic>? userJson) {
    if (userJson == null) return null;

    try {
      return UserModel.fromJson(userJson);
    } catch (_) {
      return null;
    }
  }

  static int _parseStatus(Map<String, dynamic> json) {
    final rawStatus = json['status'] ?? json['code'] ?? json['statusCode'];

    if (rawStatus is int) return rawStatus;

    if (rawStatus is String) {
      return int.tryParse(rawStatus) ?? 200;
    }

    if (json['success'] == true) return 200;

    return 200;
  }

  static String _parseMessage(Map<String, dynamic> json) {
    final messages = json['messages'];

    if (messages is String) {
      return messages;
    }

    if (messages is Map) {
      return messages['success']?.toString() ??
          messages['error']?.toString() ??
          messages['message']?.toString() ??
          'Berhasil';
    }

    return json['message']?.toString() ?? 'Berhasil';
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();

    return int.tryParse(value.toString());
  }
}