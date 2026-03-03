import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/enums/payment_method_enum.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../login/data/models/user.dart';
import '../../../../register/data/repositories/register_repo.dart';
import '../../../../subscription/data/models/subscription_model.dart';
import '../../../../subscription/presentation/manager/controllers/subscription_controller.dart';
import '../../../data/models/config_model.dart';
import '../../../data/models/organization.dart';
import '../../../data/models/role.dart';
import '../../../home.dart';

class UserController extends GetxController {
  final RxList<User> allUserList = <User>[].obs;
  final RxList<User> userList = <User>[].obs;
  final RxString hint = 'Sélectionner un organisme'.obs;
  final RxList<User?> selectedUsers = <User?>[].obs;
  final RxList<RoleModel> roleList = <RoleModel>[].obs;
  final RxList<OrganizationModel> organizationList = <OrganizationModel>[].obs;
  Map<String, Map<String, bool>> optionsMap = {};
  String? slugRole;

  /// Configuration model
  Rx<ConfigModel?> configModel = Rx<ConfigModel?>(null);

  /// Text editing controllers for project details
  TextEditingController functionController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step2FormKey = GlobalKey<FormState>();

  /// Loading
  RxBool isLoading = false.obs;

  /// Array List
  List<String> listOfSlugs = [];

  ProjectModel? project;
  User? user;
  UserSubscriptionModel? paymentData;

  /// Flag to prevent multiple payment processing
  bool _isProcessingPayment = false;

  @override
  Future<void> onInit() async {
    super.onInit();
    await getAllUsers();
    await getAllOrganization();
    await getDefaultConfig();
  }

  /// Get All User
  Future<void> getAllUsers() async {
    final result = await injector<HomeRepoImpl>().getAllUsers();
    result.fold(
      (failure) {},
      (users) {
        if (users?.isEmpty ?? true) {
        } else {
          allUserList.assignAll(users!);
          allUserList.removeWhere((user) =>
              selectedUsers.any((selectedUser) => selectedUser?.id == user.id));
          userList.assignAll(allUserList);
        }
      },
    );
  }

  /// Get All Organization
  Future<void> getAllOrganization() async {
    final result = await injector<HomeRepoImpl>().getAllOrganizations();
    result.fold(
      (failure) {},
      (organizations) {
        if (organizations?.isEmpty ?? true) {
        } else {
          organizationList.assignAll(
              organizations!); // Assign fetched projects to the projectList
        }
      },
    );
  }

  /// Get Default Configuration
  Future<void> getDefaultConfig() async {
    final result = await injector<HomeRepoImpl>().getDefaultConfig();
    result.fold(
      (failure) {
        // Handle failure - you might want to set a default config or show error
        print('Failed to load config: ${failure.message}');
      },
      (config) {
        configModel.value = config;
        print('object ${configModel.value?.priceSubscription}');
      },
    );
  }

  /// Create or update payment data
  void setPaymentData({
    required int userCount,
    String paymentMethod = 'Konnect',
    bool isPaidComplete = true,
    String paymentRef = '',
    String notes = '',
  }) {
    if (user?.id == null || project?.id == null) {
      print('User or project data is missing ${user?.id}, ${project?.id}');
      return;
    }

    paymentData = UserSubscriptionModel(
      userId: user!.id!,
      projectId: project!.id!,
      nbStakeholderPaid: userCount,
      month: DateTime.now().month,
      year: DateTime.now().year,
      paymentMethod: paymentMethod,
      isPaidComplete: isPaidComplete,
      paymentRef: paymentRef,
      notes: notes,
    );
  }

