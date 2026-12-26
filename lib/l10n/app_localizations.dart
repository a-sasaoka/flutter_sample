import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter Sample'**
  String get appTitle;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccess;

  /// No description provided for @semanticsEmailInput.
  ///
  /// In en, this message translates to:
  /// **'Email input field'**
  String get semanticsEmailInput;

  /// No description provided for @semanticsPasswordInput.
  ///
  /// In en, this message translates to:
  /// **'Password input field'**
  String get semanticsPasswordInput;

  /// No description provided for @semanticsLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Login execute button'**
  String get semanticsLoginButton;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpTitle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUp;

  /// No description provided for @googleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Google Sign In'**
  String get googleSignUp;

  /// No description provided for @emailVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Verification'**
  String get emailVerificationTitle;

  /// No description provided for @emailVerificationDescription.
  ///
  /// In en, this message translates to:
  /// **'A verification email has been sent.'**
  String get emailVerificationDescription;

  /// No description provided for @checkVerificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Check verification status'**
  String get checkVerificationStatus;

  /// No description provided for @resendVerificationMail.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get resendVerificationMail;

  /// No description provided for @resendVerificationMailSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verification email has been resent.'**
  String get resendVerificationMailSuccess;

  /// No description provided for @emailVerificationWaiting.
  ///
  /// In en, this message translates to:
  /// **'Once your email is verified, you will be redirected automatically.'**
  String get emailVerificationWaiting;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordMailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email has been sent.'**
  String get resetPasswordMailSent;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request is taking too long. Please try again in a place with better signal.'**
  String get errorTimeout;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try restarting the app or try again later.'**
  String get errorUnknown;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error has occurred.'**
  String get errorOccurred;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'A temporary server problem occurred. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Authentication required. Please login again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to perform this action.'**
  String get errorUnauthorized;

  /// No description provided for @errorDataParse.
  ///
  /// In en, this message translates to:
  /// **'Failed to process data. Please try updating the app.'**
  String get errorDataParse;

  /// No description provided for @errorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Failed to save or load local data.'**
  String get errorDatabase;

  /// No description provided for @errorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The request is invalid.'**
  String get errorBadRequest;

  /// No description provided for @errorDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'An error has occurred'**
  String get errorDialogTitle;

  /// No description provided for @errorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed.'**
  String get errorLoginFailed;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is badly formatted.'**
  String get errorInvalidEmail;

  /// No description provided for @errorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errorUserDisabled;

  /// No description provided for @errorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use.'**
  String get errorEmailAlreadyInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak. Please make it more complex.'**
  String get errorWeakPassword;

  /// No description provided for @errorRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Re-authentication is required to continue. Please verify your account and try again.'**
  String get errorRequiresRecentLogin;

  /// No description provided for @errorUserMismatch.
  ///
  /// In en, this message translates to:
  /// **'The selected account does not match the currently signed-in account. Please try again with the same account.'**
  String get errorUserMismatch;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is incorrect.'**
  String get errorWrongPassword;

  /// No description provided for @errorReauthInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the re-authentication credentials. Please try again.'**
  String get errorReauthInvalidCredential;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a while and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorReauthCancelled.
  ///
  /// In en, this message translates to:
  /// **'Re-authentication was cancelled.'**
  String get errorReauthCancelled;

  /// No description provided for @errorMissingEmail.
  ///
  /// In en, this message translates to:
  /// **'No email address is linked to this account. Please try another authentication method.'**
  String get errorMissingEmail;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'👋 This is the home screen. Use the buttons below to navigate to each page.'**
  String get homeDescription;

  /// No description provided for @homeCurrentEnv.
  ///
  /// In en, this message translates to:
  /// **'Current Environment'**
  String get homeCurrentEnv;

  /// No description provided for @homeToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get homeToSettings;

  /// No description provided for @homeToUserList.
  ///
  /// In en, this message translates to:
  /// **'Go to User List (API Fetch)'**
  String get homeToUserList;

  /// No description provided for @homeToResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Go to Reset Password'**
  String get homeToResetPassword;

  /// No description provided for @homeToChat.
  ///
  /// In en, this message translates to:
  /// **'Go to AI Chat'**
  String get homeToChat;

  /// No description provided for @homeToMemos.
  ///
  /// In en, this message translates to:
  /// **'Go to Memos'**
  String get homeToMemos;

  /// No description provided for @homeToNotFound.
  ///
  /// In en, this message translates to:
  /// **'Navigate to invalid path (NotFound test)'**
  String get homeToNotFound;

  /// No description provided for @homeGetAppInfo.
  ///
  /// In en, this message translates to:
  /// **'Get App Info'**
  String get homeGetAppInfo;

  /// No description provided for @homeAppName.
  ///
  /// In en, this message translates to:
  /// **'App Name'**
  String get homeAppName;

  /// No description provided for @homeBundleId.
  ///
  /// In en, this message translates to:
  /// **'Bundle ID'**
  String get homeBundleId;

  /// No description provided for @homeCrashTest.
  ///
  /// In en, this message translates to:
  /// **'Crash Test'**
  String get homeCrashTest;

  /// No description provided for @homeAnalyticsTest.
  ///
  /// In en, this message translates to:
  /// **'Analytics Test'**
  String get homeAnalyticsTest;

  /// No description provided for @homeToGraph.
  ///
  /// In en, this message translates to:
  /// **'Go to the chart creation screen'**
  String get homeToGraph;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Gemini Assistant'**
  String get chatTitle;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a message...'**
  String get chatHint;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'AI is thinking...'**
  String get thinking;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The response from AI was empty.'**
  String get chatEmptyMessage;

  /// No description provided for @chatError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get chatError;

  /// No description provided for @chatAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get chatAttachImage;

  /// No description provided for @chatCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get chatCamera;

  /// No description provided for @chatGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get chatGallery;

  /// No description provided for @chatRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get chatRemoveImage;

  /// No description provided for @chatDefaultPromptWithImage.
  ///
  /// In en, this message translates to:
  /// **'Please describe this image in detail.'**
  String get chatDefaultPromptWithImage;

  /// No description provided for @chatActionMemoCreated.
  ///
  /// In en, this message translates to:
  /// **'Created memo \"{title}\"'**
  String chatActionMemoCreated(String title);

  /// No description provided for @chatActionMemoCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create memo'**
  String get chatActionMemoCreateFailed;

  /// No description provided for @chatActionMemosListed.
  ///
  /// In en, this message translates to:
  /// **'Retrieved memos ({count})'**
  String chatActionMemosListed(int count);

  /// No description provided for @chatActionMemosListFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retrieve memos'**
  String get chatActionMemosListFailed;

  /// No description provided for @chatActionThemeChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed theme to {theme}'**
  String chatActionThemeChanged(String theme);

  /// No description provided for @chatActionThemeChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change theme'**
  String get chatActionThemeChangeFailed;

  /// No description provided for @chatActionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unsupported action: {action}'**
  String chatActionUnknown(String action);

  /// No description provided for @chatActionSearchWebExecuted.
  ///
  /// In en, this message translates to:
  /// **'Searched \"{query}\"'**
  String chatActionSearchWebExecuted(String query);

  /// No description provided for @chatActionSearchWebFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to search the web'**
  String get chatActionSearchWebFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsThemeSection.
  ///
  /// In en, this message translates to:
  /// **'🎨 Theme Settings'**
  String get settingsThemeSection;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle Dark Mode (simple)'**
  String get settingsThemeToggle;

  /// No description provided for @settingsColorSection.
  ///
  /// In en, this message translates to:
  /// **'🎨 Theme Color'**
  String get settingsColorSection;

  /// No description provided for @settingsColorIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get settingsColorIndigo;

  /// No description provided for @settingsColorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get settingsColorTeal;

  /// No description provided for @settingsColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get settingsColorOrange;

  /// No description provided for @settingsColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get settingsColorPink;

  /// No description provided for @settingsTextScaleSection.
  ///
  /// In en, this message translates to:
  /// **'🔤 Text Scale Settings'**
  String get settingsTextScaleSection;

  /// No description provided for @settingsTextScaleSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsTextScaleSmall;

  /// No description provided for @settingsTextScaleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsTextScaleNormal;

  /// No description provided for @settingsTextScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsTextScaleLarge;

  /// No description provided for @settingsTextScalePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview text for font scaling'**
  String get settingsTextScalePreview;

  /// No description provided for @settingsLocaleSection.
  ///
  /// In en, this message translates to:
  /// **'🌐 Locale Settings'**
  String get settingsLocaleSection;

  /// No description provided for @settingsLocaleSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLocaleSystem;

  /// No description provided for @settingsLocaleJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese (ja)'**
  String get settingsLocaleJa;

  /// No description provided for @settingsLocaleEn.
  ///
  /// In en, this message translates to:
  /// **'English (en)'**
  String get settingsLocaleEn;

  /// No description provided for @settingsPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsPreview;

  /// No description provided for @memoTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Memos'**
  String get memoTitle;

  /// No description provided for @memoEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memos yet!'**
  String get memoEmpty;

  /// No description provided for @memoInputTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get memoInputTitleHint;

  /// No description provided for @memoInputContentHint.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get memoInputContentHint;

  /// No description provided for @memoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Memo'**
  String get memoAdd;

  /// No description provided for @memoSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get memoSave;

  /// No description provided for @memoSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get memoSyncing;

  /// No description provided for @memoSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get memoSynced;

  /// No description provided for @memoUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Not Synced'**
  String get memoUnsynced;

  /// No description provided for @memoDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this memo?'**
  String get memoDeleteConfirm;

  /// No description provided for @memoSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search memos...'**
  String get memoSearchHint;

  /// No description provided for @memoSortCreatedAtDesc.
  ///
  /// In en, this message translates to:
  /// **'Created: Newest'**
  String get memoSortCreatedAtDesc;

  /// No description provided for @memoSortCreatedAtAsc.
  ///
  /// In en, this message translates to:
  /// **'Created: Oldest'**
  String get memoSortCreatedAtAsc;

  /// No description provided for @memoSortUpdatedAtDesc.
  ///
  /// In en, this message translates to:
  /// **'Updated: Newest'**
  String get memoSortUpdatedAtDesc;

  /// No description provided for @memoSortUpdatedAtAsc.
  ///
  /// In en, this message translates to:
  /// **'Updated: Oldest'**
  String get memoSortUpdatedAtAsc;

  /// No description provided for @memoSortTitleAsc.
  ///
  /// In en, this message translates to:
  /// **'Title: A-Z'**
  String get memoSortTitleAsc;

  /// No description provided for @memoSortTitleDesc.
  ///
  /// In en, this message translates to:
  /// **'Title: Z-A'**
  String get memoSortTitleDesc;

  /// No description provided for @memoSortCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get memoSortCustom;

  /// No description provided for @memoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Memo deleted'**
  String get memoDeleted;

  /// No description provided for @memoUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get memoUndo;

  /// No description provided for @memoCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get memoCategoryAll;

  /// No description provided for @memoCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get memoCategoryWork;

  /// No description provided for @memoCategoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get memoCategoryPersonal;

  /// No description provided for @memoCategoryIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get memoCategoryIdea;

  /// No description provided for @memoCategorySelect.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get memoCategorySelect;

  /// No description provided for @memoFilterUnsyncedOnly.
  ///
  /// In en, this message translates to:
  /// **'Unsynced only'**
  String get memoFilterUnsyncedOnly;

  /// No description provided for @memoSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memos match your search criteria'**
  String get memoSearchEmpty;

  /// No description provided for @memoClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get memoClearFilter;

  /// No description provided for @widgetMemoEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No memos yet'**
  String get widgetMemoEmptyTitle;

  /// No description provided for @widgetMemoEmptyContent.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first memo!'**
  String get widgetMemoEmptyContent;

  /// No description provided for @chartLine.
  ///
  /// In en, this message translates to:
  /// **'Line Chart'**
  String get chartLine;

  /// No description provided for @chartBar.
  ///
  /// In en, this message translates to:
  /// **'Bar Chart'**
  String get chartBar;

  /// No description provided for @chartPie.
  ///
  /// In en, this message translates to:
  /// **'Pie Chart'**
  String get chartPie;

  /// No description provided for @chartDisplayTitle.
  ///
  /// In en, this message translates to:
  /// **'{chartName} Display'**
  String chartDisplayTitle(String chartName);

  /// No description provided for @chartInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Chart Data Input'**
  String get chartInputTitle;

  /// No description provided for @chartItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get chartItemLabel;

  /// No description provided for @chartItemValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get chartItemValue;

  /// No description provided for @chartViewGraph.
  ///
  /// In en, this message translates to:
  /// **'View Graph'**
  String get chartViewGraph;

  /// No description provided for @chartNoData.
  ///
  /// In en, this message translates to:
  /// **'No data available. Please add items first.'**
  String get chartNoData;

  /// No description provided for @chartAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get chartAddItem;

  /// No description provided for @chartDataList.
  ///
  /// In en, this message translates to:
  /// **'Data List'**
  String get chartDataList;

  /// No description provided for @chartClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get chartClearAll;

  /// No description provided for @chartClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all data?'**
  String get chartClearConfirm;

  /// No description provided for @chartViewSales.
  ///
  /// In en, this message translates to:
  /// **'View Sales Trend Chart'**
  String get chartViewSales;

  /// No description provided for @salesChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Trends'**
  String get salesChartTitle;

  /// No description provided for @salesChartPeriod7Days.
  ///
  /// In en, this message translates to:
  /// **'7 Days'**
  String get salesChartPeriod7Days;

  /// No description provided for @salesChartPeriod14Days.
  ///
  /// In en, this message translates to:
  /// **'14 Days'**
  String get salesChartPeriod14Days;

  /// No description provided for @salesChartTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get salesChartTotalSales;

  /// No description provided for @salesChartDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average'**
  String get salesChartDailyAverage;

  /// No description provided for @userListTitle.
  ///
  /// In en, this message translates to:
  /// **'User List'**
  String get userListTitle;

  /// No description provided for @userListLastFetched.
  ///
  /// In en, this message translates to:
  /// **'Last fetched: {dateTime}'**
  String userListLastFetched(String dateTime);

  /// No description provided for @userListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get userListEmpty;

  /// No description provided for @userSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email...'**
  String get userSearchHint;

  /// No description provided for @userSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users match your search criteria'**
  String get userSearchEmpty;

  /// No description provided for @userClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get userClearFilter;

  /// No description provided for @userListFetchError.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch users. Please pull down to refresh.'**
  String get userListFetchError;

  /// No description provided for @userListLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more users...'**
  String get userListLoadingMore;

  /// No description provided for @userListNextPageError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load more users.'**
  String get userListNextPageError;

  /// No description provided for @userListAllLoaded.
  ///
  /// In en, this message translates to:
  /// **'All users loaded'**
  String get userListAllLoaded;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The page could not be found.'**
  String get notFoundMessage;

  /// No description provided for @notFoundBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get notFoundBackToHome;

  /// No description provided for @versionUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get versionUpTitle;

  /// No description provided for @versionUpMessageOptional.
  ///
  /// In en, this message translates to:
  /// **'A new version is available.'**
  String get versionUpMessageOptional;

  /// No description provided for @versionUpMessageMandatory.
  ///
  /// In en, this message translates to:
  /// **'A new version is required.'**
  String get versionUpMessageMandatory;

  /// No description provided for @versionUpCancel.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get versionUpCancel;

  /// No description provided for @versionUpUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get versionUpUpdate;

  /// No description provided for @developerLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer Log'**
  String get developerLogTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navMemos.
  ///
  /// In en, this message translates to:
  /// **'Memos'**
  String get navMemos;

  /// No description provided for @navChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get navChart;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStart;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Simple Memo Feature'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Desc.
  ///
  /// In en, this message translates to:
  /// **'Quickly write down ideas and tasks anytime, anywhere.'**
  String get onboardingPage1Desc;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Seamless Sync Everywhere'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Desc.
  ///
  /// In en, this message translates to:
  /// **'Write memos even offline; they sync to the cloud automatically once online.'**
  String get onboardingPage2Desc;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'AI Chat Assistant'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Desc.
  ///
  /// In en, this message translates to:
  /// **'Summarize memos and brainstorm ideas with the support of our AI assistant.'**
  String get onboardingPage3Desc;

  /// No description provided for @devStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Viewer & Editor'**
  String get devStorageTitle;

  /// No description provided for @devStoragePrefsTab.
  ///
  /// In en, this message translates to:
  /// **'SharedPreferences'**
  String get devStoragePrefsTab;

  /// No description provided for @devStorageSecureTab.
  ///
  /// In en, this message translates to:
  /// **'SecureStorage'**
  String get devStorageSecureTab;

  /// No description provided for @devStorageEditDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Key'**
  String get devStorageEditDialogTitle;

  /// No description provided for @devStorageAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Key'**
  String get devStorageAddDialogTitle;

  /// No description provided for @devStorageConfirmClear.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all data?'**
  String get devStorageConfirmClear;

  /// No description provided for @devStorageKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get devStorageKey;

  /// No description provided for @devStorageValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get devStorageValue;

  /// No description provided for @devStorageType.
  ///
  /// In en, this message translates to:
  /// **'Data Type'**
  String get devStorageType;

  /// No description provided for @devStorageClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get devStorageClearAll;

  /// No description provided for @devStorageError.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String devStorageError(String message);

  /// No description provided for @devStorageNoPrefsData.
  ///
  /// In en, this message translates to:
  /// **'No SharedPreferences data found.'**
  String get devStorageNoPrefsData;

  /// No description provided for @devStorageNoSecureData.
  ///
  /// In en, this message translates to:
  /// **'No SecureStorage data found.'**
  String get devStorageNoSecureData;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Settings'**
  String get profileTitle;

  /// No description provided for @profileSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully'**
  String get profileSaveSuccess;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name (Required)'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get profileNameHint;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get profileNameRequired;

  /// No description provided for @profileNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Name cannot contain only whitespace'**
  String get profileNameEmpty;

  /// No description provided for @profileNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be 128 characters or less'**
  String get profileNameMaxLength;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address (Required)'**
  String get profileEmailLabel;

  /// No description provided for @profileEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get profileEmailRequired;

  /// No description provided for @profileEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get profileEmailInvalid;

  /// No description provided for @profileEmailMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Email must be 256 characters or less'**
  String get profileEmailMaxLength;

  /// No description provided for @profileDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get profileDisplayNameLabel;

  /// No description provided for @profileDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Taro'**
  String get profileDisplayNameHint;

  /// No description provided for @profileDisplayNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Display name must be 128 characters or less'**
  String get profileDisplayNameMaxLength;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (no hyphen)'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter half-width digits only'**
  String get profilePhoneInvalid;

  /// No description provided for @profilePhoneMobileLength.
  ///
  /// In en, this message translates to:
  /// **'Mobile/IP phone number must be 11 digits'**
  String get profilePhoneMobileLength;

  /// No description provided for @profilePhoneLandlineLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be 10 digits'**
  String get profilePhoneLandlineLength;

  /// No description provided for @profileSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSaveButton;

  /// No description provided for @profileCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current setting: {value}'**
  String profileCurrentValue(String value);

  /// No description provided for @profileValueNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileValueNotSet;

  /// No description provided for @profileAvatarSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Photo'**
  String get profileAvatarSelectTitle;

  /// No description provided for @profileAvatarCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get profileAvatarCamera;

  /// No description provided for @profileAvatarGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Library'**
  String get profileAvatarGallery;

  /// No description provided for @profileAvatarDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove Current Photo'**
  String get profileAvatarDelete;

  /// No description provided for @profileAvatarPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get profileAvatarPermissionDeniedTitle;

  /// No description provided for @profileAvatarPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please allow access to Camera and Photos in your device settings.'**
  String get profileAvatarPermissionDeniedMessage;

  /// No description provided for @profileAvatarOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get profileAvatarOpenSettings;

  /// No description provided for @profileAvatarCropperTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Photo'**
  String get profileAvatarCropperTitle;

  /// No description provided for @appLockSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Passcode'**
  String get appLockSetupTitle;

  /// No description provided for @appLockSetupEnterFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a new 4-digit passcode'**
  String get appLockSetupEnterFirst;

  /// No description provided for @appLockSetupEnterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Re-enter to confirm'**
  String get appLockSetupEnterConfirm;

  /// No description provided for @appLockSetupMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passcodes do not match. Please try again.'**
  String get appLockSetupMismatch;

  /// No description provided for @appLockBiometricPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometrics'**
  String get appLockBiometricPromptTitle;

  /// No description provided for @appLockBiometricPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Would you like to unlock using Biometrics (Face ID / Touch ID / Fingerprint)?'**
  String get appLockBiometricPromptMessage;

  /// No description provided for @appLockBiometricAuthReason.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics to unlock the app'**
  String get appLockBiometricAuthReason;

  /// No description provided for @appLockEnableBiometricButton.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get appLockEnableBiometricButton;

  /// No description provided for @appLockSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get appLockSkipButton;

  /// No description provided for @appLockEnterPasscodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Passcode'**
  String get appLockEnterPasscodeTitle;

  /// No description provided for @appLockPasscodeIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passcode'**
  String get appLockPasscodeIncorrect;

  /// No description provided for @appLockLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Locked out. Please wait {seconds} seconds.'**
  String appLockLockedOut(int seconds);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map (Google Maps)'**
  String get mapTitle;

  /// No description provided for @mapFetchLocation.
  ///
  /// In en, this message translates to:
  /// **'Move to Current Location'**
  String get mapFetchLocation;

  /// No description provided for @mapPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required.'**
  String get mapPermissionDenied;

  /// No description provided for @mapPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Please allow it in settings.'**
  String get mapPermissionDeniedForever;

  /// No description provided for @mapServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location service (GPS) is disabled on your device.'**
  String get mapServiceDisabled;

  /// No description provided for @mapOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get mapOpenSettings;

  /// No description provided for @mapFetchError.
  ///
  /// In en, this message translates to:
  /// **'Failed to get location'**
  String get mapFetchError;

  /// No description provided for @mapSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search address or landmark'**
  String get mapSearchHint;

  /// No description provided for @mapSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results found for \"{query}\".'**
  String mapSearchEmpty(String query);

  /// No description provided for @mapSearchError.
  ///
  /// In en, this message translates to:
  /// **'Failed to search location'**
  String get mapSearchError;

  /// No description provided for @mapSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get mapSearchClear;

  /// No description provided for @mapSearchSelectCandidateTitle.
  ///
  /// In en, this message translates to:
  /// **'Select search result'**
  String get mapSearchSelectCandidateTitle;

  /// No description provided for @mapSpotDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Spot Details'**
  String get mapSpotDetailTitle;

  /// No description provided for @mapSpotCategoryCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get mapSpotCategoryCafe;

  /// No description provided for @mapSpotCategoryPark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get mapSpotCategoryPark;

  /// No description provided for @mapSpotCategoryRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get mapSpotCategoryRestaurant;

  /// No description provided for @mapSpotCategorySightseeing.
  ///
  /// In en, this message translates to:
  /// **'Sightseeing'**
  String get mapSpotCategorySightseeing;

  /// No description provided for @mapSpotCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get mapSpotCategoryShopping;

  /// No description provided for @mapSpotCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mapSpotCategoryOther;

  /// No description provided for @mapSpotRating.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating}'**
  String mapSpotRating(String rating);

  /// No description provided for @mapSpotStartRoute.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get mapSpotStartRoute;

  /// No description provided for @mapRouteNavigationTitle.
  ///
  /// In en, this message translates to:
  /// **'Route Guidance'**
  String get mapRouteNavigationTitle;

  /// No description provided for @mapRouteDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get mapRouteDistance;

  /// No description provided for @mapRouteDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get mapRouteDuration;

  /// No description provided for @mapRouteMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String mapRouteMinutes(int minutes);

  /// No description provided for @mapRouteKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String mapRouteKm(String km);

  /// No description provided for @mapRouteClose.
  ///
  /// In en, this message translates to:
  /// **'End Guidance'**
  String get mapRouteClose;

  /// No description provided for @mapRouteExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand details'**
  String get mapRouteExpand;

  /// No description provided for @mapRouteCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get mapRouteCollapse;

  /// No description provided for @mapRouteCalculating.
  ///
  /// In en, this message translates to:
  /// **'Searching route...'**
  String get mapRouteCalculating;

  /// No description provided for @mapRouteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to search route'**
  String get mapRouteError;

  /// No description provided for @mapTravelModeDriving.
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get mapTravelModeDriving;

  /// No description provided for @mapTravelModeWalking.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get mapTravelModeWalking;

  /// No description provided for @mapTravelModeBicycling.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get mapTravelModeBicycling;

  /// No description provided for @mapTravelModeTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get mapTravelModeTransit;

  /// No description provided for @mapRouteWalkingWarning.
  ///
  /// In en, this message translates to:
  /// **'Walking directions may lack sidewalks or pedestrian paths. Use caution.'**
  String get mapRouteWalkingWarning;

  /// No description provided for @mapRouteBicyclingWarning.
  ///
  /// In en, this message translates to:
  /// **'Bicycling directions may lack dedicated bike lanes. Follow traffic rules.'**
  String get mapRouteBicyclingWarning;

  /// No description provided for @mapTransitGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Transit Directions'**
  String get mapTransitGuideTitle;

  /// No description provided for @mapTransitGuideApiNotice.
  ///
  /// In en, this message translates to:
  /// **'Due to Google Maps API limitations, transit directions (trains and buses) in Japan cannot be drawn directly within the app.'**
  String get mapTransitGuideApiNotice;

  /// No description provided for @mapTransitGuidePrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to open transit directions in the official Google Maps app for up-to-date schedules and fares?'**
  String get mapTransitGuidePrompt;

  /// No description provided for @mapTransitGuideOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open Google Maps'**
  String get mapTransitGuideOpenMaps;

  /// No description provided for @mapTransitGuideCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mapTransitGuideCancel;

  /// No description provided for @mapTransitGuideError.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Maps'**
  String get mapTransitGuideError;

  /// No description provided for @devLottieTitle.
  ///
  /// In en, this message translates to:
  /// **'Lottie Animation Demo'**
  String get devLottieTitle;

  /// No description provided for @devLottieControlPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get devLottieControlPlay;

  /// No description provided for @devLottieControlPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get devLottieControlPause;

  /// No description provided for @devLottieControlStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get devLottieControlStop;

  /// No description provided for @devLottieControlReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get devLottieControlReverse;

  /// No description provided for @devLottieProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress (Seek): {progress}%'**
  String devLottieProgress(int progress);

  /// No description provided for @devLottieLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop Playback'**
  String get devLottieLoop;

  /// No description provided for @devLottieAssetSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Animation Asset'**
  String get devLottieAssetSelect;

  /// No description provided for @devLottieAssetOnboardingMemo.
  ///
  /// In en, this message translates to:
  /// **'Onboarding 1 (Memo)'**
  String get devLottieAssetOnboardingMemo;

  /// No description provided for @devLottieAssetOnboardingSync.
  ///
  /// In en, this message translates to:
  /// **'Onboarding 2 (Sync)'**
  String get devLottieAssetOnboardingSync;

  /// No description provided for @devLottieAssetOnboardingChat.
  ///
  /// In en, this message translates to:
  /// **'Onboarding 3 (Chat)'**
  String get devLottieAssetOnboardingChat;

  /// No description provided for @devLottieAssetEmptyBox.
  ///
  /// In en, this message translates to:
  /// **'Empty State (Empty Box)'**
  String get devLottieAssetEmptyBox;

  /// No description provided for @devLottieAssetNotFound.
  ///
  /// In en, this message translates to:
  /// **'404 Error (Not Found)'**
  String get devLottieAssetNotFound;

  /// No description provided for @devLottieAssetSuccessCheck.
  ///
  /// In en, this message translates to:
  /// **'Success Check (Success)'**
  String get devLottieAssetSuccessCheck;

  /// No description provided for @devLottieCompleted.
  ///
  /// In en, this message translates to:
  /// **'Animation completed!'**
  String get devLottieCompleted;

  /// No description provided for @devLottieNetworkSection.
  ///
  /// In en, this message translates to:
  /// **'Network Loading Example'**
  String get devLottieNetworkSection;

  /// No description provided for @notificationChannelHighImportanceName.
  ///
  /// In en, this message translates to:
  /// **'High Importance Notifications'**
  String get notificationChannelHighImportanceName;

  /// No description provided for @notificationChannelHighImportanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for important notifications and reminders.'**
  String get notificationChannelHighImportanceDescription;

  /// No description provided for @notificationDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationDefaultTitle;

  /// No description provided for @devNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications & DeepLink Demo'**
  String get devNotificationTitle;

  /// No description provided for @devNotificationTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'FCM Token'**
  String get devNotificationTokenLabel;

  /// No description provided for @devNotificationTokenCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Token'**
  String get devNotificationTokenCopy;

  /// No description provided for @devNotificationTokenCopied.
  ///
  /// In en, this message translates to:
  /// **'FCM Token copied to clipboard'**
  String get devNotificationTokenCopied;

  /// No description provided for @devNotificationPermissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission: {status}'**
  String devNotificationPermissionLabel(String status);

  /// No description provided for @devNotificationRequestPermission.
  ///
  /// In en, this message translates to:
  /// **'Request Permission'**
  String get devNotificationRequestPermission;

  /// No description provided for @devNotificationTestSection.
  ///
  /// In en, this message translates to:
  /// **'Trigger Test Notifications (DeepLink Verification)'**
  String get devNotificationTestSection;

  /// No description provided for @devNotificationTestChatTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Chat Notification Test'**
  String get devNotificationTestChatTitle;

  /// No description provided for @devNotificationTestChatBody.
  ///
  /// In en, this message translates to:
  /// **'You have a new message from AI Assistant. Tap to open chat.'**
  String get devNotificationTestChatBody;

  /// No description provided for @devNotificationTestMemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Memo Detail Notification Test'**
  String get devNotificationTestMemoTitle;

  /// No description provided for @devNotificationTestMemoBody.
  ///
  /// In en, this message translates to:
  /// **'Your memo has been updated. Tap to view details.'**
  String get devNotificationTestMemoBody;

  /// No description provided for @devNotificationTestProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Notification Test'**
  String get devNotificationTestProfileTitle;

  /// No description provided for @devNotificationTestProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile information was updated. Tap to check.'**
  String get devNotificationTestProfileBody;

  /// No description provided for @devNotificationSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get devNotificationSendTest;

  /// No description provided for @devNotificationLatestPayloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest Detected Notification Payload'**
  String get devNotificationLatestPayloadLabel;

  /// No description provided for @devNotificationTokenNotObtained.
  ///
  /// In en, this message translates to:
  /// **'Token not obtained (Real device or simulator)'**
  String get devNotificationTokenNotObtained;

  /// No description provided for @devNotificationStatusAuthorized.
  ///
  /// In en, this message translates to:
  /// **'Authorized'**
  String get devNotificationStatusAuthorized;

  /// No description provided for @devNotificationStatusDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get devNotificationStatusDenied;

  /// No description provided for @devNotificationStatusNotDetermined.
  ///
  /// In en, this message translates to:
  /// **'Not Determined'**
  String get devNotificationStatusNotDetermined;

  /// No description provided for @devNotificationStatusProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get devNotificationStatusProvisional;

  /// No description provided for @notificationBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications to Stay Updated'**
  String get notificationBannerTitle;

  /// No description provided for @notificationBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Receive real-time updates for messages and important announcements.'**
  String get notificationBannerBody;

  /// No description provided for @notificationBannerEnableButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get notificationBannerEnableButton;

  /// No description provided for @notificationBannerSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notificationBannerSettingsButton;

  /// No description provided for @notificationBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get notificationBannerDismiss;

  /// No description provided for @devImageCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Image Cache Demo'**
  String get devImageCacheTitle;

  /// No description provided for @devImageCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'Demonstrates high-performance image loading, shimmer placeholders, error fallbacks, and cache clearance using cached_network_image.'**
  String get devImageCacheDescription;

  /// No description provided for @devImageCacheSectionShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes & Display Variations'**
  String get devImageCacheSectionShapes;

  /// No description provided for @devImageCacheStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Rectangle)'**
  String get devImageCacheStandard;

  /// No description provided for @devImageCacheRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded Corners'**
  String get devImageCacheRounded;

  /// No description provided for @devImageCacheCircle.
  ///
  /// In en, this message translates to:
  /// **'Circular Avatar'**
  String get devImageCacheCircle;

  /// No description provided for @devImageCacheSectionErrors.
  ///
  /// In en, this message translates to:
  /// **'Fallbacks on Error / Unset'**
  String get devImageCacheSectionErrors;

  /// No description provided for @devImageCacheErrorUrl.
  ///
  /// In en, this message translates to:
  /// **'Non-existent URL (404 Error)'**
  String get devImageCacheErrorUrl;

  /// No description provided for @devImageCacheEmptyUrl.
  ///
  /// In en, this message translates to:
  /// **'Unset (null / empty string)'**
  String get devImageCacheEmptyUrl;

  /// No description provided for @devImageCacheSectionOperations.
  ///
  /// In en, this message translates to:
  /// **'Cache Operations'**
  String get devImageCacheSectionOperations;

  /// No description provided for @devImageCacheClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Image Cache'**
  String get devImageCacheClearButton;

  /// No description provided for @devImageCacheClearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Image cache cleared successfully'**
  String get devImageCacheClearSuccess;

  /// No description provided for @devImageCacheClearError.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear cache: {error}'**
  String devImageCacheClearError(String error);

  /// No description provided for @homeQrScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Scanner'**
  String get homeQrScannerTitle;

  /// No description provided for @qrScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Scanner'**
  String get qrScannerTitle;

  /// No description provided for @qrScannerHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get qrScannerHistoryTitle;

  /// No description provided for @qrScannerScanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Align QR code within the frame'**
  String get qrScannerScanPrompt;

  /// No description provided for @qrScannerTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on light'**
  String get qrScannerTorchOn;

  /// No description provided for @qrScannerTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off light'**
  String get qrScannerTorchOff;

  /// No description provided for @qrScannerSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get qrScannerSwitchCamera;

  /// No description provided for @qrScannerPickImage.
  ///
  /// In en, this message translates to:
  /// **'Scan from Image'**
  String get qrScannerPickImage;

  /// No description provided for @qrScannerPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Required'**
  String get qrScannerPermissionDeniedTitle;

  /// No description provided for @qrScannerPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please allow camera access to scan QR codes.'**
  String get qrScannerPermissionDeniedMessage;

  /// No description provided for @qrScannerOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get qrScannerOpenSettings;

  /// No description provided for @qrScannerUnsupportedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Unavailable'**
  String get qrScannerUnsupportedTitle;

  /// No description provided for @qrScannerUnsupportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera is not available on this device or in the simulator. Please test on a real device.'**
  String get qrScannerUnsupportedMessage;

  /// No description provided for @qrScannerResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Result'**
  String get qrScannerResultTitle;

  /// No description provided for @qrScannerOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Open URL'**
  String get qrScannerOpenUrl;

  /// No description provided for @qrScannerCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get qrScannerCopy;

  /// No description provided for @qrScannerCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get qrScannerCopied;

  /// No description provided for @qrScannerRescan.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get qrScannerRescan;

  /// No description provided for @qrScannerInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'No QR code found in the selected image'**
  String get qrScannerInvalidImage;

  /// No description provided for @qrScannerUnsupportedSimulator.
  ///
  /// In en, this message translates to:
  /// **'Analyzing QR codes from images is not supported on the iOS Simulator due to OS limitations. Please test on a real device.'**
  String get qrScannerUnsupportedSimulator;

  /// No description provided for @qrScannerHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scan history yet'**
  String get qrScannerHistoryEmpty;

  /// No description provided for @qrScannerDeleteSingleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this history?'**
  String get qrScannerDeleteSingleConfirm;

  /// No description provided for @qrScannerDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get qrScannerDeleteAll;

  /// No description provided for @qrScannerDeleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all scan history?'**
  String get qrScannerDeleteAllConfirm;

  /// No description provided for @qrScannerDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get qrScannerDeleteSuccess;

  /// No description provided for @qrScannerDeleteAllSuccess.
  ///
  /// In en, this message translates to:
  /// **'All history deleted'**
  String get qrScannerDeleteAllSuccess;

  /// No description provided for @qrScannerFailedToOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Failed to open URL'**
  String get qrScannerFailedToOpenUrl;

  /// No description provided for @qrScannerFailedToProcessImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan image'**
  String get qrScannerFailedToProcessImage;

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'📜 Legal'**
  String get settingsLegalSection;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @legalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load document'**
  String get legalLoadError;

  /// No description provided for @legalOpenUrlFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open link'**
  String get legalOpenUrlFailed;

  /// No description provided for @signUpAgreementPrefix.
  ///
  /// In en, this message translates to:
  /// **'By signing up, you agree to our '**
  String get signUpAgreementPrefix;

  /// No description provided for @signUpAgreementAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get signUpAgreementAnd;

  /// No description provided for @signUpAgreementSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get signUpAgreementSuffix;

  /// No description provided for @offlineBannerOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineBannerOffline;

  /// No description provided for @offlineBannerOnline.
  ///
  /// In en, this message translates to:
  /// **'Connection restored'**
  String get offlineBannerOnline;

  /// No description provided for @validationNotOnlyWhitespace.
  ///
  /// In en, this message translates to:
  /// **'Cannot be only whitespace'**
  String get validationNotOnlyWhitespace;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Must be at least {minLength} characters'**
  String validationPasswordMinLength(int minLength);

  /// No description provided for @devRebuildTitle.
  ///
  /// In en, this message translates to:
  /// **'Rebuild Optimization'**
  String get devRebuildTitle;

  /// No description provided for @devRebuildModeBad.
  ///
  /// In en, this message translates to:
  /// **'Bad Mode (Inefficient)'**
  String get devRebuildModeBad;

  /// No description provided for @devRebuildModeGood.
  ///
  /// In en, this message translates to:
  /// **'Good Mode (Optimized)'**
  String get devRebuildModeGood;

  /// No description provided for @devRebuildModeBadDesc.
  ///
  /// In en, this message translates to:
  /// **'Root watch, no widget extract, no const (cascade rebuilds)'**
  String get devRebuildModeBadDesc;

  /// No description provided for @devRebuildModeGoodDesc.
  ///
  /// In en, this message translates to:
  /// **'select, extracted widgets, const usage (localized rebuilds)'**
  String get devRebuildModeGoodDesc;

  /// No description provided for @devRebuildSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, category, description...'**
  String get devRebuildSearchHint;

  /// No description provided for @devRebuildCountBadge.
  ///
  /// In en, this message translates to:
  /// **'Rebuild: {count}'**
  String devRebuildCountBadge(int count);

  /// No description provided for @devRebuildResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get devRebuildResetButton;

  /// No description provided for @devRebuildEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching items found'**
  String get devRebuildEmpty;

  /// No description provided for @devRebuildItemContainerCategory.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get devRebuildItemContainerCategory;

  /// No description provided for @devRebuildItemContainerDesc.
  ///
  /// In en, this message translates to:
  /// **'A versatile box widget for sizing, padding, and background color.'**
  String get devRebuildItemContainerDesc;

  /// No description provided for @devRebuildItemListViewCategory.
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get devRebuildItemListViewCategory;

  /// No description provided for @devRebuildItemListViewDesc.
  ///
  /// In en, this message translates to:
  /// **'A scrollable list that lazily creates offscreen items to save memory.'**
  String get devRebuildItemListViewDesc;

  /// No description provided for @devRebuildItemAnimatedContainerCategory.
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get devRebuildItemAnimatedContainerCategory;

  /// No description provided for @devRebuildItemAnimatedContainerDesc.
  ///
  /// In en, this message translates to:
  /// **'A widget that automatically animates smoothly when its properties change.'**
  String get devRebuildItemAnimatedContainerDesc;

  /// No description provided for @devRebuildItemTextFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get devRebuildItemTextFieldCategory;

  /// No description provided for @devRebuildItemTextFieldDesc.
  ///
  /// In en, this message translates to:
  /// **'A field widget allowing users to enter and edit text.'**
  String get devRebuildItemTextFieldDesc;

  /// No description provided for @devRebuildItemElevatedButtonCategory.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get devRebuildItemElevatedButtonCategory;

  /// No description provided for @devRebuildItemElevatedButtonDesc.
  ///
  /// In en, this message translates to:
  /// **'A Material button with elevation shadow and tap ripple effect.'**
  String get devRebuildItemElevatedButtonDesc;

  /// No description provided for @devRebuildItemSwitchCategory.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get devRebuildItemSwitchCategory;

  /// No description provided for @devRebuildItemSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'A toggle switch to intuitively turn settings or flags ON and OFF.'**
  String get devRebuildItemSwitchDesc;

  /// No description provided for @devRebuildItemShimmerCategory.
  ///
  /// In en, this message translates to:
  /// **'Visual Effect'**
  String get devRebuildItemShimmerCategory;

  /// No description provided for @devRebuildItemShimmerDesc.
  ///
  /// In en, this message translates to:
  /// **'Displays a shimmering skeleton during loading to improve perceived speed.'**
  String get devRebuildItemShimmerDesc;

  /// No description provided for @devRebuildItemCustomPaintCategory.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get devRebuildItemCustomPaintCategory;

  /// No description provided for @devRebuildItemCustomPaintDesc.
  ///
  /// In en, this message translates to:
  /// **'A widget that provides a canvas on which to draw custom graphics.'**
  String get devRebuildItemCustomPaintDesc;

  /// No description provided for @devRebuildItemStackCategory.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get devRebuildItemStackCategory;

  /// No description provided for @devRebuildItemStackDesc.
  ///
  /// In en, this message translates to:
  /// **'A layout that overlays multiple children on top of each other.'**
  String get devRebuildItemStackDesc;

  /// No description provided for @devRebuildItemHeroCategory.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get devRebuildItemHeroCategory;

  /// No description provided for @devRebuildItemHeroDesc.
  ///
  /// In en, this message translates to:
  /// **'An animation where an element appears to fly between two screens.'**
  String get devRebuildItemHeroDesc;

  /// No description provided for @homeShareTitle.
  ///
  /// In en, this message translates to:
  /// **'SNS Share'**
  String get homeShareTitle;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'SNS Share'**
  String get shareTitle;

  /// No description provided for @shareTextSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Text & URL Share (OS Standard)'**
  String get shareTextSectionTitle;

  /// No description provided for @shareTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Share Text'**
  String get shareTextLabel;

  /// No description provided for @shareUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Share URL (Optional)'**
  String get shareUrlLabel;

  /// No description provided for @shareSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject (Optional)'**
  String get shareSubjectLabel;

  /// No description provided for @shareExecuteButton.
  ///
  /// In en, this message translates to:
  /// **'Open Share Sheet'**
  String get shareExecuteButton;

  /// No description provided for @shareImageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Image Share (OS Standard)'**
  String get shareImageSectionTitle;

  /// No description provided for @sharePickImageButton.
  ///
  /// In en, this message translates to:
  /// **'Select Image from Gallery'**
  String get sharePickImageButton;

  /// No description provided for @shareSampleImageButton.
  ///
  /// In en, this message translates to:
  /// **'Share Sample Image'**
  String get shareSampleImageButton;

  /// No description provided for @shareSelectedImage.
  ///
  /// In en, this message translates to:
  /// **'Selected: {fileName}'**
  String shareSelectedImage(String fileName);

  /// No description provided for @shareClearImage.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get shareClearImage;

  /// No description provided for @shareDirectSnsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct Share to SNS'**
  String get shareDirectSnsSectionTitle;

  /// No description provided for @shareToXButton.
  ///
  /// In en, this message translates to:
  /// **'Post on X (Twitter)'**
  String get shareToXButton;

  /// No description provided for @shareToLineButton.
  ///
  /// In en, this message translates to:
  /// **'Send via LINE'**
  String get shareToLineButton;

  /// No description provided for @shareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sharing completed successfully'**
  String get shareSuccess;

  /// No description provided for @shareDismissed.
  ///
  /// In en, this message translates to:
  /// **'Sharing was cancelled'**
  String get shareDismissed;

  /// No description provided for @shareUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Share feature is unavailable'**
  String get shareUnavailable;

  /// No description provided for @shareDirectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Opened {snsName}'**
  String shareDirectSuccess(String snsName);

  /// No description provided for @shareDirectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open {snsName}'**
  String shareDirectFailed(String snsName);

  /// No description provided for @shareDefaultText.
  ///
  /// In en, this message translates to:
  /// **'Sharing from Flutter Sample App! #Flutter'**
  String get shareDefaultText;

  /// No description provided for @uiEffectsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive Lottie Button (Practice)'**
  String get uiEffectsSectionTitle;

  /// No description provided for @uiEffectsSectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Tapping the button spins loading and pops a checkmark animation upon completion.'**
  String get uiEffectsSectionDesc;

  /// No description provided for @uiEffectsSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Data'**
  String get uiEffectsSubmitButton;

  /// No description provided for @uiEffectsRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get uiEffectsRetryButton;

  /// No description provided for @uiEffectsResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset Status'**
  String get uiEffectsResetButton;

  /// No description provided for @uiEffectsSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data submission completed!'**
  String get uiEffectsSubmitSuccess;

  /// No description provided for @accountDeletionButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get accountDeletionButton;

  /// No description provided for @accountDeletionStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get accountDeletionStep1Title;

  /// No description provided for @accountDeletionStep1Description.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account will permanently remove the following data and cannot be undone.'**
  String get accountDeletionStep1Description;

  /// No description provided for @accountDeletionItemAccount.
  ///
  /// In en, this message translates to:
  /// **'• Account and sign-in credentials'**
  String get accountDeletionItemAccount;

  /// No description provided for @accountDeletionItemProfile.
  ///
  /// In en, this message translates to:
  /// **'• Profile details and avatar image'**
  String get accountDeletionItemProfile;

  /// No description provided for @accountDeletionItemMemos.
  ///
  /// In en, this message translates to:
  /// **'• All cloud and local memos'**
  String get accountDeletionItemMemos;

  /// No description provided for @accountDeletionItemHistory.
  ///
  /// In en, this message translates to:
  /// **'• QR scan history, cache, and app lock settings'**
  String get accountDeletionItemHistory;

  /// No description provided for @accountDeletionStep1Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get accountDeletionStep1Continue;

  /// No description provided for @accountDeletionStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Final Confirmation'**
  String get accountDeletionStep2Title;

  /// No description provided for @accountDeletionStep2Description.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?\nThis action cannot be reversed and all associated data will be permanently deleted.'**
  String get accountDeletionStep2Description;

  /// No description provided for @accountDeletionStep2Confirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently Delete Account'**
  String get accountDeletionStep2Confirm;

  /// No description provided for @accountDeletionProcessing.
  ///
  /// In en, this message translates to:
  /// **'Deleting account and data...'**
  String get accountDeletionProcessing;

  /// No description provided for @accountDeletionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeletionCompleted;

  /// No description provided for @reauthDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Identity'**
  String get reauthDialogTitle;

  /// No description provided for @reauthDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'For your security, please verify your identity before deleting your account.'**
  String get reauthDialogDescription;

  /// No description provided for @reauthTargetEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Account: {email}'**
  String reauthTargetEmailLabel(String email);

  /// No description provided for @reauthPasswordTab.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get reauthPasswordTab;

  /// No description provided for @reauthGoogleTab.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get reauthGoogleTab;

  /// No description provided for @reauthPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Verify and Continue'**
  String get reauthPasswordSubmit;

  /// No description provided for @reauthGoogleSubmit.
  ///
  /// In en, this message translates to:
  /// **'Re-authenticate with Google'**
  String get reauthGoogleSubmit;

  /// No description provided for @reauthUnavailableProvider.
  ///
  /// In en, this message translates to:
  /// **'No supported re-authentication method was found. Please sign out, sign in again, and try again.'**
  String get reauthUnavailableProvider;

  /// No description provided for @memoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Memo'**
  String get memoEdit;

  /// No description provided for @memoViewList.
  ///
  /// In en, this message translates to:
  /// **'List View'**
  String get memoViewList;

  /// No description provided for @memoViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar View'**
  String get memoViewCalendar;

  /// No description provided for @memoCalendarFormatMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get memoCalendarFormatMonth;

  /// No description provided for @memoCalendarFormatTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'2 Weeks'**
  String get memoCalendarFormatTwoWeeks;

  /// No description provided for @memoCalendarFormatWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get memoCalendarFormatWeek;

  /// No description provided for @memoCalendarSelectedDateCount.
  ///
  /// In en, this message translates to:
  /// **'{count} memo(s)'**
  String memoCalendarSelectedDateCount(int count);

  /// No description provided for @memoCalendarDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memos for this date.'**
  String get memoCalendarDayEmpty;

  /// No description provided for @memoReminderSection.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get memoReminderSection;

  /// No description provided for @memoReminderEnable.
  ///
  /// In en, this message translates to:
  /// **'Notify at scheduled time'**
  String get memoReminderEnable;

  /// No description provided for @memoReminderDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get memoReminderDateLabel;

  /// No description provided for @memoReminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get memoReminderTimeLabel;

  /// No description provided for @memoReminderClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get memoReminderClear;

  /// No description provided for @memoReminderPastError.
  ///
  /// In en, this message translates to:
  /// **'Please select a future date and time.'**
  String get memoReminderPastError;

  /// No description provided for @memoReminderExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get memoReminderExpired;

  /// No description provided for @memoReminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is required to schedule reminders.'**
  String get memoReminderPermissionDenied;

  /// No description provided for @memoReminderOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get memoReminderOpenSettings;

  /// No description provided for @memoNotFound.
  ///
  /// In en, this message translates to:
  /// **'The specified memo could not be found.'**
  String get memoNotFound;

  /// No description provided for @devNotificationScheduleTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Test (10s later)'**
  String get devNotificationScheduleTestTitle;

  /// No description provided for @devNotificationScheduleTestBody.
  ///
  /// In en, this message translates to:
  /// **'Scheduled local notification. Tap to open memos.'**
  String get devNotificationScheduleTestBody;

  /// No description provided for @devNotificationScheduleReserved.
  ///
  /// In en, this message translates to:
  /// **'Scheduled a test notification for 10 seconds later.'**
  String get devNotificationScheduleReserved;

  /// No description provided for @devNotificationPendingSection.
  ///
  /// In en, this message translates to:
  /// **'Pending Scheduled Notifications'**
  String get devNotificationPendingSection;

  /// No description provided for @devNotificationPendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending scheduled notifications.'**
  String get devNotificationPendingEmpty;

  /// No description provided for @devNotificationPendingId.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String devNotificationPendingId(int id);

  /// No description provided for @devNotificationRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get devNotificationRefresh;

  /// No description provided for @devNotificationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get devNotificationCancel;

  /// No description provided for @devNotificationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled the scheduled notification.'**
  String get devNotificationCancelled;

  /// No description provided for @homePdfExportTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF & CSV Report Export'**
  String get homePdfExportTitle;

  /// No description provided for @memoExportReport.
  ///
  /// In en, this message translates to:
  /// **'Export Report'**
  String get memoExportReport;

  /// No description provided for @salesChartExportReport.
  ///
  /// In en, this message translates to:
  /// **'Export Report'**
  String get salesChartExportReport;

  /// No description provided for @pdfExportTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF & CSV Export'**
  String get pdfExportTitle;

  /// No description provided for @pdfExportSourceMemos.
  ///
  /// In en, this message translates to:
  /// **'Memos'**
  String get pdfExportSourceMemos;

  /// No description provided for @pdfExportSourceSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get pdfExportSourceSales;

  /// No description provided for @pdfExportMemoFilterApplied.
  ///
  /// In en, this message translates to:
  /// **'Filtered'**
  String get pdfExportMemoFilterApplied;

  /// No description provided for @pdfExportMemoAllScope.
  ///
  /// In en, this message translates to:
  /// **'All Memos'**
  String get pdfExportMemoAllScope;

  /// No description provided for @pdfExportMemoAllToggle.
  ///
  /// In en, this message translates to:
  /// **'Include all memos'**
  String get pdfExportMemoAllToggle;

  /// No description provided for @pdfExportCsvBomLabel.
  ///
  /// In en, this message translates to:
  /// **'UTF-8 with BOM (for Excel)'**
  String get pdfExportCsvBomLabel;

  /// No description provided for @pdfExportCsvBomDescription.
  ///
  /// In en, this message translates to:
  /// **'Prevents garbled Japanese text when opening CSV in Excel'**
  String get pdfExportCsvBomDescription;

  /// No description provided for @pdfExportPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} page(s)'**
  String pdfExportPageCount(int count);

  /// No description provided for @pdfExportGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF preview...'**
  String get pdfExportGenerating;

  /// No description provided for @pdfExportPinchHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom, drag to scroll'**
  String get pdfExportPinchHint;

  /// No description provided for @pdfExportEmptyPreview.
  ///
  /// In en, this message translates to:
  /// **'No pages to preview.'**
  String get pdfExportEmptyPreview;

  /// No description provided for @pdfExportGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate PDF preview.'**
  String get pdfExportGenerateFailed;

  /// No description provided for @pdfExportPrintButton.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get pdfExportPrintButton;

  /// No description provided for @pdfExportSharePdfButton.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get pdfExportSharePdfButton;

  /// No description provided for @pdfExportShareCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Share CSV'**
  String get pdfExportShareCsvButton;

  /// No description provided for @pdfExportPrintCompleted.
  ///
  /// In en, this message translates to:
  /// **'Print dialog completed.'**
  String get pdfExportPrintCompleted;

  /// No description provided for @pdfExportPrintCancelled.
  ///
  /// In en, this message translates to:
  /// **'Printing was cancelled.'**
  String get pdfExportPrintCancelled;

  /// No description provided for @pdfExportMemoReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Memos Report'**
  String get pdfExportMemoReportTitle;

  /// No description provided for @pdfExportSalesReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Summary Report'**
  String get pdfExportSalesReportTitle;

  /// No description provided for @pdfExportGeneratedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated'**
  String get pdfExportGeneratedAtLabel;

  /// No description provided for @pdfExportScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get pdfExportScopeLabel;

  /// No description provided for @pdfExportPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get pdfExportPeriodLabel;

  /// No description provided for @pdfExportTotalCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pdfExportTotalCountLabel;

  /// No description provided for @pdfExportUnsyncedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Unsynced'**
  String get pdfExportUnsyncedCountLabel;

  /// No description provided for @pdfExportReminderCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get pdfExportReminderCountLabel;

  /// No description provided for @pdfExportCategorySummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get pdfExportCategorySummaryLabel;

  /// No description provided for @pdfExportMaxSalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak Day'**
  String get pdfExportMaxSalesLabel;

  /// No description provided for @pdfExportEmptyMemoReport.
  ///
  /// In en, this message translates to:
  /// **'No memos match the current export scope.'**
  String get pdfExportEmptyMemoReport;

  /// No description provided for @pdfExportEmptySalesReport.
  ///
  /// In en, this message translates to:
  /// **'No sales data available.'**
  String get pdfExportEmptySalesReport;

  /// No description provided for @pdfExportPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pdfExportPageLabel;

  /// No description provided for @pdfExportColumnNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get pdfExportColumnNo;

  /// No description provided for @pdfExportColumnTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get pdfExportColumnTitle;

  /// No description provided for @pdfExportColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get pdfExportColumnCategory;

  /// No description provided for @pdfExportColumnContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get pdfExportColumnContent;

  /// No description provided for @pdfExportColumnUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get pdfExportColumnUpdatedAt;

  /// No description provided for @pdfExportColumnReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get pdfExportColumnReminder;

  /// No description provided for @pdfExportColumnSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get pdfExportColumnSyncStatus;

  /// No description provided for @pdfExportColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pdfExportColumnDate;

  /// No description provided for @pdfExportColumnAmount.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get pdfExportColumnAmount;

  /// No description provided for @pdfExportColumnDiffFromAverage.
  ///
  /// In en, this message translates to:
  /// **'vs Avg'**
  String get pdfExportColumnDiffFromAverage;

  /// No description provided for @pdfExportCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get pdfExportCategoryNone;

  /// No description provided for @pdfExportReminderNone.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get pdfExportReminderNone;

  /// No description provided for @pdfExportFormattedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String pdfExportFormattedCount(int count);

  /// No description provided for @memoAiScanButton.
  ///
  /// In en, this message translates to:
  /// **'Auto-fill from Photo with AI'**
  String get memoAiScanButton;

  /// No description provided for @memoAiScanRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan another photo'**
  String get memoAiScanRescan;

  /// No description provided for @memoAiScanOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'AI scan is unavailable while offline.'**
  String get memoAiScanOfflineHint;

  /// No description provided for @memoAiScanAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing image and extracting fields...'**
  String get memoAiScanAnalyzing;

  /// No description provided for @memoAiScanPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Extracted Result (Review & edit)'**
  String get memoAiScanPreviewTitle;

  /// No description provided for @memoAiScanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Analyze this image (receipt, business card, handwritten note, or document) and extract structured data according to the provided JSON schema. Write title, summary, and tags in natural English. Choose category from work, personal, or idea, and include document type keywords (such as receipt or business card) in tags. Use null for amount or date if not clearly readable.'**
  String get memoAiScanPrompt;

  /// No description provided for @memoAiScanFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount: {amount}'**
  String memoAiScanFieldAmount(String amount);

  /// No description provided for @memoAiScanFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String memoAiScanFieldDate(String date);

  /// No description provided for @memoAiScanFieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags: {tags}'**
  String memoAiScanFieldTags(String tags);

  /// No description provided for @memoAiScanConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply to existing input?'**
  String get memoAiScanConfirmTitle;

  /// No description provided for @memoAiScanConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to overwrite your current title and content with the extracted result or append it to the end.'**
  String get memoAiScanConfirmMessage;

  /// No description provided for @memoAiScanOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get memoAiScanOverwrite;

  /// No description provided for @memoAiScanAppend.
  ///
  /// In en, this message translates to:
  /// **'Append'**
  String get memoAiScanAppend;

  /// No description provided for @memoAiScanErrorUnsupportedImage.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format. Please select a PNG, JPEG, or WebP image.'**
  String get memoAiScanErrorUnsupportedImage;

  /// No description provided for @memoAiScanErrorParse.
  ///
  /// In en, this message translates to:
  /// **'Could not read the extracted result. Please try again with another photo.'**
  String get memoAiScanErrorParse;

  /// No description provided for @memoAiScanErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No information could be extracted from the image. Please try a clearer photo.'**
  String get memoAiScanErrorEmpty;

  /// No description provided for @memoAiScanErrorPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera or photo library permission was denied.'**
  String get memoAiScanErrorPermission;

  /// No description provided for @memoAiScanErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred during AI analysis. Please try again later.'**
  String get memoAiScanErrorGeneric;

  /// No description provided for @subscriptionSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionSectionTitle;

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan & Pro Upgrade'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionBadgeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get subscriptionBadgeFree;

  /// No description provided for @subscriptionBadgePro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get subscriptionBadgePro;

  /// No description provided for @subscriptionBadgeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subscriptionBadgeExpired;

  /// No description provided for @subscriptionBadgeLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get subscriptionBadgeLoading;

  /// No description provided for @subscriptionMockBanner.
  ///
  /// In en, this message translates to:
  /// **'Simulation mode (no real charges will be made)'**
  String get subscriptionMockBanner;

  /// No description provided for @subscriptionUnconfiguredBanner.
  ///
  /// In en, this message translates to:
  /// **'Billing engine is not connected yet (coming soon)'**
  String get subscriptionUnconfiguredBanner;

  /// No description provided for @subscriptionHeroFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Get more with Pro'**
  String get subscriptionHeroFreeTitle;

  /// No description provided for @subscriptionHeroFreeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a monthly or annual plan that you can manage or cancel anytime.'**
  String get subscriptionHeroFreeSubtitle;

  /// No description provided for @subscriptionHeroProTitle.
  ///
  /// In en, this message translates to:
  /// **'You are on the Pro plan'**
  String get subscriptionHeroProTitle;

  /// No description provided for @subscriptionHeroProSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All Pro benefits are currently unlocked.'**
  String get subscriptionHeroProSubtitle;

  /// No description provided for @subscriptionHeroExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Pro plan has expired'**
  String get subscriptionHeroExpiredTitle;

  /// No description provided for @subscriptionHeroExpiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade again or restore your previous purchase.'**
  String get subscriptionHeroExpiredSubtitle;

  /// No description provided for @subscriptionBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro Benefits'**
  String get subscriptionBenefitsTitle;

  /// No description provided for @subscriptionBenefitAiLimit.
  ///
  /// In en, this message translates to:
  /// **'Expanded limits for AI chat and auto-fill'**
  String get subscriptionBenefitAiLimit;

  /// No description provided for @subscriptionBenefitPdfExport.
  ///
  /// In en, this message translates to:
  /// **'Unlock advanced report export templates'**
  String get subscriptionBenefitPdfExport;

  /// No description provided for @subscriptionBenefitThemes.
  ///
  /// In en, this message translates to:
  /// **'Additional custom themes and visual polish'**
  String get subscriptionBenefitThemes;

  /// No description provided for @subscriptionBenefitPrioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Early access to upcoming features'**
  String get subscriptionBenefitPrioritySupport;

  /// No description provided for @subscriptionSelectPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get subscriptionSelectPlanTitle;

  /// No description provided for @subscriptionPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Pro Monthly'**
  String get subscriptionPlanMonthly;

  /// No description provided for @subscriptionPlanYearly.
  ///
  /// In en, this message translates to:
  /// **'Pro Yearly'**
  String get subscriptionPlanYearly;

  /// No description provided for @subscriptionPriceMonthly.
  ///
  /// In en, this message translates to:
  /// **'\$4.99'**
  String get subscriptionPriceMonthly;

  /// No description provided for @subscriptionPriceYearly.
  ///
  /// In en, this message translates to:
  /// **'\$39.99'**
  String get subscriptionPriceYearly;

  /// No description provided for @subscriptionPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get subscriptionPeriodMonthly;

  /// No description provided for @subscriptionPeriodYearly.
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get subscriptionPeriodYearly;

  /// No description provided for @subscriptionYearlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Save 33%'**
  String get subscriptionYearlyBadge;

  /// No description provided for @subscriptionYearlyMonthlyEquivalent.
  ///
  /// In en, this message translates to:
  /// **'~\$3.33/month (Save \$19.89/year)'**
  String get subscriptionYearlyMonthlyEquivalent;

  /// No description provided for @subscriptionUpgradeButton.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get subscriptionUpgradeButton;

  /// No description provided for @subscriptionRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get subscriptionRestoreButton;

  /// No description provided for @subscriptionManageButton.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get subscriptionManageButton;

  /// No description provided for @subscriptionManageMockNotice.
  ///
  /// In en, this message translates to:
  /// **'OS store subscription management is simulated in mock mode.'**
  String get subscriptionManageMockNotice;

  /// No description provided for @subscriptionCurrentPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get subscriptionCurrentPlanLabel;

  /// No description provided for @subscriptionExpiresAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires / Renews'**
  String get subscriptionExpiresAtLabel;

  /// No description provided for @subscriptionAutoRenewLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-Renewal'**
  String get subscriptionAutoRenewLabel;

  /// No description provided for @subscriptionAutoRenewOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get subscriptionAutoRenewOn;

  /// No description provided for @subscriptionAutoRenewOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get subscriptionAutoRenewOff;

  /// No description provided for @subscriptionAutoRenewNotice.
  ///
  /// In en, this message translates to:
  /// **'Payment is charged to your store account at confirmation. Subscriptions automatically renew unless cancelled at least 24 hours before the end of the current period. You can manage or cancel anytime in your store account settings.'**
  String get subscriptionAutoRenewNotice;

  /// No description provided for @subscriptionPurchaseSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade complete!'**
  String get subscriptionPurchaseSuccessTitle;

  /// No description provided for @subscriptionPurchaseSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'{plan} is now active.'**
  String subscriptionPurchaseSuccessBody(String plan);

  /// No description provided for @subscriptionPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pro plan is now active'**
  String get subscriptionPurchaseSuccess;

  /// No description provided for @subscriptionPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase was cancelled'**
  String get subscriptionPurchaseCancelled;

  /// No description provided for @subscriptionPurchaseExpiredNotice.
  ///
  /// In en, this message translates to:
  /// **'Recorded as an expired mock receipt'**
  String get subscriptionPurchaseExpiredNotice;

  /// No description provided for @subscriptionRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored successfully'**
  String get subscriptionRestoreSuccess;

  /// No description provided for @subscriptionRestoreExpired.
  ///
  /// In en, this message translates to:
  /// **'Purchase history found, but the plan has expired'**
  String get subscriptionRestoreExpired;

  /// No description provided for @subscriptionRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No purchases found to restore'**
  String get subscriptionRestoreEmpty;

  /// No description provided for @subscriptionErrorPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Please try again later.'**
  String get subscriptionErrorPaymentFailed;

  /// No description provided for @subscriptionErrorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Billing is not configured in this environment yet.'**
  String get subscriptionErrorNotConfigured;

  /// No description provided for @subscriptionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subscription information'**
  String get subscriptionLoadError;

  /// No description provided for @proGateDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro feature'**
  String get proGateDefaultTitle;

  /// No description provided for @proGateDefaultDescription.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro to immediately unlock this demo content.'**
  String get proGateDefaultDescription;

  /// No description provided for @proGateUpgradeButton.
  ///
  /// In en, this message translates to:
  /// **'View Pro Plans'**
  String get proGateUpgradeButton;

  /// No description provided for @proGateDemoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro Feature Gate Demo'**
  String get proGateDemoSectionTitle;

  /// No description provided for @proGateDemoUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro demo content is unlocked'**
  String get proGateDemoUnlockedTitle;

  /// No description provided for @proGateDemoUnlockedDescription.
  ///
  /// In en, this message translates to:
  /// **'Visible because the entitlement check (isProProvider) is true.'**
  String get proGateDemoUnlockedDescription;

  /// No description provided for @devSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription DevTools'**
  String get devSubscriptionTitle;

  /// No description provided for @devSubscriptionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Entitlement'**
  String get devSubscriptionStatusTitle;

  /// No description provided for @devSubscriptionUserIdLabel.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get devSubscriptionUserIdLabel;

  /// No description provided for @devSubscriptionStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get devSubscriptionStatusLabel;

  /// No description provided for @devSubscriptionEngineLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing Engine'**
  String get devSubscriptionEngineLabel;

  /// No description provided for @devSubscriptionMockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mock billing controls are unavailable in this environment or while signed out.'**
  String get devSubscriptionMockUnavailable;

  /// No description provided for @devSubscriptionPurchaseScenarioTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Simulation Scenario'**
  String get devSubscriptionPurchaseScenarioTitle;

  /// No description provided for @devSubscriptionRestoreScenarioTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Simulation Scenario'**
  String get devSubscriptionRestoreScenarioTitle;

  /// No description provided for @devSubscriptionScenarioSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get devSubscriptionScenarioSuccess;

  /// No description provided for @devSubscriptionScenarioCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get devSubscriptionScenarioCancel;

  /// No description provided for @devSubscriptionScenarioPaymentError.
  ///
  /// In en, this message translates to:
  /// **'Payment Error'**
  String get devSubscriptionScenarioPaymentError;

  /// No description provided for @devSubscriptionScenarioExpired.
  ///
  /// In en, this message translates to:
  /// **'Expire Immediately'**
  String get devSubscriptionScenarioExpired;

  /// No description provided for @devSubscriptionRestoreFollowPersisted.
  ///
  /// In en, this message translates to:
  /// **'Use Saved Receipt'**
  String get devSubscriptionRestoreFollowPersisted;

  /// No description provided for @devSubscriptionRestoreActiveMonthly.
  ///
  /// In en, this message translates to:
  /// **'Active (Monthly)'**
  String get devSubscriptionRestoreActiveMonthly;

  /// No description provided for @devSubscriptionRestoreActiveYearly.
  ///
  /// In en, this message translates to:
  /// **'Active (Yearly)'**
  String get devSubscriptionRestoreActiveYearly;

  /// No description provided for @devSubscriptionRestoreExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get devSubscriptionRestoreExpired;

  /// No description provided for @devSubscriptionRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No History'**
  String get devSubscriptionRestoreEmpty;

  /// No description provided for @devSubscriptionRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Restore Error'**
  String get devSubscriptionRestoreError;

  /// No description provided for @devSubscriptionQuickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick State Overrides'**
  String get devSubscriptionQuickActionsTitle;

  /// No description provided for @devSubscriptionGrantMonthly.
  ///
  /// In en, this message translates to:
  /// **'Grant Monthly Pro'**
  String get devSubscriptionGrantMonthly;

  /// No description provided for @devSubscriptionGrantYearly.
  ///
  /// In en, this message translates to:
  /// **'Grant Yearly Pro'**
  String get devSubscriptionGrantYearly;

  /// No description provided for @devSubscriptionExpireNow.
  ///
  /// In en, this message translates to:
  /// **'Expire Now'**
  String get devSubscriptionExpireNow;

  /// No description provided for @devSubscriptionResetFree.
  ///
  /// In en, this message translates to:
  /// **'Reset to Free'**
  String get devSubscriptionResetFree;

  /// No description provided for @devSubscriptionStateUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mock entitlement updated'**
  String get devSubscriptionStateUpdated;

  /// No description provided for @devSubscriptionOpenPaywall.
  ///
  /// In en, this message translates to:
  /// **'Open Paywall Screen'**
  String get devSubscriptionOpenPaywall;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
