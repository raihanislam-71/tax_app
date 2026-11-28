import 'package:get/get.dart';
import '../modules/ai_chat/views/ai_chat_view.dart';
import '../modules/generic/generic_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/new_chat/views/new_chat_view.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/splash/views/splash_view.dart';

class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const createAccount = '/create-account';
  static const forgetPassword = '/forget-password';
  static const verificationCode = '/verification-code';
  static const resetPassword = '/reset-password';
  static const home = '/home';
  static const aiChat = '/ai-chat';
  static const newChat = '/new-chat';
  static const chatHistory = '/chat-history';
  static const upgrade = '/upgrade';
  static const chooseSubscription = '/choose-subscription';
  static const documents = '/documents';
  static const taxResources = '/tax-resources';
  static const categories = '/categories';
  static const articles = '/articles';
  static const notifications = '/notifications';
  static const savedArticles = '/saved-articles';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const terms = '/terms';
  static const privacy = '/privacy';

  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: splash,
      page: () => const SplashView(),
    ),
    GetPage(name: forgetPassword, page: () => const GenericView()),
    GetPage(name: verificationCode, page: () => const GenericView()),
    GetPage(
      name: home,
      page: () => const HomeView(),
    ),
    GetPage(name: resetPassword, page: () => const GenericView()),
    GetPage(name: aiChat, page: () => const AiChatView()),
    GetPage(name: newChat, page: () => const NewChatView()),
    GetPage(name: chatHistory, page: () => const GenericView()),
    GetPage(name: upgrade, page: () => const GenericView()),
    GetPage(name: chooseSubscription, page: () => const GenericView()),
    GetPage(name: documents, page: () => const GenericView()),
    GetPage(name: taxResources, page: () => const GenericView()),
    GetPage(name: categories, page: () => const GenericView()),
    GetPage(name: articles, page: () => const GenericView()),
    GetPage(
      name: notifications,
      page: () => const NotificationsView(),
    ),
    GetPage(name: savedArticles, page: () => const GenericView()),
    GetPage(name: profile, page: () => const GenericView()),
    GetPage(name: editProfile, page: () => const GenericView()),
    GetPage(name: terms, page: () => const GenericView()),
    GetPage(name: privacy, page: () => const GenericView()),
  ];
}
