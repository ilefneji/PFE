import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/models/journal_model.dart';
import '../../../data/repositories/journal_repo.dart';

class JournalController extends GetxController {
  // Allowed fields (dynamic)
  final RxList<String> allowedFields = <String>[].obs;
  final RxBool allowedFieldsLoading = false.obs;

  static const Map<String, List<String>> ORG_ALLOWED_FIELDS = {
    'bureau_etude': ['observations'],
    'bureau_controle': [
      'essaisControle',
      'accidents',
      'observations', // keep if you want it editable (DB has it)
    ],
    'entreprise_execution': [
      'materiaux',
      'experience',
      'ressources',
      'travaux',
      'approvisionnement',
    ],
  };
  // Form controllers
  final TextEditingController dateController = TextEditingController();
  final TextEditingController meteoController = TextEditingController();
  final TextEditingController accidentsController = TextEditingController();
  final TextEditingController materiauxController = TextEditingController();
  final TextEditingController essaisController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController observationsController = TextEditingController();

  final TextEditingController ressourcesController = TextEditingController();
  final TextEditingController approvisionnementController =
      TextEditingController();
  final TextEditingController travauxController = TextEditingController();

  // Lists / selection
  final RxList<JournalModel> journalList = <JournalModel>[].obs;
  final RxList<JournalModel> filteredJournalList = <JournalModel>[].obs;
  final Rx<JournalModel?> selectedJournal = Rx<JournalModel?>(null);

  // Search / sort
  final RxString searchText = ''.obs;
  final RxBool sortAscending = true.obs;

  // Loading / submitting
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  // Project ID
  final RxInt projectId = 0.obs;

  // -----------------------------
  // TODAY (GET OR CREATE)
  // -----------------------------
  /// يرجّع JournalModel? باش نعملو null-check في الـUI
  Future<JournalModel?> openTodayJournal(
      int projectId, BuildContext context) async {
    final result = await injector<JournalRepository>().getToday(projectId);
    return result.fold(
      (failure) {
        errorMessage.value = failure.message;
        Helper.showSnackBar(failure.message, context, SnackBarType.error);
        return null;
      },
      (journal) => journal,
    );
  }

