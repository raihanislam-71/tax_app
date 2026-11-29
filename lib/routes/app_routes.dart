/// Typed route constants for GetX named navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String createAccount = '/create-account';
  static const String verifyEmail = '/verify-email';
  static const String forgetPassword = '/forget-password';
  static const String verificationCode = '/verification-code';
  static const String resetPassword = '/reset-password';

  // Main & Notifications
  static const String home = '/home';
  static const String notifications = '/notifications';
  static const String notificationUpdates = '/notification-updates';

  // AI Chat
  static const String aiChat = '/ai-chat';
  static const String newChat = '/new-chat';
  static const String aiChatConversation = '/ai-chat/conversation';
  static const String chatHistory = '/chat-history';

  // Subscription & Tax Resources
  static const String upgrade = '/upgrade';
  static const String chooseSubscription = '/choose-subscription';
  static const String mySubscription = '/subscription/details';
  static const String trialEnded = '/subscription/trial-ended';
  static const String documents = '/documents';
  static const String faxHistory = '/fax-history';
  static const String taxResources = '/tax-resources';
  static const String categories = '/categories';
  static const String articles = '/articles';
  static const String savedArticles = '/saved-articles';

  // Profile & Support
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String deleteAccount = '/delete-account';
  static const String accountDeleted = '/account-deleted';
  static const String helpFaqs = '/help-faqs';
  static const String contactSupport = '/contact-support';
  static const String supportRequestSent = '/support-request-sent';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String privacyPolicy = '/privacy-policy';
  static const String dataPrivacy = '/data-privacy';
}
