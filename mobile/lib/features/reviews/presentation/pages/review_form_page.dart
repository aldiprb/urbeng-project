import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../data/repositories/review_repository.dart';

final reviewFormRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

class ReviewFormPage extends ConsumerStatefulWidget {
  final int bengkelId;
  final String namaBengkel;

  const ReviewFormPage({
    super.key,
    required this.bengkelId,
    required this.namaBengkel,
  });

  @override
  ConsumerState<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends ConsumerState<ReviewFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();

  int _selectedRating = 0;
  bool _isSubmitting = false;

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color crimsonLight = Color(0xFFFFF1F2);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF64748B);
  static const Color pageBg = Color(0xFFF5F4F2);
  static const Color border = Color(0xFFE5E7EB);

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<int?> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();

    final possibleIdKeys = [
      'user_id',
      'userId',
      'id',
      'current_user_id',
      'currentUserId',
      'auth_user_id',
      'logged_user_id',
    ];

    for (final key in possibleIdKeys) {
      final value = prefs.get(key);

      if (value is int) {
        return value;
      }

      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) {
          return parsed;
        }
      }
    }

    final possibleEmailKeys = [
      'email',
      'user_email',
      'current_user_email',
      'currentUserEmail',
      'auth_email',
      'logged_user_email',
    ];

    String? email;

    for (final key in possibleEmailKeys) {
      final value = prefs.getString(key);

      if (value != null && value.trim().isNotEmpty) {
        email = value.trim().toLowerCase();
        break;
      }
    }

    if (email == null) {
      return null;
    }

    try {
      final response = await SupabaseService.client
          .from('users')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      final id = response['id'];

      if (id is int) {
        await prefs.setInt('user_id', id);
        return id;
      }

      final parsedId = int.tryParse(id.toString());

      if (parsedId != null) {
        await prefs.setInt('user_id', parsedId);
      }

      return parsedId;
    } catch (_) {
      return null;
    }
  }

  Future<void> _submitReview() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih rating bintang terlebih dahulu.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final currentUserId = await _getCurrentUserId();

      if (currentUserId == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'User belum terbaca. Silakan login ulang sebelum mengirim ulasan.',
            ),
            backgroundColor: crimsonRed,
          ),
        );

        return;
      }

      final repository = ref.read(reviewFormRepositoryProvider);

      await repository.submitReview(
        bengkelId: widget.bengkelId,
        userId: currentUserId,
        rating: _selectedRating,
        ulasan: _reviewController.text.trim(),
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: Colors.amber,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ulasan Terkirim',
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            content: const Text(
              'Terima kasih! Ulasan Anda berhasil dikirim dan akan tampil pada halaman detail bengkel.',
              style: TextStyle(
                color: muted,
                height: 1.5,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pop(true);
                },
                child: const Text(
                  'Selesai',
                  style: TextStyle(
                    color: crimsonRed,
                    fontWeight: FontWeight.w900,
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
          content: Text('Gagal mengirim ulasan: $e'),
          backgroundColor: crimsonRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Tulis Ulasan',
          style: TextStyle(
            color: ink,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 74,
                                height: 74,
                                decoration: const BoxDecoration(
                                  color: crimsonLight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.rate_review_rounded,
                                  color: crimsonRed,
                                  size: 34,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Bagaimana pengalaman Anda di',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.namaBengkel,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (index) {
                                  final isSelected = index < _selectedRating;

                                  return IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedRating = index + 1;
                                      });
                                    },
                                    iconSize: 42,
                                    splashRadius: 28,
                                    icon: Icon(
                                      isSelected
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: isSelected
                                          ? Colors.amber
                                          : const Color(0xFFCBD5E1),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getRatingText(_selectedRating),
                                style: TextStyle(
                                  color: _selectedRating > 0
                                      ? Colors.amber.shade700
                                      : muted,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ulasan Anda',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tuliskan pengalaman Anda agar pengendara lain bisa memilih bengkel terbaik.',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _reviewController,
                                maxLines: 6,
                                maxLength: 500,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  hintText:
                                      'Tuliskan detail pengalaman Anda, layanan yang diterima, atau saran untuk bengkel ini...',
                                  hintStyle: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                  counterStyle: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                  alignLabelWithHint: true,
                                  contentPadding: const EdgeInsets.all(16),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: border,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: crimsonRed,
                                      width: 1.4,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: crimsonRed,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: crimsonRed,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  final text = value?.trim() ?? '';

                                  if (text.isEmpty) {
                                    return 'Berikan ulasan singkat mengenai pengalaman Anda.';
                                  }

                                  if (text.length < 5) {
                                    return 'Ulasan terlalu singkat.';
                                  }

                                  return null;
                                },
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton.icon(
                                  onPressed:
                                      _isSubmitting ? null : _submitReview,
                                  icon: const Icon(
                                    Icons.send_rounded,
                                    size: 19,
                                  ),
                                  label: const Text('KIRIM ULASAN'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: crimsonRed,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        crimsonRed.withValues(alpha: 0.45),
                                    elevation: 0,
                                    textStyle: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.3,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_isSubmitting)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Mengirim ulasan Anda...',
            ),
        ],
      ),
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat Buruk';
      case 2:
        return 'Buruk';
      case 3:
        return 'Cukup';
      case 4:
        return 'Bagus';
      case 5:
        return 'Sangat Puas!';
      default:
        return 'Pilih Rating';
    }
  }
}