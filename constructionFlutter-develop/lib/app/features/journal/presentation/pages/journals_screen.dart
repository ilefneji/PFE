import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/app_text_styles.dart';
import '../../../../config/config.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/models/journal_model.dart';
import '../manager/controllers/journal_controller.dart';

class JournalsScreen extends StatefulWidget {
  final bool isStandalone;

  const JournalsScreen({super.key, this.isStandalone = false});

  @override
  State<JournalsScreen> createState() => _JournalsScreenState();
}

class _JournalsScreenState extends State<JournalsScreen>
    with SingleTickerProviderStateMixin {
  final JournalController controller = Get.find<JournalController>();

  late AnimationController _animationController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _searchController.addListener(() {
      controller.updateSearchText(_searchController.text);
    });

    // Ouvre automatiquement le formulaire du journal du jour
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final j = await controller.openTodayJournal(
          controller.projectId.value, context);

      if (!mounted) return;

      if (j != null && j.id != null) {
        controller.selectedJournal.value = j;
        controller.loadJournalToForm(j);

        Get.toNamed(
          AppRoutes.JOURNAL_FORM,
          arguments: {'journalId': j.id!, 'isEditing': true},
        );
        return;
      }

      // ✅ on reste sur la liste, pas de navigation vers un form vide

    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationController.forward(from: 0.0);
  }

@override
Widget build(BuildContext context) {
  if (widget.isStandalone) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Journal de Chantier',
          style: AppTextStyles.settingsStyle.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          _buildSearchAndFilterBar(),
          Expanded(child: _buildJournalList(isEmbedded: false)),
        ],
      ),
    );
  }

  // ✅ Embedded (non-standalone): PAS de Expanded si parent height est inconnue
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _buildSearchAndFilterBar(),
      _buildJournalList(isEmbedded: true),
    ],
  );
}

Widget _buildJournalList({required bool isEmbedded}) {
  return Obx(() {
    if (controller.isLoading.value) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryColor,
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (controller.filteredJournalList.isEmpty) {
      return controller.searchText.value.isEmpty
          ? _buildEmptyState()
          : _buildNoResultsState();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: ListView.builder(
        key: ValueKey<int>(controller.filteredJournalList.length),
        padding: const EdgeInsets.all(16),
        itemCount: controller.filteredJournalList.length,
        shrinkWrap: isEmbedded, // ✅ important en embedded
        physics: isEmbedded
            ? const NeverScrollableScrollPhysics() // ✅ important en embedded
            : const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final journal = controller.filteredJournalList[index];

          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    index / controller.filteredJournalList.length,
                    (index + 1) / controller.filteredJournalList.length,
                    curve: Curves.easeOutQuart,
                  ),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(
                      index / controller.filteredJournalList.length,
                      (index + 1) / controller.filteredJournalList.length,
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
                child: _buildJournalCard(context, journal),
              ),
            ),
          );
        },
      ),
    );
  });
}
  // -----------------------------
  // UI widgets
  // -----------------------------
  Widget _buildSearchAndFilterBar() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.grey200.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher un journal...',
                  hintStyle: AppTextStyles.settingsStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.grey600),
                  suffixIcon: Obx(
                    () => controller.searchText.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: AppColors.grey600, size: 20),
                            onPressed: () => _searchController.clear(),
                          )
                        : const SizedBox.shrink(),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Text(
                    controller.filteredJournalList.isEmpty &&
                            controller.searchText.value.isEmpty
                        ? 'Tous les journaux'
                        : controller.searchText.value.isEmpty
                            ? '${controller.journalList.length} journaux'
                            : '${controller.filteredJournalList.length} résultats',
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 14,
                      color: AppColors.grey700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.toggleSortOrder();
                    HapticFeedback.lightImpact();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Obx(
                          () => Icon(
                            controller.sortAscending.value
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 16,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Trier par date',
                          style: AppTextStyles.settingsStyle.copyWith(
                            fontSize: 14,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.book_outlined,
                  size: 64, color: AppColors.primaryColor),
            ),
            const SizedBox(height: 24),
            Text(
              'Aucun journal de chantier',
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.grey800,
              ),
            ),
          ],
        ),
      );

  Widget _buildNoResultsState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey200.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_off,
                  size: 48, color: AppColors.grey600),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun résultat trouvé',
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.grey700,
              ),
            ),
          ],
        ),
      );

  Widget _buildJournalCard(BuildContext context, JournalModel journal) {
    String formattedDate = 'Date non disponible';
    if (journal.jour != null && journal.mois != null && journal.annee != null) {
      try {
        final date = DateTime(journal.annee!, journal.mois!, journal.jour!);
        formattedDate = DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
      } catch (_) {}
    }

    IconData weatherIcon = Icons.wb_sunny;
    if (journal.meteo != null) {
      final meteo = journal.meteo!.toLowerCase();
      if (meteo.contains('pluie') || meteo.contains('pluvieux')) {
        weatherIcon = Icons.water_drop;
      } else if (meteo.contains('nuage') || meteo.contains('couvert')) {
        weatherIcon = Icons.cloud;
      } else if (meteo.contains('orage')) {
        weatherIcon = Icons.flash_on;
      } else if (meteo.contains('vent')) {
        weatherIcon = Icons.air;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();

            // ✅ save selected
            controller.selectedJournal.value = journal;

            // ✅ id nullable => check
            if (journal.id == null) return;

            Get.toNamed(
              AppRoutes.JOURNAL_DETAIL,
              arguments: {'journalId': journal.id!},
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey200, width: 1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.calendar_today,
                              size: 20, color: AppColors.primaryColor),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formattedDate,
                          style: AppTextStyles.settingsStyle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.grey800,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.grey200.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(weatherIcon,
                              size: 16, color: AppColors.primaryColor),
                          const SizedBox(width: 6),
                          Text(
                            journal.meteo ?? 'N/Alkfmdt,hysùpyr,n',
                            style: AppTextStyles.settingsStyle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.grey700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
