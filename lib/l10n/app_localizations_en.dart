// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Sample';

  @override
  String get hello => 'Hello';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading...';

  @override
  String get send => 'Send';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginEmailLabel => 'Email Address';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get loginSuccess => 'Login successful!';

  @override
  String get semanticsEmailInput => 'Email input field';

  @override
  String get semanticsPasswordInput => 'Password input field';

  @override
  String get semanticsLoginButton => 'Login execute button';

  @override
  String get signUpTitle => 'Sign Up';

  @override
  String get signUp => 'Create Account';

  @override
  String get googleSignUp => 'Google Sign In';

  @override
  String get emailVerificationTitle => 'Email Verification';

  @override
  String get emailVerificationDescription =>
      'A verification email has been sent.';

  @override
  String get checkVerificationStatus => 'Check verification status';

  @override
  String get resendVerificationMail => 'Resend verification email';

  @override
  String get resendVerificationMailSuccess =>
      'Verification email has been resent.';

  @override
  String get emailVerificationWaiting =>
      'Once your email is verified, you will be redirected automatically.';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordMailSent => 'Password reset email has been sent.';

  @override
  String get errorNetwork => 'Please check your internet connection.';

  @override
  String get errorTimeout =>
      'The request is taking too long. Please try again in a place with better signal.';

  @override
  String get errorUnknown =>
      'An error occurred. Please try restarting the app or try again later.';

  @override
  String get errorOccurred => 'An error has occurred.';

  @override
  String get errorServer =>
      'A temporary server problem occurred. Please try again later.';

  @override
  String get errorUnauthenticated =>
      'Authentication required. Please login again.';

  @override
  String get errorUnauthorized =>
      'You don\'t have permission to perform this action.';

  @override
  String get errorDataParse =>
      'Failed to process data. Please try updating the app.';

  @override
  String get errorDatabase => 'Failed to save or load local data.';

  @override
  String get errorBadRequest => 'The request is invalid.';

  @override
  String get errorDialogTitle => 'An error has occurred';

  @override
  String get errorLoginFailed => 'Login failed.';

  @override
  String get errorInvalidEmail => 'The email address is badly formatted.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorEmailAlreadyInUse => 'This email address is already in use.';

  @override
  String get errorWeakPassword =>
      'The password is too weak. Please make it more complex.';

  @override
  String get errorRequiresRecentLogin =>
      'Re-authentication is required to continue. Please verify your account and try again.';

  @override
  String get errorUserMismatch =>
      'The selected account does not match the currently signed-in account. Please try again with the same account.';

  @override
  String get errorWrongPassword => 'The password is incorrect.';

  @override
  String get errorReauthInvalidCredential =>
      'Could not verify the re-authentication credentials. Please try again.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a while and try again.';

  @override
  String get errorReauthCancelled => 'Re-authentication was cancelled.';

  @override
  String get errorMissingEmail =>
      'No email address is linked to this account. Please try another authentication method.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeDescription =>
      '👋 This is the home screen. Use the buttons below to navigate to each page.';

  @override
  String get homeCurrentEnv => 'Current Environment';

  @override
  String get homeToSettings => 'Go to Settings';

  @override
  String get homeToUserList => 'Go to User List (API Fetch)';

  @override
  String get homeToResetPassword => 'Go to Reset Password';

  @override
  String get homeToChat => 'Go to AI Chat';

  @override
  String get homeToMemos => 'Go to Memos';

  @override
  String get homeToNotFound => 'Navigate to invalid path (NotFound test)';

  @override
  String get homeGetAppInfo => 'Get App Info';

  @override
  String get homeAppName => 'App Name';

  @override
  String get homeBundleId => 'Bundle ID';

  @override
  String get homeCrashTest => 'Crash Test';

  @override
  String get homeAnalyticsTest => 'Analytics Test';

  @override
  String get homeToGraph => 'Go to the chart creation screen';

  @override
  String get chatTitle => 'Gemini Assistant';

  @override
  String get chatHint => 'Enter a message...';

  @override
  String get thinking => 'AI is thinking...';

  @override
  String get chatEmptyMessage => 'The response from AI was empty.';

  @override
  String get chatError => 'An error occurred';

  @override
  String get chatAttachImage => 'Attach image';

  @override
  String get chatCamera => 'Take photo';

  @override
  String get chatGallery => 'Choose from library';

  @override
  String get chatRemoveImage => 'Remove image';

  @override
  String get chatDefaultPromptWithImage =>
      'Please describe this image in detail.';

  @override
  String chatActionMemoCreated(String title) {
    return 'Created memo \"$title\"';
  }

  @override
  String get chatActionMemoCreateFailed => 'Failed to create memo';

  @override
  String chatActionMemosListed(int count) {
    return 'Retrieved memos ($count)';
  }

  @override
  String get chatActionMemosListFailed => 'Failed to retrieve memos';

  @override
  String chatActionThemeChanged(String theme) {
    return 'Changed theme to $theme';
  }

  @override
  String get chatActionThemeChangeFailed => 'Failed to change theme';

  @override
  String chatActionUnknown(String action) {
    return 'Unsupported action: $action';
  }

  @override
  String chatActionSearchWebExecuted(String query) {
    return 'Searched \"$query\"';
  }

  @override
  String get chatActionSearchWebFailed => 'Failed to search the web';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsThemeSection => '🎨 Theme Settings';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeToggle => 'Toggle Dark Mode (simple)';

  @override
  String get settingsColorSection => '🎨 Theme Color';

  @override
  String get settingsColorIndigo => 'Indigo';

  @override
  String get settingsColorTeal => 'Teal';

  @override
  String get settingsColorOrange => 'Orange';

  @override
  String get settingsColorPink => 'Pink';

  @override
  String get settingsTextScaleSection => '🔤 Text Scale Settings';

  @override
  String get settingsTextScaleSmall => 'Small';

  @override
  String get settingsTextScaleNormal => 'Normal';

  @override
  String get settingsTextScaleLarge => 'Large';

  @override
  String get settingsTextScalePreview => 'Preview text for font scaling';

  @override
  String get settingsLocaleSection => '🌐 Locale Settings';

  @override
  String get settingsLocaleSystem => 'System';

  @override
  String get settingsLocaleJa => 'Japanese (ja)';

  @override
  String get settingsLocaleEn => 'English (en)';

  @override
  String get settingsPreview => 'Preview';

  @override
  String get memoTitle => 'Offline Memos';

  @override
  String get memoEmpty => 'No memos yet!';

  @override
  String get memoInputTitleHint => 'Title';

  @override
  String get memoInputContentHint => 'Content';

  @override
  String get memoAdd => 'Add Memo';

  @override
  String get memoSave => 'Save';

  @override
  String get memoSyncing => 'Syncing...';

  @override
  String get memoSynced => 'Synced';

  @override
  String get memoUnsynced => 'Not Synced';

  @override
  String get memoDeleteConfirm => 'Are you sure you want to delete this memo?';

  @override
  String get memoSearchHint => 'Search memos...';

  @override
  String get memoSortCreatedAtDesc => 'Created: Newest';

  @override
  String get memoSortCreatedAtAsc => 'Created: Oldest';

  @override
  String get memoSortUpdatedAtDesc => 'Updated: Newest';

  @override
  String get memoSortUpdatedAtAsc => 'Updated: Oldest';

  @override
  String get memoSortTitleAsc => 'Title: A-Z';

  @override
  String get memoSortTitleDesc => 'Title: Z-A';

  @override
  String get memoSortCustom => 'Custom';

  @override
  String get memoDeleted => 'Memo deleted';

  @override
  String get memoUndo => 'Undo';

  @override
  String get memoCategoryAll => 'All';

  @override
  String get memoCategoryWork => 'Work';

  @override
  String get memoCategoryPersonal => 'Personal';

  @override
  String get memoCategoryIdea => 'Idea';

  @override
  String get memoCategorySelect => 'Category';

  @override
  String get memoFilterUnsyncedOnly => 'Unsynced only';

  @override
  String get memoSearchEmpty => 'No memos match your search criteria';

  @override
  String get memoClearFilter => 'Clear filters';

  @override
  String get widgetMemoEmptyTitle => 'No memos yet';

  @override
  String get widgetMemoEmptyContent => 'Tap + to create your first memo!';

  @override
  String get chartLine => 'Line Chart';

  @override
  String get chartBar => 'Bar Chart';

  @override
  String get chartPie => 'Pie Chart';

  @override
  String chartDisplayTitle(String chartName) {
    return '$chartName Display';
  }

  @override
  String get chartInputTitle => 'Chart Data Input';

  @override
  String get chartItemLabel => 'Item Name';

  @override
  String get chartItemValue => 'Value';

  @override
  String get chartViewGraph => 'View Graph';

  @override
  String get chartNoData => 'No data available. Please add items first.';

  @override
  String get chartAddItem => 'Add Item';

  @override
  String get chartDataList => 'Data List';

  @override
  String get chartClearAll => 'Clear All';

  @override
  String get chartClearConfirm => 'Are you sure you want to clear all data?';

  @override
  String get chartViewSales => 'View Sales Trend Chart';

  @override
  String get salesChartTitle => 'Sales Trends';

  @override
  String get salesChartPeriod7Days => '7 Days';

  @override
  String get salesChartPeriod14Days => '14 Days';

  @override
  String get salesChartTotalSales => 'Total Sales';

  @override
  String get salesChartDailyAverage => 'Daily Average';

  @override
  String get userListTitle => 'User List';

  @override
  String userListLastFetched(String dateTime) {
    return 'Last fetched: $dateTime';
  }

  @override
  String get userListEmpty => 'No users found.';

  @override
  String get userSearchHint => 'Search by name or email...';

  @override
  String get userSearchEmpty => 'No users match your search criteria';

  @override
  String get userClearFilter => 'Clear search';

  @override
  String get userListFetchError =>
      'Failed to fetch users. Please pull down to refresh.';

  @override
  String get userListLoadingMore => 'Loading more users...';

  @override
  String get userListNextPageError => 'Failed to load more users.';

  @override
  String get userListAllLoaded => 'All users loaded';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'The page could not be found.';

  @override
  String get notFoundBackToHome => 'Back to Home';

  @override
  String get versionUpTitle => 'Update Available';

  @override
  String get versionUpMessageOptional => 'A new version is available.';

  @override
  String get versionUpMessageMandatory => 'A new version is required.';

  @override
  String get versionUpCancel => 'Later';

  @override
  String get versionUpUpdate => 'Update';

  @override
  String get developerLogTitle => 'Developer Log';

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navMemos => 'Memos';

  @override
  String get navChart => 'Chart';

  @override
  String get navUsers => 'Users';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get Started';

  @override
  String get onboardingPage1Title => 'Simple Memo Feature';

  @override
  String get onboardingPage1Desc =>
      'Quickly write down ideas and tasks anytime, anywhere.';

  @override
  String get onboardingPage2Title => 'Seamless Sync Everywhere';

  @override
  String get onboardingPage2Desc =>
      'Write memos even offline; they sync to the cloud automatically once online.';

  @override
  String get onboardingPage3Title => 'AI Chat Assistant';

  @override
  String get onboardingPage3Desc =>
      'Summarize memos and brainstorm ideas with the support of our AI assistant.';

  @override
  String get devStorageTitle => 'Storage Viewer & Editor';

  @override
  String get devStoragePrefsTab => 'SharedPreferences';

  @override
  String get devStorageSecureTab => 'SecureStorage';

  @override
  String get devStorageEditDialogTitle => 'Edit Key';

  @override
  String get devStorageAddDialogTitle => 'Add Key';

  @override
  String get devStorageConfirmClear =>
      'Are you sure you want to clear all data?';

  @override
  String get devStorageKey => 'Key';

  @override
  String get devStorageValue => 'Value';

  @override
  String get devStorageType => 'Data Type';

  @override
  String get devStorageClearAll => 'Clear All';

  @override
  String devStorageError(String message) {
    return 'Error: $message';
  }

  @override
  String get devStorageNoPrefsData => 'No SharedPreferences data found.';

  @override
  String get devStorageNoSecureData => 'No SecureStorage data found.';

  @override
  String get profileTitle => 'Profile Settings';

  @override
  String get profileSaveSuccess => 'Profile saved successfully';

  @override
  String get profileNameLabel => 'Full Name (Required)';

  @override
  String get profileNameHint => 'John Doe';

  @override
  String get profileNameRequired => 'Name is required';

  @override
  String get profileNameEmpty => 'Name cannot contain only whitespace';

  @override
  String get profileNameMaxLength => 'Name must be 128 characters or less';

  @override
  String get profileEmailLabel => 'Email Address (Required)';

  @override
  String get profileEmailRequired => 'Email is required';

  @override
  String get profileEmailInvalid => 'Please enter a valid email address';

  @override
  String get profileEmailMaxLength => 'Email must be 256 characters or less';

  @override
  String get profileDisplayNameLabel => 'Display Name';

  @override
  String get profileDisplayNameHint => 'Taro';

  @override
  String get profileDisplayNameMaxLength =>
      'Display name must be 128 characters or less';

  @override
  String get profilePhoneLabel => 'Phone Number (no hyphen)';

  @override
  String get profilePhoneInvalid => 'Please enter half-width digits only';

  @override
  String get profilePhoneMobileLength =>
      'Mobile/IP phone number must be 11 digits';

  @override
  String get profilePhoneLandlineLength => 'Phone number must be 10 digits';

  @override
  String get profileSaveButton => 'Save';

  @override
  String profileCurrentValue(String value) {
    return 'Current setting: $value';
  }

  @override
  String get profileValueNotSet => 'Not set';

  @override
  String get profileAvatarSelectTitle => 'Change Profile Photo';

  @override
  String get profileAvatarCamera => 'Take Photo';

  @override
  String get profileAvatarGallery => 'Choose from Library';

  @override
  String get profileAvatarDelete => 'Remove Current Photo';

  @override
  String get profileAvatarPermissionDeniedTitle => 'Permission Required';

  @override
  String get profileAvatarPermissionDeniedMessage =>
      'Please allow access to Camera and Photos in your device settings.';

  @override
  String get profileAvatarOpenSettings => 'Open Settings';

  @override
  String get profileAvatarCropperTitle => 'Crop Photo';

  @override
  String get appLockSetupTitle => 'Set Passcode';

  @override
  String get appLockSetupEnterFirst => 'Enter a new 4-digit passcode';

  @override
  String get appLockSetupEnterConfirm => 'Re-enter to confirm';

  @override
  String get appLockSetupMismatch =>
      'Passcodes do not match. Please try again.';

  @override
  String get appLockBiometricPromptTitle => 'Enable Biometrics';

  @override
  String get appLockBiometricPromptMessage =>
      'Would you like to unlock using Biometrics (Face ID / Touch ID / Fingerprint)?';

  @override
  String get appLockBiometricAuthReason => 'Use biometrics to unlock the app';

  @override
  String get appLockEnableBiometricButton => 'Enable';

  @override
  String get appLockSkipButton => 'Skip';

  @override
  String get appLockEnterPasscodeTitle => 'Enter Passcode';

  @override
  String get appLockPasscodeIncorrect => 'Incorrect passcode';

  @override
  String appLockLockedOut(int seconds) {
    return 'Locked out. Please wait $seconds seconds.';
  }

  @override
  String get mapTitle => 'Map (Google Maps)';

  @override
  String get mapFetchLocation => 'Move to Current Location';

  @override
  String get mapPermissionDenied => 'Location permission is required.';

  @override
  String get mapPermissionDeniedForever =>
      'Location permission is permanently denied. Please allow it in settings.';

  @override
  String get mapServiceDisabled =>
      'Location service (GPS) is disabled on your device.';

  @override
  String get mapOpenSettings => 'Open Settings';

  @override
  String get mapFetchError => 'Failed to get location';

  @override
  String get mapSearchHint => 'Search address or landmark';

  @override
  String mapSearchEmpty(String query) {
    return 'No results found for \"$query\".';
  }

  @override
  String get mapSearchError => 'Failed to search location';

  @override
  String get mapSearchClear => 'Clear search';

  @override
  String get mapSearchSelectCandidateTitle => 'Select search result';

  @override
  String get mapSpotDetailTitle => 'Spot Details';

  @override
  String get mapSpotCategoryCafe => 'Cafe';

  @override
  String get mapSpotCategoryPark => 'Park';

  @override
  String get mapSpotCategoryRestaurant => 'Restaurant';

  @override
  String get mapSpotCategorySightseeing => 'Sightseeing';

  @override
  String get mapSpotCategoryShopping => 'Shopping';

  @override
  String get mapSpotCategoryOther => 'Other';

  @override
  String mapSpotRating(String rating) {
    return 'Rating: $rating';
  }

  @override
  String get mapSpotStartRoute => 'Get Directions';

  @override
  String get mapRouteNavigationTitle => 'Route Guidance';

  @override
  String get mapRouteDistance => 'Distance';

  @override
  String get mapRouteDuration => 'Duration';

  @override
  String mapRouteMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String mapRouteKm(String km) {
    return '$km km';
  }

  @override
  String get mapRouteClose => 'End Guidance';

  @override
  String get mapRouteExpand => 'Expand details';

  @override
  String get mapRouteCollapse => 'Collapse';

  @override
  String get mapRouteCalculating => 'Searching route...';

  @override
  String get mapRouteError => 'Failed to search route';

  @override
  String get mapTravelModeDriving => 'Drive';

  @override
  String get mapTravelModeWalking => 'Walk';

  @override
  String get mapTravelModeBicycling => 'Bike';

  @override
  String get mapTravelModeTransit => 'Transit';

  @override
  String get mapRouteWalkingWarning =>
      'Walking directions may lack sidewalks or pedestrian paths. Use caution.';

  @override
  String get mapRouteBicyclingWarning =>
      'Bicycling directions may lack dedicated bike lanes. Follow traffic rules.';

  @override
  String get mapTransitGuideTitle => 'Transit Directions';

  @override
  String get mapTransitGuideApiNotice =>
      'Due to Google Maps API limitations, transit directions (trains and buses) in Japan cannot be drawn directly within the app.';

  @override
  String get mapTransitGuidePrompt =>
      'Would you like to open transit directions in the official Google Maps app for up-to-date schedules and fares?';

  @override
  String get mapTransitGuideOpenMaps => 'Open Google Maps';

  @override
  String get mapTransitGuideCancel => 'Cancel';

  @override
  String get mapTransitGuideError => 'Could not open Google Maps';

  @override
  String get devLottieTitle => 'Lottie Animation Demo';

  @override
  String get devLottieControlPlay => 'Play';

  @override
  String get devLottieControlPause => 'Pause';

  @override
  String get devLottieControlStop => 'Stop';

  @override
  String get devLottieControlReverse => 'Reverse';

  @override
  String devLottieProgress(int progress) {
    return 'Progress (Seek): $progress%';
  }

  @override
  String get devLottieLoop => 'Loop Playback';

  @override
  String get devLottieAssetSelect => 'Select Animation Asset';

  @override
  String get devLottieAssetOnboardingMemo => 'Onboarding 1 (Memo)';

  @override
  String get devLottieAssetOnboardingSync => 'Onboarding 2 (Sync)';

  @override
  String get devLottieAssetOnboardingChat => 'Onboarding 3 (Chat)';

  @override
  String get devLottieAssetEmptyBox => 'Empty State (Empty Box)';

  @override
  String get devLottieAssetNotFound => '404 Error (Not Found)';

  @override
  String get devLottieAssetSuccessCheck => 'Success Check (Success)';

  @override
  String get devLottieCompleted => 'Animation completed!';

  @override
  String get devLottieNetworkSection => 'Network Loading Example';

  @override
  String get notificationChannelHighImportanceName =>
      'High Importance Notifications';

  @override
  String get notificationChannelHighImportanceDescription =>
      'Used for important notifications and reminders.';

  @override
  String get notificationDefaultTitle => 'Notification';

  @override
  String get devNotificationTitle => 'Push Notifications & DeepLink Demo';

  @override
  String get devNotificationTokenLabel => 'FCM Token';

  @override
  String get devNotificationTokenCopy => 'Copy Token';

  @override
  String get devNotificationTokenCopied => 'FCM Token copied to clipboard';

  @override
  String devNotificationPermissionLabel(String status) {
    return 'Notification Permission: $status';
  }

  @override
  String get devNotificationRequestPermission => 'Request Permission';

  @override
  String get devNotificationTestSection =>
      'Trigger Test Notifications (DeepLink Verification)';

  @override
  String get devNotificationTestChatTitle => 'AI Chat Notification Test';

  @override
  String get devNotificationTestChatBody =>
      'You have a new message from AI Assistant. Tap to open chat.';

  @override
  String get devNotificationTestMemoTitle => 'Memo Detail Notification Test';

  @override
  String get devNotificationTestMemoBody =>
      'Your memo has been updated. Tap to view details.';

  @override
  String get devNotificationTestProfileTitle => 'Profile Notification Test';

  @override
  String get devNotificationTestProfileBody =>
      'Your profile information was updated. Tap to check.';

  @override
  String get devNotificationSendTest => 'Send Test Notification';

  @override
  String get devNotificationLatestPayloadLabel =>
      'Latest Detected Notification Payload';

  @override
  String get devNotificationTokenNotObtained =>
      'Token not obtained (Real device or simulator)';

  @override
  String get devNotificationStatusAuthorized => 'Authorized';

  @override
  String get devNotificationStatusDenied => 'Denied';

  @override
  String get devNotificationStatusNotDetermined => 'Not Determined';

  @override
  String get devNotificationStatusProvisional => 'Provisional';

  @override
  String get notificationBannerTitle => 'Enable Notifications to Stay Updated';

  @override
  String get notificationBannerBody =>
      'Receive real-time updates for messages and important announcements.';

  @override
  String get notificationBannerEnableButton => 'Enable Notifications';

  @override
  String get notificationBannerSettingsButton => 'Open Settings';

  @override
  String get notificationBannerDismiss => 'Dismiss';

  @override
  String get devImageCacheTitle => 'Image Cache Demo';

  @override
  String get devImageCacheDescription =>
      'Demonstrates high-performance image loading, shimmer placeholders, error fallbacks, and cache clearance using cached_network_image.';

  @override
  String get devImageCacheSectionShapes => 'Shapes & Display Variations';

  @override
  String get devImageCacheStandard => 'Standard (Rectangle)';

  @override
  String get devImageCacheRounded => 'Rounded Corners';

  @override
  String get devImageCacheCircle => 'Circular Avatar';

  @override
  String get devImageCacheSectionErrors => 'Fallbacks on Error / Unset';

  @override
  String get devImageCacheErrorUrl => 'Non-existent URL (404 Error)';

  @override
  String get devImageCacheEmptyUrl => 'Unset (null / empty string)';

  @override
  String get devImageCacheSectionOperations => 'Cache Operations';

  @override
  String get devImageCacheClearButton => 'Clear Image Cache';

  @override
  String get devImageCacheClearSuccess => 'Image cache cleared successfully';

  @override
  String devImageCacheClearError(String error) {
    return 'Failed to clear cache: $error';
  }

  @override
  String get homeQrScannerTitle => 'QR Scanner';

  @override
  String get qrScannerTitle => 'QR Scanner';

  @override
  String get qrScannerHistoryTitle => 'Scan History';

  @override
  String get qrScannerScanPrompt => 'Align QR code within the frame';

  @override
  String get qrScannerTorchOn => 'Turn on light';

  @override
  String get qrScannerTorchOff => 'Turn off light';

  @override
  String get qrScannerSwitchCamera => 'Switch camera';

  @override
  String get qrScannerPickImage => 'Scan from Image';

  @override
  String get qrScannerPermissionDeniedTitle => 'Camera Permission Required';

  @override
  String get qrScannerPermissionDeniedMessage =>
      'Please allow camera access to scan QR codes.';

  @override
  String get qrScannerOpenSettings => 'Open Settings';

  @override
  String get qrScannerUnsupportedTitle => 'Camera Unavailable';

  @override
  String get qrScannerUnsupportedMessage =>
      'Camera is not available on this device or in the simulator. Please test on a real device.';

  @override
  String get qrScannerResultTitle => 'Scan Result';

  @override
  String get qrScannerOpenUrl => 'Open URL';

  @override
  String get qrScannerCopy => 'Copy';

  @override
  String get qrScannerCopied => 'Copied to clipboard';

  @override
  String get qrScannerRescan => 'Scan Again';

  @override
  String get qrScannerInvalidImage => 'No QR code found in the selected image';

  @override
  String get qrScannerUnsupportedSimulator =>
      'Analyzing QR codes from images is not supported on the iOS Simulator due to OS limitations. Please test on a real device.';

  @override
  String get qrScannerHistoryEmpty => 'No scan history yet';

  @override
  String get qrScannerDeleteSingleConfirm => 'Delete this history?';

  @override
  String get qrScannerDeleteAll => 'Delete All';

  @override
  String get qrScannerDeleteAllConfirm =>
      'Are you sure you want to delete all scan history?';

  @override
  String get qrScannerDeleteSuccess => 'Deleted';

  @override
  String get qrScannerDeleteAllSuccess => 'All history deleted';

  @override
  String get qrScannerFailedToOpenUrl => 'Failed to open URL';

  @override
  String get qrScannerFailedToProcessImage => 'Failed to scan image';

  @override
  String get settingsLegalSection => '📜 Legal';

  @override
  String get termsOfServiceTitle => 'Terms of Service';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get legalLoadError => 'Failed to load document';

  @override
  String get legalOpenUrlFailed => 'Failed to open link';

  @override
  String get signUpAgreementPrefix => 'By signing up, you agree to our ';

  @override
  String get signUpAgreementAnd => ' and ';

  @override
  String get signUpAgreementSuffix => '.';

  @override
  String get offlineBannerOffline => 'No internet connection';

  @override
  String get offlineBannerOnline => 'Connection restored';

  @override
  String get validationNotOnlyWhitespace => 'Cannot be only whitespace';

  @override
  String get validationEmailRequired => 'Please enter your email';

  @override
  String get validationEmailInvalid => 'Please enter a valid email address';

  @override
  String get validationPasswordRequired => 'Please enter your password';

  @override
  String validationPasswordMinLength(int minLength) {
    return 'Must be at least $minLength characters';
  }

  @override
  String get devRebuildTitle => 'Rebuild Optimization';

  @override
  String get devRebuildModeBad => 'Bad Mode (Inefficient)';

  @override
  String get devRebuildModeGood => 'Good Mode (Optimized)';

  @override
  String get devRebuildModeBadDesc =>
      'Root watch, no widget extract, no const (cascade rebuilds)';

  @override
  String get devRebuildModeGoodDesc =>
      'select, extracted widgets, const usage (localized rebuilds)';

  @override
  String get devRebuildSearchHint => 'Search by name, category, description...';

  @override
  String devRebuildCountBadge(int count) {
    return 'Rebuild: $count';
  }

  @override
  String get devRebuildResetButton => 'Reset';

  @override
  String get devRebuildEmpty => 'No matching items found';

  @override
  String get devRebuildItemContainerCategory => 'Layout';

  @override
  String get devRebuildItemContainerDesc =>
      'A versatile box widget for sizing, padding, and background color.';

  @override
  String get devRebuildItemListViewCategory => 'Scroll';

  @override
  String get devRebuildItemListViewDesc =>
      'A scrollable list that lazily creates offscreen items to save memory.';

  @override
  String get devRebuildItemAnimatedContainerCategory => 'Animation';

  @override
  String get devRebuildItemAnimatedContainerDesc =>
      'A widget that automatically animates smoothly when its properties change.';

  @override
  String get devRebuildItemTextFieldCategory => 'Input';

  @override
  String get devRebuildItemTextFieldDesc =>
      'A field widget allowing users to enter and edit text.';

  @override
  String get devRebuildItemElevatedButtonCategory => 'Button';

  @override
  String get devRebuildItemElevatedButtonDesc =>
      'A Material button with elevation shadow and tap ripple effect.';

  @override
  String get devRebuildItemSwitchCategory => 'Input';

  @override
  String get devRebuildItemSwitchDesc =>
      'A toggle switch to intuitively turn settings or flags ON and OFF.';

  @override
  String get devRebuildItemShimmerCategory => 'Visual Effect';

  @override
  String get devRebuildItemShimmerDesc =>
      'Displays a shimmering skeleton during loading to improve perceived speed.';

  @override
  String get devRebuildItemCustomPaintCategory => 'Painting';

  @override
  String get devRebuildItemCustomPaintDesc =>
      'A widget that provides a canvas on which to draw custom graphics.';

  @override
  String get devRebuildItemStackCategory => 'Layout';

  @override
  String get devRebuildItemStackDesc =>
      'A layout that overlays multiple children on top of each other.';

  @override
  String get devRebuildItemHeroCategory => 'Navigation';

  @override
  String get devRebuildItemHeroDesc =>
      'An animation where an element appears to fly between two screens.';

  @override
  String get homeShareTitle => 'SNS Share';

  @override
  String get shareTitle => 'SNS Share';

  @override
  String get shareTextSectionTitle => 'Text & URL Share (OS Standard)';

  @override
  String get shareTextLabel => 'Share Text';

  @override
  String get shareUrlLabel => 'Share URL (Optional)';

  @override
  String get shareSubjectLabel => 'Subject (Optional)';

  @override
  String get shareExecuteButton => 'Open Share Sheet';

  @override
  String get shareImageSectionTitle => 'Image Share (OS Standard)';

  @override
  String get sharePickImageButton => 'Select Image from Gallery';

  @override
  String get shareSampleImageButton => 'Share Sample Image';

  @override
  String shareSelectedImage(String fileName) {
    return 'Selected: $fileName';
  }

  @override
  String get shareClearImage => 'Clear';

  @override
  String get shareDirectSnsSectionTitle => 'Direct Share to SNS';

  @override
  String get shareToXButton => 'Post on X (Twitter)';

  @override
  String get shareToLineButton => 'Send via LINE';

  @override
  String get shareSuccess => 'Sharing completed successfully';

  @override
  String get shareDismissed => 'Sharing was cancelled';

  @override
  String get shareUnavailable => 'Share feature is unavailable';

  @override
  String shareDirectSuccess(String snsName) {
    return 'Opened $snsName';
  }

  @override
  String shareDirectFailed(String snsName) {
    return 'Could not open $snsName';
  }

  @override
  String get shareDefaultText => 'Sharing from Flutter Sample App! #Flutter';

  @override
  String get uiEffectsSectionTitle => 'Interactive Lottie Button (Practice)';

  @override
  String get uiEffectsSectionDesc =>
      'Tapping the button spins loading and pops a checkmark animation upon completion.';

  @override
  String get uiEffectsSubmitButton => 'Submit Data';

  @override
  String get uiEffectsRetryButton => 'Retry';

  @override
  String get uiEffectsResetButton => 'Reset Status';

  @override
  String get uiEffectsSubmitSuccess => 'Data submission completed!';

  @override
  String get accountDeletionButton => 'Delete Account';

  @override
  String get accountDeletionStep1Title => 'Delete Account';

  @override
  String get accountDeletionStep1Description =>
      'Deleting your account will permanently remove the following data and cannot be undone.';

  @override
  String get accountDeletionItemAccount => '• Account and sign-in credentials';

  @override
  String get accountDeletionItemProfile => '• Profile details and avatar image';

  @override
  String get accountDeletionItemMemos => '• All cloud and local memos';

  @override
  String get accountDeletionItemHistory =>
      '• QR scan history, cache, and app lock settings';

  @override
  String get accountDeletionStep1Continue => 'Continue';

  @override
  String get accountDeletionStep2Title => 'Final Confirmation';

  @override
  String get accountDeletionStep2Description =>
      'Are you sure?\nThis action cannot be reversed and all associated data will be permanently deleted.';

  @override
  String get accountDeletionStep2Confirm => 'Permanently Delete Account';

  @override
  String get accountDeletionProcessing => 'Deleting account and data...';

  @override
  String get accountDeletionCompleted => 'Your account has been deleted.';

  @override
  String get reauthDialogTitle => 'Verify Your Identity';

  @override
  String get reauthDialogDescription =>
      'For your security, please verify your identity before deleting your account.';

  @override
  String reauthTargetEmailLabel(String email) {
    return 'Account: $email';
  }

  @override
  String get reauthPasswordTab => 'Password';

  @override
  String get reauthGoogleTab => 'Google';

  @override
  String get reauthPasswordSubmit => 'Verify and Continue';

  @override
  String get reauthGoogleSubmit => 'Re-authenticate with Google';

  @override
  String get reauthUnavailableProvider =>
      'No supported re-authentication method was found. Please sign out, sign in again, and try again.';

  @override
  String get memoEdit => 'Edit Memo';

  @override
  String get memoViewList => 'List View';

  @override
  String get memoViewCalendar => 'Calendar View';

  @override
  String get memoCalendarFormatMonth => 'Month';

  @override
  String get memoCalendarFormatTwoWeeks => '2 Weeks';

  @override
  String get memoCalendarFormatWeek => 'Week';

  @override
  String memoCalendarSelectedDateCount(int count) {
    return '$count memo(s)';
  }

  @override
  String get memoCalendarDayEmpty => 'No memos for this date.';

  @override
  String get memoReminderSection => 'Reminder';

  @override
  String get memoReminderEnable => 'Notify at scheduled time';

  @override
  String get memoReminderDateLabel => 'Date';

  @override
  String get memoReminderTimeLabel => 'Time';

  @override
  String get memoReminderClear => 'Clear';

  @override
  String get memoReminderPastError => 'Please select a future date and time.';

  @override
  String get memoReminderExpired => 'Expired';

  @override
  String get memoReminderPermissionDenied =>
      'Notification permission is required to schedule reminders.';

  @override
  String get memoReminderOpenSettings => 'Open Settings';

  @override
  String get memoNotFound => 'The specified memo could not be found.';

  @override
  String get devNotificationScheduleTestTitle => 'Scheduled Test (10s later)';

  @override
  String get devNotificationScheduleTestBody =>
      'Scheduled local notification. Tap to open memos.';

  @override
  String get devNotificationScheduleReserved =>
      'Scheduled a test notification for 10 seconds later.';

  @override
  String get devNotificationPendingSection => 'Pending Scheduled Notifications';

  @override
  String get devNotificationPendingEmpty =>
      'No pending scheduled notifications.';

  @override
  String devNotificationPendingId(int id) {
    return 'ID: $id';
  }

  @override
  String get devNotificationRefresh => 'Refresh';

  @override
  String get devNotificationCancel => 'Cancel';

  @override
  String get devNotificationCancelled =>
      'Cancelled the scheduled notification.';

  @override
  String get homePdfExportTitle => 'PDF & CSV Report Export';

  @override
  String get memoExportReport => 'Export Report';

  @override
  String get salesChartExportReport => 'Export Report';

  @override
  String get pdfExportTitle => 'PDF & CSV Export';

  @override
  String get pdfExportSourceMemos => 'Memos';

  @override
  String get pdfExportSourceSales => 'Sales';

  @override
  String get pdfExportMemoFilterApplied => 'Filtered';

  @override
  String get pdfExportMemoAllScope => 'All Memos';

  @override
  String get pdfExportMemoAllToggle => 'Include all memos';

  @override
  String get pdfExportCsvBomLabel => 'UTF-8 with BOM (for Excel)';

  @override
  String get pdfExportCsvBomDescription =>
      'Prevents garbled Japanese text when opening CSV in Excel';

  @override
  String pdfExportPageCount(int count) {
    return '$count page(s)';
  }

  @override
  String get pdfExportGenerating => 'Generating PDF preview...';

  @override
  String get pdfExportPinchHint => 'Pinch to zoom, drag to scroll';

  @override
  String get pdfExportEmptyPreview => 'No pages to preview.';

  @override
  String get pdfExportGenerateFailed => 'Failed to generate PDF preview.';

  @override
  String get pdfExportPrintButton => 'Print';

  @override
  String get pdfExportSharePdfButton => 'Share PDF';

  @override
  String get pdfExportShareCsvButton => 'Share CSV';

  @override
  String get pdfExportPrintCompleted => 'Print dialog completed.';

  @override
  String get pdfExportPrintCancelled => 'Printing was cancelled.';

  @override
  String get pdfExportMemoReportTitle => 'Memos Report';

  @override
  String get pdfExportSalesReportTitle => 'Sales Summary Report';

  @override
  String get pdfExportGeneratedAtLabel => 'Generated';

  @override
  String get pdfExportScopeLabel => 'Scope';

  @override
  String get pdfExportPeriodLabel => 'Period';

  @override
  String get pdfExportTotalCountLabel => 'Total';

  @override
  String get pdfExportUnsyncedCountLabel => 'Unsynced';

  @override
  String get pdfExportReminderCountLabel => 'Reminders';

  @override
  String get pdfExportCategorySummaryLabel => 'Categories';

  @override
  String get pdfExportMaxSalesLabel => 'Peak Day';

  @override
  String get pdfExportEmptyMemoReport =>
      'No memos match the current export scope.';

  @override
  String get pdfExportEmptySalesReport => 'No sales data available.';

  @override
  String get pdfExportPageLabel => 'Page';

  @override
  String get pdfExportColumnNo => 'No.';

  @override
  String get pdfExportColumnTitle => 'Title';

  @override
  String get pdfExportColumnCategory => 'Category';

  @override
  String get pdfExportColumnContent => 'Content';

  @override
  String get pdfExportColumnUpdatedAt => 'Updated';

  @override
  String get pdfExportColumnReminder => 'Reminder';

  @override
  String get pdfExportColumnSyncStatus => 'Sync';

  @override
  String get pdfExportColumnDate => 'Date';

  @override
  String get pdfExportColumnAmount => 'Sales';

  @override
  String get pdfExportColumnDiffFromAverage => 'vs Avg';

  @override
  String get pdfExportCategoryNone => 'None';

  @override
  String get pdfExportReminderNone => '-';

  @override
  String pdfExportFormattedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get memoAiScanButton => 'Auto-fill from Photo with AI';

  @override
  String get memoAiScanRescan => 'Rescan another photo';

  @override
  String get memoAiScanOfflineHint => 'AI scan is unavailable while offline.';

  @override
  String get memoAiScanAnalyzing => 'Analyzing image and extracting fields...';

  @override
  String get memoAiScanPreviewTitle => 'AI Extracted Result (Review & edit)';

  @override
  String get memoAiScanPrompt =>
      'Analyze this image (receipt, business card, handwritten note, or document) and extract structured data according to the provided JSON schema. Write title, summary, and tags in natural English. Choose category from work, personal, or idea, and include document type keywords (such as receipt or business card) in tags. Use null for amount or date if not clearly readable.';

  @override
  String memoAiScanFieldAmount(String amount) {
    return 'Amount: $amount';
  }

  @override
  String memoAiScanFieldDate(String date) {
    return 'Date: $date';
  }

  @override
  String memoAiScanFieldTags(String tags) {
    return 'Tags: $tags';
  }

  @override
  String get memoAiScanConfirmTitle => 'Apply to existing input?';

  @override
  String get memoAiScanConfirmMessage =>
      'Choose whether to overwrite your current title and content with the extracted result or append it to the end.';

  @override
  String get memoAiScanOverwrite => 'Overwrite';

  @override
  String get memoAiScanAppend => 'Append';

  @override
  String get memoAiScanErrorUnsupportedImage =>
      'Unsupported image format. Please select a PNG, JPEG, or WebP image.';

  @override
  String get memoAiScanErrorParse =>
      'Could not read the extracted result. Please try again with another photo.';

  @override
  String get memoAiScanErrorEmpty =>
      'No information could be extracted from the image. Please try a clearer photo.';

  @override
  String get memoAiScanErrorPermission =>
      'Camera or photo library permission was denied.';

  @override
  String get memoAiScanErrorGeneric =>
      'An error occurred during AI analysis. Please try again later.';

  @override
  String get subscriptionSectionTitle => 'Subscription';

  @override
  String get subscriptionTitle => 'Plan & Pro Upgrade';

  @override
  String get subscriptionBadgeFree => 'Free';

  @override
  String get subscriptionBadgePro => 'Pro';

  @override
  String get subscriptionBadgeExpired => 'Expired';

  @override
  String get subscriptionBadgeLoading => 'Checking';

  @override
  String get subscriptionMockBanner =>
      'Simulation mode (no real charges will be made)';

  @override
  String get subscriptionUnconfiguredBanner =>
      'Billing engine is not connected yet (coming soon)';

  @override
  String get subscriptionHeroFreeTitle => 'Get more with Pro';

  @override
  String get subscriptionHeroFreeSubtitle =>
      'Choose a monthly or annual plan that you can manage or cancel anytime.';

  @override
  String get subscriptionHeroProTitle => 'You are on the Pro plan';

  @override
  String get subscriptionHeroProSubtitle =>
      'All Pro benefits are currently unlocked.';

  @override
  String get subscriptionHeroExpiredTitle => 'Your Pro plan has expired';

  @override
  String get subscriptionHeroExpiredSubtitle =>
      'Upgrade again or restore your previous purchase.';

  @override
  String get subscriptionBenefitsTitle => 'Pro Benefits';

  @override
  String get subscriptionBenefitAiLimit =>
      'Expanded limits for AI chat and auto-fill';

  @override
  String get subscriptionBenefitPdfExport =>
      'Unlock advanced report export templates';

  @override
  String get subscriptionBenefitThemes =>
      'Additional custom themes and visual polish';

  @override
  String get subscriptionBenefitPrioritySupport =>
      'Early access to upcoming features';

  @override
  String get subscriptionSelectPlanTitle => 'Choose a plan';

  @override
  String get subscriptionPlanMonthly => 'Pro Monthly';

  @override
  String get subscriptionPlanYearly => 'Pro Yearly';

  @override
  String get subscriptionPriceMonthly => '\$4.99';

  @override
  String get subscriptionPriceYearly => '\$39.99';

  @override
  String get subscriptionPeriodMonthly => '/ month';

  @override
  String get subscriptionPeriodYearly => '/ year';

  @override
  String get subscriptionYearlyBadge => 'Save 33%';

  @override
  String get subscriptionYearlyMonthlyEquivalent =>
      '~\$3.33/month (Save \$19.89/year)';

  @override
  String get subscriptionUpgradeButton => 'Upgrade to Pro';

  @override
  String get subscriptionRestoreButton => 'Restore Purchases';

  @override
  String get subscriptionManageButton => 'Manage Subscription';

  @override
  String get subscriptionManageMockNotice =>
      'OS store subscription management is simulated in mock mode.';

  @override
  String get subscriptionCurrentPlanLabel => 'Current Plan';

  @override
  String get subscriptionExpiresAtLabel => 'Expires / Renews';

  @override
  String get subscriptionAutoRenewLabel => 'Auto-Renewal';

  @override
  String get subscriptionAutoRenewOn => 'On';

  @override
  String get subscriptionAutoRenewOff => 'Off';

  @override
  String get subscriptionAutoRenewNotice =>
      'Payment is charged to your store account at confirmation. Subscriptions automatically renew unless cancelled at least 24 hours before the end of the current period. You can manage or cancel anytime in your store account settings.';

  @override
  String get subscriptionPurchaseSuccessTitle => 'Upgrade complete!';

  @override
  String subscriptionPurchaseSuccessBody(String plan) {
    return '$plan is now active.';
  }

  @override
  String get subscriptionPurchaseSuccess => 'Pro plan is now active';

  @override
  String get subscriptionPurchaseCancelled => 'Purchase was cancelled';

  @override
  String get subscriptionPurchaseExpiredNotice =>
      'Recorded as an expired mock receipt';

  @override
  String get subscriptionRestoreSuccess => 'Purchases restored successfully';

  @override
  String get subscriptionRestoreExpired =>
      'Purchase history found, but the plan has expired';

  @override
  String get subscriptionRestoreEmpty => 'No purchases found to restore';

  @override
  String get subscriptionErrorPaymentFailed =>
      'Payment failed. Please try again later.';

  @override
  String get subscriptionErrorNotConfigured =>
      'Billing is not configured in this environment yet.';

  @override
  String get subscriptionLoadError => 'Failed to load subscription information';

  @override
  String get proGateDefaultTitle => 'Pro feature';

  @override
  String get proGateDefaultDescription =>
      'Upgrade to Pro to immediately unlock this demo content.';

  @override
  String get proGateUpgradeButton => 'View Pro Plans';

  @override
  String get proGateDemoSectionTitle => 'Pro Feature Gate Demo';

  @override
  String get proGateDemoUnlockedTitle => 'Pro demo content is unlocked';

  @override
  String get proGateDemoUnlockedDescription =>
      'Visible because the entitlement check (isProProvider) is true.';

  @override
  String get devSubscriptionTitle => 'Subscription DevTools';

  @override
  String get devSubscriptionStatusTitle => 'Current Entitlement';

  @override
  String get devSubscriptionUserIdLabel => 'User ID';

  @override
  String get devSubscriptionStatusLabel => 'Status';

  @override
  String get devSubscriptionEngineLabel => 'Billing Engine';

  @override
  String get devSubscriptionMockUnavailable =>
      'Mock billing controls are unavailable in this environment or while signed out.';

  @override
  String get devSubscriptionPurchaseScenarioTitle =>
      'Purchase Simulation Scenario';

  @override
  String get devSubscriptionRestoreScenarioTitle =>
      'Restore Simulation Scenario';

  @override
  String get devSubscriptionScenarioSuccess => 'Success';

  @override
  String get devSubscriptionScenarioCancel => 'Cancelled';

  @override
  String get devSubscriptionScenarioPaymentError => 'Payment Error';

  @override
  String get devSubscriptionScenarioExpired => 'Expire Immediately';

  @override
  String get devSubscriptionRestoreFollowPersisted => 'Use Saved Receipt';

  @override
  String get devSubscriptionRestoreActiveMonthly => 'Active (Monthly)';

  @override
  String get devSubscriptionRestoreActiveYearly => 'Active (Yearly)';

  @override
  String get devSubscriptionRestoreExpired => 'Expired';

  @override
  String get devSubscriptionRestoreEmpty => 'No History';

  @override
  String get devSubscriptionRestoreError => 'Restore Error';

  @override
  String get devSubscriptionQuickActionsTitle => 'Quick State Overrides';

  @override
  String get devSubscriptionGrantMonthly => 'Grant Monthly Pro';

  @override
  String get devSubscriptionGrantYearly => 'Grant Yearly Pro';

  @override
  String get devSubscriptionExpireNow => 'Expire Now';

  @override
  String get devSubscriptionResetFree => 'Reset to Free';

  @override
  String get devSubscriptionStateUpdated => 'Mock entitlement updated';

  @override
  String get devSubscriptionOpenPaywall => 'Open Paywall Screen';
}
