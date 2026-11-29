import 'package:get/get.dart';

import '../modules/ai_chat/views/ai_chat_view.dart';
import '../modules/ai_chat_conversation/views/ai_chat_conversation_view.dart';
import '../modules/chat_history/views/chat_history_view.dart';
import '../modules/contact_support/bindings/contact_support_binding.dart';
import '../modules/contact_support/bindings/support_request_sent_binding.dart';
import '../modules/contact_support/views/contact_support_view.dart';
import '../modules/contact_support/views/support_request_sent_view.dart';
import '../modules/create_account/views/create_account_view.dart';
import '../modules/fax_history/bindings/fax_history_binding.dart';
import '../modules/fax_history/views/fax_history_view.dart';
import '../modules/generic/generic_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/views/login_view.dart';
import '../modules/new_chat/views/new_chat_view.dart';
import '../modules/notifications/views/notification_updates_view.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/privacy_policy/bindings/privacy_policy_binding.dart';
import '../modules/privacy_policy/views/privacy_policy_view.dart';
import '../modules/profile/views/account_deleted_view.dart';
import '../modules/help_faqs/bindings/help_faqs_binding.dart';
import '../modules/help_faqs/views/help_faqs_view.dart';
import '../modules/profile/views/data_privacy_view.dart';
import '../modules/profile/views/delete_account_view.dart';
import '../modules/profile/views/edit_profile_view.dart';
import '../modules/reset_password/views/reset_password_view.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/subscription/views/choose_subscription_view.dart';
import '../modules/subscription/views/my_subscription_view.dart';
import '../modules/subscription/views/trial_ended_view.dart';
import '../modules/subscription/views/upgrade_view.dart';
import '../modules/terms_conditions/bindings/terms_conditions_binding.dart';
import '../modules/terms_conditions/views/terms_conditions_view.dart';
import '../modules/verification_code/views/verification_code_view.dart';
import '../modules/verify_email/views/verify_email_view.dart';
import 'app_routes.dart';

/// Declarative GetPage registry for all app routes.
abstract final class AppPages {
  static const String initial = AppRoutes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage<void>(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage<void>(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      transition: Transition.fadeIn,
    ),
    GetPage<void>(name: AppRoutes.login, page: () => const LoginView()),
    GetPage<void>(
      name: AppRoutes.createAccount,
      page: () => const CreateAccountView(),
    ),
    GetPage<void>(
      name: AppRoutes.verifyEmail,
      page: () => const VerifyEmailView(),
    ),
    GetPage<void>(
      name: AppRoutes.forgetPassword,
      page: () => const GenericView(),
    ),
    GetPage<void>(
      name: AppRoutes.verificationCode,
      page: () => const VerificationCodeView(),
    ),
    GetPage<void>(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordView(),
    ),
    GetPage<void>(name: AppRoutes.home, page: () => const HomeView()),
    GetPage<void>(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
    ),
    GetPage<void>(
      name: AppRoutes.notificationUpdates,
      page: () => const NotificationUpdatesView(),
    ),
    GetPage<void>(name: AppRoutes.aiChat, page: () => const AiChatView()),
    GetPage<void>(name: AppRoutes.newChat, page: () => const NewChatView()),
    GetPage<void>(
      name: AppRoutes.aiChatConversation,
      page: () => const AiChatConversationView(),
    ),
    GetPage<void>(
      name: AppRoutes.chatHistory,
      page: () => const ChatHistoryView(),
    ),
    GetPage<void>(name: AppRoutes.upgrade, page: () => const UpgradeView()),
    GetPage<void>(
      name: AppRoutes.chooseSubscription,
      page: () => const ChooseSubscriptionView(),
    ),
    GetPage<void>(
      name: AppRoutes.mySubscription,
      page: () => const MySubscriptionView(),
    ),
    GetPage<void>(
      name: AppRoutes.trialEnded,
      page: () => const TrialEndedView(),
    ),
    GetPage<void>(
      name: AppRoutes.documents,
      page: () => const FaxHistoryView(),
      binding: FaxHistoryBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.faxHistory,
      page: () => const FaxHistoryView(),
      binding: FaxHistoryBinding(),
    ),
    GetPage<void>(name: AppRoutes.taxResources, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.categories, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.articles, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.savedArticles, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.profile, page: () => const GenericView()),
    GetPage<void>(
      name: AppRoutes.editProfile,
      page: () => const EditProfileView(),
    ),
    GetPage<void>(
      name: AppRoutes.deleteAccount,
      page: () => const DeleteAccountView(),
    ),
    GetPage<void>(
      name: AppRoutes.accountDeleted,
      page: () => const AccountDeletedView(),
    ),
    GetPage<void>(
      name: AppRoutes.helpFaqs,
      page: () => const HelpFaqsView(),
      binding: HelpFaqsBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.contactSupport,
      page: () => const ContactSupportView(),
      binding: ContactSupportBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.supportRequestSent,
      page: () => const SupportRequestSentView(),
      binding: SupportRequestSentBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.terms,
      page: () => const TermsConditionsView(),
      binding: TermsConditionsBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.privacy,
      page: () => const PrivacyPolicyView(),
      binding: PrivacyPolicyBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.privacyPolicy,
      page: () => const PrivacyPolicyView(),
      binding: PrivacyPolicyBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.dataPrivacy,
      page: () => const DataPrivacyView(),
    ),
  ];
}
