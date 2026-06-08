import 'dart:math' as math;

import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _decimalFormatter = NumberFormat('#,##0.0', 'id_ID');
  static final NumberFormat _integerFormatter = NumberFormat('#,##0', 'id_ID');
  static final DateFormat _dateFormatter = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _dateTimeFormatter =
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  static final DateFormat _timeFormatter = DateFormat('HH:mm', 'id_ID');

  static String distanceMeters(
    double? meters, {
    String placeholder = '-',
  }) {
    if (meters == null || !meters.isFinite || meters < 0) {
      return placeholder;
    }

    if (meters < 1000) {
      return '${meters.round()} m';
    }

    final kilometers = meters / 1000;
    return distanceKilometers(kilometers);
  }

  static String distanceKilometers(
    double? kilometers, {
    String placeholder = '-',
  }) {
    if (kilometers == null || !kilometers.isFinite || kilometers < 0) {
      return placeholder;
    }

    if (kilometers >= 100) {
      return '${_integerFormatter.format(kilometers.round())} km';
    }

    if (kilometers >= 10) {
      return '${kilometers.toStringAsFixed(1)} km';
    }

    return '${_decimalFormatter.format(kilometers)} km';
  }

  static String coordinate(
    double? value, {
    int fractionDigits = 6,
    String placeholder = '-',
  }) {
    if (value == null || !value.isFinite) {
      return placeholder;
    }

    return value.toStringAsFixed(fractionDigits);
  }

  static String coordinatePair(
    double? latitude,
    double? longitude, {
    int fractionDigits = 6,
    String separator = ', ',
    String placeholder = '-',
  }) {
    if (latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite) {
      return placeholder;
    }

    return '${coordinate(latitude, fractionDigits: fractionDigits)}'
        '$separator'
        '${coordinate(longitude, fractionDigits: fractionDigits)}';
  }

  static String rating(
    double? value, {
    String placeholder = '-',
  }) {
    if (value == null || !value.isFinite) {
      return placeholder;
    }

    final normalized = value.clamp(0, 5);
    return normalized.toStringAsFixed(1);
  }

  static String reviewCount(
    int? total, {
    String placeholder = '0 ulasan',
  }) {
    if (total == null || total < 0) {
      return placeholder;
    }

    return '$total ulasan';
  }

  static String openHours(
    String? value, {
    String placeholder = 'Jam belum tersedia',
  }) {
    final normalized = value?.trim() ?? '';
    return normalized.isEmpty ? placeholder : normalized;
  }

  static String phoneNumber(
    String? value, {
    String placeholder = '-',
  }) {
    final digits = _digitsOnly(value);
    if (digits.isEmpty) {
      return placeholder;
    }

    var normalized = digits;
    if (normalized.startsWith('62')) {
      normalized = '0${normalized.substring(2)}';
    }

    if (!normalized.startsWith('0')) {
      normalized = '0$normalized';
    }

    if (normalized.length <= 4) {
      return normalized;
    }

    final buffer = StringBuffer();
    for (var index = 0; index < normalized.length; index++) {
      buffer.write(normalized[index]);

      final nextIndex = index + 1;
      final shouldInsertSeparator =
          nextIndex < normalized.length &&
              (nextIndex == 4 ||
                  (nextIndex > 4 && (nextIndex - 4) % 4 == 0));

      if (shouldInsertSeparator) {
        buffer.write(' ');
      }
    }

    return buffer.toString();
  }

  static String whatsappNumber(
    String? value, {
    String placeholder = '-',
  }) {
    final digits = _digitsOnly(value);
    if (digits.isEmpty) {
      return placeholder;
    }

    if (digits.startsWith('62')) {
      return digits;
    }

    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }

    return '62$digits';
  }

  static String date(
    DateTime? value, {
    String placeholder = '-',
  }) {
    if (value == null) {
      return placeholder;
    }

    return _dateFormatter.format(value.toLocal());
  }

  static String dateTime(
    DateTime? value, {
    String placeholder = '-',
  }) {
    if (value == null) {
      return placeholder;
    }

    return _dateTimeFormatter.format(value.toLocal());
  }

  static String time(
    DateTime? value, {
    String placeholder = '-',
  }) {
    if (value == null) {
      return placeholder;
    }

    return _timeFormatter.format(value.toLocal());
  }

  static String relativeTime(
    DateTime? value, {
    String placeholder = '-',
  }) {
    if (value == null) {
      return placeholder;
    }

    final now = DateTime.now();
    final localValue = value.toLocal();
    final difference = now.difference(localValue);

    if (difference.inSeconds.abs() < 60) {
      return 'Baru saja';
    }

    if (difference.inMinutes.abs() < 60) {
      final minutes = difference.inMinutes.abs();
      return difference.isNegative
          ? 'Dalam $minutes menit'
          : '$minutes menit lalu';
    }

    if (difference.inHours.abs() < 24) {
      final hours = difference.inHours.abs();
      return difference.isNegative ? 'Dalam $hours jam' : '$hours jam lalu';
    }

    if (difference.inDays.abs() < 7) {
      final days = difference.inDays.abs();
      return difference.isNegative ? 'Dalam $days hari' : '$days hari lalu';
    }

    return date(localValue, placeholder: placeholder);
  }

  static String currency(
    num? value, {
    String symbol = 'Rp',
    String placeholder = '-',
  }) {
    if (value == null) {
      return placeholder;
    }

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '$symbol ',
      decimalDigits: 0,
    );

    return formatter.format(value);
  }

  static String shortText(
    String? value, {
    int maxLength = 80,
    String placeholder = '-',
  }) {
    final normalized = _normalizeSpaces(value);
    if (normalized.isEmpty) {
      return placeholder;
    }

    if (normalized.length <= maxLength) {
      return normalized;
    }

    return '${normalized.substring(0, math.max(0, maxLength - 1)).trim()}...';
  }

  static String titleCase(
    String? value, {
    String placeholder = '-',
  }) {
    final normalized = _normalizeSpaces(value);
    if (normalized.isEmpty) {
      return placeholder;
    }

    return normalized
        .split(' ')
        .map((word) {
          if (word.isEmpty) {
            return word;
          }

          return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  static String _digitsOnly(String? value) {
    return (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  }

  static String _normalizeSpaces(String? value) {
    return (value ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
