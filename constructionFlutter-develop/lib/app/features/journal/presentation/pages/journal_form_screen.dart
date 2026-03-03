import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../../../core/helpers/helpers.dart';
import '../../data/models/journal_model.dart';
import '../manager/controllers/journal_controller.dart';

class JournalFormScreen extends StatefulWidget {
  const JournalFormScreen({super.key});

  @override
  State<JournalFormScreen> createState() => _JournalFormScreenState();
}

class _JournalFormScreenState extends State<JournalFormScreen>
    with SingleTickerProviderStateMixin {
  final JournalController controller = Get.find<JournalController>();
  final _formKey = GlobalKey<FormState>();

  late bool isEditing;
  late String journalId;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Focus nodes
  final FocusNode _meteoFocus = FocusNode();
  final FocusNode _accidentsFocus = FocusNode();
  final FocusNode _materiauxFocus = FocusNode();
  final FocusNode _ressourcesFocus = FocusNode();
  final FocusNode _approvisionnementFocus = FocusNode();
  final FocusNode _travauxFocus = FocusNode();
  final FocusNode _essaisFocus = FocusNode();
  final FocusNode _experienceFocus = FocusNode();
  final FocusNode _observationsFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    final args = Get.arguments ?? {};
    isEditing = (args['isEditing'] ?? false) as bool;
    journalId = (args['journalId'] ?? '').toString();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final hiveUser = injector<HiveHelper>().getUser();
      final hiveOrgType = hiveUser?.organization?.organismeType;

      if (isEditing) {
        final found = controller.journalList.firstWhereOrNull(
          (j) => j.id?.toString() == journalId,
        );

        if (found != null) {
          controller.selectedJournal.value = found;
          controller.loadJournalToForm(found);
          final u = injector<HiveHelper>().getUser();
          debugPrint(
              "HIVE USER => id=${u?.id} orgId=${u?.organizationId} orgType=${u?.organization?.organismeType}");
          await controller.fetchAllowedFieldsLocal(
            fallbackOrganismeType: found.organismeType ?? hiveOrgType,
          );
          return;
        }

        // fallback create mode if journal not found
        isEditing = false;
        journalId = '';
        controller.selectedJournal.value = null;
        controller.clearForm();
        controller.dateController.text =
            DateFormat('dd/MM/yyyy').format(DateTime.now());

        await controller.fetchAllowedFieldsLocal(
          fallbackOrganismeType: hiveOrgType,
        );

        if (!mounted) return;
        setState(() {});
        return;
      }

      // create mode
      controller.selectedJournal.value = null;
      controller.clearForm();
      controller.dateController.text =
          DateFormat('dd/MM/yyyy').format(DateTime.now());

      await controller.fetchAllowedFieldsLocal(
        fallbackOrganismeType: hiveOrgType,
      );
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _meteoFocus.dispose();
    _accidentsFocus.dispose();
    _materiauxFocus.dispose();
    _ressourcesFocus.dispose();
    _approvisionnementFocus.dispose();
    _travauxFocus.dispose();
    _essaisFocus.dispose();
    _experienceFocus.dispose();
    _observationsFocus.dispose();
    super.dispose();
  }

  // Add journal variable for null check
  JournalModel? get journal => controller.selectedJournal.value;
  // Helper method for section headers
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 16.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.grey800,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for chips
  Widget _buildWhoChip(String label) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.grey200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.grey700,
        ),
      ),
    );
  }

  // Wrapper card
  Widget _card({required Widget child}) => Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
          side: const BorderSide(color: AppColors.grey200, width: 1),
        ),
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Debug prints
    print('JournalFormScreen: journal = ${journal?.id?.toString() ?? 'null'}');
    print('JournalFormScreen: allowedFields = ${controller.allowedFields}');
    print('JournalFormScreen: isEditing = $isEditing, journalId = $journalId');

    final bool requiresJournalButMissing = isEditing && journal == null;

    return Scaffold(
      backgroundColor: AppColors.grey200.withOpacity(0.3),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          isEditing ? 'Modifier le journal' : 'Nouveau journal',
          style: AppTextStyles.settingsStyle.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.grey800,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.grey700),
          onPressed: () {
            HapticFeedback.lightImpact();
            Get.back();
          },
        ),
        actions: [
          Obx(() {
            if (controller.isSubmitting.value) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                ),
              );
            }

            // ✅ disable submit if editing but journal not loaded
            return IconButton(
              icon: const Icon(Icons.check, color: AppColors.primaryColor),
              onPressed: requiresJournalButMissing
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      _submitForm(context);
                    },
            );
          }),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Only block screen if EDIT mode requires journal but it is missing
                  if (requiresJournalButMissing)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          'Impossible de modifier: journal introuvable.',
                          style:
                              const TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ),
                    )
                  else ...[
                    // ❗ Create locked after 18h (create only)
                    if (!isEditing && !controller.isJournalCreationAllowed())
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.danger.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_clock,
                                color: AppColors.danger, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Création impossible',
                                    style: AppTextStyles.settingsStyle.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'La création de journal est fermée après 18h.',
                                    style: AppTextStyles.settingsStyle.copyWith(
                                      fontSize: 13,
                                      color: AppColors.grey700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    _buildFormHeader(),
                    const SizedBox(height: 16),

                    // Champs dynamiques selon allowedFields
                    Obx(() {
                      if (controller.allowedFieldsLoading.value) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      // ✅ If allowedFields isn't ready yet, show all fields OR show a safe message
                      if (controller.allowedFields.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text('Chargement des champs autorisés...'),
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.allowedFields.contains('date')) ...[
                            _buildSectionHeader(context, 'Date du journal'),
                            _card(child: _buildDateField(context)),
                          ],
                          if (controller.allowedFields.contains('meteo')) ...[
                            _buildSectionHeader(
                                context, 'Conditions météorologiques'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.meteoController,
                                    label: 'Météo',
                                    hint: 'Ex: Ensoleillé, 25°C',
                                    icon: Icons.wb_sunny,
                                    focusNode: _meteoFocus,
                                    nextFocus: _accidentsFocus,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Veuillez saisir la météo';
                                      }
                                      return null;
                                    },
                                  ),
                                  _buildWhoChip('Rempli par : HSE'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields
                              .contains('accidents')) ...[
                            _buildSectionHeader(
                                context, 'Sécurité et incidents'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.accidentsController,
                                    label: 'Accidents',
                                    hint:
                                        'Décrivez les accidents survenus (si applicable)',
                                    icon: Icons.warning_amber_rounded,
                                    focusNode: _accidentsFocus,
                                    nextFocus: _materiauxFocus,
                                    maxLines: 3,
                                  ),
                                  _buildWhoChip('Rempli par : HSE'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields
                              .contains('materiaux')) ...[
                            _buildSectionHeader(
                                context, 'Matériaux et équipements'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.materiauxController,
                                    label: 'Matériaux/Équipements',
                                    hint:
                                        'Listez les matériaux et équipements utilisés',
                                    icon: Icons.category,
                                    focusNode: _materiauxFocus,
                                    nextFocus: _ressourcesFocus,
                                    maxLines: 3,
                                  ),
                                  _buildWhoChip('Rempli par : Entreprise'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields
                              .contains('ressources')) ...[
                            _buildSectionHeader(context,
                                'Ressources (main d’œuvre / matériel)'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.ressourcesController,
                                    label: 'Ressources',
                                    hint: 'Ex: 12 ouvriers, 1 grue...',
                                    icon: Icons.groups_2,
                                    focusNode: _ressourcesFocus,
                                    nextFocus: _approvisionnementFocus,
                                    maxLines: 3,
                                  ),
                                  _buildWhoChip('Rempli par : Entreprise'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields
                              .contains('approvisionnement')) ...[
                            _buildSectionHeader(
                                context, 'Approvisionnement quotidien'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller:
                                        controller.approvisionnementController,
                                    label: 'Approvisionnement',
                                    hint: 'Ex: Ciment 50 sacs...',
                                    icon: Icons.local_shipping_outlined,
                                    focusNode: _approvisionnementFocus,
                                    nextFocus: _travauxFocus,
                                    maxLines: 3,
                                  ),
                                  _buildWhoChip('Rempli par : Entreprise'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields.contains('travaux')) ...[
                            _buildSectionHeader(
                                context, 'Travaux réalisés / en cours'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.travauxController,
                                    label: 'Travaux',
                                    hint: 'Ex: Zone A - Ferraillage...',
                                    icon: Icons.construction,
                                    focusNode: _travauxFocus,
                                    nextFocus: _essaisFocus,
                                    maxLines: 4,
                                  ),
                                  _buildWhoChip('Rempli par : Entreprise'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields
                              .contains('essaisControle')) ...[
                            _buildSectionHeader(context, 'Contrôle et qualité'),
                            _card(
                              child: Column(
                                children: [
                                  _buildTextField(
                                    controller: controller.essaisController,
                                    label: 'Essais de contrôle / réception',
                                    hint:
                                        'Décrivez les essais effectués et résultats',
                                    icon: Icons.check_circle_outline,
                                    focusNode: _essaisFocus,
                                    nextFocus: _experienceFocus,
                                    maxLines: 3,
                                  ),
                                  _buildWhoChip(
                                      'Rempli par : Bureau de contrôle'),
                                ],
                              ),
                            ),
                          ],
                          if (controller.allowedFields.contains('experience') ||
                              controller.allowedFields
                                  .contains('observations')) ...[
                            _buildSectionHeader(
                                context, 'Notes et observations'),
                            _card(
                              child: Column(
                                children: [
                                  if (controller.allowedFields
                                      .contains('experience')) ...[
                                    _buildTextField(
                                      controller:
                                          controller.experienceController,
                                      label: 'Expérience',
                                      hint: 'Partagez votre expérience du jour',
                                      icon: Icons.psychology,
                                      focusNode: _experienceFocus,
                                      nextFocus: _observationsFocus,
                                      maxLines: 3,
                                    ),
                                    _buildWhoChip('Rempli par : Entreprise'),
                                    const SizedBox(height: 16),
                                  ],
                                  if (controller.allowedFields
                                      .contains('observations')) ...[
                                    _buildTextField(
                                      controller:
                                          controller.observationsController,
                                      label: 'Observations',
                                      hint: 'Notez vos observations générales',
                                      icon: Icons.visibility,
                                      focusNode: _observationsFocus,
                                      maxLines: 3,
                                    ),
                                    _buildWhoChip(
                                        'Rempli par : Maître d’ouvrage'),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    }),

                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormHeader() => Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isEditing ? Icons.edit_note : Icons.note_add,
                size: 24,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing
                        ? 'Modification du journal'
                        : 'Création d\'un nouveau journal',
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.grey800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isEditing
                        ? 'Mettez à jour les informations du journal'
                        : 'Remplissez les informations pour créer un nouveau journal',
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 14,
                      color: AppColors.grey600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildSubmitButton() => Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            _submitForm(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Obx(() {
            if (controller.isSubmitting.value) {
              return const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              );
            }
            return Text(
              isEditing ? 'Mettre à jour' : 'Créer le journal',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            );
          }),
        ),
      );

  Widget _buildDateField(BuildContext context) => InkWell(
        onTap: () async {
          HapticFeedback.selectionClick();
          await controller.selectDate(context);
          setState(() {}); // refresh date text
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.grey200.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey300),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date sélectionnée',
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.dateController.text.isEmpty
                          ? 'Sélectionner une date'
                          : controller.dateController.text,
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: controller.dateController.text.isEmpty
                            ? AppColors.grey500
                            : AppColors.grey800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_calendar,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    FocusNode? focusNode,
    FocusNode? nextFocus,
    String? Function(String?)? validator,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getIconColor(icon).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: _getIconColor(icon)),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTextStyles.settingsStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLines: maxLines,
            onFieldSubmitted: (_) {
              if (nextFocus != null)
                FocusScope.of(context).requestFocus(nextFocus);
            },
            textInputAction:
                nextFocus != null ? TextInputAction.next : TextInputAction.done,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.settingsStyle.copyWith(
                fontSize: 14,
                color: AppColors.grey500,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.grey300, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.grey300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _getIconColor(icon), width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.danger, width: 1.5),
              ),
              filled: true,
              fillColor: AppColors.grey200.withOpacity(0.3),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            style: AppTextStyles.settingsStyle.copyWith(
              fontSize: 15,
              color: AppColors.grey800,
              height: 1.5,
            ),
            validator: validator,
          ),
        ],
      );

  Color _getIconColor(IconData icon) {
    if (icon == Icons.wb_sunny) return AppColors.primaryColor;
    if (icon == Icons.warning_amber_rounded) return AppColors.danger;
    if (icon == Icons.category) return AppColors.mediumBlue;
    if (icon == Icons.check_circle_outline) return AppColors.mediumGreen;
    if (icon == Icons.psychology) return AppColors.mediumYellow;
    if (icon == Icons.visibility) return AppColors.darkBlue;
    if (icon == Icons.groups_2) return AppColors.mediumBlue;
    if (icon == Icons.local_shipping_outlined) return AppColors.darkBlue;
    if (icon == Icons.construction) return AppColors.primaryColor;
    return AppColors.primaryColor;
  }

  void _submitForm(BuildContext context) async {
    FocusScope.of(context).unfocus();

    // ✅ Option A: after 18h => no modification too
    final canCreate =
        controller.isJournalCreationAllowed(); // (should be before 18h)
    final selected = controller.selectedJournal.value;
    final canEdit = selected?.isEditable ?? true;

    if (!isEditing && !canCreate) {
      controller.showCreationLockedMessage(context);
      return;
    }

    if (isEditing && !canEdit) {
      Helper.showSnackBar(
        selected?.lockedReason ?? 'Lecture seule après 18h.',
        context,
        SnackBarType.warning,
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Veuillez remplir tous les champs obligatoires',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(10),
        ),
      );
      return;
    }

    bool success;
    if (isEditing) {
      success = await controller.updateJournal(context, journalId);
    } else {
      success = await controller.createJournal(context);
    }

    if (success) {
      await controller.getAllJournals();
      _showSuccessAnimation(context);
    }

    if (controller.allowedFieldsLoading.value) {
      Helper.showSnackBar(
          'Chargement des champs autorisés...', context, SnackBarType.warning);
      return;
    }
  }

  void _showSuccessAnimation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.mediumGreen,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isEditing
                    ? 'Journal mis à jour avec succès'
                    : 'Journal créé avec succès',
                style: AppTextStyles.settingsStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Vous pouvez maintenant le consulter dans la liste des journaux',
                style: AppTextStyles.settingsStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.grey600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.of(context).pop();
      Get.back();
    });
  }
}
