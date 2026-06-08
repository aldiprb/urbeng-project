import '../constants/app_strings.dart';

typedef StringValidator = String? Function(String? value);

class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );

  static final RegExp _whatsAppRegex = RegExp(
    r'^(?:\+62|62|0)8[1-9][0-9]{6,11}$',
  );

  static StringValidator compose(List<StringValidator> validators) {
    return (value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) {
          return result;
        }
      }

      return null;
    };
  }

  static String? required(
    String? value, {
    String? message,
  }) {
    if (_isBlank(value)) {
      return message ?? AppStrings.validationRequired;
    }

    return null;
  }

  static String? email(
    String? value, {
    bool isRequired = true,
    String? requiredMessage,
    String? invalidMessage,
  }) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) {
      return isRequired
          ? requiredMessage ?? AppStrings.validationRequired
          : null;
    }

    if (!_emailRegex.hasMatch(normalized)) {
      return invalidMessage ?? AppStrings.validationEmail;
    }

    return null;
  }

  static String? password(
    String? value, {
    bool isRequired = true,
    int minLength = 8,
    String? requiredMessage,
    String? invalidMessage,
  }) {
    final normalized = value ?? '';
    if (normalized.trim().isEmpty) {
      return isRequired
          ? requiredMessage ?? AppStrings.validationRequired
          : null;
    }

    if (normalized.length < minLength) {
      return invalidMessage ?? AppStrings.validationPassword;
    }

    return null;
  }

  static String? confirmPassword(
    String? value, {
    required String password,
    String? requiredMessage,
    String? mismatchMessage,
  }) {
    final requiredValidation = required(
      value,
      message: requiredMessage,
    );
    if (requiredValidation != null) {
      return requiredValidation;
    }

    if ((value ?? '') != password) {
      return mismatchMessage ?? AppStrings.validationPasswordMatch;
    }

    return null;
  }

  static String? fullName(
    String? value, {
    int minLength = 3,
  }) {
    final requiredValidation = required(value);
    if (requiredValidation != null) {
      return requiredValidation;
    }

    if (_normalize(value).length < minLength) {
      return 'Nama minimal $minLength karakter.';
    }

    return null;
  }

  static String? whatsappNumber(
    String? value, {
    bool isRequired = true,
    String? requiredMessage,
    String? invalidMessage,
  }) {
    final normalized = _digitsOnly(value);
    if (normalized.isEmpty) {
      return isRequired
          ? requiredMessage ?? AppStrings.validationRequired
          : null;
    }

    final formatted = normalized.startsWith('62')
        ? normalized
        : normalized.startsWith('0')
            ? normalized
            : '0$normalized';

    if (!_whatsAppRegex.hasMatch(formatted)) {
      return invalidMessage ?? 'Nomor WhatsApp tidak valid.';
    }

    return null;
  }

  static String? workshopName(
    String? value, {
    int minLength = 3,
  }) {
    final requiredValidation = required(value);
    if (requiredValidation != null) {
      return requiredValidation;
    }

    if (_normalize(value).length < minLength) {
      return 'Nama bengkel minimal $minLength karakter.';
    }

    return null;
  }

  static String? address(
    String? value, {
    int minLength = 8,
  }) {
    final requiredValidation = required(value);
    if (requiredValidation != null) {
      return requiredValidation;
    }

    if (_normalize(value).length < minLength) {
      return 'Alamat minimal $minLength karakter.';
    }

    return null;
  }

  static String? operatingHours(
    String? value, {
    bool isRequired = true,
  }) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) {
      return isRequired ? AppStrings.validationRequired : null;
    }

    if (normalized.length < 5) {
      return 'Jam operasional belum lengkap.';
    }

    return null;
  }

  static String? review(
    String? value, {
    bool isRequired = true,
    int minLength = 8,
  }) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) {
      return isRequired ? AppStrings.validationRequired : null;
    }

    if (normalized.length < minLength) {
      return 'Ulasan minimal $minLength karakter.';
    }

    return null;
  }

  static String? reportDescription(
    String? value, {
    bool isRequired = true,
    int minLength = 8,
  }) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) {
      return isRequired ? AppStrings.validationRequired : null;
    }

    if (normalized.length < minLength) {
      return 'Laporan minimal $minLength karakter.';
    }

    return null;
  }

  static String? searchKeyword(
    String? value, {
    bool isRequired = false,
  }) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) {
      return isRequired ? 'Masukkan kata kunci pencarian.' : null;
    }

    if (normalized.length < 2) {
      return 'Kata kunci minimal 2 karakter.';
    }

    return null;
  }

  static String? latitude(
    String? value, {
    bool isRequired = true,
  }) {
    final number = _parseCoordinate(
      value,
    );
    if (number == null) {
      return _isBlank(value) && !isRequired
          ? null
          : _coordinateMessage(value, 'Latitude');
    }

    if (number < -90 || number > 90) {
      return 'Latitude harus berada di antara -90 dan 90.';
    }

    return null;
  }

  static String? longitude(
    String? value, {
    bool isRequired = true,
  }) {
    final number = _parseCoordinate(
      value,
    );
    if (number == null) {
      return _isBlank(value) && !isRequired
          ? null
          : _coordinateMessage(value, 'Longitude');
    }

    if (number < -180 || number > 180) {
      return 'Longitude harus berada di antara -180 dan 180.';
    }

    return null;
  }

  static String? rating(
    double? value, {
    bool isRequired = true,
  }) {
    if (value == null) {
      return isRequired ? 'Rating wajib dipilih.' : null;
    }

    if (value < 1 || value > 5) {
      return 'Rating harus berada di antara 1 sampai 5.';
    }

    return null;
  }

  static String? requiredObject<T>(
    T? value, {
    String? message,
  }) {
    if (value == null) {
      return message ?? AppStrings.validationRequired;
    }

    return null;
  }

  static double? _parseCoordinate(String? value) {
    final normalized = _normalize(value).replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }

    return double.tryParse(normalized);
  }

  static String _coordinateMessage(String? value, String label) {
    if (_isBlank(value)) {
      return AppStrings.validationRequired;
    }

    return '$label tidak valid.';
  }

  static String _normalize(String? value) {
    return value?.trim() ?? '';
  }

  static String _digitsOnly(String? value) {
    return (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  }

  static bool _isBlank(String? value) {
    return _normalize(value).isEmpty;
  }
}
