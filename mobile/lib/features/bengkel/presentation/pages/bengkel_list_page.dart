import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/bengkel_model.dart';
import '../../data/repositories/bengkel_repository.dart';
import '../../../../shared/widgets/loading_widget.dart';
import 'bengkel_detail_page.dart';

final bengkelRepositoryProvider = Provider<BengkelRepository>((ref) {
  return BengkelRepository();
});

final bengkelListProvider =
    FutureProvider.autoDispose<List<BengkelModel>>((ref) async {
  final repository = ref.read(bengkelRepositoryProvider);
  return repository.getBengkelList();
});

class BengkelListPage extends ConsumerStatefulWidget {
  const BengkelListPage({super.key});

  @override
  ConsumerState<BengkelListPage> createState() => _BengkelListPageState();
}

class _BengkelListPageState extends ConsumerState<BengkelListPage> {
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color crimsonDark = Color(0xFF991B1B);
  static const Color crimsonLight = Color(0xFFFFF1F2);
  static const Color crimsonBorder = Color(0xFFFECACA);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE5E7EB);

  static const LatLng medanCenter = LatLng(3.5952, 98.6722);

  Position? _userPosition;
  BengkelModel? _selectedBengkel;

  List<BengkelModel>? _nearbyBengkelList;
  List<LatLng> _routeLine = [];

  bool _isGettingLocation = false;
  bool _isLoadingRoute = false;
  bool _isLoadingNearby = false;

  String _query = '';
  int _selectedRadiusKm = 5;

  int get _radiusMeter => _selectedRadiusKm * 1000;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_userPosition != null) {
      await _loadNearbyBengkel();
    } else {
      ref.invalidate(bengkelListProvider);
      await ref.read(bengkelListProvider.future);
    }
  }

  Future<bool> _getUserLocation() async {
    try {
      setState(() {
        _isGettingLocation = true;
      });

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS belum aktif. Aktifkan lokasi perangkat dulu.'),
          ),
        );

        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin lokasi ditolak.'),
          ),
        );

        return false;
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin lokasi ditolak permanen. Buka pengaturan browser/perangkat.',
            ),
          ),
        );

        return false;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _userPosition = position;
        _selectedBengkel = null;
        _routeLine = [];
      });

      _mapController.move(
        LatLng(position.latitude, position.longitude),
        _selectedRadiusKm == 5 ? 13.3 : 12.4,
      );

      await _loadNearbyBengkel();

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil lokasi: $e'),
        ),
      );

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  Future<void> _loadNearbyBengkel() async {
    if (_userPosition == null) return;

    try {
      setState(() {
        _isLoadingNearby = true;
      });

      final repository = ref.read(bengkelRepositoryProvider);

      final result = await repository.getBengkelTerdekat(
        lat: _userPosition!.latitude,
        lng: _userPosition!.longitude,
        radius: _selectedRadiusKm,
        query: _query,
      );

      setState(() {
        _nearbyBengkelList = result;
      });

      _fitMapToRadiusAndMarkers(result);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat bengkel radius $_selectedRadiusKm km: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingNearby = false;
        });
      }
    }
  }

  Future<void> _changeRadius(int radiusKm) async {
    if (_selectedRadiusKm == radiusKm) return;

    setState(() {
      _selectedRadiusKm = radiusKm;
      _selectedBengkel = null;
      _routeLine = [];
    });

    if (_userPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Radius $radiusKm km dipilih. Aktifkan lokasi untuk melihat area radius.',
          ),
        ),
      );
      return;
    }

    await _loadNearbyBengkel();
  }

  void _fitMapToRadiusAndMarkers(List<BengkelModel> bengkelList) {
    if (_userPosition == null) return;

    final points = <LatLng>[
      LatLng(_userPosition!.latitude, _userPosition!.longitude),
      ..._buildRadiusPolygon(
        _userPosition!.latitude,
        _userPosition!.longitude,
        _radiusMeter.toDouble(),
      ),
      ...bengkelList
          .where((bengkel) => bengkel.latitude != 0 && bengkel.longitude != 0)
          .map((bengkel) => LatLng(bengkel.latitude, bengkel.longitude)),
    ];

    if (points.isEmpty) return;

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(48),
      ),
    );
  }

  List<BengkelModel> _filterBengkel(List<BengkelModel> list) {
    final q = _query.trim().toLowerCase();

    final filtered = list.where((bengkel) {
      if (q.isEmpty) return true;

      final combined = [
        bengkel.nama,
        bengkel.alamat,
        bengkel.kecamatan,
        bengkel.kategori,
        bengkel.noWhatsapp ?? '',
      ].join(' ').toLowerCase();

      return combined.contains(q);
    }).toList();

    if (_userPosition != null) {
      filtered.sort((a, b) {
        final da = _distanceToBengkel(a);
        final db = _distanceToBengkel(b);
        return da.compareTo(db);
      });
    }

    return filtered;
  }

  double _distanceToBengkel(BengkelModel bengkel) {
    if (_userPosition == null) {
      return bengkel.jarakMeter ?? 0;
    }

    return Geolocator.distanceBetween(
      _userPosition!.latitude,
      _userPosition!.longitude,
      bengkel.latitude,
      bengkel.longitude,
    );
  }

  String _formatDistance(BengkelModel bengkel) {
    if (_userPosition == null) {
      return 'Aktifkan lokasi';
    }

    final distance = _distanceToBengkel(bengkel);

    if (distance < 1000) {
      return '${distance.round()} m';
    }

    return '${(distance / 1000).toStringAsFixed(2)} km';
  }

  String _estimateTravelTime(BengkelModel bengkel) {
    if (_userPosition == null) return '-';

    final distance = _distanceToBengkel(bengkel);
    final minutes = math.max(1, (distance / 350).round());

    return '±$minutes menit';
  }

  void _selectBengkel(BengkelModel bengkel) {
    setState(() {
      _selectedBengkel = bengkel;
    });

    if (bengkel.latitude != 0 && bengkel.longitude != 0) {
      _mapController.move(
        LatLng(bengkel.latitude, bengkel.longitude),
        16,
      );
    }
  }

  Future<void> _handleRouteButton(BengkelModel bengkel) async {
    if (_userPosition == null) {
      final success = await _getUserLocation();

      if (!success || _userPosition == null) {
        return;
      }
    }

    await _loadRouteToBengkel(bengkel);
  }

  Future<void> _loadRouteToBengkel(BengkelModel bengkel) async {
    if (_userPosition == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aktifkan lokasi dulu untuk melihat rute.'),
        ),
      );

      return;
    }

    if (bengkel.latitude == 0 || bengkel.longitude == 0) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Koordinat bengkel tidak valid.'),
        ),
      );

      return;
    }

    try {
      setState(() {
        _isLoadingRoute = true;
        _selectedBengkel = bengkel;
        _routeLine = [];
      });

      final startLng = _userPosition!.longitude;
      final startLat = _userPosition!.latitude;
      final endLng = bengkel.longitude;
      final endLat = bengkel.latitude;

      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '$startLng,$startLat;$endLng,$endLat'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil rute dari OSRM.');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = data['routes'];

      if (routes is! List || routes.isEmpty) {
        throw Exception('Rute tidak ditemukan.');
      }

      final geometry = routes.first['geometry'];
      final coordinates = geometry['coordinates'];

      if (coordinates is! List || coordinates.isEmpty) {
        throw Exception('Koordinat rute tidak tersedia.');
      }

      final points = coordinates.map<LatLng>((coord) {
        final lng = (coord[0] as num).toDouble();
        final lat = (coord[1] as num).toDouble();

        return LatLng(lat, lng);
      }).toList();

      setState(() {
        _routeLine = points;
      });

      if (points.isNotEmpty) {
        final bounds = LatLngBounds.fromPoints(points);

        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(80),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _routeLine = [
          LatLng(_userPosition!.latitude, _userPosition!.longitude),
          LatLng(bengkel.latitude, bengkel.longitude),
        ];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat rute jalan. Ditampilkan garis langsung. Detail: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRoute = false;
        });
      }
    }
  }

  void _openDetail(BengkelModel bengkel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BengkelDetailPage(
          bengkel: bengkel,
        ),
      ),
    );
  }

  Future<void> _openWhatsapp(BengkelModel bengkel) async {
    final rawPhone = bengkel.noWhatsapp ?? '';
    final cleaned = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleaned.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor WhatsApp bengkel tidak tersedia.'),
        ),
      );

      return;
    }

    final phone = cleaned.startsWith('0')
        ? '62${cleaned.substring(1)}'
        : cleaned.startsWith('62')
            ? cleaned
            : '62$cleaned';

    final message = Uri.encodeComponent(
      'Halo ${bengkel.nama}, saya menemukan bengkel Anda melalui aplikasi UrBeng.',
    );

    final uri = Uri.parse('https://wa.me/$phone?text=$message');

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka WhatsApp.'),
        ),
      );
    }
  }

  Future<void> _openGoogleMapsRoute(BengkelModel bengkel) async {
    final destination = '${bengkel.latitude},${bengkel.longitude}';

    Uri uri;

    if (_userPosition != null) {
      final origin = '${_userPosition!.latitude},${_userPosition!.longitude}';

      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destination&travelmode=driving',
      );
    } else {
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$destination',
      );
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka Google Maps.'),
        ),
      );
    }
  }

  List<LatLng> _buildRadiusPolygon(
    double centerLat,
    double centerLng,
    double radiusMeters, {
    int segments = 72,
  }) {
    final points = <LatLng>[];

    const earthRadius = 6378137.0;

    final latRad = centerLat * math.pi / 180.0;
    final lngRad = centerLng * math.pi / 180.0;
    final angularDistance = radiusMeters / earthRadius;

    for (int i = 0; i < segments; i++) {
      final bearing = 2 * math.pi * i / segments;

      final pointLat = math.asin(
        math.sin(latRad) * math.cos(angularDistance) +
            math.cos(latRad) * math.sin(angularDistance) * math.cos(bearing),
      );

      final pointLng = lngRad +
          math.atan2(
            math.sin(bearing) *
                math.sin(angularDistance) *
                math.cos(latRad),
            math.cos(angularDistance) - math.sin(latRad) * math.sin(pointLat),
          );

      points.add(
        LatLng(
          pointLat * 180.0 / math.pi,
          pointLng * 180.0 / math.pi,
        ),
      );
    }

    return points;
  }

  List<Marker> _buildMarkers(List<BengkelModel> bengkelList) {
    final markers = <Marker>[];

    if (_userPosition != null) {
      markers.add(
        Marker(
          point: LatLng(
            _userPosition!.latitude,
            _userPosition!.longitude,
          ),
          width: 46,
          height: 46,
          child: const _UserMarker(),
        ),
      );
    }

    for (final bengkel in bengkelList) {
      if (bengkel.latitude == 0 || bengkel.longitude == 0) continue;

      final isSelected = _selectedBengkel?.id == bengkel.id;

      markers.add(
        Marker(
          point: LatLng(bengkel.latitude, bengkel.longitude),
          width: isSelected ? 58 : 48,
          height: isSelected ? 58 : 48,
          child: GestureDetector(
            onTap: () => _selectBengkel(bengkel),
            child: _BengkelMarker(
              selected: isSelected,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final bengkelState = ref.watch(bengkelListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: bengkelState.when(
          loading: () {
            return const Center(
              child: AppLoadingWidget(
                message: 'Memuat data bengkel...',
              ),
            );
          },
          error: (error, stackTrace) {
            return _ErrorView(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(bengkelListProvider);
              },
            );
          },
          data: (allBengkelList) {
            final sourceList = _nearbyBengkelList ?? allBengkelList;
            final filtered = _filterBengkel(sourceList);
            final isDesktop = MediaQuery.of(context).size.width >= 900;

            return RefreshIndicator(
              color: crimsonRed,
              onRefresh: _refresh,
              child: isDesktop
                  ? _DesktopLayout(
                      map: _buildMap(filtered),
                      panel: _buildListPanel(filtered),
                    )
                  : _MobileLayout(
                      map: _buildMap(filtered),
                      panel: _buildListPanel(filtered),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMap(List<BengkelModel> bengkelList) {
    final radiusPolygon = _userPosition == null
        ? <LatLng>[]
        : _buildRadiusPolygon(
            _userPosition!.latitude,
            _userPosition!.longitude,
            _radiusMeter.toDouble(),
          );

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFE5E7EB),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: medanCenter,
          initialZoom: 12.5,
          minZoom: 5,
          maxZoom: 19,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.urbeng.app',
          ),

          if (_userPosition != null)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: LatLng(
                    _userPosition!.latitude,
                    _userPosition!.longitude,
                  ),
                  radius: _radiusMeter.toDouble(),
                  useRadiusInMeter: true,
                  color: crimsonRed.withValues(alpha: 0.12),
                  borderColor: crimsonRed.withValues(alpha: 0.85),
                  borderStrokeWidth: 2,
                ),
              ],
            ),

          if (radiusPolygon.isNotEmpty)
            PolygonLayer(
              polygons: [
                Polygon(
                  points: radiusPolygon,
                  color: Colors.transparent,
                  borderColor: crimsonDark.withValues(alpha: 0.70),
                  borderStrokeWidth: 1.5,
                ),
              ],
            ),

          if (_routeLine.isNotEmpty)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: _routeLine,
                  color: crimsonRed,
                  strokeWidth: 5,
                ),
              ],
            ),

          MarkerLayer(
            markers: _buildMarkers(bengkelList),
          ),

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                _MapTopBar(
                  controller: _searchController,
                  isGettingLocation: _isGettingLocation,
                  onSearch: () async {
                    setState(() {
                      _query = _searchController.text.trim();
                    });

                    if (_userPosition != null) {
                      await _loadNearbyBengkel();
                    }
                  },
                  onLocation: _getUserLocation,
                ),
                const SizedBox(height: 10),
                _RadiusSelector(
                  selectedRadiusKm: _selectedRadiusKm,
                  isLoading: _isLoadingNearby,
                  onChanged: _changeRadius,
                ),
              ],
            ),
          ),

          if (_selectedBengkel != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _RouteInfoCard(
                bengkel: _selectedBengkel!,
                distance: _formatDistance(_selectedBengkel!),
                estimatedTime: _estimateTravelTime(_selectedBengkel!),
                hasUserLocation: _userPosition != null,
                isLoadingRoute: _isLoadingRoute,
                hasRoute: _routeLine.isNotEmpty,
                onDetail: () => _openDetail(_selectedBengkel!),
                onWhatsapp: () => _openWhatsapp(_selectedBengkel!),
                onGoogleMaps: () => _openGoogleMapsRoute(_selectedBengkel!),
                onRoute: () => _handleRouteButton(_selectedBengkel!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildListPanel(List<BengkelModel> bengkelList) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: border),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Find Workshop',
                    style: TextStyle(
                      color: ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (_userPosition != null)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: crimsonBorder),
                    ),
                    child: Text(
                      'Radius $_selectedRadiusKm km',
                      style: const TextStyle(
                        color: crimsonRed,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: crimsonLight,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: crimsonBorder),
                  ),
                  child: Text(
                    '${bengkelList.length} bengkel',
                    style: const TextStyle(
                      color: crimsonRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoadingNearby
                ? const Center(
                    child: CircularProgressIndicator(
                      color: crimsonRed,
                    ),
                  )
                : bengkelList.isEmpty
                    ? const _EmptyView()
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: bengkelList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final bengkel = bengkelList[index];

                          return _BengkelCard(
                            bengkel: bengkel,
                            selected: _selectedBengkel?.id == bengkel.id,
                            distance: _formatDistance(bengkel),
                            estimatedTime: _estimateTravelTime(bengkel),
                            isLoadingRoute: _isLoadingRoute &&
                                _selectedBengkel?.id == bengkel.id,
                            onTap: () => _selectBengkel(bengkel),
                            onDetail: () => _openDetail(bengkel),
                            onWhatsapp: () => _openWhatsapp(bengkel),
                            onRoute: () => _handleRouteButton(bengkel),
                            onGoogleMaps: () => _openGoogleMapsRoute(bengkel),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _RadiusSelector extends StatelessWidget {
  final int selectedRadiusKm;
  final bool isLoading;
  final ValueChanged<int> onChanged;

  const _RadiusSelector({
    required this.selectedRadiusKm,
    required this.isLoading,
    required this.onChanged,
  });


  static const Color muted = _BengkelListPageState.muted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(999),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Radius:',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _RadiusChip(
              label: '5 km',
              active: selectedRadiusKm == 5,
              enabled: !isLoading,
              onTap: () => onChanged(5),
            ),
            const SizedBox(width: 8),
            _RadiusChip(
              label: '10 km',
              active: selectedRadiusKm == 10,
              enabled: !isLoading,
              onTap: () => onChanged(10),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadiusChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const _RadiusChip({
    required this.label,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  static const Color crimsonRed = _BengkelListPageState.crimsonRed;
  static const Color crimsonBorder = _BengkelListPageState.crimsonBorder;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? crimsonRed : Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? crimsonRed : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? crimsonRed : crimsonBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : crimsonRed,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  final Widget map;
  final Widget panel;

  const _DesktopLayout({
    required this.map,
    required this.panel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Row(
        children: [
          SizedBox(
            width: 390,
            child: panel,
          ),
          Expanded(
            child: map,
          ),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final Widget map;
  final Widget panel;

  const _MobileLayout({
    required this.map,
    required this.panel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mapHeight = constraints.maxHeight * 0.52;

        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Column(
            children: [
              SizedBox(
                height: mapHeight,
                width: double.infinity,
                child: map,
              ),
              Expanded(
                child: panel,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MapTopBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isGettingLocation;
  final VoidCallback onSearch;
  final VoidCallback onLocation;

  const _MapTopBar({
    required this.controller,
    required this.isGettingLocation,
    required this.onSearch,
    required this.onLocation,
  });

  static const Color muted = _BengkelListPageState.muted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch(),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                decoration: const InputDecoration(
                  hintText: 'Cari bengkel, kecamatan, layanan...',
                  hintStyle: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: muted,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _RoundMapButton(
            icon: Icons.search_rounded,
            onTap: onSearch,
          ),
          const SizedBox(width: 10),
          _RoundMapButton(
            icon: isGettingLocation
                ? Icons.hourglass_top_rounded
                : Icons.my_location_rounded,
            onTap: isGettingLocation ? null : onLocation,
          ),
        ],
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _RoundMapButton({
    required this.icon,
    required this.onTap,
  });

  static const Color crimsonRed = _BengkelListPageState.crimsonRed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: crimsonRed,
      borderRadius: BorderRadius.circular(14),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            color: Colors.white,
            size: 21,
          ),
        ),
      ),
    );
  }
}

class _RouteInfoCard extends StatelessWidget {
  final BengkelModel bengkel;
  final String distance;
  final String estimatedTime;
  final bool hasUserLocation;
  final bool isLoadingRoute;
  final bool hasRoute;
  final VoidCallback onDetail;
  final VoidCallback onWhatsapp;
  final VoidCallback onGoogleMaps;
  final VoidCallback onRoute;

  const _RouteInfoCard({
    required this.bengkel,
    required this.distance,
    required this.estimatedTime,
    required this.hasUserLocation,
    required this.isLoadingRoute,
    required this.hasRoute,
    required this.onDetail,
    required this.onWhatsapp,
    required this.onGoogleMaps,
    required this.onRoute,
  });

  static const Color crimsonRed = _BengkelListPageState.crimsonRed;
  static const Color crimsonLight = _BengkelListPageState.crimsonLight;
  static const Color crimsonBorder = _BengkelListPageState.crimsonBorder;
  static const Color ink = _BengkelListPageState.ink;
  static const Color muted = _BengkelListPageState.muted;

  @override
  Widget build(BuildContext context) {
    final routeText = isLoadingRoute
        ? 'Memuat rute...'
        : hasRoute
            ? 'Rute jalan aktif'
            : hasUserLocation
                ? distance
                : 'Lokasi belum aktif';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 14,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: crimsonBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bengkel.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${bengkel.alamat}, ${bengkel.kecamatan}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _MiniChip(
                  icon: Icons.route_rounded,
                  text: routeText,
                ),
                const SizedBox(width: 8),
                _MiniChip(
                  icon: Icons.timer_rounded,
                  text: estimatedTime,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SmallButton(
                    label: isLoadingRoute ? 'Loading' : 'Rute',
                    icon: Icons.near_me_rounded,
                    background: crimsonRed,
                    foreground: Colors.white,
                    onTap: onRoute,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SmallButton(
                    label: 'Detail',
                    icon: Icons.info_outline_rounded,
                    background: crimsonRed,
                    foreground: Colors.white,
                    onTap: onDetail,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SmallButton(
                    label: 'Maps',
                    icon: Icons.map_rounded,
                    background: crimsonLight,
                    foreground: crimsonRed,
                    onTap: onGoogleMaps,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SmallButton(
                    label: 'WA',
                    icon: Icons.chat_rounded,
                    background: const Color(0xFF16A34A),
                    foreground: Colors.white,
                    onTap: onWhatsapp,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BengkelCard extends StatelessWidget {
  final BengkelModel bengkel;
  final bool selected;
  final String distance;
  final String estimatedTime;
  final bool isLoadingRoute;
  final VoidCallback onTap;
  final VoidCallback onDetail;
  final VoidCallback onWhatsapp;
  final VoidCallback onRoute;
  final VoidCallback onGoogleMaps;

  const _BengkelCard({
    required this.bengkel,
    required this.selected,
    required this.distance,
    required this.estimatedTime,
    required this.isLoadingRoute,
    required this.onTap,
    required this.onDetail,
    required this.onWhatsapp,
    required this.onRoute,
    required this.onGoogleMaps,
  });

  static const Color crimsonRed = _BengkelListPageState.crimsonRed;
  static const Color crimsonLight = _BengkelListPageState.crimsonLight;
  static const Color ink = _BengkelListPageState.ink;
  static const Color muted = _BengkelListPageState.muted;
  static const Color border = _BengkelListPageState.border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? crimsonLight : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: crimsonRed.withValues(alpha: 0.08),
        highlightColor: crimsonRed.withValues(alpha: 0.04),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? crimsonRed : border,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: selected ? 0.08 : 0.04),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WorkshopThumbnail(
                    imageUrl: bengkel.imageUrl,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bengkel.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${bengkel.alamat}, ${bengkel.kecamatan}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _MiniChip(
                              icon: Icons.star_rounded,
                              text: bengkel.rating.toStringAsFixed(1),
                            ),
                            _MiniChip(
                              icon: Icons.route_rounded,
                              text: distance,
                            ),
                            _MiniChip(
                              icon: Icons.timer_rounded,
                              text: estimatedTime,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SmallButton(
                      label: isLoadingRoute ? 'Memuat...' : 'Rute',
                      icon: Icons.near_me_rounded,
                      background: crimsonRed,
                      foreground: Colors.white,
                      onTap: onRoute,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SquareButton(
                    icon: Icons.info_outline_rounded,
                    onTap: onDetail,
                  ),
                  const SizedBox(width: 8),
                  _SquareButton(
                    icon: Icons.map_rounded,
                    onTap: onGoogleMaps,
                  ),
                  const SizedBox(width: 8),
                  _SquareButton(
                    icon: Icons.chat_rounded,
                    background: const Color(0xFF16A34A),
                    foreground: Colors.white,
                    onTap: onWhatsapp,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkshopThumbnail extends StatelessWidget {
  final String? imageUrl;

  const _WorkshopThumbnail({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 74,
        height: 74,
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _ThumbnailFallback(),
              )
            : const _ThumbnailFallback(),
      ),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _BengkelListPageState.crimsonLight,
      child: const Icon(
        Icons.storefront_rounded,
        color: _BengkelListPageState.crimsonRed,
        size: 34,
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniChip({
    required this.icon,
    required this.text,
  });

  static const Color crimsonLight = _BengkelListPageState.crimsonLight;
  static const Color crimsonRed = _BengkelListPageState.crimsonRed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: crimsonLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: crimsonRed,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: crimsonRed,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: background,
          foregroundColor: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _SquareButton({
    required this.icon,
    required this.onTap,
    this.background = Colors.white,
    this.foreground = _BengkelListPageState.crimsonRed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: foreground.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              icon,
              color: foreground,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _BengkelMarker extends StatelessWidget {
  final bool selected;

  const _BengkelMarker({
    required this.selected,
  });

  static const Color crimsonRed = _BengkelListPageState.crimsonRed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? crimsonRed : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: crimsonRed,
          width: selected ? 4 : 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        Icons.build_rounded,
        color: selected ? Colors.white : crimsonRed,
        size: selected ? 28 : 23,
      ),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2563EB).withValues(alpha: 0.20),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.45),
              blurRadius: 10,
              spreadRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              color: _BengkelListPageState.crimsonRed,
              size: 54,
            ),
            SizedBox(height: 12),
            Text(
              'Bengkel tidak ditemukan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _BengkelListPageState.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Aktifkan lokasi, pilih radius 5 km / 10 km, atau ubah kata kunci pencarian.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _BengkelListPageState.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _BengkelListPageState.crimsonBorder,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: _BengkelListPageState.crimsonRed,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat data',
              style: TextStyle(
                color: _BengkelListPageState.ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _BengkelListPageState.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _BengkelListPageState.crimsonRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}