  /// Update Payment
  Future<void> updatePayment(String konnectId, [BuildContext? context]) async {
    if (paymentData == null) {
      if (context != null) {
        Helper.showSnackBar(
          'Aucune donnée de paiement disponible',
          context,
          SnackBarType.error,
        );
      }
      return;
    }

    try {
      final result = await injector<HomeRepoImpl>()
          .updatePayment(paymentData!.copyWith(paymentRef: konnectId));

      await result.fold(
        (failure) async {
          print('Failed to update payment: ${failure.message}');
          if (context != null) {
            Helper.showSnackBar(
              'Erreur lors de la mise à jour du paiement: ${failure.message}',
              context,
              SnackBarType.error,
            );
          }
        },
        (response) async {
          if (context != null) {
            Helper.showSnackBar(
              'Paiement enregistré, ajout de l\'utilisateur en cours...',
              context,
              SnackBarType.info,
            );
          }

          await _retryUpdateProjectAfterPayment(context);

          // Clear payment data after successful processing
          paymentData = null;
        },
      );
    } catch (e) {
      print('Unexpected error during payment update: $e');
      if (context != null) {
        Helper.showSnackBar(
          'Erreur inattendue lors du paiement: $e',
          context,
          SnackBarType.error,
        );
      }
    }
  }

  /// Retry updating project and adding user after successful payment
  Future<void> _retryUpdateProjectAfterPayment(BuildContext? context) async {
    final User? currentUser =
        injector<HiveHelper>().getUser(); // Get the current user

    if (user == null || project == null) {
      if (context != null) {
        Helper.showSnackBar(
          'Données utilisateur ou projet manquantes',
          context,
          SnackBarType.error,
        );
      }
      return;
    }

    // Prevent multiple executions
    if (_isProcessingPayment) {
      return;
    }

    try {
      _isProcessingPayment = true; // Set flag to prevent multiple executions

      if (context != null) {
        isLoading.value = true;
      }

      // Check if user is already in the project to avoid duplicates
      final existingUserProjects = project?.userProjects ?? [];

      // Prepare project data with user permissions and roles
      final existingPermissions = project?.userProjectPermissions ?? [];
      project?.userProjectPermissions = [
        ...existingPermissions.map((e) => UserProjectPermissions(
            projectId: e!.projectId,
            userId: e.userId,
            permissionSlugs: e.permissionSlugs ?? [])),
        UserProjectPermissions(
            projectId: project!.id,
            userId: user!.id!,
            permissionSlugs: listOfSlugs),
      ];
      project?.organizationId = currentUser?.organizationId;
      // Properly append new user to existing userProjects array
      project?.userProjects = [
        ...existingUserProjects,
        UserProjects(
          userId: user!.id,
          role: functionController.text.isNotEmpty
              ? functionController.text
              : 'Member',
          projectId: project?.id,
          status: 'pending', // Set default status for new user
        ),
      ];

      // Retry updating the project
      final result = await injector<HomeRepoImpl>().updateProject(project!);
      await result.fold(
        (failure) async {
          if (context != null) {
            Helper.showSnackBar(
              "Erreur lors de l'ajout de l'utilisateur: ${failure.message}",
              context,
              SnackBarType.error,
            );
          }
        },
        (success) async {
          selectedUsers.value.add(user);
          selectedUsers.refresh(); // Trigger UI update

          // Refresh project data
          await Get.find<HomeController>().getAllProjects();

          if (context != null) {
            // Close any open dialogs
            int popCount = 0;
            while (Navigator.canPop(context) && popCount < 3) {
              Navigator.of(context).pop();
              popCount++;
            }

            // Show success message
            Helper.showSnackBar(
              'Paiement effectué avec succès! ${user?.firstname ?? ''} ${user?.lastname ?? ''} a été ajouté au projet.',
              context,
              SnackBarType.success,
            );
          }

          // Clear data after successful operation
          clearData();
        },
      );
    } catch (e) {
      if (context != null) {
        Helper.showSnackBar(
          'Erreur inattendue lors de l\'ajout de l\'utilisateur: $e',
          context,
          SnackBarType.error,
        );
      }
    } finally {
      // Always reset flags and loading state
      if (context != null) {
        isLoading.value = false;
      }
      _isProcessingPayment = false; // Reset flag to allow future payments
    }
  }

