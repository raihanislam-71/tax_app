/// Centralized API endpoint constants.
///
/// All paths are relative to [baseUrl].
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl =
      'https://data-kinfolk-stopper.ngrok-free.dev/api/v1';

  // ── Auth ──────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendOtp = '/auth/resend-otp';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyResetOtp = '/auth/verify-reset-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';

  // ── Profile & Home ────────────────────────────────────
  static const String home = '/home';
  static const String me = '/users/me';
  static const String mePrivacy = '/users/me/privacy';
  static const String meNotificationSettings =
      '/users/me/notification-settings';
  static const String acceptAiDisclaimer = '/users/me/accept-ai-disclaimer';
  static const String exportData = '/users/me/export';
  static const String deviceToken = '/users/me/device-token';
  static const String deleteAllChats = '/users/me/chats';
  static const String deleteAllDocuments = '/users/me/documents';

  // ── Plans & Subscription ──────────────────────────────
  static const String plans = '/plans';
  static const String subscription = '/subscription';
  static const String subscriptionDevActivate = '/subscription/dev-activate';
  static const String subscriptionDevCancel = '/subscription/dev-cancel';
  static const String subscriptionRestore = '/subscription/restore';

  // ── AI Chat ───────────────────────────────────────────
  static const String chatSuggestions = '/chats/suggestions';
  static const String chats = '/chats';
  static String chatDetail(String chatId) => '/chats/$chatId';
  static String chatMessages(String chatId) => '/chats/$chatId/messages';
  static String retryMessage(String chatId, String msgId) =>
      '/chats/$chatId/messages/$msgId/retry';
  static String messageFeedback(String chatId, String msgId) =>
      '/chats/$chatId/messages/$msgId/feedback';
  static const String deleteOlderPreview = '/chats/delete-older/preview';
  static const String deleteOlderChats = '/chats/delete-older';

  // ── Tax Services ──────────────────────────────────────
  static const String taxIrs = '/tax/irs';
  static const String taxStates = '/tax/states';
  static String taxStateDetail(String code) => '/tax/states/$code';
  static const String taxOffices = '/tax/offices';
  static String taxOfficeDetail(String officeId) => '/tax/offices/$officeId';

  // ── Documents & IRS Forms ─────────────────────────────
  static const String documentCategories = '/documents/categories';
  static const String documents = '/documents';
  static String documentDetail(String id) => '/documents/$id';
  static String documentFile(String id) => '/documents/$id/file';
  static String documentUrl(String id) => '/documents/$id/url';
  static const String forms = '/forms';
  static String formDetail(String id) => '/forms/$id';
  static String formSave(String id) => '/forms/$id/save';

  // ── Fax ───────────────────────────────────────────────
  static const String faxes = '/faxes';
  static String faxDetail(String id) => '/faxes/$id';
  static String faxRetry(String id) => '/faxes/$id/retry';

  // ── Articles ──────────────────────────────────────────
  static const String articleCategories = '/articles/categories';
  static const String articles = '/articles';
  static String articleDetail(String id) => '/articles/$id';
  static String articleSave(String id) => '/articles/$id/save';

  // ── Notifications ─────────────────────────────────────
  static const String notifications = '/notifications';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const String notificationsReadAll = '/notifications/read-all';

  // ── Help & Content ────────────────────────────────────
  static const String faqCategories = '/faqs/categories';
  static const String faqs = '/faqs';
  static const String supportTopics = '/support/topics';
  static const String supportTickets = '/support/tickets';
  static const String contentTerms = '/content/terms';
  static const String contentPrivacy = '/content/privacy';
  static const String contentAiDisclaimer = '/content/ai-disclaimer';
}
