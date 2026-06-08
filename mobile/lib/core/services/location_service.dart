import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../constants/app_strings.dart';
import 'storage_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  final storageService = ref.watch(storageServiceProvider);

  return LocationService(
    storageService: storageService,
  );
});

class LocationService {
  LocationService({
    required StorageService storageService,
  }) : _storageService = storageService;

  static const LocationSettings _defaultLocationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  final StorageService _storageService;

  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  Future<LocationPermission> ensurePermissionGranted() async {
    final servicesEnabled = await isLocationServiceEnabled();
    if (!servicesEnabled) {
      throw const LocationException(
        message: AppStrings.locationServiceDisabled,
      );
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(
        message: AppStrings.locationPermissionDenied,
      );
    }

    return permission;
  }

  Future<AppLocation> getCurrentLocation({
    bool cacheResult = true,
    LocationSettings locationSettings = _defaultLocationSettings,
    Duration? timeLimit = const Duration(seconds: 15),
  }) async {
    await ensurePermissionGranted();

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      ).timeout(timeLimit ?? const Duration(seconds: 15));

      final location = AppLocation.fromPosition(
        position,
        source: LocationSource.live,
      );

      if (cacheResult) {
        await _cacheLocation(location);
      }

      return location;
    } on LocationException {
      rethrow;
    } on Exception {
      throw const LocationException(
        message: AppStrings.genericError,
      );
    }
  }

  Future<AppLocation?> getDeviceLastKnownLocation({
    bool cacheResult = true,
  }) async {
    final servicesEnabled = await isLocationServiceEnabled();
    if (!servicesEnabled) {
      return null;
    }

    try {
      final permission = await checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getLastKnownPosition();
      if (position == null) {
        return null;
      }

      final location = AppLocation.fromPosition(
        position,
        source: LocationSource.deviceLastKnown,
      );

      if (cacheResult) {
        await _cacheLocation(location);
      }

      return location;
    } catch (_) {
      return null;
    }
  }

  Future<AppLocation?> getCachedLocation() async {
    final cached = await _storageService.getLastKnownLocation();
    if (cached == null) {
      return null;
    }

    return AppLocation(
      latitude: cached.latitude,
      longitude: cached.longitude,
      source: LocationSource.cache,
    );
  }

  Future<AppLocation> getBestAvailableLocation({
    bool allowDeviceLastKnown = true,
    bool allowCachedLocation = true,
    Duration? timeLimit = const Duration(seconds: 15),
  }) async {
    try {
      return await getCurrentLocation(timeLimit: timeLimit);
    } on LocationException catch (error) {
      if (allowDeviceLastKnown) {
        final lastKnown = await getDeviceLastKnownLocation();
        if (lastKnown != null) {
          return lastKnown;
        }
      }

      if (allowCachedLocation) {
        final cached = await getCachedLocation();
        if (cached != null) {
          return cached;
        }
      }

      throw error;
    }
  }

  Future<void> clearCachedLocation() {
    return _storageService.clearLastKnownLocation();
  }

  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  double distanceInMetersBetween(
    LatLng start,
    LatLng end,
  ) {
    return Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
  }

  double distanceInKilometersBetween(
    LatLng start,
    LatLng end,
  ) {
    return distanceInMetersBetween(start, end) / 1000;
  }

  double distanceFromUserInMeters(
    AppLocation userLocation,
    LatLng bengkelLocation,
  ) {
    return distanceInMetersBetween(userLocation.latLng, bengkelLocation);
  }

  double distanceFromUserInKilometers(
    AppLocation userLocation,
    LatLng bengkelLocation,
  ) {
    return distanceFromUserInMeters(userLocation, bengkelLocation) / 1000;
  }

  List<T> sortByDistance<T>(
    List<T> items, {
    required AppLocation userLocation,
    required LatLng Function(T item) locationSelector,
  }) {
    final sortedItems = List<T>.from(items);
    sortedItems.sort((first, second) {
      final firstDistance = distanceFromUserInMeters(
        userLocation,
        locationSelector(first),
      );
      final secondDistance = distanceFromUserInMeters(
        userLocation,
        locationSelector(second),
      );

      return firstDistance.compareTo(secondDistance);
    });

    return sortedItems;
  }

  Future<void> _cacheLocation(AppLocation location) {
    return _storageService.saveLastKnownLocation(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }
}

class AppLocation {
  const AppLocation({
    required this.latitude,
    required this.longitude,
    required this.source,
    this.accuracy,
    this.altitude,
    this.heading,
    this.speed,
    this.timestamp,
  });

  final double latitude;
  final double longitude;
  final LocationSource source;
  final double? accuracy;
  final double? altitude;
  final double? heading;
  final double? speed;
  final DateTime? timestamp;

  LatLng get latLng => LatLng(latitude, longitude);

  factory AppLocation.fromPosition(
    Position position, {
    required LocationSource source,
  }) {
    return AppLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      source: source,
      accuracy: position.accuracy,
      altitude: position.altitude,
      heading: position.heading,
      speed: position.speed,
      timestamp: position.timestamp,
    );
  }
}

enum LocationSource {
  live,
  deviceLastKnown,
  cache,
}

class LocationException implements Exception {
  const LocationException({
    required this.message,
  });

  final String message;

  @override
  String toString() => 'LocationException(message: $message)';
}
