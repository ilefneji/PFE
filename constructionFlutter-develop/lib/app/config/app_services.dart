class AppServiceApi {
  /// User Endpoints
  static const register = '/users/register';
  static const sendActivationCode = '/users/send-activation-code';
  static const validateActivationCode = '/users/validate-activation-code';
  static const validateResetCode = '/users/validate-reset-code';
  static const   updateUser = '/users/update-user';
  static const login = '/users/login';
  static const forgotPassword = '/users/forgot-password';
  static const resetPassword = '/users/reset-password';
  static const changePassword = '/users/change-password';

  /// Social Authentication Endpoints
  static const googleLogin = '/users/google/login';
  static const googleRegister = '/users/google/register';
  static const microsoftLogin = '/users/microsoft/login';
  static const microsoftRegister = '/users/microsoft/register';
  static const appleLogin = '/users/apple/login';
  static const appleRegister = '/users/apple/register';
  static const updateToken = '/users/update-device-token';

  static String deactivateAccount({required int id}) => '/users/deactivate/$id';
  static const updateImage = '/users/update-image';
  static const getMe = '/users/get-me';
  static const getAllUsers = '/users';
  static const invite = '/users/invite';
  static const resendCode = '/users/resend-activation-code';

  /// Project Endpoints
  static const createProject = '/projects';
  static const getProjects = '/projects';

  static String getProjectById({required int id}) => '/projects/$id';
  static String getProjectByIdProject({required int id}) => '/projects/project/$id';
  static String getProjectByIdUser({required int id}) => '/projects/user/$id';

  static String updateProject({required int id}) => '/projects/$id';
  static String updateSubProject({required int id}) => '/projects/subproject/$id';

  static String archiveProject({required int id}) => '/projects/archiveProject/$id';

  static String deleteProject({required int id}) => '/projects/$id';
  static String getProjectNameAndPermissions({required int projectId , required int userId}) => '/projects/$projectId/permissions/$userId';

  /// Subscription Endpoints
  static const getSubscriptions = '/subscriptions';
  static  String getSubscriptionsByProjectId(int projectId,int organizationId) => '/subscriptions/project?projectId=$projectId&organizationId=$organizationId';
  static  String getSubscriptionsByUserId(int userId,int organizationId) => '/subscriptions/user?userId=$userId&organizationId=$organizationId';
  static  String downloadInvoiceBySub(int idSubscription) => '/subscriptions/$idSubscription/invoice';
  static  String getUserProjectPaymentStatus({required int userId}) => '/subscriptions/user/$userId/paid-project-ids';

  static String updateSubscription({required int id}) => '/subscriptions/$id';

  /// Activity Endpoints
  static const createActivity = '/activities';
  static const getActivities = '/activities';

  static String getActivityById({required int id}) => '/activities/$id';
  static String getActivityByProjectId({required int id}) => '/activities/project/$id';

  static String updateActivity({required int id}) => '/activities/$id';

  static String deleteActivity({required int id}) => '/activities/$id';

  /// Planning Endpoints
  static const createPlanning = '/plannings';
  static const getPlannings = '/plannings';

  static String getPlanningById({required int id}) => '/plannings/$id';

  static String updatePlanning({required int id}) => '/plannings/$id';

  static String deletePlanning({required int id}) => '/plannings/$id';

  /// Meet Endpoints
  static const createMeet = '/meets';
  static const getMeets = '/meets';

  static String getMeetById({required int id}) => '/meets/$id';

  static String updateMeet({required int id}) => '/meets/$id';

  static String deleteMeet({required int id}) => '/meets/$id';

  /// Event Endpoints
  static const createEvent = '/events';
  static const getEvents = '/events';

  static String getEventById({required int id}) => '/events/$id';
  static String approvedPvById({required int userId , required pvId}) => '/pvs/$userId/$pvId/approval';
  static String getEventByIdProject({required int id}) => '/events/project/$id';
  static String getEventByIdUser({required int id}) => '/events/user/$id';

  static String updateEvent({required int id}) => '/events/$id';

  static String deleteEvent({required int id}) => '/events/$id';


  /// Pv Endpoints
  static const createRE = '/pvs';
  static const createPv = '/pv-comment';
  static const getPvs = '/pvs';

  static String getPvById({required int id}) => '/pvs/$id';
  static String getAllPvsByUserId({required int idUser}) => '/pvs/user/$idUser';
  static String getAllPvsByEventId({required int eventId}) => '/pv-comment/event/$eventId';
  static String getAllEventRapportByEventId({required int eventId}) => '/pvs/event/$eventId';
  static String getAllPvsByProjectId({required int projectId}) => '/pvs/project/$projectId';
  static String getAllPvCommentByProjectId({required int projectId}) => '/pv-comment/project/${projectId}';

  static String updatePv({required int id}) => '/pvs/$id';

  static String deletePv({required int id}) => '/pvs/$id';

  /// Activity Projects Endpoints
  static const createActivityProject = '/activity-projects';
  static const getActivityProjects = '/activity-projects';

  static String getActivityProjectById({required int id}) => '/activity-projects/$id';

  static String updateActivityProject({required int id}) => '/activity-projects/$id';

  static String deleteActivityProject({required int id}) => '/activity-projects/$id';

  /// User Project Permissions Endpoints
  static const createUserProjectPermission = '/user-project-permissions';
  static const getUserProjectPermissions = '/user-project-permissions';

  static String getUserProjectPermissionById({required int id}) => '/user-project-permissions/$id';

  static String updateUserProjectPermission({required int id}) => '/user-project-permissions/$id';

  static String deleteUserProjectPermission({required int id}) => '/user-project-permissions/$id';

  /// User Project Roles Endpoints
  static const createUserProjectRole = '/user-project-roles';
  static const getUserProjectRoles = '/user-project-roles';

  static String getUserProjectRoleById({required int id}) => '/user-project-roles/$id';

  static String updateUserProjectRole({required int id}) => '/user-project-roles/$id';

  static String deleteUserProjectRole({required int id}) => '/user-project-roles/$id';

  /// Control Endpoints
  static const createControl = '/controls';
  static const getControls = '/controls';

  static String getControlById({required int id}) => '/controls/$id';

  static String updateControl({required int id}) => '/controls/$id';

  static String deleteControl({required int id}) => '/controls/$id';

  /// Control Activities Endpoints
  static const createControlActivity = '/control-activities';
  static const getControlActivities = '/control-activities';

  static String getControlActivityById({required int id}) => '/control-activities/$id';

  static String updateControlActivity({required int id}) => '/control-activities/$id';

  static String deleteControlActivity({required int id}) => '/control-activities/$id';

  /// Activity Families Endpoints
  static const createActivityFamily = '/activity-families';
  static const getActivityFamilies = '/activity-families';

  static String getActivityFamilyById({required int id}) => '/activity-families/$id';

  static String updateActivityFamily({required int id}) => '/activity-families/$id';

  static String deleteActivityFamily({required int id}) => '/activity-families/$id';

  /// Meet Files Endpoints
  static const createMeetFile = '/meet-files';
  static const getMeetFiles = '/meet-files';

  static String getMeetFileById({required int id}) => '/meet-files/$id';

  static String updateMeetFile({required int id}) => '/meet-files/$id';

  static String deleteMeetFile({required int id}) => '/meet-files/$id';

  /// Meet Users Endpoints
  static const createMeetUser = '/meet-users';
  static const getMeetUsers = '/meet-users';

  static String getMeetUserById({required int id}) => '/meet-users/$id';

  static String updateMeetUser({required int id}) => '/meet-users/$id';

  static String deleteMeetUser({required int id}) => '/meet-users/$id';

  /// Meet Items Endpoints
  static const createMeetItem = '/meet-items';
  static const getMeetItems = '/meet-items';

  static String getMeetItemById({required int id}) => '/meet-items/$id';

  static String updateMeetItem({required int id}) => '/meet-items/$id';

  static String deleteMeetItem({required int id}) => '/meet-items/$id';

  /// Roles Endpoints
  static const createRole = '/roles';
  static const getRoles = '/roles';

  static String getRoleById({required int id}) => '/roles/$id';

  static String updateRole({required int id}) => '/roles/$id';

  static String deleteRole({required int id}) => '/roles/$id';

  /// Tasks Endpoints
  static const createTask= '/tasks';
  static const getTasks = '/tasks';

  static String getTaskById({required int id}) => '/tasks/$id';

  static String updateTask({required int id}) => '/tasks/$id';

  static String deleteTask({required int id}) => '/tasks/$id';

  /// Tasks Endpoints


  static String getCountNotificationsByUserId({required int id}) => '/notifications/count?userId=$id';

  static String getAllNotificationsByUserId({required int id}) => '/notifications/all?userId=$id';
  
  static String markNotificationsAsRead({required int userId}) => '/notifications/mark-read?userId=$userId';
  static String rejectProjectInviteByUserIdProjectId({required int idUser,required int idProject}) => '/user-project-s/reject-invitation?userId=$idUser&projectId=$idProject';
  static String acceptProjectInviteByUserIdProjectId({required int idUser,required int idProject}) => '/user-project-s/accept-invitation?userId=$idUser&projectId=$idProject';

  /// Permissions Endpoints
  static const createPermission = '/permissions';
  static const getPermissions = '/permissions';

  static String getPermissionById({required int id}) => '/permissions/$id';

  static String updatePermission({required int id}) => '/permissions/$id';

  static String deletePermission({required int id}) => '/permissions/$id';

  /// Organizations Endpoints
  static const createOrganization = '/organizations';
  static const getOrganizations = '/organizations';

  static String getOrganizationById({required int id}) => '/organizations/$id';

  static String updateOrganization({required int id}) => '/organizations/$id';

  static String deleteOrganization({required int id}) => '/organizations/$id';

  /// Role Permissions Endpoints
  static const createRolePermission = '/role-permissions';
  static const getRolePermissions = '/role-permissions';

  static String getRolePermissionById({required int id}) => '/role-permissions/$id';

  static String updateRolePermission({required int id}) => '/role-permissions/$id';

  static String deleteRolePermission({required int id}) => '/role-permissions/$id';


  /// Zone Endpoints
  static const createZone = '/zones';

  static String getZonesByProjectId({required int id}) => '/zones/project/$id';
  static String deleteZone({required int id}) => '/zones/$id';

  /// Document Endpoints
  static const createFile = '/files';
  static const createFolder = '/folders';

  static String deleteFolder({required int id}) => '/folders/$id';
  static String deleteFile({required int id}) => '/files/$id';

  static String updateFolder({required int id}) => '/folders/$id';
  static String updateFile({required int id}) => '/files/$id';

  static String getTreeByProjectId({required int projectId}) => '/folders/tree/$projectId';
  static String getAllFilesByFolderId({required int folderId}) => '/files/folder/$folderId';


  /// Reserve Projects Endpoints
  static const createReserve = '/reserve';
  static const addObjection = '/reserve/objection';
  static const getAllReserves  = '/reserve';

  static String getReserveById({required int id}) => '/reserve/$id';
  static String getReserveByProjectId({required int id}) => '/reserve?projectId=$id';

  static String updateReserve({required int id}) => '/reserve/$id';

  static String deleteReserve({required int id}) => '/reserve/$id';


  /// Journal Endpoints
  static  String createJournal(int projectId) => '/journal-chantier/project/$projectId';
  static String getJournals(int projectId) => '/journal-chantier/project/$projectId';
  static String updateJournal({required String id}) => '/journal-chantier/${id}';
  static String deleteJournal({required String id}) => '/journal-chantier/${id}';

  static String getGalleryByProjectId({required int id}) => '/reserve/gallery-with-children/${id}';
  static String getTasksControl = '/task-controls';
  static String getTodayJournal(int projectId) =>
    '/journal-chantier/project/$projectId/today';
  /// File Upload Endpoint
  static const uploadFile = '/files/upload';
}
