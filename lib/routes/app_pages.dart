import 'package:get/get.dart';

import '../modules/ai_chat/bindings/ai_chat_binding.dart';
import '../modules/ai_chat/views/ai_chat_view.dart';
import '../modules/ai_chat_conversation/bindings/ai_chat_conversation_binding.dart';
import '../modules/ai_chat_conversation/views/ai_chat_conversation_view.dart';
import '../modules/chat_history/bindings/chat_history_binding.dart';
import '../modules/chat_history/views/chat_history_view.dart';
import '../modules/create_account/bindings/create_account_binding.dart';
import '../modules/create_account/views/create_account_view.dart';
import '../modules/generic/generic_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/new_chat/bindings/new_chat_binding.dart';
import '../modules/new_chat/views/new_chat_view.dart';
import '../modules/notifications/bindings/notifications_binding.dart';
import '../modules/notifications/views/notification_updates_view.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/reset_password/bindings/reset_password_binding.dart';
import '../modules/reset_password/views/reset_password_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/subscription/bindings/subscription_binding.dart';
import '../modules/subscription/views/choose_subscription_view.dart';
import '../modules/subscription/views/my_subscription_view.dart';
import '../modules/subscription/views/trial_ended_view.dart';
import '../modules/subscription/views/upgrade_view.dart';
import '../modules/verification_code/bindings/verification_code_binding.dart';
import '../modules/verification_code/views/verification_code_view.dart';
import '../modules/verify_email/bindings/verify_email_binding.dart';
import '../modules/verify_email/views/verify_email_view.dart';
import 'app_routes.dart';

/// Declarative GetPage registry binding each route to its MVC module.
abstract final class AppPages {
  static const String initial = AppRoutes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage<void>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<void>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.createAccount,
      page: () => const CreateAccountView(),
      binding: CreateAccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.verifyEmail,
      page: () => const VerifyEmailView(),
      binding: VerifyEmailBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.forgetPassword,
      page: () => const GenericView(),
    ),
    GetPage<void>(
      name: AppRoutes.verificationCode,
      page: () => const VerificationCodeView(),
      binding: VerificationCodeBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordView(),
      binding: ResetPasswordBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.notificationUpdates,
      page: () => const NotificationUpdatesView(),
    ),
    GetPage<void>(
      name: AppRoutes.aiChat,
      page: () => const AiChatView(),
      binding: AiChatBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.newChat,
      page: () => const NewChatView(),
      binding: NewChatBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.aiChatConversation,
      page: () => const AiChatConversationView(),
      binding: AiChatConversationBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.chatHistory,
      page: () => const ChatHistoryView(),
      binding: ChatHistoryBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.upgrade,
      page: () => const UpgradeView(),
      binding: SubscriptionBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.chooseSubscription,
      page: () => const ChooseSubscriptionView(),
      binding: SubscriptionBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.mySubscription,
      page: () => const MySubscriptionView(),
      binding: SubscriptionBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.trialEnded,
      page: () => const TrialEndedView(),
      binding: SubscriptionBinding(),
    ),
    GetPage<void>(name: AppRoutes.documents, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.taxResources, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.categories, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.articles, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.savedArticles, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.profile, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.editProfile, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.terms, page: () => const GenericView()),
    GetPage<void>(name: AppRoutes.privacy, page: () => const GenericView()),
  ];
}
