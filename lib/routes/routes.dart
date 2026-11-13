import 'package:get/get.dart';
import 'package:smart_swatcher/screens/in_app/networks_screen.dart';
import 'package:smart_swatcher/screens/company/in_app/create_product_screen.dart';
import 'package:smart_swatcher/screens/auth/company/company_login_screen.dart';
import 'package:smart_swatcher/screens/auth/company/company_profile_info.dart';
import 'package:smart_swatcher/screens/auth/company/company_role_selection.dart';
import 'package:smart_swatcher/screens/auth/company/company_username_check.dart';
import 'package:smart_swatcher/screens/auth/company/create_company_account.dart';
import 'package:smart_swatcher/screens/auth/shared/otp_verification_screen.dart';
import 'package:smart_swatcher/screens/auth/stylist/create_stylist_account_screen.dart';
import 'package:smart_swatcher/screens/auth/stylist/licence_upload_screen.dart';
import 'package:smart_swatcher/screens/auth/stylist/pro_registration_screen.dart';
import 'package:smart_swatcher/screens/auth/stylist/stylist_login_screen.dart';
import 'package:smart_swatcher/screens/auth/stylist/update_password_screen.dart';
import 'package:smart_swatcher/screens/company/home/home_page.dart';
import 'package:smart_swatcher/screens/conversations/conversation_detail_screen.dart';
import 'package:smart_swatcher/screens/conversations/conversations_screen.dart';
import 'package:smart_swatcher/screens/conversations/new_conversation_screen.dart';
import 'package:smart_swatcher/screens/company/in_app/analytics/downloads_screen.dart';
import 'package:smart_swatcher/screens/company/in_app/analytics/engagement_screen.dart';
import 'package:smart_swatcher/screens/formulator/formulation/add_description.dart';
import 'package:smart_swatcher/screens/formulator/formulation/choose_cdl.dart';
import 'package:smart_swatcher/screens/formulator/formulation/correction_details.dart';
import 'package:smart_swatcher/screens/formulator/formulation/grey_exceeds.dart';
import 'package:smart_swatcher/screens/formulator/formulation_or_correction.dart';
import 'package:smart_swatcher/screens/home/home_screen.dart';
import 'package:smart_swatcher/screens/in_app/other_profile_screen.dart';
import 'package:smart_swatcher/screens/in_app/recommended_accounts_screen.dart';
import 'package:smart_swatcher/screens/reference/hair_formulator_guide.dart';
import 'package:smart_swatcher/screens/reference/mixing_ratio_guide.dart';
import 'package:smart_swatcher/screens/reference/reference_hub.dart';
import 'package:smart_swatcher/screens/reference/trouble_shooting_guide.dart';
import 'package:smart_swatcher/screens/settings/blocked_accounts_screen.dart';
import 'package:smart_swatcher/screens/settings/bookmarked_screen.dart';
import 'package:smart_swatcher/screens/settings/change_password_screen.dart';
import 'package:smart_swatcher/screens/settings/faq_screen.dart';
import 'package:smart_swatcher/screens/settings/privacy_policy_screen.dart';
import 'package:smart_swatcher/screens/settings/terms_condition_screen.dart';
import 'package:smart_swatcher/screens/space/audio_session_screen.dart';
import 'package:smart_swatcher/screens/space/create_space.dart';
import 'package:smart_swatcher/screens/space/my_events_screen.dart';
import 'package:smart_swatcher/screens/space/share_space.dart';
import 'package:smart_swatcher/screens/notification/notification_screen.dart';
import 'package:smart_swatcher/screens/notification/notification_settings.dart';
import 'package:smart_swatcher/screens/posts/comments_screen.dart';
import 'package:smart_swatcher/screens/posts/create_post_screen.dart';
import 'package:smart_swatcher/screens/posts/post_drafts_screen.dart';
import 'package:smart_swatcher/screens/settings/edit_profile.dart';
import 'package:smart_swatcher/screens/splash/company/onboarding_screen.dart';
import 'package:smart_swatcher/screens/splash/get_started.dart';
import 'package:smart_swatcher/screens/splash/stylist/onboarding_screen.dart';
import 'package:smart_swatcher/screens/subscription/plan_overview.dart';
import 'package:smart_swatcher/screens/subscription/subscription_plans_screen.dart';

