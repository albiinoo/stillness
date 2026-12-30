import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/stillness_button.dart';

/// Menampilkan Crisis Support Bottom Sheet offline-ready tanpa menutup layar
/// atau menghapus draf yang sedang diketik pengguna.
Future<void> showCrisisBottomSheet(
  BuildContext context, {
  String? empathyLead,
  VoidCallback? onSavePrivateInstead,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    barrierColor: AppColors.textPrimary.withValues(alpha: 0.42),
    builder: (_) => CrisisBottomSheet(
      empathyLead: empathyLead,
      onSavePrivateInstead: onSavePrivateInstead,
    ),
  );
}

class CrisisBottomSheet extends StatefulWidget {
  const CrisisBottomSheet({
    super.key,
    this.empathyLead,
    this.onSavePrivateInstead,
  });

  final String? empathyLead;
  final VoidCallback? onSavePrivateInstead;

  @override
  State<CrisisBottomSheet> createState() => _CrisisBottomSheetState();
}

class _CrisisBottomSheetState extends State<CrisisBottomSheet> {
  bool _showGrounding = false;
  late Future<Map<String, dynamic>> _dataFuture;

  static const _fallbackData = <String, dynamic>{
    'disclaimer':
        'Stillness bukan layanan medis atau konseling klinis. Jika kamu dalam kondisi darurat, segera hubungi layanan profesional di bawah ini.',
    'grounding_steps': [
      '5 hal yang bisa kamu lihat di sekitarmu saat ini',
      '4 benda yang bisa kamu sentuh dan rasakan teksturnya',
      '3 suara lembut yang bisa kamu dengar di sekitar',
      '2 aroma yang bisa kamu cium atau bayangkan',
      '1 napas pelan: tarik 4 detik, tahan 2 detik, hembuskan 6 detik',
    ],
    'resources': [
      {
        'title': 'Layanan Darurat Nasional 112 / 119',
        'description': 'Bebas pulsa 24 jam situasi gawat darurat.',
        'contact_value': '112',
        'action_label': 'Salin 112',
      },
      {
        'title': 'Kesehatan Mental Kemenkes / Puskesmas',
        'description': 'Rujukan konseling tenaga profesional terdekat.',
        'contact_value': 'https://ayosehat.kemkes.go.id',
        'action_label': 'Salin Info',
      },
      {
        'title': 'Into The Light Indonesia',
        'description': 'Direktori terverifikasi layanan konseling Indonesia.',
        'contact_value':
            'https://www.intothelightid.org/tentang-bunuh-diri/layanan-konseling/',
        'action_label': 'Salin Link',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadBundledResources();
  }

  Future<Map<String, dynamic>> _loadBundledResources() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/crisis_resources.json',
      );
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return _fallbackData;
    }
  }

  Future<void> _openCrisisResource(
    BuildContext context,
    Map<String, dynamic> item,
  ) async {
    final val = (item['contact_value'] as String? ?? '112').trim();
    final contactType = (item['contact_type'] as String? ?? '').trim();
    final isPhone = contactType == 'phone' || !val.startsWith('http');
    final uri = isPhone ? Uri(scheme: 'tel', path: val) : Uri.tryParse(val);

    var launched = false;
    if (uri != null) {
      try {
        launched = await launchUrl(
          uri,
          mode: isPhone
              ? LaunchMode.platformDefault
              : LaunchMode.externalApplication,
        );
      } catch (_) {
        launched = false;
      }
    }

    if (!launched) {
      await Clipboard.setData(ClipboardData(text: val));
      if (context.mounted) {
        showGentleSnackbar(
          context,
          message: 'Kontak "$val" berhasil disalin ke clipboard.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textTheme = theme.textTheme;
    final mistBg =
        isDark ? AppColors.darkSurfaceMist : AppColors.bgSurfaceMist;
    final skyBg =
        isDark ? AppColors.darkSurfaceMist : AppColors.bgSurfaceSky;
    final handleColor =
        isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      initialData: _fallbackData,
      builder: (context, snapshot) {
        final data = snapshot.data ?? _fallbackData;
        final disclaimer = data['disclaimer'] as String? ?? '';
        final grounding = List<String>.from(
          data['grounding_steps'] as List? ?? const [],
        );
        final resources = List<Map<String, dynamic>>.from(
          (data['resources'] as List? ?? const [])
              .map((e) => Map<String, dynamic>.from(e as Map)),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: handleColor,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bantuan Krisis (Offline-Ready)',
                style: textTheme.titleLarge,
              ),
              if (widget.empathyLead != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.empathyLead!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Non-Medical Disclaimer Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.reportBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Disclaimer Non-Medis',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.reportText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(disclaimer, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Hotline Cards
              ...resources.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: mistBg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] as String? ?? '',
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['description'] as String? ?? '',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: AppSpacing.touchMin,
                          child: TextButton(
                            onPressed: () => _openCrisisResource(context, item),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.reportBg,
                              foregroundColor: AppColors.reportText,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                            ),
                            child: Text(
                              item['action_label'] as String? ?? 'Buka',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Expandable Grounding 5-4-3-2-1
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => setState(() => _showGrounding = !_showGrounding),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: skyBg,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Grounding 5-4-3-2-1 (1 Menit)',
                            style: textTheme.labelLarge?.copyWith(
                              color: isDark
                                  ? AppColors.accentSkySoft
                                  : AppColors.ctaPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            _showGrounding
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: AppColors.accentSky,
                          ),
                        ],
                      ),
                      if (_showGrounding) ...[
                        const SizedBox(height: 8),
                        ...grounding.map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('• $step', style: textTheme.bodySmall),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (widget.onSavePrivateInstead != null) ...[
                const SizedBox(height: 14),
                StillnessButton(
                  label: 'Simpan di Jurnal Privat saja',
                  variant: StillnessButtonVariant.skyTonal,
                  onPressed: widget.onSavePrivateInstead,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
