import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../config/app_text_styles.dart';
import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../../../core/helpers/helpers.dart';
import '../../data/models/journal_model.dart';
import '../manager/controllers/journal_controller.dart';

class JournalDetailScreen extends StatefulWidget {
  const JournalDetailScreen({Key? key}) : super(key: key);

  @override
  State<JournalDetailScreen> createState() => _JournalDetailScreenState();
}

class _JournalDetailScreenState extends State<JournalDetailScreen>
    with SingleTickerProviderStateMixin {
  final JournalController controller = Get.find<JournalController>();
  late String journalId;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  
  bool _clientCanEditFallback(JournalModel j) {
  // Only lock if journal was sent
  return j.sentAt == null;
}

bool _effectiveEditable(JournalModel? j) {
  if (j == null) return false;

  // If backend sends truth, use it
  if (j.isEditable != null) return j.isEditable!;

  // Otherwise fallback
  return _clientCanEditFallback(j);
}

String _effectiveLockedReason(JournalModel? j) {
  if (j == null) return 'Lecture seule.';
  if (j.lockedReason != null) return j.lockedReason!;
  if (j.sentAt != null) return 'Journal déjà envoyé';

  return 'Lecture seule.';
}

  bool _isAllowedField(String key) {
    // base fields always visible
    if (key == 'date') return true;

    final fields = controller.allowedFields;
    if (fields.isEmpty) return true; // safety: if not loaded yet, show all

    return fields.contains(key);
  }

  Widget _sectionIfAllowed({
    required String key,
    required String title,
    required String? content,
    required IconData icon,
    required Color color,
  }) {
    if (!_isAllowedField(key)) return const SizedBox.shrink();
    return _buildSection(title, content, icon, color);
  }

  @override
  void initState() {
    super.initState();
    final Map<String, dynamic> args = Get.arguments ?? {};
    debugPrint("✅ OPENED SCREEN => JournaldetailScreen");
    journalId = (args['journalId'] ?? '').toString();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final found = controller.journalList.firstWhereOrNull(
        (j) => j.id?.toString() == journalId,
      );

      if (found != null) {
        controller.selectedJournal.value = found;

        await controller.fetchAllowedFieldsLocal(
          fallbackOrganismeType: found.organismeType?.toString(),
        );
      } else {
        debugPrint("⚠️ Journal not found in list for id=$journalId");
        await controller.fetchAllowedFieldsLocal(); // optional
      }
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutQuint),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.grey200.withOpacity(0.3),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Text(
            'Journal de Chantier',
            style: AppTextStyles.settingsStyle.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.grey800,
            ),
          ),
          actions: [
            Obx(() {
              final j = controller.journalList.firstWhereOrNull(
                    (x) => x.id?.toString() == journalId,
                  ) ??
                  controller.selectedJournal.value;
              print('DETAIL editable debug: '
                  'isEditable=${j?.isEditable}, '
                  'lockedReason=${j?.lockedReason}, '
                  'sentAt=${j?.sentAt}, '
                  'nowHour=${DateTime.now().hour}, '
                  'fallback=${j != null ? _clientCanEditFallback(j) : null}');
              final editable = _effectiveEditable(j);
              return Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color:
                          editable ? AppColors.primaryColor : AppColors.grey500,
                    ),
                    onPressed: editable
                        ? () {
                            HapticFeedback.lightImpact();
                            final journal =
                                controller.journalList.firstWhereOrNull(
                                      (x) => x.id?.toString() == journalId,
                                    ) ??
                                    controller.selectedJournal.value;

                            if (journal != null) {
                              controller.selectedJournal.value =
                                  journal; // keep in sync
                              controller.loadJournalToForm(journal);

                              Get.toNamed(
                                AppRoutes.JOURNAL_FORM,
                                arguments: {
                                  'journalId': journalId,
                                  'isEditing': true
                                },
                              );
                            }
                          }
                        : () {
                            HapticFeedback.lightImpact();
                            Helper.showSnackBar(
                              _effectiveLockedReason(j),
                              context,
                              SnackBarType.warning,
                            );
                          },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.send,
                      color:
                          editable ? AppColors.primaryColor : AppColors.grey500,
                    ),
                    tooltip: 'Envoyer',
                    onPressed: editable
                        ? () async {
                            HapticFeedback.lightImpact();
                            // TODO: Appeler la méthode d'envoi/soumission du journal ici
                            Helper.showSnackBar('Journal envoyé !', context,
                                SnackBarType.success);
                          }
                        : null,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.download,
                      color:
                          editable ? AppColors.primaryColor : AppColors.grey500,
                    ),
                    tooltip: 'Télécharger PDF',
                    onPressed: () async {
                      final journal = controller.journalList.firstWhereOrNull(
                            (x) => x.id?.toString() == journalId,
                          ) ??
                          controller.selectedJournal.value;
                      if (journal != null) {
                        await exportJournalAsPdf(journal);
                      }
                    },
                  ),
                  // Icône de suppression supprimée (suppression désactivée)
                ],
              );
            }),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
                strokeWidth: 3,
              ),
            );
          }

          final journal = controller.selectedJournal.value;
          if (journal == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppColors.grey400),
                  const SizedBox(height: 16),
                  Text(
                    'Journal non trouvé',
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.grey700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Retour'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor),
                  ),
                ],
              ),
            );
          }

          final isEditable = _effectiveEditable(journal);
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(journal),
                    const SizedBox(height: 16),
                    if (!isEditable)
                      _buildLockedBanner(_effectiveLockedReason(journal)),
                    const SizedBox(height: 12),
                    _sectionIfAllowed(
                      key: 'meteo',
                      title: 'Météo',
                      content: journal.meteo,
                      icon: _getWeatherIcon(journal.meteo),
                      color: AppColors.primaryColor,
                    ),
                    _sectionIfAllowed(
                      key: 'accidents',
                      title: 'Accidents',
                      content: journal.accidents,
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.danger,
                    ),
                    _sectionIfAllowed(
                      key: 'materiaux',
                      title: 'Matériaux/Équipements',
                      content: journal.materiaux,
                      icon: Icons.category,
                      color: AppColors.mediumBlue,
                    ),
                    _sectionIfAllowed(
                      key: 'ressources',
                      title: 'Ressources',
                      content: journal.ressources,
                      icon: Icons.groups_2,
                      color: AppColors.mediumBlue,
                    ),
                    _sectionIfAllowed(
                      key: 'approvisionnement',
                      title: 'Approvisionnement',
                      content: journal.approvisionnement,
                      icon: Icons.local_shipping_outlined,
                      color: AppColors.mediumGreen,
                    ),
                    _sectionIfAllowed(
                      key: 'travaux',
                      title: 'Travaux',
                      content: journal.travaux,
                      icon: Icons.construction,
                      color: AppColors.darkBlue,
                    ),
                    _sectionIfAllowed(
                      key: 'essaisControle',
                      title: 'Essais de contrôle',
                      content: journal.essaisControle,
                      icon: Icons.check_circle_outline,
                      color: AppColors.mediumGreen,
                    ),
                    _sectionIfAllowed(
                      key: 'experience',
                      title: 'Expérience',
                      content: journal.experience,
                      icon: Icons.psychology,
                      color: AppColors.mediumYellow,
                    ),
                    _sectionIfAllowed(
                      key: 'observations',
                      title: 'Observations',
                      content: journal.observations,
                      icon: Icons.visibility,
                      color: AppColors.darkBlue,
                    ),
                    _buildActionButtons(isEditable),
                  ],
                ),
              ),
            ),
          );
        }),
      );

  // ----------------------------
  // UI helpers
  // ----------------------------
  Widget _buildLockedBanner(String reason) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.mediumYellow.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mediumYellow.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock, color: AppColors.mediumYellow),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              reason,
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 13,
                color: AppColors.grey800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String? meteo) {
    if (meteo == null) return Icons.wb_sunny;

    final m = meteo.toLowerCase();
    if (m.contains('pluie') || m.contains('pluvieux')) return Icons.water_drop;
    if (m.contains('nuage') || m.contains('couvert')) return Icons.cloud;
    if (m.contains('neige')) return Icons.ac_unit;
    if (m.contains('orage')) return Icons.flash_on;
    if (m.contains('vent')) return Icons.air;
    return Icons.wb_sunny;
  }

  Widget _buildActionButtons(bool isEditable) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isEditable
                ? () {
                    HapticFeedback.lightImpact();
                    final journal = controller.journalList.firstWhereOrNull(
                          (j) => j.id?.toString() == journalId,
                        ) ??
                        controller.selectedJournal.value;
                    if (journal != null) {
                      controller.loadJournalToForm(journal);
                      Get.toNamed(
                        AppRoutes.JOURNAL_FORM,
                        arguments: {'journalId': journalId, 'isEditing': true},
                      );
                    }
                  }
                : null,
            icon: const Icon(Icons.edit),
            label: Text(isEditable ? 'Modifier' : 'Lecture seule'),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isEditable ? AppColors.primaryColor : AppColors.grey500,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Retour'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.grey700,
              side: const BorderSide(color: AppColors.grey400),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(JournalModel journal) {
    String formattedDate = 'Date non disponible';
    if (journal.jour != null && journal.mois != null && journal.annee != null) {
      try {
        final date = DateTime(journal.annee!, journal.mois!, journal.jour!);
        formattedDate = DateFormat('dd MMMM yyyy', 'fr_FR').format(date);
      } catch (_) {
        formattedDate = 'Date invalide';
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_today,
                    size: 24, color: AppColors.primaryColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date du journal',
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 14,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.grey800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.grey200),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  Icons.access_time,
                  'Créé le',
                  journal.createdAt != null
                      ? _formatDateTime(journal.createdAt.toString())
                      : 'N/Akjnlkm',
                ),
              ),
              if (journal.updatedAt != null &&
                  journal.updatedAt != journal.createdAt)
                Expanded(
                  child: _buildInfoItem(
                    Icons.update,
                    'Mis à jour le',
                    _formatDateTime(journal.updatedAt.toString()),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.grey600),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.settingsStyle
                  .copyWith(fontSize: 12, color: AppColors.grey600),
            ),
            Text(
              value,
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.grey700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSection(
      String title, String? content, IconData icon, Color color) {
    final value =
        (content == null || content.trim().isEmpty) ? 'N/A' : content.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            title: Text(
              title,
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.grey800,
              ),
            ),
            iconColor: color,
            collapsedIconColor: color,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.1)),
                ),
                child: Text(
                  value,
                  style: AppTextStyles.settingsStyle.copyWith(
                    fontSize: 14,
                    color:
                        value == 'N/A' ? AppColors.grey500 : AppColors.grey700,
                    height: 1.5,
                    fontStyle:
                        value == 'N/A' ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final DateTime dt = DateTime.parse(dateTimeStr);
      return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
    } catch (_) {
      return dateTimeStr;
    }
  }

  Future<void> exportJournalAsPdf(JournalModel journal) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Journal de Chantier',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            pw.Text(
                'Date : \\${journal.jour}/\\${journal.mois}/\\${journal.annee}'),
            pw.Text('Projet : \\${journal.user?.organizationId ?? ''}'),
            pw.Text(
                'Organisme : \\${journal.user?.organization?.organismeType ?? ''}'),
            pw.SizedBox(height: 12),
            pw.Text('Météo : \\${journal.meteo ?? ''}'),
            pw.Text('Accidents : \\${journal.accidents ?? ''}'),
            pw.Text('Matériaux : \\${journal.materiaux ?? ''}'),
            pw.Text('Expérience : \\${journal.experience ?? ''}'),
            pw.Text('Observations : \\${journal.observations ?? ''}'),
            // Ajoute d'autres champs si besoin
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