  Future<void> addUser(BuildContext context, String mail) async {
    if (!GetUtils.isEmail(mail)) {
      Helper.showSnackBar('Veuillez saisir une adresse email valide', context,
          SnackBarType.error);
      return;
    }

    // Check if user already exists
    if (allUserList
        .any((user) => user.email?.toLowerCase() == mail.toLowerCase())) {
      Helper.showSnackBar(
          'Cet utilisateur existe déjà', context, SnackBarType.error);
      return;
    }

    isLoading.value = true;
    try {
      final result = await injector<RegisterRepoImpl>().inviteUser(email: mail);
      await result.fold(
        (failure) {
          Helper.showSnackBar(failure.message, context, SnackBarType.error);
        },
        (r) async {
          user = r;

          Helper.showSnackBar(
              'Utilisateur ajouté avec succès.', context, SnackBarType.success);
        },
      );
    } catch (e) {
      Helper.showSnackBar(
          'Une erreur est survenue: $e', context, SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  // Show payment popup when stakeholder limit is exceeded
  Future<void> _showPaymentPopup(BuildContext context) async {
    final TextEditingController userCountController = TextEditingController();
    final currentUserCount = project?.userProjects?.length ?? 0;
    // Capture current user/project to ensure they persist while dialogs are open
    final capturedUser = user;
    final capturedProject = project;

    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (BuildContext context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                    ),
                    child: const Icon(
                      Icons.people_alt_outlined,
                      color: AppColors.primaryColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Limite de parties prenantes atteinte',
                      style: AppTextStyles.cardStyle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vous avez ajouté ${user?.firstname ?? ''} ${user?.lastname ?? ''} au projet.',
                    style: AppTextStyles.cardStyle.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.group,
                          size: 15,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Parties prenantes actuelles: $currentUserCount',
                          style: AppTextStyles.cardStyle.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Text(
                'Choisissez une option de paiement:',
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 16),

              // Action buttons
              Column(
                children: [
                  // Pay for just the added user
                  CustomButton(
                      icon: Icons.payment_outlined,
                      onPressed: () {
                        final parentContext = Get.context ?? context;
                        Navigator.pop(context);
                        // Restore captured state in case it was cleared elsewhere
                        if (user == null && capturedUser != null) user = capturedUser;
                        if (project == null && capturedProject != null) project = capturedProject;
                        _proceedToPayment(parentContext, 1);
                      },
                      title: 'Payer pour cette personne'),
                  const SizedBox(height: 12),

                  // Choose custom number of users
                  CustomButton(
                      color: Colors.white,
                      hasBorder: true,
                      icon: Icons.group_add_outlined,
                      onPressed: () {
                        final parentContext = Get.context ?? context;
                        Navigator.pop(context);
                        // Restore captured state in case it was cleared elsewhere
                        if (user == null && capturedUser != null) user = capturedUser;
                        if (project == null && capturedProject != null) project = capturedProject;
                        _showCustomUserCountDialog(parentContext);
                      },
                      title: "Choisir le nombre d'utilisateurs"),
                  const SizedBox(height: 12),

                  // Cancel
                  CustomButton(
                      color: Colors.white,
                      hasBorder: true,
                      icon: Icons.cancel_outlined,
                      onPressed: () => Navigator.pop(context),
                      title: 'Annuler')
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Show dialog to choose custom number of users to pay for
  Future<void> _showCustomUserCountDialog(BuildContext context) async {
    final TextEditingController userCountController = TextEditingController();

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (BuildContext context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calculate_outlined,
                      color: AppColors.primaryColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Nombre d\'utilisateurs à payer',
                      style: AppTextStyles.cardStyle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Description
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Combien d\'utilisateurs voulez-vous payer?',
                      style: AppTextStyles.cardStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Input field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: userCountController,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.cardStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Nombre d\'utilisateurs',
                    labelStyle: AppTextStyles.cardStyle.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                    hintText: 'Ex: 5',
                    hintStyle: AppTextStyles.cardStyle.copyWith(
                      color: Colors.grey.shade500,
                    ),
                    prefixIcon: const Icon(
                      Icons.people,
                      color: AppColors.primaryColor,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onPressed: () {
                        final userCount =
                            int.tryParse(userCountController.text) ?? 0;
                        if (userCount > 0) {
                          final parentContext = Get.context ?? context;
                          Navigator.pop(context);
                          _proceedToPayment(parentContext, userCount);
                        } else {
                          // Show error for invalid number
                          Get.snackbar(
                            'Erreur',
                            'Veuillez entrer un nombre valide d\'utilisateurs',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red.shade100,
                            colorText: Colors.red.shade800,
                            icon: Icon(
                              Icons.error_outline,
                              color: Colors.red.shade800,
                            ),
                          );
                        }
                      },
                      title: 'Confirmer',
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      hasBorder: true,
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                      title: 'Annuler',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Proceed to payment with specified number of users
  Future<void> _proceedToPayment(BuildContext context, int userCount) async {
    try {
      // Ensure configuration is loaded and has a valid subscription price
      if (configModel.value?.priceSubscription == null ||
          (configModel.value!.priceSubscription!) <= 0.0) {
        await getDefaultConfig();
      }

      final double price = configModel.value?.priceSubscription ?? 0.0;
      if (price <= 0) {
        Helper.showSnackBar(
          "Le prix de l'abonnement est indisponible. Veuillez réessayer.",
          context,
          SnackBarType.error,
        );
        return;
      }

      // Store payment data for later use in updatePayment
      setPaymentData(userCount: userCount);

      await Get.find<SubscriptionController>()
          .paidUsersInvoice(price, context, paymentData!);

      // Show confirmation message
      Helper.showSnackBar(
        'Redirection vers le paiement pour $userCount utilisateur${userCount > 1 ? 's' : ''}',
        context,
        SnackBarType.info,
      );
    } catch (e) {
      Helper.showSnackBar(
        'Erreur lors de la redirection vers le paiement: $e',
        context,
        SnackBarType.error,
      );
    }
  }

  Future<void> updateUser(BuildContext context) async {}

  Future<void> updateProject(BuildContext context) async {
    final currentUser = injector<HiveHelper>().getUser();
    isLoading.toggle();
    project?.userProjectPermissions = [
      ...project?.userProjectPermissions?.map((e) => UserProjectPermissions(
              projectId: e!.projectId,
              userId: e.userId,
              permissionSlugs: e.permissionSlugs ?? [])) ??
          [],
      UserProjectPermissions(
          projectId: project!.id,
          userId: user!.id!,
          permissionSlugs: listOfSlugs),
    ];
    project?.organizationId = currentUser?.organizationId;

    project?.userProjects = [
      UserProjects(
        userId: user!.id,
        role: '',
        projectId: project?.id,
        status: 'pending', // Set default status for new user
      ),
    ];
    bool shouldClearData = true; // Avoid clearing when showing payment popup
    try {
      final result = await injector<HomeRepoImpl>().updateProject(project!);
      await result.fold(
        (l) async {
          FailureHelper.instance.handleFailures(l, context);
        },
        (r) async {
          if (r != null) {
            selectedUsers.add(user);
            await Get.find<HomeController>().getAllProjects();
            isLoading.toggle();
            Navigator.of(context).pop();
            Helper.showSnackBar('Votre projet a été mis à jour avec succès',
                context, SnackBarType.success);
          }
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      if (shouldClearData) {
        clearData();
      }
      isLoading.value = false;
    }
  }

  Future<void> addUserProjectRole(BuildContext context) async {
    isLoading.toggle();
    try {
      final result = await injector<HomeRepoImpl>().addUserProjectRole(
        projectId: project!.id!,
        userId: user!.id!,
        listSlugs: listOfSlugs,
      );
      await result.fold(
        (l) {
          FailureHelper.instance.handleFailures(l, context);
        },
        (r) async {
          if (r != null) {
            Helper.showSnackBar('Utilisateur ajouté avec succès.', context,
                SnackBarType.success);
          }
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle();
    }
  }

  void clearData() {
    hint.value = 'Sélectionner un organisme';
    optionsMap.clear();
    functionController.clear();
    emailController.clear();
    listOfSlugs.clear();
    user = null; // Reset user selection
    update(); // Update UI
  }

  void addSlug(String slug) {
    if (!listOfSlugs.contains(slug)) {
      listOfSlugs.add(slug);
    }
  }

  // Method to remove a slug from the list
  void removeSlug(String slug) {
    if (listOfSlugs.contains(slug)) {
      listOfSlugs.remove(slug);
    }
  }
}
