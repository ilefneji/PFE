import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/subscription.dart'; 
import '../controllers/subscription_controller.dart';

class SubscriptionListPage extends StatelessWidget {
  const SubscriptionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize date formatting for French locale
    initializeDateFormatting('fr_FR', null);
    
    final SubscriptionController controller = Get.find<SubscriptionController>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('liste_abonnements'.tr),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchSubscriptions(),
            tooltip: 'actualiser'.tr,
          ),
          _actionButton(theme, Icons.add_circle_outline, 'ajouter_un_abonnement'.tr, AppColors.primaryColor, () { 
            // TODO: Implement add subscription navigation/dialog
            Get.snackbar('Action'.tr, 'Ajouter un nouvel abonnement'.tr);
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.subscriptions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.subscriptions_outlined, size: 80, color: theme.disabledColor),
                const SizedBox(height: 20),
                Text(
                  'aucun_abonnement_trouve'.tr, 
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'veuillez_ajouter_un_nouvel_abonnement'.tr, 
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: controller.subscriptions.length,
          itemBuilder: (context, index) {
            final subscriptionModel = controller.subscriptions[index]; 
            final subDetails = subscriptionModel.subscription;
            
            if (subDetails == null) {
              return Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('erreur_chargement_abonnement'.tr)));
            }

            final project = subDetails.project;
            final monthName = DateFormat('MMMM', 'fr_FR').format(DateTime(DateTime.now().year, subDetails.month ?? 1));
            final year = subDetails.year ?? DateTime.now().year;
            final String currencySymbol =  'TND';
            final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: currencySymbol, decimalDigits: 2);
            final shortDateFormat = DateFormat('dd MMM yyyy', 'fr_FR');
            
            Color projectColor = AppColors.primaryColor; 
            if (project?.color != null && project!.color!.startsWith('#')) {
              try {
                final colorString = project.color!.length == 7 ? project.color!.substring(1, 7) : project.color!.substring(1);
                if (colorString.length == 6) { 
                  projectColor = Color(int.parse(colorString, radix: 16) + 0xFF000000);
                }
              } catch (e) { /* Default color remains */ }
            }

            return Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 20),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: projectColor.withOpacity(0.6), width: 1),
                borderRadius: BorderRadius.circular(16)
              ),
              clipBehavior: Clip.antiAlias, 
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (subscriptionModel.id != null) {
                    controller.getSubscription(subscriptionModel.id!);
                    _showSubscriptionDetailsDialog(context, controller, projectColor);
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 8,
                      color: projectColor.withOpacity(0.8),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  project?.name ?? 'nom_projet_indisponible'.tr,
                                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: projectColor),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _buildStatusBadge(subDetails.status, theme),
                              const SizedBox(width: 10),

                              ElevatedButton.icon(
                                onPressed: () => controller.downloadInvoice(subscriptionModel.subscription!.id!),
                                icon: const Icon(Icons.download_rounded, size: 18),
                                label: Text('Télécharger Facture'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: projectColor.withOpacity(0.1),
                                  foregroundColor: projectColor,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),

                            ],
                          ),
                          if (project?.description != null && project!.description!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                project.description!,
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, height: 1.4),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          const SizedBox(height: 16),
                          _buildInfoRow(theme, Icons.calendar_today_outlined, 'periode_abonnement'.tr, '$monthName $year', AppColors.secondaryColor),
                          const SizedBox(height: 10),
                          _buildInfoRow(
                            theme,
                            Icons.monetization_on_outlined,
                            'montant_abonnement'.tr, 
                            '${currencyFormat.format(subscriptionModel.subscription?.priceTotal  ?? 0)} ',
                            Colors.green.shade700,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoRow(theme, Icons.people_outline, 'utilisateurs_inclus'.tr, '${subDetails.userIds.length} ${subDetails.userIds.length == 1 ? 'utilisateur'.tr : 'utilisateurs'.tr}', Colors.blue.shade700),
                          
                          const SizedBox(height: 16),
                          // Download Invoice Button

                          if (project?.localisation != null && project!.localisation!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: _buildInfoRow(theme, Icons.location_on_outlined, 'localisation_projet'.tr, project.localisation!, Colors.orange.shade700),
                            ),

                          if (project?.budget != null && project!.budget! > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: _buildInfoRow(theme, Icons.account_balance_wallet_outlined, 'budget_projet'.tr, currencyFormat.format(project.budget), Colors.teal.shade700),
                            ),

                          if (project?.delai != null && project!.delai! > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: _buildInfoRow(theme, Icons.hourglass_bottom_outlined, 'duree_projet'.tr, '${project.delai} ${project.delaiUnity ?? 'jours'.tr}', Colors.cyan.shade700),
                            ),

                          if (project?.startDate != null || project?.endDate != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: _buildInfoRow(
                                theme,
                                Icons.date_range_outlined,
                                'chronologie_du_projet'.tr, 
                                '${project?.startDate != null ? shortDateFormat.format(project!.startDate!) : 'nd'.tr} - ${project?.endDate != null ? shortDateFormat.format(project!.endDate!) : 'nd'.tr}',
                                Colors.purple.shade700,
                              ),
                            ),
                          
                          const SizedBox(height: 10),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildStatusBadge(String? status, ThemeData theme) {
    bool isPaid = status?.toLowerCase() == 'paid';
    Color backgroundColor = isPaid ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12);
    Color foregroundColor = isPaid ? Colors.green.shade800 : Colors.red.shade800;
    IconData iconData = isPaid ? Icons.check_circle_outline : Icons.error_outline_rounded;
    String text = isPaid ? 'paye'.tr : 'impaye'.tr;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: foregroundColor.withOpacity(0.5), width: 0.8)
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: 15, color: foregroundColor),
          const SizedBox(width: 6),
          Text(
            text.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: foregroundColor, fontWeight: FontWeight.bold, letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String label, String value, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor.withOpacity(0.85)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.textTheme.bodyLarge?.color?.withOpacity(0.8)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButton(ThemeData theme, IconData icon, String tooltip, Color color, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: color, size: 22),
      onPressed: onPressed,
      tooltip: tooltip,
      splashRadius: 20,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }

  void _showSubscriptionDetailsDialog(BuildContext context, SubscriptionController controller, Color projectColor) {
    final ThemeData theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR',  decimalDigits: 2);
    final shortDateFormat = DateFormat('dd MMM yyyy', 'fr_FR');
    
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titlePadding: EdgeInsets.zero,
        contentPadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: projectColor,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'details_de_l_abonnement'.tr,
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Get.back(),
                splashRadius: 20,
              )
            ]
          ),
        ),
        content: Obx(() {
          if (controller.isLoading.value || controller.selectedSubscription.value == null) {
            return const SizedBox(
              height: 180,
              width: double.maxFinite,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          
          final model = controller.selectedSubscription.value!;
          final subscription = model.subscription;
          if (subscription == null) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('erreur_details_abonnement'.tr)));

          final project = subscription.project;
          final monthName = DateFormat('MMMM', 'fr_FR').format(DateTime(DateTime.now().year, subscription.month ?? 1));
          
          return SizedBox(
            width: MediaQuery.of(context).size.width * 0.9, 
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailItem(theme, 'nom_du_projet'.tr, project?.name ?? 'nd'.tr, Icons.business_center_outlined, projectColor),
                  if (project?.description != null && project!.description!.isNotEmpty)
                    _buildDetailItem(theme, 'description_projet'.tr, project.description!, Icons.article_outlined, theme.hintColor, isFullText: true),
                  const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                  _buildDetailItem(theme, 'montant_abonnement'.tr, '${currencyFormat.format(subscription.priceTotal ?? 0)} ''${'TND'.tr}', Icons.monetization_on_outlined, Colors.green.shade700),
                  const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                  _buildDetailItem(theme, 'periode_abonnement'.tr, '$monthName ${subscription.year}', Icons.calendar_today_outlined, AppColors.secondaryColor),
                  const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                  _buildDetailItem(theme, 'id_paiement'.tr, subscription.konnectIdPaiment ?? 'nd'.tr, Icons.vpn_key_outlined, Colors.purple.shade600),
                  const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                  _buildDetailItem(theme, 'statut_abonnement'.tr, '', Icons.info_outline, theme.hintColor, customContent: _buildStatusBadge(subscription.status, theme)),
                  if (project != null) ...[
                    const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                    _buildDetailItem(theme, 'localisation_projet'.tr, project.localisation ?? 'nd'.tr, Icons.location_on_outlined, Colors.orange.shade700),
                    const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                    _buildDetailItem(theme, 'budget_projet'.tr, project.budget != null ? currencyFormat.format(project.budget) : 'nd'.tr, Icons.account_balance_wallet_outlined, Colors.teal.shade700),
                    const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                    _buildDetailItem(theme, 'duree_projet'.tr, project.delai != null ? '${project.delai} ${project.delaiUnity ?? 'jours'.tr}' : 'nd'.tr, Icons.hourglass_bottom_outlined, Colors.cyan.shade700),
                    const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                    _buildDetailItem(theme, 'chronologie_du_projet'.tr, '${project.startDate != null ? shortDateFormat.format(project.startDate!) : 'nd'.tr} - ${project.endDate != null ? shortDateFormat.format(project.endDate!) : 'nd'.tr}', Icons.date_range_outlined, Colors.purple.shade700),
                    const SizedBox(height: 8), Divider(), const SizedBox(height: 8),
                    _buildDetailItem(theme, 'statut_du_projet'.tr, '', Icons.developer_board_outlined, theme.hintColor, 
                      customContent: Text(project.isActive == true ? 'projet_actif'.tr : 'projet_inactif'.tr, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, color: project.isActive == true ? Colors.green.shade700 : Colors.red.shade700))),
                  ],
                  const SizedBox(height: 16), Divider(thickness: 1.5), const SizedBox(height: 16),
                  Text('utilisateurs_abonnes'.tr, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: projectColor)),
                  const SizedBox(height: 10),
                  if (subscription.subscriptionUsers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('aucun_utilisateur_pour_cet_abonnement'.tr, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: theme.hintColor)),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subscription.subscriptionUsers.length,
                      itemBuilder: (ctx, i) {
                        final subUser = subscription.subscriptionUsers[i];
                        return _buildUserListItem(theme, subUser, projectColor.withOpacity(0.08));
                      },
                    ),
                ],
              ),
            ),
          );
        }),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.only(bottom: 16, top: 0, left: 20, right: 20),
        actions: [
          if (controller.selectedSubscription.value?.id != null)
            ElevatedButton.icon(
              icon: const Icon(Icons.download_rounded, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: projectColor.withOpacity(0.1),
                foregroundColor: projectColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              onPressed: () => controller.downloadInvoice(controller.selectedSubscription.value!.id!),
              label: Text('télécharger_facture'.tr),
            ),
          const SizedBox(width: 10),
          TextButton.icon(
            icon: const Icon(Icons.done_all_rounded),
            style: TextButton.styleFrom(foregroundColor: AppColors.primaryColor, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
            onPressed: () => Get.back(),
            label: Text('compris'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailItem(ThemeData theme, String label, String value, IconData icon, Color iconColor, {Widget? customContent, bool isFullText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor.withOpacity(0.9), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                customContent ?? Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, color: theme.textTheme.bodyLarge?.color?.withOpacity(0.85)),
                  maxLines: isFullText ? null : 3,
                  overflow: isFullText ? TextOverflow.visible : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserListItem(ThemeData theme, SubscriptionUser subUser, Color tileColor) {
    final userName = '${subUser.user?.firstname ?? ''} ${subUser.user?.lastname ?? 'utilisateur_inconnu'.tr}';
    final isPaid = subUser.isPaid ?? false;
    return Card(
      elevation: 0.5,
      margin: const EdgeInsets.symmetric(vertical: 5),
      color: tileColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: isPaid ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
          child: Icon(isPaid ? Icons.check_circle_outline : Icons.highlight_off_outlined, color: isPaid ? Colors.green.shade700 : Colors.red.shade700, size: 20),
        ),
        title: Text(userName, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        trailing: Text(
          isPaid ? 'paye'.tr.toUpperCase() : 'impaye'.tr.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(color: isPaid ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