import '../screens/auth/stylist/experience_screen.dart';
import '../screens/auth/stylist/forgot_password_screen.dart';
import '../screens/auth/stylist/set_username_screen.dart';
import '../screens/company/in_app/analytics/events_screen.dart';
import '../screens/company/in_app/analytics/followers_screen.dart';
import '../screens/company/in_app/analytics/saves_screen.dart';
import '../screens/company/in_app/analytics/views_screen.dart';
import '../screens/formulator/create_folder.dart';
import '../screens/formulator/folder_screen.dart';
import '../screens/formulator/formulation/choose_nbl.dart';
import '../screens/formulator/formulation/formulation_preview.dart';
import '../screens/formulator/formulation/grey_coverage.dart';
import '../screens/formulator/formulation/select_desire_level.dart';
import '../screens/formulator/formulation/upload_hair.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  //general
  static const String splashScreen = '/splash-screen';
  static const String getStarted = '/get-started';
  static const String onboardingScreen = '/onboarding-screen';
  static const String updateAppScreen = '/update-app-screen';
  static const String noInternetScreen = '/no-internet-screen';
  static const String notificationScreen = '/notification-screen';
  static const String notificationSettingsScreen =
      '/notification-settings-screen';
  static const String commentsScreen = '/comments-screen';

  //auth
  static const String createStylistAccountScreen =
      '/create-stylist-account-screen';
  static const String setStylistUsernameScreen = '/set-stylist-username-screen';
  static const String otpVerificationScreen = '/otp-verification-screen';
  static const String companyUsernameScreen = '/company-username-screen';
  static const String experienceScreen = '/experience-screen';
  static const String licenceUploadScreen = '/licence-upload-screen';
  static const String proRegistrationScreen = '/pro-registration-screen';
  static const String updatePasswordScreen = '/update-password-screen';
  static const String forgotPasswordScreen = '/forgot-password-screen';
  static const String stylistLoginScreen = '/stylist-login-screen';
  static const String editProfileScreen = '/edit-profile-screen';

  //stylist
  static const String homeScreen = '/home-screen';
  static const String studioScreen = '/studio-screen';
  static const String formulatorScreen = '/formulator-screen';
  static const String colorClubScreen = '/color-club-screen';
  static const String profileScreen = '/profile-screen';
  static const String settingsScreen = '/settings-screen';
  static const String shareSpaceScreen = '/share-space-screen';
  static const String createSpaceScreen = '/create-space-screen';
  static const String createPost = '/create-post';
  static const String postDraftsScreen = '/post-draft-screen';
  static const String subscriptionPlansScreen = '/subscription-plans-screen';
  static const String subscriptionPlanOverviewScreen =
      '/subscription-plan-overview-screen';
  static const String referenceHubScreen = '/reference-hub-screen';
  static const String hairFormulatorGuide = '/hair-formulator-guide';
  static const String mixingRatioGuide = '/mixing-ratio-guide';
  static const String troubleShootingGuide = '/trouble-shooting-guide';

  static const String blockedAccountScreen = '/blocked-accounts-screen';
  static const String changePasswordScreen = '/change-password-screen';
  static const String faqScreen = '/faq-screen';
  static const String privacyPolicyScreen = '/privacy-policy-screen';
  static const String termsConditionScreen = '/terms-condition-screen';
  static const String bookmarkedScreen = '/bookmarked-screen';

  static const String createFolder = '/create-folder';
  static const String folderScreen = '/folder-screen';
  static const String formulationOrCorrection = '/formulation-or-correction';
  static const String addDescription = '/add-description';
  static const String chooseNbl = '/choose-nbl';
  static const String chooseCdl = '/choose-cdl';
  static const String correctionDetails = '/correction-details';
  static const String clientDetails = '/client-details';
  static const String formulationPreview = '/formulation-preview';
  static const String greyCoverage = '/grey-coverage';
  static const String greyExceeds = '/grey-exceeds';
  static const String selectDesireLevel = '/select-desire-level';
  static const String uploadHair = '/upload-hair';

  static const String companyProfileInfo = '/company-profile-info';
  static const String companyRoleScreen = '/company-role-screen';
  static const String downloadsScreen = '/downloads-screen';
  static const String engagementScreen = '/engagement-screen';
  static const String eventsScreen = '/events-screen';
  static const String followersScreen = '/followers-screen';
  static const String savesScreen = '/saves-screen';
  static const String viewsScreen = '/views-screen';
  static const String otherProfileScreen = '/other-profile-screen';

  static const String recommendedAccountScreen = '/recommended-account-screen';
  static const String networksScreen = '/networks-screen';
  static const String createProductScreen = '/create-product-screen';
  static const String myEventsScreen = '/my-events-screen';
  static const String audioSessionScreen = '/audio-session-screen';
  static const String conversationsScreen = '/conversations-screen';
  static const String conversationDetailScreen = '/conversation-detail-screen';
  static const String newConversationScreen = '/new-conversation-screen';

  //company
  static const String onboardCompany = '/onboard-company';
  static const String companyHomePage = '/company-home-page';
  static const String createCompanyAccount = '/create-company-account';
  static const String companyLoginScreen = '/company-login-screen';

  static final routes = [
    //company
    GetPage(
      name: companyLoginScreen,
      page: () {
        return const CompanyLoginScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: onboardCompany,
      page: () {
        return const CompanyOnboarding();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: createCompanyAccount,
      page: () {
        return const CreateCompanyAccount();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: companyUsernameScreen,
      page: () {
        return const CompanyUsernameScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: companyProfileInfo,
      page: () {
        return const CompanyProfileInfo();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: companyRoleScreen,
      page: () {
        return const CompanyRoleSelection();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: companyHomePage,
      page: () {
        return const CompanyHomePage();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: downloadsScreen,
      page: () {
        return const DownloadsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: engagementScreen,
      page: () {
        return const EngagementScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: eventsScreen,
      page: () {
        return const EventsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: followersScreen,
      page: () {
        return const FollowersScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: savesScreen,
      page: () {
        return const SavesScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: viewsScreen,
      page: () {
        return const ViewsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: otherProfileScreen,
      page: () {
        return const OtherProfileScreen();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: createProductScreen,
      page: () => const CreateProductScreen(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: networksScreen,
      page: () => const NetworksScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: recommendedAccountScreen,
      page: () {
        return const RecommendedAccountsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: myEventsScreen,
      page: () {
        return const MyEventsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: audioSessionScreen,
      page: () {
        return const AudioSessionScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: conversationsScreen,
      page: () {
        return const ConversationsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: conversationDetailScreen,
      page: () {
        return const ConversationDetailScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: newConversationScreen,
      page: () {
        return const NewConversationScreen();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: getStarted,
      page: () {
        return const GetStartedScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: splashScreen,
      page: () {
        return const SplashScreen();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: createStylistAccountScreen,
      page: () {
        return const CreateStylistAccountScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: otpVerificationScreen,
      page: () {
        return const OtpVerificationScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: setStylistUsernameScreen,
      page: () {
        return const SetUsernameScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: homeScreen,
      page: () {
        return const HomeScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: experienceScreen,
      page: () {
        return const ExperienceScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: licenceUploadScreen,
      page: () {
        return const LicenceUploadScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: proRegistrationScreen,
      page: () {
        return const ProRegistrationScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: updatePasswordScreen,
      page: () {
        return const UpdatePasswordScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: forgotPasswordScreen,
      page: () {
        return const ForgotPasswordScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: stylistLoginScreen,
      page: () {
        return const StylistLoginScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: settingsScreen,
      page: () {
        return const SettingsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: notificationScreen,
      page: () {
        return const NotificationScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: notificationSettingsScreen,
      page: () {
        return const NotificationSettings();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: onboardingScreen,
      page: () {
        return const OnboardingScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: createSpaceScreen,
      page: () {
        return const CreateSpaceScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: shareSpaceScreen,
      page: () {
        return const ShareSpaceScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: commentsScreen,
      page: () {
        return const CommentsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: createPost,
      page: () {
        return const CreatePostScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: postDraftsScreen,
      page: () {
        return const PostDraftsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: editProfileScreen,
      page: () {
        return const EditProfileScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: subscriptionPlansScreen,
      page: () {
        return const SubscriptionPlansScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: referenceHubScreen,
      page: () {
        return const ReferenceHub();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: subscriptionPlanOverviewScreen,
      page: () {
        return const PlanOverviewScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: hairFormulatorGuide,
      page: () {
        return const HairFormulatorGuide();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: mixingRatioGuide,
      page: () {
        return const MixingRatioGuide();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: troubleShootingGuide,
      page: () {
        return const TroubleShootingGuide();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: blockedAccountScreen,
      page: () {
        return const BlockedAccountsScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: bookmarkedScreen,
      page: () {
        return const BookmarkedScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: changePasswordScreen,
      page: () {
        return const ChangePasswordScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: faqScreen,
      page: () {
        return const FaqScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: privacyPolicyScreen,
      page: () {
        return const PrivacyPolicyScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: termsConditionScreen,
      page: () {
        return const TermsConditionScreen();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: createFolder,
      page: () {
        return const CreateFolderScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: folderScreen,
      page: () {
        return const FolderScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: formulationOrCorrection,
      page: () {
        return const FormulationOrCorrectionScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: addDescription,
      page: () {
        return const AddDescription();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: chooseNbl,
      page: () {
        return const ChooseNbl();
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: formulationPreview,
      page: () {
        return const FormulationPreview();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: greyCoverage,
      page: () {
        return const GreyCoverage();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: greyExceeds,
      page: () {
        return const GreyExceeds();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: selectDesireLevel,
      page: () {
        return const SelectDesireLevel();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: uploadHair,
      page: () {
        return const UploadHair();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: chooseCdl,
      page: () {
        return const ChooseCdl();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: correctionDetails,
      page: () {
        return const CorrectionDetailsScreen();
      },
      transition: Transition.fadeIn,
    ),
  ];
}