  /// ✅ Compute allowedFields from Hive user (with fallback)
  Future<void> fetchAllowedFieldsLocal({String? fallbackOrganismeType}) async {
    allowedFieldsLoading.value = true;

    try {
      final user = injector<HiveHelper>().getUser();

      final hiveOrg = user?.organization?.organismeType;

      // ✅ priority: fallback (from journal) then hive
      final raw = (fallbackOrganismeType ?? hiveOrg ?? '').trim();

      final key = raw
          .toLowerCase()
          .replaceAll('organismetype.', '') // ✅ IMPORTANT
          .replaceAll('enum.', '') // optional
          .replaceAll(' ', '_')
          .replaceAll('-', '_');
      final base = <String>['date', 'meteo'];

      /// 🔎 FULL DEBUG BLOCK
      print('------------------ ALLOWED FIELDS DEBUG ------------------');
      print('fallbackOrganismeType = "$fallbackOrganismeType"');
      print('hiveOrganismeType     = "$hiveOrg"');
      print('raw (chosen value)    = "$raw"');
      print('normalized key        = "$key"');
      print('ORG_ALLOWED_FIELDS keys = ${ORG_ALLOWED_FIELDS.keys.toList()}');
      print('------------------------------------------------------------');

      // If key empty => show all
      if (key.isEmpty) {
        allowedFields.value = [
          ...base,
          'accidents',
          'materiaux',
          'ressources',
          'approvisionnement',
          'travaux',
          'essaisControle',
          'experience',
          'observations',
        ];

        print('⚠️ key empty -> returning ALL fields');
        return;
      }

      final fields = ORG_ALLOWED_FIELDS[key];

      print('fields from map       = $fields');

      if (fields == null) {
        print('❌ No match in ORG_ALLOWED_FIELDS for key="$key"');
      }

      allowedFields.value = [...base, ...(fields ?? [])];

      print('final allowedFields   = ${allowedFields.toList()}');
      print('------------------ END DEBUG ------------------');
    } catch (e) {
      allowedFields.value = ['date', 'meteo'];
      print('fetchAllowedFieldsLocal ERROR: $e');
    } finally {
      allowedFieldsLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();

    // projectId
    if (Get.arguments != null && Get.arguments['projectId'] != null) {
      projectId.value = Get.arguments['projectId'];
    } else {
      try {
        projectId.value = Get.find<HomeController>().selectedIdProject;
      } catch (_) {}
    }

    filteredJournalList.value = journalList;

    ever(searchText, (_) => _filterJournals());
    ever(sortAscending, (_) => _sortJournals());

    if (projectId.value > 0) {
      getAllJournals();
    }

    fetchAllowedFieldsLocal();
  }

  @override
  void onClose() {
    dateController.dispose();
    meteoController.dispose();
    accidentsController.dispose();
    materiauxController.dispose();
    essaisController.dispose();
    experienceController.dispose();
    observationsController.dispose();
    ressourcesController.dispose();
    approvisionnementController.dispose();
    travauxController.dispose();
    super.onClose();
  }

  // -----------------------------
  // FETCH
  // -----------------------------
  Future<void> getAllJournals() async {
    if (projectId.value <= 0) return;

    isLoading.value = true;
    try {
      final result =
          await injector<JournalRepository>().getJournals(projectId.value);

      result.fold((failure) {
        errorMessage.value = failure.message;
      }, (journals) {
        journalList.value = journals ?? [];
        _sortJournals();
      });
    } catch (e) {
      errorMessage.value =
          'Erreur lors de la récupération des journaux: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  // -----------------------------
  // SORT / FILTER
  // -----------------------------
  void toggleSortOrder() {
    sortAscending.value = !sortAscending.value;
    _sortJournals();
  }

  void _sortJournals() {
    final sortedList = List<JournalModel>.from(journalList);

    sortedList.sort((a, b) {
      DateTime? dateA;
      DateTime? dateB;

      try {
        if (a.jour != null && a.mois != null && a.annee != null) {
          dateA = DateTime(a.annee!, a.mois!, a.jour!);
        }
        if (b.jour != null && b.mois != null && b.annee != null) {
          dateB = DateTime(b.annee!, b.mois!, b.jour!);
        }
      } catch (_) {}

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return sortAscending.value
          ? dateA.compareTo(dateB)
          : dateB.compareTo(dateA);
    });

    journalList.value = sortedList;
    _filterJournals();
  }

  void _filterJournals() {
    final query = searchText.value.toLowerCase();
    final user = injector<HiveHelper>().getUser();
    filteredJournalList.value = journalList.where((journal) {
      // Filtrer par organisme

      final date = (journal.jour != null &&
              journal.mois != null &&
              journal.annee != null)
          ? '${journal.jour}/${journal.mois}/${journal.annee}'
          : '';

      final meteo = journal.meteo?.toLowerCase() ?? '';
      final accidents = journal.accidents?.toLowerCase() ?? '';
      final observations = journal.observations?.toLowerCase() ?? '';
      final materiaux = journal.materiaux?.toLowerCase() ?? '';
      final experience = journal.experience?.toLowerCase() ?? '';

      return date.contains(query) ||
          meteo.contains(query) ||
          accidents.contains(query) ||
          observations.contains(query) ||
          materiaux.contains(query) ||
          experience.contains(query);
    }).toList();
  }

  void updateSearchText(String text) {
    searchText.value = text;
  }

  // -----------------------------
  // FORM HELPERS
  // -----------------------------
  JournalModel? getJournalById(String id, BuildContext context) {
    try {
      final journal = journalList.firstWhere((j) => j.id == id);
      selectedJournal.value = journal;
      return journal;
    } catch (_) {
      errorMessage.value = 'Journal non trouvé';
      Helper.showSnackBar('Erreur', context, SnackBarType.error);
      return null;
    }
  }

  void loadJournalToForm(JournalModel journal) {
    dateController.text = (journal.jour != null &&
            journal.mois != null &&
            journal.annee != null)
        ? '${journal.jour!.toString().padLeft(2, '0')}/${journal.mois!.toString().padLeft(2, '0')}/${journal.annee}'
        : '';

    meteoController.text = journal.meteo ?? '';
    accidentsController.text = journal.accidents ?? '';
    materiauxController.text = journal.materiaux ?? '';
    essaisController.text = journal.essaisControle ?? '';
    experienceController.text = journal.experience ?? '';
    observationsController.text = journal.observations ?? '';

    ressourcesController.text = journal.ressources ?? '';
    approvisionnementController.text = journal.approvisionnement ?? '';
    travauxController.text = journal.travaux ?? '';
  }

  void clearForm() {
    dateController.clear();
    meteoController.clear();
    accidentsController.clear();
    materiauxController.clear();
    essaisController.clear();
    experienceController.clear();
    observationsController.clear();
    ressourcesController.clear();
    approvisionnementController.clear();
    travauxController.clear();
  }

  // -----------------------------
  // PAYLOAD BUILDERS
  // -----------------------------
  Map<String, dynamic> buildCreatePayload() {
    final payload = <String, dynamic>{};

    final dt = DateFormat('dd/MM/yyyy').parse(dateController.text);
    payload['jour'] = dt.day;
    payload['mois'] = dt.month;
    payload['annee'] = dt.year;

    String? clean(String v) {
      final t = v.trim();
      return t.isEmpty ? null : t;
    }

    void putIfAllowed(String key, String value) {
      if (!allowedFields.contains(key)) return;
      payload[key] = clean(value);
    }

    putIfAllowed('accidents', accidentsController.text);
    putIfAllowed('materiaux', materiauxController.text);
    putIfAllowed('essaisControle', essaisController.text);
    putIfAllowed('experience', experienceController.text);
    putIfAllowed('observations', observationsController.text);
    putIfAllowed('ressources', ressourcesController.text);
    putIfAllowed('approvisionnement', approvisionnementController.text);
    putIfAllowed('travaux', travauxController.text);

    payload['meteo'] = allowedFields.contains('meteo')
        ? (clean(meteoController.text) ?? 'N/A')
        : 'N/A';

    return payload;
  }

  Map<String, dynamic> buildUpdatePayload() {
    // allowed fields coming from fetchAllowedFieldsLocal()
    final allowed = allowedFields.toList();

    final Map<String, dynamic> body = {};

    // IMPORTANT: only include fields that are allowed
    if (allowed.contains('meteo')) {
      body['meteo'] = meteoController.text.trim();
    }
    if (allowed.contains('accidents')) {
      body['accidents'] = accidentsController.text.trim();
    }
    if (allowed.contains('materiaux')) {
      body['materiaux'] = materiauxController.text.trim();
    }
    if (allowed.contains('ressources')) {
      body['ressources'] = ressourcesController.text.trim();
    }
    if (allowed.contains('approvisionnement')) {
      body['approvisionnement'] = approvisionnementController.text.trim();
    }
    if (allowed.contains('travaux')) {
      body['travaux'] = travauxController.text.trim();
    }
    if (allowed.contains('essaisControle')) {
      body['essaisControle'] = essaisController.text.trim();
    }
    if (allowed.contains('experience')) {
      body['experience'] = experienceController.text.trim();
    }
    if (allowed.contains('observations')) {
      body['observations'] = observationsController.text.trim();
    }

    // optional: remove empty strings (avoid sending "edits" that are empty)
    body.removeWhere((k, v) => v is String && v.trim().isEmpty);

    // ✅ DEBUG (super important)
    print('------ UPDATE PAYLOAD DEBUG ------');
    print('allowedFields = $allowed');
    print('payload = $body');
    print('----------------------------------');

    return body;
  }

  // -----------------------------
  // CREATE / UPDATE / DELETE
  // -----------------------------
  bool _validateCreate(BuildContext context) {
    if (dateController.text.isEmpty) {
      Helper.showSnackBar(
          'Veuillez sélectionner une date', context, SnackBarType.error);
      return false;
    }
    if (allowedFields.contains('meteo') &&
        meteoController.text.trim().isEmpty) {
      Helper.showSnackBar(
          'Veuillez saisir la météo', context, SnackBarType.error);
      return false;
    }
    return true;
  }

  Future<bool> createJournal(BuildContext context) async {
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      if (!_validateCreate(context)) return false;

      final payload = buildCreatePayload();
      final result = await injector<JournalRepository>()
          .addJournalPayload(payload, projectId.value);

      return result.fold(
        (failure) {
          errorMessage.value = failure.message;
          Helper.showSnackBar('Erreur', context, SnackBarType.error);
          return false;
        },
        (_) async {
          await getAllJournals();
          Helper.showSnackBar(
              'Journal créé avec succès', context, SnackBarType.success);
          clearForm();
          return true;
        },
      );
    } catch (e) {
      errorMessage.value = 'Erreur lors de la création: ${e.toString()}';
      Helper.showSnackBar('Erreur', context, SnackBarType.error);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> updateJournal(BuildContext context, String journalId) async {
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final payload = buildUpdatePayload();
      final result = await injector<JournalRepository>()
          .updateJournalPayload(journalId, payload);

      return result.fold(
        (failure) {
          errorMessage.value = failure.message;
          Helper.showSnackBar('Erreur', context, SnackBarType.error);
          return false;
        },
        (_) async {
          await getAllJournals();
          Helper.showSnackBar(
              'Journal mis à jour avec succès', context, SnackBarType.success);
          return true;
        },
      );
    } catch (e) {
      errorMessage.value = 'Erreur lors de la mise à jour: ${e.toString()}';
      Helper.showSnackBar('Erreur', context, SnackBarType.error);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteJournal(String journalId, BuildContext context) async {
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final result =
          await injector<JournalRepository>().deleteJournal(journalId);

      return result.fold(
        (failure) {
          errorMessage.value = failure.message;
          Helper.showSnackBar(
              'Erreur lors de la suppression', context, SnackBarType.error);
          return false;
        },
        (_) {
          journalList.removeWhere((j) => j.id == journalId);
          _filterJournals();
          Helper.showSnackBar(
              'Journal supprimé avec succès', context, SnackBarType.success);
          return true;
        },
      );
    } catch (e) {
      errorMessage.value = 'Erreur lors de la suppression: ${e.toString()}';
      Helper.showSnackBar('Erreur', context, SnackBarType.error);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  // -----------------------------
  // DATE PICKER / RULES
  // -----------------------------
  Future<void> selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
    );

    if (picked != null) {
      dateController.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  bool isJournalCreationAllowed() => true;

  void showCreationLockedMessage(BuildContext context) {
    Helper.showSnackBar(
      'La création de journal est impossible après 18h.',
      context,
      SnackBarType.error,
    );
  }
}
