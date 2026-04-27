import '../env_config.dart';

class ApiConstants {
  static String get baseUrl =>
      EnvConfig.apiBaseUrl.isNotEmpty
          ? EnvConfig.apiBaseUrl
          : "https://api-idx.asteron.tech/";

  static String get socketUrl =>
      EnvConfig.apiBaseUrl.isNotEmpty
          ? EnvConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')
          : "https://api-idx.asteron.tech";
  static const String deepLinkUrl = "https://idx.asteron.tech/";

  // 98.82.14.117:3000
  ///"https://ddfapi.realtor.ca/odata/";
  ///"https://melt-backend.onrender.com/api/";

  static const String loginApi = "auth/app/login";
  static const String propertyViewEventAPI = "/api/property-view/event";
  static const String recentViewAPI = "api/property/recent-view";
  static const String logoutApi = "auth/logout";
  static const String refreshTokenApi = "auth/refresh-token";
  static const String socialLoginAPI = "auth/login/social";
  static const String forgotPassWordAPI = "user/forgot-password";
  static const String generateOtpAPI = "auth/generate-otp";
  static const String verifyOtpAPI = "auth/verify-otp";
  static const String recentViewedAPI = "auth/recent-viewed";
  static const String resetPasswordAPI = "auth/reset-password";
  static const String changePasswordAPI = "api/change-password";
  static const String notificationAPI = "api/notification-settings";
  static const String referralCodeAPI = "api/referral/code";
  static const String notificationListAPI = "/api/notifications";
  static const String signApi = "auth/signup";
  static const String signReferralPrefs = "api/referral/login-prefs";
  static const String getProfileAPI = "api/profile";
  static const String propertyApi = "api/properties";
  static const String propertySimilarApi = "api/properties/similar";
  static const String propertyDetailApi = "api/property";
  static const String verifyChangePhoneProfileAPI = "api/change-phone";
  static const String verifyChangeEmailProfileAPI = "api/change-email";
  static const String chatUserListAPI = "api/chat/user-list";
  static const String shareMemberListApi = "api/chat/list";
  static const String sendPropertyAPI = "api/chat/send-property-messages";
  static const String individualPropertyDetail = "api/property/v3";
  static const String messageListAPI = "api/chat/messages";
  static const String getChatStartId = "api/chat/start";
  static const String fileUploadAPI = "api/chat/file-upload";
  static const String chatMemberListAPI = "api/chat/user-chats";
  static const String chatListAPI = "api/chat/list";
  static const String likePropertyAPI = "api/property-likes/toggle";
  static const String propertyLikesAPI = "api/property-likes";
  static const String callRequestsAPI = "api/call-requests";
  static const String attendeesAPI = "api/call-requests/users";
  static const String createAppointmentRoute = "api/call-requests/logined";
  static const String propertyFilterAPI = "api/properties/constants";
  static const String clusterOnMap = "api/properties/cluster";
  static const String attendeesFilterAPI = "api/call-requests/users";
  static const String locationSearchAPI = "api/location/search";
  static const String singleChatProfileAPI = "api/chat/contact-details";
  static const String fileUploadGroupAPI = "api/chat/file-upload";
  static const String inviteMember = "api/invite";
  static const String notificationReadAPI = "api/notifications/mark-read";
  static const String branchCompanyAPI = "auth/company-options";
  static const String notificationCount = "api/notifications/unread-count";
  static const String generateInviteLinks = "api/chat/invite-links";
  static const String timeStampAPI = "api/admin/chat/toggle-timestamp";
  static const String shareContactAPI = "api/contacts";
  static const String addReminderAPI = "api/chat/reminder";
  static const String completeReminderAPI = "api/chat/reminder/completed";
  static const String deleteReminderAPI = "api/chat/reminder";
  static const String callHistoryAPI = "api/meeting/call-history";

  static const String propertiesZoomAPI =
      "properties?zoom_level=10&lat_min=NaN&lat_max=NaN&lng_min=NaN&lng_max=NaN&center_lat=undefined&center_lng=undefined";
}
