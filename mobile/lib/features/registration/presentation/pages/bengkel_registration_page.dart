import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../shared/widgets/loading_widget.dart';

final bengkelRegistrationProvider = Provider((ref) {
  // TODO:
  // Sambungkan ke BengkelRepository kalau API sudah siap.
  //
  // final apiClient = ref.read(apiClientProvider);
  // return BengkelRepository(apiClient: apiClient);

  return null;
});

class BengkelRegistrationPage extends ConsumerStatefulWidget {
  const BengkelRegistrationPage({super.key});

  @override
  ConsumerState<BengkelRegistrationPage> createState() =>
      _BengkelRegistrationPageState();
}

class _BengkelRegistrationPageState
    extends ConsumerState<BengkelRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final _namaBengkelController = TextEditingController();
  final _pemilikController = TextEditingController();
  final _alamatController = TextEditingController();
  final _kecamatanController = TextEditingController();
  final _noWhatsappController = TextEditingController();
  final _jenisLayananController = TextEditingController();
  final _jamOperasionalController = TextEditingController();

  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  final MapController _mapController = MapController();
  final ImagePicker _imagePicker = ImagePicker();

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE5E7EB);
  static const Color pageBg = Color(0xFFFFFFFF);
  static const Color panelBg = Color(0xFFF9FAFB);

  final LatLng _defaultMedanCenter = const LatLng(3.5952, 98.6722);

  LatLng? _selectedLocation;
  XFile? _thumbnailFile;
  final List<XFile> _galleryFiles = [];

  bool _isSubmitting = false;
  bool _isPickingLocation = false;

  final List<_SubmissionItem> _mySubmissions = const [
    // Dummy data. Hapus jika data sudah dari API.
    // _SubmissionItem(
    //   namaBengkel: 'Jaya Motor',
    //   kecamatan: 'Medan Johor',
    //   alamat: 'Jl. Karya Wisata No. 20',
    //   jenisLayanan: 'Servis mesin, ganti oli',
    //   jamOperasional: '08:00 - 20:00',
    //   status: 'pending',
    // ),
  ];

  @override
  void dispose() {
    _namaBengkelController.dispose();
    _pemilikController.dispose();
    _alamatController.dispose();
    _kecamatanController.dispose();
    _noWhatsappController.dispose();
    _jenisLayananController.dispose();
    _jamOperasionalController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _setLocation(LatLng point) {
    setState(() {
      _selectedLocation = point;
      _latitudeController.text = point.latitude.toStringAsFixed(7);
      _longitudeController.text = point.longitude.toStringAsFixed(7);
    });

    _mapController.move(point, 15);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isPickingLocation = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS perangkat belum aktif.'),
            backgroundColor: crimsonRed,
          ),
        );

        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin lokasi belum diberikan.'),
            backgroundColor: crimsonRed,
          ),
        );

        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _setLocation(
        LatLng(
          position.latitude,
          position.longitude,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mendapatkan lokasi: $e'),
          backgroundColor: crimsonRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingLocation = false);
      }
    }
  }

  Future<void> _pickThumbnail() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (file == null) return;

    setState(() {
      _thumbnailFile = file;
    });
  }

  Future<void> _pickGalleryImages() async {
    final files = await _imagePicker.pickMultiImage(
      imageQuality: 80,
    );

    if (files.isEmpty) return;

    setState(() {
      _galleryFiles
        ..clear()
        ..addAll(files);
    });
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    if (_thumbnailFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto thumbnail wajib dipilih.'),
          backgroundColor: crimsonRed,
        ),
      );
      return;
    }

    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan tentukan titik koordinat bengkel di peta.'),
          backgroundColor: crimsonRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final payload = {
        'nama_bengkel': _namaBengkelController.text.trim(),
        'pemilik': _pemilikController.text.trim(),
        'alamat': _alamatController.text.trim(),
        'kecamatan': _kecamatanController.text.trim(),
        'no_whatsapp': _noWhatsappController.text.trim(),
        'jenis_layanan': _jenisLayananController.text.trim(),
        'jam_operasional': _jamOperasionalController.text.trim(),
        'latitude': _latitudeController.text.trim(),
        'longitude': _longitudeController.text.trim(),
        'thumbnail_path': _thumbnailFile?.path,
        'foto_lainnya': _galleryFiles.map((e) => e.path).toList(),
      };

      debugPrint('Payload pendaftaran bengkel: $payload');

      // TODO:
      // Ganti simulasi ini dengan repository:
      //
      // final repo = ref.read(bengkelRegistrationProvider);
      // await repo.submitWorkshopRegistration(
      //   data: payload,
      //   thumbnail: File(_thumbnailFile!.path),
      //   gallery: _galleryFiles.map((e) => File(e.path)).toList(),
      // );

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                ),
                SizedBox(width: 10),
                Text(
                  'Berhasil',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            content: const Text(
              'Terima kasih! Pendaftaran bengkel Anda telah masuk ke antrean dan sedang menunggu verifikasi oleh Admin.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text(
                  'Tutup',
                  style: TextStyle(
                    color: crimsonRed,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pendaftaran: $e'),
          backgroundColor: crimsonRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Color(0xFF9CA3AF),
        fontSize: 14,
      ),
      prefixIcon: Icon(icon, color: muted),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: crimsonRed,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: crimsonRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: crimsonRed,
          width: 1.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Daftarkan Bengkel',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: border,
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 950;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 42 : 18,
                    vertical: isWide ? 34 : 22,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PageHeader(),
                          const SizedBox(height: 28),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: _buildRegistrationForm(),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  flex: 5,
                                  child: _SubmissionStatusPanel(
                                    submissions: _mySubmissions,
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                _buildRegistrationForm(),
                                const SizedBox(height: 24),
                                _SubmissionStatusPanel(
                                  submissions: _mySubmissions,
                                ),
                              ],
                            ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isSubmitting)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Mengirim data pendaftaran...',
            ),
        ],
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return _SurfacePanel(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _PanelTitle(title: 'Formulir Pendaftaran'),
            const SizedBox(height: 22),

            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoColumn = constraints.maxWidth >= 620;

                if (isTwoColumn) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _namaBengkelField()),
                      const SizedBox(width: 14),
                      Expanded(child: _pemilikField()),
                    ],
                  );
                }

                return Column(
                  children: [
                    _namaBengkelField(),
                    const SizedBox(height: 14),
                    _pemilikField(),
                  ],
                );
              },
            ),

            const SizedBox(height: 14),

            _fieldLabel('Alamat Lengkap'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _alamatController,
              maxLines: 2,
              decoration: _inputDecoration(
                hintText: 'Nama jalan, nomor bangunan, dan patokan...',
                icon: Icons.location_on_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Alamat lengkap wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 14),

            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoColumn = constraints.maxWidth >= 620;

                if (isTwoColumn) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _kecamatanField()),
                      const SizedBox(width: 14),
                      Expanded(child: _whatsappField()),
                    ],
                  );
                }

                return Column(
                  children: [
                    _kecamatanField(),
                    const SizedBox(height: 14),
                    _whatsappField(),
                  ],
                );
              },
            ),

            const SizedBox(height: 14),

            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoColumn = constraints.maxWidth >= 620;

                if (isTwoColumn) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _jenisLayananField()),
                      const SizedBox(width: 14),
                      Expanded(child: _jamOperasionalField()),
                    ],
                  );
                }

                return Column(
                  children: [
                    _jenisLayananField(),
                    const SizedBox(height: 14),
                    _jamOperasionalField(),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoColumn = constraints.maxWidth >= 620;

                if (isTwoColumn) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _ThumbnailPickerCard(
                        file: _thumbnailFile,
                        onTap: _pickThumbnail,
                      )),
                      const SizedBox(width: 14),
                      Expanded(child: _GalleryPickerCard(
                        files: _galleryFiles,
                        onTap: _pickGalleryImages,
                      )),
                    ],
                  );
                }

                return Column(
                  children: [
                    _ThumbnailPickerCard(
                      file: _thumbnailFile,
                      onTap: _pickThumbnail,
                    ),
                    const SizedBox(height: 14),
                    _GalleryPickerCard(
                      files: _galleryFiles,
                      onTap: _pickGalleryImages,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            _MapSelectionBox(
              selectedLocation: _selectedLocation,
              latitudeController: _latitudeController,
              longitudeController: _longitudeController,
              mapController: _mapController,
              defaultCenter: _defaultMedanCenter,
              isPickingLocation: _isPickingLocation,
              onTapMap: _setLocation,
              onUseCurrentLocation: _useCurrentLocation,
            ),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitRegistration,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Kirim Pendaftaran Bengkel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: crimsonRed,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: crimsonRed.withValues(alpha: 0.45),
                  elevation: 0,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _namaBengkelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Nama Bengkel'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _namaBengkelController,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hintText: 'Misal: Jaya Motor',
            icon: Icons.storefront_rounded,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama bengkel wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _pemilikField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Nama Pemilik'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _pemilikController,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hintText: 'Nama pemilik bengkel',
            icon: Icons.person_outline_rounded,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama pemilik wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _kecamatanField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Kecamatan'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _kecamatanController,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hintText: 'Misal: Medan Johor',
            icon: Icons.map_outlined,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Kecamatan wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _whatsappField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('No. WhatsApp'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _noWhatsappController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hintText: '081234...',
            icon: Icons.phone_outlined,
          ),
          validator: (value) {
            final phone = value?.trim() ?? '';
            if (phone.isEmpty) {
              return 'Nomor WhatsApp wajib diisi';
            }
            if (phone.length < 10) {
              return 'Nomor WhatsApp tidak valid';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _jenisLayananField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Jenis Layanan'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _jenisLayananController,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hintText: 'Tambal ban, Servis mesin',
            icon: Icons.handyman_outlined,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Jenis layanan wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _jamOperasionalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Jam Operasional'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _jamOperasionalController,
          textInputAction: TextInputAction.done,
          decoration: _inputDecoration(
            hintText: '08:00 - 20:00 atau 24 Jam',
            icon: Icons.access_time_rounded,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Jam operasional wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: ink,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: crimsonRed),
          ),
        ],
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MITRA URBENG',
          style: TextStyle(
            color: _BengkelRegistrationPageState.crimsonRed,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Daftarkan Bengkel Anda',
          style: TextStyle(
            color: _BengkelRegistrationPageState.ink,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Mari bantu pengendara di Medan menemukan layanan Anda. Lengkapi data di bawah ini dan tentukan titik lokasi akurat di peta.',
          style: TextStyle(
            color: _BengkelRegistrationPageState.muted,
            fontSize: 15,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class _SurfacePanel extends StatelessWidget {
  final Widget child;

  const _SurfacePanel({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _BengkelRegistrationPageState.panelBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _BengkelRegistrationPageState.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PanelTitle extends StatelessWidget {
  final String title;

  const _PanelTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: _BengkelRegistrationPageState.border,
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.assignment_rounded,
            color: _BengkelRegistrationPageState.crimsonRed,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: _BengkelRegistrationPageState.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThumbnailPickerCard extends StatelessWidget {
  final XFile? file;
  final VoidCallback onTap;

  const _ThumbnailPickerCard({
    required this.file,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _UploadBox(
      title: 'Foto Thumbnail',
      helper: 'Pilih 1 foto utama bengkel.',
      requiredMark: true,
      onTap: onTap,
      preview: file == null
          ? null
          : Image.file(
              File(file!.path),
              fit: BoxFit.cover,
            ),
      footerText: file?.name,
    );
  }
}

class _GalleryPickerCard extends StatelessWidget {
  final List<XFile> files;
  final VoidCallback onTap;

  const _GalleryPickerCard({
    required this.files,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _UploadBox(
      title: 'Foto Galeri',
      helper: 'Bisa pilih banyak foto sekaligus.',
      requiredMark: false,
      onTap: onTap,
      preview: files.isEmpty
          ? null
          : GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: files.length > 4 ? 4 : files.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(files[index].path),
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
      footerText: files.isEmpty ? null : '${files.length} foto dipilih',
    );
  }
}

class _UploadBox extends StatelessWidget {
  final String title;
  final String helper;
  final bool requiredMark;
  final VoidCallback onTap;
  final Widget? preview;
  final String? footerText;

  const _UploadBox({
    required this.title,
    required this.helper,
    required this.requiredMark,
    required this.onTap,
    this.preview,
    this.footerText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              color: _BengkelRegistrationPageState.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
            children: [
              TextSpan(text: title),
              if (requiredMark)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: _BengkelRegistrationPageState.crimsonRed,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 132,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _BengkelRegistrationPageState.border,
                ),
              ),
              child: preview == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          color: _BengkelRegistrationPageState.crimsonRed,
                          size: 34,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          helper,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _BengkelRegistrationPageState.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: preview!,
                    ),
            ),
          ),
        ),
        if (footerText != null) ...[
          const SizedBox(height: 6),
          Text(
            footerText!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _BengkelRegistrationPageState.muted,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}

class _MapSelectionBox extends StatelessWidget {
  final LatLng? selectedLocation;
  final TextEditingController latitudeController;
  final TextEditingController longitudeController;
  final MapController mapController;
  final LatLng defaultCenter;
  final bool isPickingLocation;
  final void Function(LatLng point) onTapMap;
  final VoidCallback onUseCurrentLocation;

  const _MapSelectionBox({
    required this.selectedLocation,
    required this.latitudeController,
    required this.longitudeController,
    required this.mapController,
    required this.defaultCenter,
    required this.isPickingLocation,
    required this.onTapMap,
    required this.onUseCurrentLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _BengkelRegistrationPageState.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _BengkelRegistrationPageState.crimsonRed,
                fontSize: 14,
              ),
              children: [
                TextSpan(text: 'Tentukan Titik Koordinat Peta'),
                TextSpan(text: ' *'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Klik area pada peta di bawah ini untuk menancapkan pin lokasi bengkel Anda secara akurat.',
            style: TextStyle(
              color: _BengkelRegistrationPageState.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _BengkelRegistrationPageState.border,
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: selectedLocation ?? defaultCenter,
                initialZoom: selectedLocation == null ? 12 : 15,
                maxZoom: 19,
                onTap: (tapPosition, point) {
                  onTapMap(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.urbeng.app',
                ),
                MarkerLayer(
                  markers: [
                    if (selectedLocation != null)
                      Marker(
                        point: selectedLocation!,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: _BengkelRegistrationPageState.crimsonRed,
                          size: 46,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: isPickingLocation ? null : onUseCurrentLocation,
            icon: isPickingLocation
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
            label: Text(
              isPickingLocation
                  ? 'Mencari lokasi...'
                  : 'Gunakan Lokasi GPS Saya Saat Ini',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _BengkelRegistrationPageState.ink,
              side: const BorderSide(
                color: _BengkelRegistrationPageState.border,
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: latitudeController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    hintText: 'Latitude',
                    filled: true,
                    fillColor: Color(0xFFF8FAFC),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Wajib';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: longitudeController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    hintText: 'Longitude',
                    filled: true,
                    fillColor: Color(0xFFF8FAFC),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Wajib';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubmissionStatusPanel extends StatelessWidget {
  final List<_SubmissionItem> submissions;

  const _SubmissionStatusPanel({
    required this.submissions,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelTitle(title: 'Status Pengajuan Anda'),
          const SizedBox(height: 20),
          if (submissions.isEmpty)
            const _EmptySubmissionState()
          else
            Column(
              children: submissions.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SubmissionCard(item: item),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _EmptySubmissionState extends StatelessWidget {
  const _EmptySubmissionState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 42),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.storefront_rounded,
              color: _BengkelRegistrationPageState.muted,
              size: 58,
            ),
            SizedBox(height: 14),
            Text(
              'Belum ada pengajuan',
              style: TextStyle(
                color: _BengkelRegistrationPageState.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Bengkel yang Anda daftarkan akan muncul di sini untuk dipantau status verifikasinya oleh Admin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _BengkelRegistrationPageState.muted,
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

class _SubmissionCard extends StatelessWidget {
  final _SubmissionItem item;

  const _SubmissionCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final badge = _statusBadgeData(item.status);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _BengkelRegistrationPageState.border,
        ),
        boxShadow: [
          BoxShadow(
            color: _BengkelRegistrationPageState.crimsonRed
                .withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.namaBengkel,
                      style: const TextStyle(
                        color: _BengkelRegistrationPageState.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: _BengkelRegistrationPageState.muted,
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.kecamatan,
                            style: const TextStyle(
                              color: _BengkelRegistrationPageState.muted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badge.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status.toUpperCase(),
                  style: TextStyle(
                    color: badge.foreground,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.alamat,
              style: const TextStyle(
                color: _BengkelRegistrationPageState.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SubmissionMeta(
                  icon: Icons.handyman_outlined,
                  text: item.jenisLayanan,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SubmissionMeta(
                  icon: Icons.access_time_rounded,
                  text: item.jamOperasional,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _StatusBadgeData _statusBadgeData(String status) {
    switch (status) {
      case 'verified':
        return const _StatusBadgeData(
          background: Color(0xFFDCFCE7),
          foreground: Color(0xFF166534),
        );
      case 'rejected':
        return const _StatusBadgeData(
          background: Color(0xFFFEE2E2),
          foreground: Color(0xFFB91C1C),
        );
      case 'pending':
      default:
        return const _StatusBadgeData(
          background: Color(0xFFFEF3C7),
          foreground: Color(0xFF92400E),
        );
    }
  }
}

class _SubmissionMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SubmissionMeta({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: _BengkelRegistrationPageState.muted,
          size: 15,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _BengkelRegistrationPageState.muted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmissionItem {
  final String namaBengkel;
  final String kecamatan;
  final String alamat;
  final String jenisLayanan;
  final String jamOperasional;
  final String status;

  const _SubmissionItem({
    required this.namaBengkel,
    required this.kecamatan,
    required this.alamat,
    required this.jenisLayanan,
    required this.jamOperasional,
    required this.status,
  });
}

class _StatusBadgeData {
  final Color background;
  final Color foreground;

  const _StatusBadgeData({
    required this.background,
    required this.foreground,
  });
}