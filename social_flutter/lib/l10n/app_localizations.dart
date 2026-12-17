import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_zh.dart';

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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('zh'),
  ];

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navItineraries.
  ///
  /// In en, this message translates to:
  /// **'Itineraries'**
  String get navItineraries;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @saveItineraryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save itinerary'**
  String get saveItineraryTooltip;

  /// No description provided for @unsaveItineraryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveItineraryTooltip;

  /// No description provided for @savedItinerariesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedItinerariesTitle;

  /// No description provided for @noSavedItinerariesYet.
  ///
  /// In en, this message translates to:
  /// **'No saved itineraries yet. Tap the bookmark on any itinerary to keep it here.'**
  String get noSavedItinerariesYet;

  /// No description provided for @searchSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Search saved…'**
  String get searchSavedHint;

  /// No description provided for @savedSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No saved itineraries match your search.'**
  String get savedSearchNoResults;

  /// No description provided for @feedTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get feedTitle;

  /// No description provided for @feedTabTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get feedTabTop;

  /// No description provided for @feedTabRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get feedTabRecent;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No public itineraries yet. Check back soon!'**
  String get feedEmpty;

  /// No description provided for @feedTopEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough rated trips yet — check Recent.'**
  String get feedTopEmpty;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re Offline! Some features may be unavailable.'**
  String get offlineBanner;

  /// No description provided for @offlineActionTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineActionTitle;

  /// No description provided for @offlineActionMessage.
  ///
  /// In en, this message translates to:
  /// **'Changes can\'t be made without an internet connection. Reconnect and try again.'**
  String get offlineActionMessage;

  /// No description provided for @downloadBanner.
  ///
  /// In en, this message translates to:
  /// **'For a better experience, download the Ntripi app.'**
  String get downloadBanner;

  /// No description provided for @downloadBannerButton.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadBannerButton;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your journey'**
  String get loginSubtitle;

  /// Above the sign-in and sign-up forms while a shared trip link waits for the sign-in (ParkedLinkNotice).
  ///
  /// In en, this message translates to:
  /// **'Sign in or create a free account to open the trip you were sent.'**
  String get signInToOpenTrip;

  /// Above the sign-in and sign-up forms while a shared profile link waits for the sign-in (ParkedLinkNotice).
  ///
  /// In en, this message translates to:
  /// **'Sign in or create a free account to open the profile you were sent.'**
  String get signInToOpenProfile;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email you registered with, or your @username handle.'**
  String get loginEmailHelp;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com or @username'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Your account password. Tap the eye icon to show or hide it.'**
  String get loginPasswordHelp;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginSignIn;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get loginNoAccount;

  /// No description provided for @loginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get loginSignUp;

  /// No description provided for @loginOrWithEmail.
  ///
  /// In en, this message translates to:
  /// **'or sign in with email'**
  String get loginOrWithEmail;

  /// No description provided for @loginContinueWithProvider.
  ///
  /// In en, this message translates to:
  /// **'Continue with {provider}'**
  String loginContinueWithProvider(String provider);

  /// Login screen, beside the Google button: this device cannot run Google sign-in (Android: Google Play services missing, turned off or too old; iOS: a keychain or device-management error). An account created with Google has no password, so the message also names the web app, where Google sign-in works in a browser. {address} is the web app's host and path, written as text.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available on this device. Sign in with your email and password, or with Google in a browser at {address}.'**
  String googleSignInUnavailableLogin(String address);

  /// Verify-email banner snackbar: this device cannot run Google sign-in. The banner's 'Resend verification email' is the other way to verify.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available on this device. Use the verification email instead.'**
  String get googleSignInUnavailableVerify;

  /// Delete-account screen, account with a password: this device cannot run Google sign-in, so the password confirms the deletion instead.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available on this device. Use your password instead.'**
  String get googleSignInUnavailableUsePassword;

  /// Delete-account screen, account without a password: this device cannot run Google sign-in. The web deletion page (it emails a link) still works. {address} is that page's host and path, written as text.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available on this device. You can still delete your account in a browser, at {address}.'**
  String googleSignInUnavailableDeleteInBrowser(String address);

  /// Login, verify-email banner and delete-account screen: Google sign-in was cut off by a network error (Android Play services status 7 or 20).
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was interrupted. Check your connection and try again.'**
  String get googleSignInInterrupted;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join thousands of explorers sharing routes'**
  String get registerSubtitle;

  /// No description provided for @registerDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get registerDisplayName;

  /// No description provided for @registerDisplayNameHelp.
  ///
  /// In en, this message translates to:
  /// **'How your name appears to others. Up to 50 characters, any language and emoji. Falls back to @username if blank.'**
  String get registerDisplayNameHelp;

  /// No description provided for @registerDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get registerDisplayNameHint;

  /// No description provided for @registerUsername.
  ///
  /// In en, this message translates to:
  /// **'Username *'**
  String get registerUsername;

  /// No description provided for @registerUsernameHelp.
  ///
  /// In en, this message translates to:
  /// **'Your unique @handle. Lowercase letters, digits, and underscores only. This cannot be changed later.'**
  String get registerUsernameHelp;

  /// No description provided for @registerUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'yourhandle'**
  String get registerUsernameHint;

  /// No description provided for @registerDob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth *'**
  String get registerDob;

  /// No description provided for @registerDobHelp.
  ///
  /// In en, this message translates to:
  /// **'Ntripi is for people aged 16 and over. We ask once, we never show it on your profile, and other users never see it.'**
  String get registerDobHelp;

  /// No description provided for @registerDobHint.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get registerDobHint;

  /// No description provided for @registerDobRequired.
  ///
  /// In en, this message translates to:
  /// **'Your date of birth is required.'**
  String get registerDobRequired;

  /// No description provided for @registerDobTooYoung.
  ///
  /// In en, this message translates to:
  /// **'You must be at least {age} to use Ntripi.'**
  String registerDobTooYoung(int age);

  /// No description provided for @dobPickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get dobPickerHelp;

  /// No description provided for @dobFromGoogle.
  ///
  /// In en, this message translates to:
  /// **'Taken from your Google account'**
  String get dobFromGoogle;

  /// No description provided for @googleConsentDobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get googleConsentDobLabel;

  /// No description provided for @acceptTermsDobPrompt.
  ///
  /// In en, this message translates to:
  /// **'We also need your date of birth. Ntripi is for people aged 16 and over.'**
  String get acceptTermsDobPrompt;

  /// No description provided for @errorUnderage.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 16 to use Ntripi.'**
  String get errorUnderage;

  /// No description provided for @errorDobRequired.
  ///
  /// In en, this message translates to:
  /// **'A date of birth is required to continue.'**
  String get errorDobRequired;

  /// No description provided for @registerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email *'**
  String get registerEmail;

  /// No description provided for @registerEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Used to sign in and recover your account. We never display it publicly.'**
  String get registerEmailHelp;

  /// No description provided for @registerEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get registerEmailHint;

  /// No description provided for @registerEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get registerEmailRequired;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email.'**
  String get registerEmailInvalid;

  /// No description provided for @registerPassword.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get registerPassword;

  /// No description provided for @registerPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters with at least one digit.'**
  String get registerPasswordHelp;

  /// No description provided for @registerPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Min. 8 characters'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get registerPasswordRequired;

  /// No description provided for @registerPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 8 characters.'**
  String get registerPasswordTooShort;

  /// No description provided for @registerPasswordNoDigit.
  ///
  /// In en, this message translates to:
  /// **'Must contain at least one digit.'**
  String get registerPasswordNoDigit;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long — up to 72 characters (fewer with non-Latin letters).'**
  String get passwordTooLong;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password *'**
  String get registerConfirmPassword;

  /// No description provided for @registerConfirmPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Type your password again to make sure it matches.'**
  String get registerConfirmPasswordHelp;

  /// No description provided for @registerConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get registerConfirmRequired;

  /// No description provided for @registerConfirmMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get registerConfirmMismatch;

  /// No description provided for @registerTosAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get registerTosAgree;

  /// No description provided for @registerTos.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get registerTos;

  /// No description provided for @registerTosComma.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get registerTosComma;

  /// No description provided for @registerGuidelines.
  ///
  /// In en, this message translates to:
  /// **'Community Guidelines'**
  String get registerGuidelines;

  /// No description provided for @registerTosAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get registerTosAnd;

  /// No description provided for @registerPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get registerPrivacyPolicy;

  /// No description provided for @registerTosSuffix.
  ///
  /// In en, this message translates to:
  /// **'. '**
  String get registerTosSuffix;

  /// No description provided for @registerTosProhibited.
  ///
  /// In en, this message translates to:
  /// **'I understand that objectionable content and abusive behavior are strictly prohibited.'**
  String get registerTosProhibited;

  /// No description provided for @registerTosHelp.
  ///
  /// In en, this message translates to:
  /// **'You must agree to the Terms of Service, Community Guidelines and Privacy Policy to create an account. Tap the highlighted links to read them.'**
  String get registerTosHelp;

  /// No description provided for @registerTosRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service and Community Guidelines.'**
  String get registerTosRequired;

  /// No description provided for @registerTosTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get registerTosTitle;

  /// No description provided for @registerGuidelinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Guidelines'**
  String get registerGuidelinesTitle;

  /// No description provided for @legalDocLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this document. Check your connection and try again.'**
  String get legalDocLoadFailed;

  /// No description provided for @legalDocOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get legalDocOpenInBrowser;

  /// No description provided for @googleTosTitle.
  ///
  /// In en, this message translates to:
  /// **'One more step'**
  String get googleTosTitle;

  /// No description provided for @googleTosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re creating a new Ntripi account. Please accept our terms to continue.'**
  String get googleTosSubtitle;

  /// No description provided for @googleTosAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept and continue'**
  String get googleTosAccept;

  /// No description provided for @acceptTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Our terms have changed'**
  String get acceptTermsTitle;

  /// No description provided for @acceptTermsBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve updated our Terms of Service, Community Guidelines and Privacy Policy. Please read and accept them to keep using Ntripi.'**
  String get acceptTermsBody;

  /// No description provided for @acceptTermsButton.
  ///
  /// In en, this message translates to:
  /// **'Accept and continue'**
  String get acceptTermsButton;

  /// No description provided for @registerCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerCreateAccount;

  /// No description provided for @registerAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get registerAlreadyHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get registerSignIn;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @latestTrip.
  ///
  /// In en, this message translates to:
  /// **'LATEST TRIP'**
  String get latestTrip;

  /// No description provided for @whereIveBeen.
  ///
  /// In en, this message translates to:
  /// **'WHERE I\'VE BEEN'**
  String get whereIveBeen;

  /// No description provided for @noStopsYet.
  ///
  /// In en, this message translates to:
  /// **'No stops yet'**
  String get noStopsYet;

  /// No description provided for @addFirstStop.
  ///
  /// In en, this message translates to:
  /// **'Add first stop'**
  String get addFirstStop;

  /// No description provided for @addStopHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your stops'**
  String get addStopHintTitle;

  /// No description provided for @addStopHintMessage.
  ///
  /// In en, this message translates to:
  /// **'To add stops, tap Edit ✎ at the top.'**
  String get addStopHintMessage;

  /// No description provided for @addCoverHintMessage.
  ///
  /// In en, this message translates to:
  /// **'To add a cover image, tap this button at the top.'**
  String get addCoverHintMessage;

  /// No description provided for @longPressEditHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Press and hold to edit'**
  String get longPressEditHintTitle;

  /// No description provided for @longPressEditHintMessage.
  ///
  /// In en, this message translates to:
  /// **'Press and hold any part of your trip — the cover, a note, a stop — to edit it straight away.'**
  String get longPressEditHintMessage;

  /// No description provided for @addProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a profile photo'**
  String get addProfilePhoto;

  /// No description provided for @addAvatarHintMessage.
  ///
  /// In en, this message translates to:
  /// **'To add a profile photo, tap this button at the top.'**
  String get addAvatarHintMessage;

  /// No description provided for @stopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} stop} other{{count} stops}}'**
  String stopCount(int count);

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expand;

  /// No description provided for @tapToSeeStops.
  ///
  /// In en, this message translates to:
  /// **'Tap to see stops'**
  String get tapToSeeStops;

  /// No description provided for @coverImageSection.
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get coverImageSection;

  /// No description provided for @coverImageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover image URL'**
  String get coverImageUrlLabel;

  /// No description provided for @uploadCoverImage.
  ///
  /// In en, this message translates to:
  /// **'Upload cover image'**
  String get uploadCoverImage;

  /// No description provided for @followRequestsBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow Requests ({count})'**
  String followRequestsBannerTitle(int count);

  /// No description provided for @tapToReview.
  ///
  /// In en, this message translates to:
  /// **'Tap to review'**
  String get tapToReview;

  /// No description provided for @editProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTooltip;

  /// No description provided for @openProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get openProfileTooltip;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @shareProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get shareProfileTooltip;

  /// No description provided for @couldNotLoadItineraries.
  ///
  /// In en, this message translates to:
  /// **'Could not load itineraries.'**
  String get couldNotLoadItineraries;

  /// No description provided for @whereTheyveBeen.
  ///
  /// In en, this message translates to:
  /// **'WHERE THEY\'VE BEEN'**
  String get whereTheyveBeen;

  /// No description provided for @itinerariesSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'ITINERARIES'**
  String get itinerariesSectionHeader;

  /// No description provided for @noPublicItinerariesYet.
  ///
  /// In en, this message translates to:
  /// **'No public itineraries yet.'**
  String get noPublicItinerariesYet;

  /// No description provided for @accountIsPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'This account is private'**
  String get accountIsPrivateTitle;

  /// No description provided for @followRequestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get followRequestSentTitle;

  /// No description provided for @followRequestPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Once they accept your request, you\'ll see their itineraries, stops and travel map.'**
  String get followRequestPendingMessage;

  /// No description provided for @followToSeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Follow {handle} to see their itineraries, stops and travel map.'**
  String followToSeeMessage(String handle);

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get uploadPhoto;

  /// No description provided for @identitySection.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get identitySection;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'BIO'**
  String get bioLabel;

  /// No description provided for @bioHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'A short description. Supports **bold** markdown and emoji.'**
  String get bioHelpMessage;

  /// No description provided for @addBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a bio'**
  String get addBioLabel;

  /// No description provided for @avatarUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar URL'**
  String get avatarUrlLabel;

  /// No description provided for @travelIdentitySection.
  ///
  /// In en, this message translates to:
  /// **'Travel identity'**
  String get travelIdentitySection;

  /// No description provided for @passportLabel.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passportLabel;

  /// No description provided for @livesInLabel.
  ///
  /// In en, this message translates to:
  /// **'Lives in'**
  String get livesInLabel;

  /// No description provided for @languagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languagesLabel;

  /// Snackbar shown when the user tries to add a language beyond the allowed maximum.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {count} languages.'**
  String maxLanguagesReached(int count);

  /// No description provided for @privacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacySection;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @dangerZoneSection.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get dangerZoneSection;

  /// No description provided for @privateAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Private account'**
  String get privateAccountLabel;

  /// No description provided for @privateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People must request to follow you to see your itineraries.'**
  String get privateAccountSubtitle;

  /// No description provided for @switchToPublicTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to public?'**
  String get switchToPublicTitle;

  /// No description provided for @switchToPublicMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{You have 1 pending follow request. Switching to public will automatically accept it. Continue?} other{You have {count} pending follow requests. Switching to public will automatically accept all of them. Continue?}}'**
  String switchToPublicMessage(int count);

  /// No description provided for @switchToPublicButton.
  ///
  /// In en, this message translates to:
  /// **'Switch to public'**
  String get switchToPublicButton;

  /// No description provided for @planFirstJourney.
  ///
  /// In en, this message translates to:
  /// **'Plan your first journey'**
  String get planFirstJourney;

  /// No description provided for @planFirstJourneyHint.
  ///
  /// In en, this message translates to:
  /// **'Add stops, transit segments and notes. Share it with friends or keep it private.'**
  String get planFirstJourneyHint;

  /// No description provided for @createItinerary.
  ///
  /// In en, this message translates to:
  /// **'Create itinerary'**
  String get createItinerary;

  /// No description provided for @needInspiration.
  ///
  /// In en, this message translates to:
  /// **'Need inspiration?'**
  String get needInspiration;

  /// No description provided for @browseForIdeas.
  ///
  /// In en, this message translates to:
  /// **'Explore the community feed for ideas.'**
  String get browseForIdeas;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsSoundEffectsDetail.
  ///
  /// In en, this message translates to:
  /// **'Play short sounds for actions in the app'**
  String get settingsSoundEffectsDetail;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsDetail.
  ///
  /// In en, this message translates to:
  /// **'Vibrate along with sounds and key actions'**
  String get settingsHapticsDetail;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get settingsHelpCenter;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Ntripi'**
  String get settingsAbout;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy'**
  String get settingsTerms;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogout;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutConfirmButton;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languagePickerTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @themePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themePickerTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @followRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow Requests'**
  String get followRequestsTitle;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noRequests;

  /// No description provided for @requestsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Requests · {count}'**
  String requestsCountLabel(int count);

  /// No description provided for @acceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptButton;

  /// No description provided for @rejectButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectButton;

  /// No description provided for @followersTabLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Followers} other{{count} Followers}}'**
  String followersTabLabel(int count);

  /// No description provided for @followingTabLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Following} other{{count} Following}}'**
  String followingTabLabel(int count);

  /// No description provided for @followRequestsSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Follow requests · {count}'**
  String followRequestsSectionLabel(int count);

  /// No description provided for @allFollowersSection.
  ///
  /// In en, this message translates to:
  /// **'All followers'**
  String get allFollowersSection;

  /// No description provided for @noFollowersYet.
  ///
  /// In en, this message translates to:
  /// **'No followers yet.'**
  String get noFollowersYet;

  /// No description provided for @notFollowingAnyone.
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet.'**
  String get notFollowingAnyone;

  /// No description provided for @peopleYouFollow.
  ///
  /// In en, this message translates to:
  /// **'People you follow'**
  String get peopleYouFollow;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @searchPeoplePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search people…'**
  String get searchPeoplePlaceholder;

  /// No description provided for @searchForPeople.
  ///
  /// In en, this message translates to:
  /// **'Search for people to follow'**
  String get searchForPeople;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'Results · {count}'**
  String searchResultsCount(int count);

  /// No description provided for @followerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} follower} other{{count} followers}}'**
  String followerCountLabel(int count);

  /// No description provided for @searchUsersHelp.
  ///
  /// In en, this message translates to:
  /// **'Find people by their @username or by their display name. Tap a result to view their profile.'**
  String get searchUsersHelp;

  /// No description provided for @myItineraries.
  ///
  /// In en, this message translates to:
  /// **'My Itineraries'**
  String get myItineraries;

  /// No description provided for @noItinerariesYet.
  ///
  /// In en, this message translates to:
  /// **'No itineraries yet.'**
  String get noItinerariesYet;

  /// No description provided for @tapToCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first trip.'**
  String get tapToCreateFirst;

  /// No description provided for @itinerariesScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get itinerariesScopeAll;

  /// No description provided for @itinerariesScopeMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get itinerariesScopeMine;

  /// No description provided for @itinerariesScopeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get itinerariesScopeShared;

  /// No description provided for @sharedItinerariesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips shared with you.'**
  String get sharedItinerariesEmpty;

  /// No description provided for @sharedItinerariesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'When someone adds you as an editor, their trip appears here.'**
  String get sharedItinerariesEmptyHint;

  /// No description provided for @editorBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editorBadgeLabel;

  /// No description provided for @deleteItineraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this itinerary?'**
  String get deleteItineraryTitle;

  /// No description provided for @deleteItineraryMessage.
  ///
  /// In en, this message translates to:
  /// **'All stops, annotations, segments, ratings, and shared links will be permanently destroyed. This cannot be undone.'**
  String get deleteItineraryMessage;

  /// No description provided for @deleteItineraryButton.
  ///
  /// In en, this message translates to:
  /// **'Delete itinerary'**
  String get deleteItineraryButton;

  /// No description provided for @newItinerary.
  ///
  /// In en, this message translates to:
  /// **'New Itinerary'**
  String get newItinerary;

  /// No description provided for @editItinerary.
  ///
  /// In en, this message translates to:
  /// **'Edit Itinerary'**
  String get editItinerary;

  /// No description provided for @coverImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get coverImageLabel;

  /// No description provided for @coverImageHelp.
  ///
  /// In en, this message translates to:
  /// **'A 1200×630 image shown on the itinerary card and link previews. Drag inside the crop box to reposition.'**
  String get coverImageHelp;

  /// No description provided for @itineraryTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get itineraryTitleLabel;

  /// No description provided for @itineraryTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10 days in Kyoto & Osaka'**
  String get itineraryTitleHint;

  /// No description provided for @itineraryTitleHelp.
  ///
  /// In en, this message translates to:
  /// **'A short, clear name for this trip. Shown on the itinerary card and share previews.'**
  String get itineraryTitleHelp;

  /// No description provided for @itineraryTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get itineraryTitleRequired;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. A summary of the trip. Use the toolbar to make text bold or italic, add headings, and create bullet or numbered lists. Switch to the Preview tab to see how it will look to readers.'**
  String get descriptionHelp;

  /// No description provided for @addDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a description'**
  String get addDescriptionLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @currencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Default currency for all stop costs and transport costs in this itinerary.'**
  String get currencyHelp;

  /// No description provided for @visibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibilityLabel;

  /// No description provided for @visibilityHelp.
  ///
  /// In en, this message translates to:
  /// **'Public: anyone can view. Followers: only people who follow you. Restricted: only the users you allowlist below. Only me: private to you.'**
  String get visibilityHelp;

  /// No description provided for @visibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get visibilityPublic;

  /// No description provided for @visibilityFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get visibilityFollowers;

  /// No description provided for @visibilityRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get visibilityRestricted;

  /// No description provided for @visibilityOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get visibilityOnlyMe;

  /// No description provided for @formSectionBasics.
  ///
  /// In en, this message translates to:
  /// **'BASICS'**
  String get formSectionBasics;

  /// No description provided for @formLabelCurrency.
  ///
  /// In en, this message translates to:
  /// **'CURRENCY'**
  String get formLabelCurrency;

  /// No description provided for @formLabelWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'WHO CAN SEE THIS?'**
  String get formLabelWhoCanSee;

  /// No description provided for @formSectionDangerZone.
  ///
  /// In en, this message translates to:
  /// **'DANGER ZONE'**
  String get formSectionDangerZone;

  /// No description provided for @formLabelDeleteItinerary.
  ///
  /// In en, this message translates to:
  /// **'DELETE ITINERARY'**
  String get formLabelDeleteItinerary;

  /// No description provided for @formDeleteItineraryHint.
  ///
  /// In en, this message translates to:
  /// **'Type the title to confirm'**
  String get formDeleteItineraryHint;

  /// No description provided for @currencySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search currency…'**
  String get currencySearchHint;

  /// No description provided for @bestTimeToVisit.
  ///
  /// In en, this message translates to:
  /// **'Best time to visit'**
  String get bestTimeToVisit;

  /// No description provided for @addBestTimeToVisit.
  ///
  /// In en, this message translates to:
  /// **'Add the best time to visit'**
  String get addBestTimeToVisit;

  /// No description provided for @formLabelBestTime.
  ///
  /// In en, this message translates to:
  /// **'BEST TIME TO VISIT'**
  String get formLabelBestTime;

  /// No description provided for @periodNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get periodNotSet;

  /// No description provided for @periodSectionMonths.
  ///
  /// In en, this message translates to:
  /// **'BEST MONTHS'**
  String get periodSectionMonths;

  /// No description provided for @periodSectionWindows.
  ///
  /// In en, this message translates to:
  /// **'WINDOWS'**
  String get periodSectionWindows;

  /// No description provided for @periodSectionWeekdays.
  ///
  /// In en, this message translates to:
  /// **'DAYS OF THE WEEK'**
  String get periodSectionWeekdays;

  /// No description provided for @periodSectionWhy.
  ///
  /// In en, this message translates to:
  /// **'WHY THIS TIME?'**
  String get periodSectionWhy;

  /// No description provided for @periodMonthsHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap every month worth travelling in. Neighbouring months join into one window.'**
  String get periodMonthsHelp;

  /// No description provided for @periodNoMonthsSelected.
  ///
  /// In en, this message translates to:
  /// **'No months picked yet'**
  String get periodNoMonthsSelected;

  /// No description provided for @periodExactDays.
  ///
  /// In en, this message translates to:
  /// **'Exact days'**
  String get periodExactDays;

  /// No description provided for @periodStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get periodStartsOn;

  /// No description provided for @periodEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get periodEndsOn;

  /// No description provided for @periodWholeMonth.
  ///
  /// In en, this message translates to:
  /// **'Whole month'**
  String get periodWholeMonth;

  /// No description provided for @periodWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get periodWeekdays;

  /// No description provided for @periodWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get periodWeekends;

  /// No description provided for @periodWhyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. cherry blossom, mild weather, fewer crowds'**
  String get periodWhyHint;

  /// No description provided for @periodClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get periodClear;

  /// No description provided for @periodClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the best time?'**
  String get periodClearConfirmTitle;

  /// No description provided for @periodClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The months, exact days, weekdays and note you picked will all be removed.'**
  String get periodClearConfirmMessage;

  /// No description provided for @currenciesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load currencies: {error}'**
  String currenciesLoadFailed(String error);

  /// No description provided for @deleteItineraryFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete itinerary'**
  String get deleteItineraryFormTitle;

  /// No description provided for @deleteItineraryFormMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{title}\" and all its stops. Type the title to confirm.'**
  String deleteItineraryFormMessage(String title);

  /// No description provided for @followButton.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get followButton;

  /// No description provided for @followingButton.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingButton;

  /// No description provided for @requestedButton.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requestedButton;

  /// No description provided for @unfollowTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfollow @{username}?'**
  String unfollowTitle(String username);

  /// No description provided for @unfollowMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll lose access to trips they share with followers.'**
  String get unfollowMessage;

  /// No description provided for @unfollowConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollowConfirm;

  /// No description provided for @unfollowKeep.
  ///
  /// In en, this message translates to:
  /// **'Stay following'**
  String get unfollowKeep;

  /// No description provided for @unfollowedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Unfollowed @{username}'**
  String unfollowedSnackbar(String username);

  /// No description provided for @cancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel request?'**
  String get cancelRequestTitle;

  /// No description provided for @cancelRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancel your follow request to @{username}?'**
  String cancelRequestMessage(String username);

  /// No description provided for @cancelRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequestConfirm;

  /// No description provided for @cancelRequestKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get cancelRequestKeep;

  /// No description provided for @declineRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline request?'**
  String get declineRequestTitle;

  /// No description provided for @declineRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Decline @{username}\'s follow request? They can send a new one later.'**
  String declineRequestMessage(String username);

  /// No description provided for @declineRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineRequestConfirm;

  /// No description provided for @removeFollower.
  ///
  /// In en, this message translates to:
  /// **'Remove follower'**
  String get removeFollower;

  /// No description provided for @removeFollowerButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeFollowerButton;

  /// No description provided for @removeFollowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove @{username} from your followers?'**
  String removeFollowerTitle(String username);

  /// No description provided for @removeFollowerMessagePrivate.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be told. They\'ll lose access to trips you share with followers, and would have to send a new request to follow you again.'**
  String get removeFollowerMessagePrivate;

  /// No description provided for @removeFollowerMessagePublic.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be told. They\'ll lose access to trips you share with followers, but can follow you again — block them to prevent that.'**
  String get removeFollowerMessagePublic;

  /// No description provided for @removeFollowerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Remove @{username} from your followers'**
  String removeFollowerSemantics(String username);

  /// No description provided for @removedFollowerSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Removed @{username} from your followers.'**
  String removedFollowerSnackbar(String username);

  /// No description provided for @unfollowSemantics.
  ///
  /// In en, this message translates to:
  /// **'Unfollow @{username}'**
  String unfollowSemantics(String username);

  /// No description provided for @undoButton.
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get undoButton;

  /// No description provided for @couldNotUndo.
  ///
  /// In en, this message translates to:
  /// **'Could not undo: {error}'**
  String couldNotUndo(String error);

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorGenericRetry.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get errorGenericRetry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred.'**
  String get errorGeneric;

  /// No description provided for @fieldHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get fieldHelpTooltip;

  /// No description provided for @typeToConfirmInstruction.
  ///
  /// In en, this message translates to:
  /// **'Type \"{text}\" to confirm:'**
  String typeToConfirmInstruction(String text);

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get daysLabel;

  /// No description provided for @noneOption.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneOption;

  /// No description provided for @discardButton.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardButton;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes will not be saved.'**
  String get discardChangesMessage;

  /// No description provided for @keepEditingButton.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditingButton;

  /// No description provided for @orderSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Order saved'**
  String get orderSavedMessage;

  /// No description provided for @segmentSelectBothStops.
  ///
  /// In en, this message translates to:
  /// **'Select both a From and a To stop.'**
  String get segmentSelectBothStops;

  /// No description provided for @segmentStopsMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'From and To stops must differ.'**
  String get segmentStopsMustDiffer;

  /// No description provided for @segmentAddLegFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one leg before saving.'**
  String get segmentAddLegFirst;

  /// No description provided for @segmentAlreadyExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Segment already exists'**
  String get segmentAlreadyExistsTitle;

  /// No description provided for @segmentAlreadyExistsMessage.
  ///
  /// In en, this message translates to:
  /// **'A segment already connects these two stops. What do you want to do?'**
  String get segmentAlreadyExistsMessage;

  /// No description provided for @segmentJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get segmentJoin;

  /// No description provided for @segmentReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get segmentReplace;

  /// No description provided for @segmentFromStopLabel.
  ///
  /// In en, this message translates to:
  /// **'From Stop'**
  String get segmentFromStopLabel;

  /// No description provided for @segmentToStopLabel.
  ///
  /// In en, this message translates to:
  /// **'To Stop'**
  String get segmentToStopLabel;

  /// No description provided for @visibilityScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see this?'**
  String get visibilityScreenTitle;

  /// No description provided for @visibilityAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get visibilityAddPerson;

  /// No description provided for @visibilitySearchByUsername.
  ///
  /// In en, this message translates to:
  /// **'Search by username…'**
  String get visibilitySearchByUsername;

  /// No description provided for @couldNotLoadRatings.
  ///
  /// In en, this message translates to:
  /// **'Could not load ratings'**
  String get couldNotLoadRatings;

  /// No description provided for @stopNotFound.
  ///
  /// In en, this message translates to:
  /// **'Stop not found.'**
  String get stopNotFound;

  /// No description provided for @mapPickLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get mapPickLocationTitle;

  /// No description provided for @mapConfirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get mapConfirmLocation;

  /// No description provided for @stopCostHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 20'**
  String get stopCostHint;

  /// No description provided for @ratingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratingsTitle;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @ratingsOverallLabel.
  ///
  /// In en, this message translates to:
  /// **'OVERALL'**
  String get ratingsOverallLabel;

  /// No description provided for @rateThisTrip.
  ///
  /// In en, this message translates to:
  /// **'Rate this trip'**
  String get rateThisTrip;

  /// No description provided for @editYourItinerary.
  ///
  /// In en, this message translates to:
  /// **'Edit your itinerary'**
  String get editYourItinerary;

  /// No description provided for @deletedUser.
  ///
  /// In en, this message translates to:
  /// **'Deleted User'**
  String get deletedUser;

  /// No description provided for @annotationContentHint.
  ///
  /// In en, this message translates to:
  /// **'What should travelers know?'**
  String get annotationContentHint;

  /// No description provided for @countryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get countryPickerTitle;

  /// No description provided for @countrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search countries…'**
  String get countrySearchHint;

  /// No description provided for @countryNoneClear.
  ///
  /// In en, this message translates to:
  /// **'None / Clear'**
  String get countryNoneClear;

  /// No description provided for @languageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search languages…'**
  String get languageSearchHint;

  /// No description provided for @coverChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get coverChangeButton;

  /// No description provided for @coverEditCropButton.
  ///
  /// In en, this message translates to:
  /// **'Edit crop'**
  String get coverEditCropButton;

  /// No description provided for @coverAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust cover photo'**
  String get coverAdjustTitle;

  /// No description provided for @mdBoldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get mdBoldTooltip;

  /// No description provided for @mdItalicTooltip.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get mdItalicTooltip;

  /// No description provided for @mdHeading1Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Heading 1'**
  String get mdHeading1Tooltip;

  /// No description provided for @mdHeading2Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Heading 2'**
  String get mdHeading2Tooltip;

  /// No description provided for @mdBulletListTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bullet list'**
  String get mdBulletListTooltip;

  /// No description provided for @mdNumberedListTooltip.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get mdNumberedListTooltip;

  /// No description provided for @mdEditTab.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get mdEditTab;

  /// No description provided for @mdPreviewTab.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get mdPreviewTab;

  /// No description provided for @legCostHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12.50'**
  String get legCostHint;

  /// No description provided for @addLegButton.
  ///
  /// In en, this message translates to:
  /// **'Add leg'**
  String get addLegButton;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @reorderOrphanTitle.
  ///
  /// In en, this message translates to:
  /// **'Save reorder?'**
  String get reorderOrphanTitle;

  /// No description provided for @reorderOrphanMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} transit segment will be deleted because its stops will no longer be in adjacent tracks:\n\n{segments}} other{{count} transit segments will be deleted because their stops will no longer be in adjacent tracks:\n\n{segments}}}'**
  String reorderOrphanMessage(int count, String segments);

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameRequired;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 4 characters'**
  String get usernameTooShort;

  /// No description provided for @usernameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Username cannot exceed 30 characters'**
  String get usernameTooLong;

  /// No description provided for @usernameInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers, periods and underscores only. Must start with a letter, end with a letter or number.'**
  String get usernameInvalidFormat;

  /// No description provided for @usernameConsecutiveSpecial.
  ///
  /// In en, this message translates to:
  /// **'Cannot have consecutive periods or underscores'**
  String get usernameConsecutiveSpecial;

  /// No description provided for @displayNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Display name cannot exceed 50 characters'**
  String get displayNameTooLong;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to unlock creating trips, rating, and following people.'**
  String get verifyEmailMessage;

  /// No description provided for @verifyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Verify with Google'**
  String get verifyEmailButton;

  /// No description provided for @emailVerifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email verified — you\'re all set!'**
  String get emailVerifiedSuccess;

  /// No description provided for @resendVerificationButton.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get resendVerificationButton;

  /// Verify-email banner snackbar, server 409 google_email_unverified: Google says the address is unverified, so Google cannot verify this account; the verification email still can.
  ///
  /// In en, this message translates to:
  /// **'Google hasn\'t verified this email address. Verify it in your Google account and try again, or use the verification email instead.'**
  String get verifyEmailGoogleUnverified;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent — check your inbox.'**
  String get verificationEmailSent;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we\'ll send you a link to set a new password.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get forgotPasswordSentTitle;

  /// No description provided for @forgotPasswordSentBody.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, we\'ve sent a password reset link. Check your inbox and spam folder. We send at most two links an hour and five a day.'**
  String get forgotPasswordSentBody;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password, then choose a new one. Changing it signs out every other device.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get changePasswordMismatch;

  /// No description provided for @changePasswordSameAsOld.
  ///
  /// In en, this message translates to:
  /// **'New password must differ from the current one.'**
  String get changePasswordSameAsOld;

  /// No description provided for @changePasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordSubmit;

  /// No description provided for @changePasswordConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This signs you out on all your other devices. Continue?'**
  String get changePasswordConfirmMessage;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices were signed out.'**
  String get changePasswordSuccess;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @speaksLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaks'**
  String get speaksLabel;

  /// No description provided for @removeButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeButton;

  /// No description provided for @doneTooltip.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneTooltip;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account, itineraries, follows, and ratings will be anonymized or deleted per our privacy policy. You will be signed out immediately. This cannot be undone.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountRequiredText.
  ///
  /// In en, this message translates to:
  /// **'DELETE MY ACCOUNT'**
  String get deleteAccountRequiredText;

  /// No description provided for @deleteAccountConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountConfirmLabel;

  /// No description provided for @deleteAccountPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get deleteAccountPasswordError;

  /// No description provided for @deleteAccountGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get deleteAccountGenericError;

  /// No description provided for @deleteAccountCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get deleteAccountCannotUndo;

  /// No description provided for @deleteAccountWillRemove.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account will permanently remove:'**
  String get deleteAccountWillRemove;

  /// No description provided for @deleteAccountBullet1.
  ///
  /// In en, this message translates to:
  /// **'Your profile and all personal data'**
  String get deleteAccountBullet1;

  /// No description provided for @deleteAccountBullet2.
  ///
  /// In en, this message translates to:
  /// **'All your itineraries and stops'**
  String get deleteAccountBullet2;

  /// No description provided for @deleteAccountBullet3.
  ///
  /// In en, this message translates to:
  /// **'Your follow relationships'**
  String get deleteAccountBullet3;

  /// No description provided for @deleteAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Ratings you gave to other itineraries will be kept anonymously as community data.'**
  String get deleteAccountNote;

  /// No description provided for @deleteAccountEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get deleteAccountEnterPassword;

  /// No description provided for @deleteAccountEnterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password to continue.'**
  String get deleteAccountEnterPasswordError;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountPasswordHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get deleteAccountPasswordHelpTitle;

  /// No description provided for @deleteAccountPasswordHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password to confirm deletion. Account deletion is permanent and cannot be undone.'**
  String get deleteAccountPasswordHelpMessage;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountGoogleExplain.
  ///
  /// In en, this message translates to:
  /// **'This account uses Google Sign-In. Re-authenticate with Google to confirm deletion.'**
  String get deleteAccountGoogleExplain;

  /// No description provided for @deleteAccountGoogleButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get deleteAccountGoogleButton;

  /// No description provided for @deleteAccountOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get deleteAccountOrDivider;

  /// No description provided for @deleteAccountGoogleAlternative.
  ///
  /// In en, this message translates to:
  /// **'Prefer Google? Re-authenticate with Google instead.'**
  String get deleteAccountGoogleAlternative;

  /// No description provided for @deleteAnnotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete annotation?'**
  String get deleteAnnotationTitle;

  /// No description provided for @deleteAnnotationMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove this annotation from the itinerary.'**
  String get deleteAnnotationMessage;

  /// No description provided for @deleteAnnotationStopMessage.
  ///
  /// In en, this message translates to:
  /// **'This annotation will be permanently removed.'**
  String get deleteAnnotationStopMessage;

  /// No description provided for @removeTransitTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove transit between stops?'**
  String get removeTransitTitle;

  /// No description provided for @removeTransitMessage.
  ///
  /// In en, this message translates to:
  /// **'The connection between these two stops will be cleared. You can add a new one later.'**
  String get removeTransitMessage;

  /// No description provided for @shareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTooltip;

  /// No description provided for @shareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get shareCopyLink;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get shareLinkCopied;

  /// No description provided for @shareVia.
  ///
  /// In en, this message translates to:
  /// **'Share via…'**
  String get shareVia;

  /// No description provided for @editDetailsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit details & image'**
  String get editDetailsTooltip;

  /// No description provided for @descriptionSection.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionSection;

  /// No description provided for @annotationsSection.
  ///
  /// In en, this message translates to:
  /// **'Annotations'**
  String get annotationsSection;

  /// No description provided for @addAnnotationButton.
  ///
  /// In en, this message translates to:
  /// **'Add annotation'**
  String get addAnnotationButton;

  /// No description provided for @noAnnotationsYet.
  ///
  /// In en, this message translates to:
  /// **'No annotations yet.'**
  String get noAnnotationsYet;

  /// No description provided for @stopsList.
  ///
  /// In en, this message translates to:
  /// **'Stop list'**
  String get stopsList;

  /// No description provided for @editStopsButton.
  ///
  /// In en, this message translates to:
  /// **'Edit stops'**
  String get editStopsButton;

  /// Edit-mode stop-list header button (tooltip) that enters arrange mode, and the list's title while arranging.
  ///
  /// In en, this message translates to:
  /// **'Arrange stops'**
  String get arrangeStops;

  /// Arrange mode's instructions above the compact track rows.
  ///
  /// In en, this message translates to:
  /// **'Drag or tap a stop, then pick where it goes: between tracks for a track of its own, or onto a track as an alternative. Drag a number to move its whole track.'**
  String get arrangeHint;

  /// Arrange mode: a stop is picked for tap-to-place.
  ///
  /// In en, this message translates to:
  /// **'Moving {name} — tap where it goes'**
  String arrangeMovingStop(String name);

  /// Arrange mode: a whole track is picked for tap-to-place.
  ///
  /// In en, this message translates to:
  /// **'Moving track {number} — tap where it goes'**
  String arrangeMovingTrack(int number);

  /// Arrange mode: drop zone between two tracks.
  ///
  /// In en, this message translates to:
  /// **'New track here'**
  String get arrangeNewTrackHere;

  /// Arrange mode: a track offered as a drop target for the picked stop.
  ///
  /// In en, this message translates to:
  /// **'Add as alternative'**
  String get arrangeAddAsAlternative;

  /// Screen-reader label of a stop's drag handle in arrange mode.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String arrangeMoveStop(String name);

  /// Screen-reader label of a track's drag handle in arrange mode.
  ///
  /// In en, this message translates to:
  /// **'Move track {number}'**
  String arrangeMoveTrack(int number);

  /// Arrange mode's button that suggests an order for the tracks by straight-line distance, and the title of the sheet it opens.
  ///
  /// In en, this message translates to:
  /// **'Order by distance'**
  String get orderByDistance;

  /// On the Order by distance button while a big trip's order is worked out.
  ///
  /// In en, this message translates to:
  /// **'Working out an order…'**
  String get orderByDistanceWorking;

  /// Order by distance's sheet, when no answer moves the trip's first stop (or nothing locates it): it stays first.
  ///
  /// In en, this message translates to:
  /// **'Starts at {name}, which stays first.'**
  String orderByDistanceStartsAt(String name);

  /// Order by distance's sheet, when no answer moves the trip's last stop: it stays last.
  ///
  /// In en, this message translates to:
  /// **'Ends at {name}, which stays last.'**
  String orderByDistanceEndsAt(String name);

  /// No description provided for @orderByDistanceStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should the trip start?'**
  String get orderByDistanceStartTitle;

  /// Order by distance: the trip keeps starting at its first stop now.
  ///
  /// In en, this message translates to:
  /// **'At {name}'**
  String orderByDistanceStartAtFirst(String name);

  /// No description provided for @orderByDistanceStartAtFirstHint.
  ///
  /// In en, this message translates to:
  /// **'It stays the first stop'**
  String get orderByDistanceStartAtFirstHint;

  /// No description provided for @orderByDistanceStartAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Wherever fits best'**
  String get orderByDistanceStartAnywhere;

  /// No description provided for @orderByDistanceWouldStartAt.
  ///
  /// In en, this message translates to:
  /// **'Would start at {name}'**
  String orderByDistanceWouldStartAt(String name);

  /// No description provided for @orderByDistanceEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should the trip end?'**
  String get orderByDistanceEndTitle;

  /// Order by distance: the trip keeps ending at its last stop now.
  ///
  /// In en, this message translates to:
  /// **'At {name}'**
  String orderByDistanceEndAtLast(String name);

  /// No description provided for @orderByDistanceEndAtLastHint.
  ///
  /// In en, this message translates to:
  /// **'It stays the last stop'**
  String get orderByDistanceEndAtLastHint;

  /// No description provided for @orderByDistanceEndAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Wherever fits best'**
  String get orderByDistanceEndAnywhere;

  /// No description provided for @orderByDistanceWouldEndAt.
  ///
  /// In en, this message translates to:
  /// **'Would end at {name}'**
  String orderByDistanceWouldEndAt(String name);

  /// No description provided for @orderByDistanceLegsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transit segments'**
  String get orderByDistanceLegsTitle;

  /// No description provided for @orderByDistanceKeepLegs.
  ///
  /// In en, this message translates to:
  /// **'Keep linked stops together'**
  String get orderByDistanceKeepLegs;

  /// No description provided for @orderByDistanceKeepLegsHint.
  ///
  /// In en, this message translates to:
  /// **'No transit segment is deleted'**
  String get orderByDistanceKeepLegsHint;

  /// No description provided for @orderByDistanceBreakLegs.
  ///
  /// In en, this message translates to:
  /// **'Delete transit segments for a better order'**
  String get orderByDistanceBreakLegs;

  /// No description provided for @orderByDistanceNoChange.
  ///
  /// In en, this message translates to:
  /// **'With these choices, the order stays as it is.'**
  String get orderByDistanceNoChange;

  /// No description provided for @orderByDistanceSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get orderByDistanceSuggest;

  /// No description provided for @orderByDistanceAlreadyInOrder.
  ///
  /// In en, this message translates to:
  /// **'The tracks are already in order by distance.'**
  String get orderByDistanceAlreadyInOrder;

  /// No description provided for @orderByDistanceTooFewLocated.
  ///
  /// In en, this message translates to:
  /// **'{located, plural, =0{None of the {total} tracks has a saved location, so they can\'t be ordered by distance.} one{Only 1 of {total} tracks has a saved location, so they can\'t be ordered by distance.} other{Only {located} of {total} tracks have a saved location, so they can\'t be ordered by distance.}}'**
  String orderByDistanceTooFewLocated(int located, int total);

  /// No description provided for @suggestedOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested order'**
  String get suggestedOrderTitle;

  /// No description provided for @suggestedOrderMoved.
  ///
  /// In en, this message translates to:
  /// **'{moved, plural, one{1 of {total} tracks moves} other{{moved} of {total} tracks move}}'**
  String suggestedOrderMoved(int moved, int total);

  /// No description provided for @suggestedOrderUnmeasured.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 track has no saved location and stays after the track before it.} other{{count} tracks have no saved location and stay after the track before them.}}'**
  String suggestedOrderUnmeasured(int count);

  /// Order by distance's preview: the number a moved track had before.
  ///
  /// In en, this message translates to:
  /// **'was {number}'**
  String arrangeWasNumber(int number);

  /// No description provided for @addStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get addStopTooltip;

  /// No description provided for @mapSection.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapSection;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openInMaps;

  /// No description provided for @otherMapsApp.
  ///
  /// In en, this message translates to:
  /// **'Other maps app'**
  String get otherMapsApp;

  /// No description provided for @openRouteInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open route in Google Maps'**
  String get openRouteInMaps;

  /// No description provided for @routeTruncated.
  ///
  /// In en, this message translates to:
  /// **'Google Maps can only show the first {count} stops'**
  String routeTruncated(int count);

  /// No description provided for @routeFromMyLocation.
  ///
  /// In en, this message translates to:
  /// **'From my location'**
  String get routeFromMyLocation;

  /// No description provided for @routeFromMyLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Directions from where you are now, through the trip\'s stops'**
  String get routeFromMyLocationHint;

  /// No description provided for @routeFromFirstStop.
  ///
  /// In en, this message translates to:
  /// **'From the first stop'**
  String get routeFromFirstStop;

  /// No description provided for @routeFromFirstStopHint.
  ///
  /// In en, this message translates to:
  /// **'Just the trip, from its first stop to its last'**
  String get routeFromFirstStopHint;

  /// No description provided for @openStreetMapContributors.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap contributors'**
  String get openStreetMapContributors;

  /// No description provided for @poweredByOSM.
  ///
  /// In en, this message translates to:
  /// **'Powered by OpenStreetMap'**
  String get poweredByOSM;

  /// No description provided for @noStopsYetTapPlus.
  ///
  /// In en, this message translates to:
  /// **'No stops yet. Tap + to add one.'**
  String get noStopsYetTapPlus;

  /// No description provided for @communityRating.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityRating;

  /// No description provided for @ratingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 rating} other{{count} ratings}}'**
  String ratingCount(int count);

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @rateIt.
  ///
  /// In en, this message translates to:
  /// **'Rate it'**
  String get rateIt;

  /// No description provided for @deleteOrphanSegmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete transit segment?} other{Delete transit segments?}}'**
  String deleteOrphanSegmentsTitle(int count);

  /// No description provided for @deleteOrphanSegmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{There is 1 transit segment connecting these two stops. Adding a stop between them will hide it because the stops will no longer be adjacent. Delete the segment and continue?} other{There are {count} transit segments connecting these two stops. Adding a stop between them will hide them because the stops will no longer be adjacent. Delete the segments and continue?}}'**
  String deleteOrphanSegmentsMessage(int count);

  /// No description provided for @deleteAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Delete & continue'**
  String get deleteAndContinue;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @stopDetailsView.
  ///
  /// In en, this message translates to:
  /// **'Stop Details'**
  String get stopDetailsView;

  /// No description provided for @editStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Stop'**
  String get editStopTitle;

  /// No description provided for @addStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Stop'**
  String get addStopTitle;

  /// No description provided for @editStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit stop'**
  String get editStopTooltip;

  /// No description provided for @duplicateStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate stop'**
  String get duplicateStopTitle;

  /// No description provided for @duplicateStopMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in this itinerary. Add it again anyway?'**
  String duplicateStopMessage(String name);

  /// No description provided for @addAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get addAnyway;

  /// No description provided for @itineraryUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Itinerary updated elsewhere'**
  String get itineraryUpdatedTitle;

  /// No description provided for @itineraryUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'This itinerary was edited from another device. Go back and reload to see the latest version.'**
  String get itineraryUpdatedMessage;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @deleteStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this stop?'**
  String get deleteStopTitle;

  /// No description provided for @deleteStopMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove the stop, its annotations, and any transit segments connected to it. This cannot be undone.'**
  String get deleteStopMessage;

  /// No description provided for @viewOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get viewOnlyTitle;

  /// No description provided for @viewOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the Edit button to make changes.'**
  String get viewOnlyMessage;

  /// No description provided for @searchForPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchForPlaceLabel;

  /// No description provided for @searchAPlaceHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Search a place'**
  String get searchAPlaceHelpTitle;

  /// No description provided for @searchAPlaceHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a place, restaurant or landmark name, then press Search. Pick a result to fill in the address and coordinates below — and the name, if you haven\'t typed one.'**
  String get searchAPlaceHelpMessage;

  /// No description provided for @searchPlaceHintText.
  ///
  /// In en, this message translates to:
  /// **'e.g. Eiffel Tower, Paris'**
  String get searchPlaceHintText;

  /// No description provided for @stopDetailsSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop details'**
  String get stopDetailsSectionLabel;

  /// No description provided for @placeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeNameLabel;

  /// No description provided for @placeNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Name of the place, restaurant, landmark, or stop.'**
  String get placeNameHelp;

  /// No description provided for @placeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Place name is required'**
  String get placeNameRequired;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHelp.
  ///
  /// In en, this message translates to:
  /// **'Street address or area description. Optional.'**
  String get addressHelp;

  /// No description provided for @mapLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link'**
  String get mapLinkLabel;

  /// No description provided for @mapLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a Google Maps link'**
  String get mapLinkHint;

  /// No description provided for @mapLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Google Maps link'**
  String get mapLinkInvalid;

  /// No description provided for @mapLinkPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get mapLinkPaste;

  /// No description provided for @mapLinkClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get mapLinkClear;

  /// No description provided for @locationModeCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get locationModeCoordinates;

  /// No description provided for @locationModeGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get locationModeGoogleMaps;

  /// No description provided for @linkPreviewOpensInMaps.
  ///
  /// In en, this message translates to:
  /// **'Opens in Google Maps'**
  String get linkPreviewOpensInMaps;

  /// No description provided for @linkPreviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading preview…'**
  String get linkPreviewLoading;

  /// No description provided for @linkPreviewTitleCopied.
  ///
  /// In en, this message translates to:
  /// **'Title copied'**
  String get linkPreviewTitleCopied;

  /// No description provided for @linkPreviewMapMobileOnly.
  ///
  /// In en, this message translates to:
  /// **'Map preview available in the mobile app'**
  String get linkPreviewMapMobileOnly;

  /// No description provided for @googleMapsSearchHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Google Maps'**
  String get googleMapsSearchHelpTitle;

  /// No description provided for @googleMapsSearchHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Ntripi searches OpenStreetMap first. If the place isn\'t there, search Google Maps. For a Google place, Ntripi keeps only Google\'s ID for it and your search words, so type the stop\'s name yourself.'**
  String get googleMapsSearchHelpMessage;

  /// No description provided for @placeSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get placeSearchButton;

  /// No description provided for @placeSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places found on OpenStreetMap.'**
  String get placeSearchNoResults;

  /// No description provided for @searchOnGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Search on Google Maps'**
  String get searchOnGoogleMaps;

  /// No description provided for @googleMapsPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Google Maps place'**
  String get googleMapsPlaceLabel;

  /// No description provided for @googlePlaceSearchedAs.
  ///
  /// In en, this message translates to:
  /// **'Searched: “{query}”'**
  String googlePlaceSearchedAs(String query);

  /// No description provided for @googlePlaceChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get googlePlaceChange;

  /// No description provided for @googlePlaceMissing.
  ///
  /// In en, this message translates to:
  /// **'Google can\'t find this place anymore. Search for it again.'**
  String get googlePlaceMissing;

  /// No description provided for @googlePlaceSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get googlePlaceSearchAgain;

  /// No description provided for @mapLinkShortLinkHint.
  ///
  /// In en, this message translates to:
  /// **'A short link can\'t appear on the trip\'s map. Search for the place above to put it there.'**
  String get mapLinkShortLinkHint;

  /// No description provided for @placeCreditOpenStreetMap.
  ///
  /// In en, this message translates to:
  /// **'Place data © OpenStreetMap contributors'**
  String get placeCreditOpenStreetMap;

  /// No description provided for @tripMapStopsNotShown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop isn\'t on the map} other{{count} stops aren\'t on the map}}'**
  String tripMapStopsNotShown(int count);

  /// No description provided for @tripMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stops on the map yet'**
  String get tripMapEmpty;

  /// No description provided for @coordinatesHelp.
  ///
  /// In en, this message translates to:
  /// **'The map location for this stop. Tap \"Pick on map\" to set or adjust it.'**
  String get coordinatesHelp;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get pickOnMap;

  /// No description provided for @placeTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Place type'**
  String get placeTypeLabel;

  /// No description provided for @placeTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'What kind of place this is (e.g. eat & drink, sleep, sight). Used for filtering and the map icon.'**
  String get placeTypeHelp;

  /// No description provided for @selectPlaceType.
  ///
  /// In en, this message translates to:
  /// **'Select place type'**
  String get selectPlaceType;

  /// No description provided for @placeTypeEatDrink.
  ///
  /// In en, this message translates to:
  /// **'Eat & Drink'**
  String get placeTypeEatDrink;

  /// No description provided for @placeTypeSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get placeTypeSleep;

  /// No description provided for @placeTypePray.
  ///
  /// In en, this message translates to:
  /// **'Pray'**
  String get placeTypePray;

  /// No description provided for @placeTypeLearnSee.
  ///
  /// In en, this message translates to:
  /// **'Learn & See'**
  String get placeTypeLearnSee;

  /// No description provided for @placeTypeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get placeTypeBuy;

  /// No description provided for @placeTypePlayWatch.
  ///
  /// In en, this message translates to:
  /// **'Play & Watch'**
  String get placeTypePlayWatch;

  /// No description provided for @placeTypeNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get placeTypeNature;

  /// No description provided for @placeTypeTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get placeTypeTransport;

  /// No description provided for @placeTypeHealBathe.
  ///
  /// In en, this message translates to:
  /// **'Heal & Bathe'**
  String get placeTypeHealBathe;

  /// No description provided for @placeTypeEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get placeTypeEntertainment;

  /// No description provided for @placeTypeSight.
  ///
  /// In en, this message translates to:
  /// **'Sight'**
  String get placeTypeSight;

  /// No description provided for @placeTypeHintEatDrink.
  ///
  /// In en, this message translates to:
  /// **'cafe, restaurant, bar, bakery, food truck'**
  String get placeTypeHintEatDrink;

  /// No description provided for @placeTypeHintSleep.
  ///
  /// In en, this message translates to:
  /// **'hotel, hostel, campsite, inn, lodge'**
  String get placeTypeHintSleep;

  /// No description provided for @placeTypeHintPray.
  ///
  /// In en, this message translates to:
  /// **'church, mosque, temple, synagogue, shrine'**
  String get placeTypeHintPray;

  /// No description provided for @placeTypeHintLearnSee.
  ///
  /// In en, this message translates to:
  /// **'museum, gallery, library, aquarium, observatory'**
  String get placeTypeHintLearnSee;

  /// No description provided for @placeTypeHintBuy.
  ///
  /// In en, this message translates to:
  /// **'shop, market, mall, boutique, stall'**
  String get placeTypeHintBuy;

  /// No description provided for @placeTypeHintPlayWatch.
  ///
  /// In en, this message translates to:
  /// **'stadium, gym, arena, court, bowling alley'**
  String get placeTypeHintPlayWatch;

  /// No description provided for @placeTypeHintNature.
  ///
  /// In en, this message translates to:
  /// **'beach, park, forest, mountain, waterfall'**
  String get placeTypeHintNature;

  /// No description provided for @placeTypeHintTransport.
  ///
  /// In en, this message translates to:
  /// **'airport, train station, bus stop, ferry terminal'**
  String get placeTypeHintTransport;

  /// No description provided for @placeTypeHintHealBathe.
  ///
  /// In en, this message translates to:
  /// **'spa, hot spring, pool, sauna, bathhouse'**
  String get placeTypeHintHealBathe;

  /// No description provided for @placeTypeHintEntertainment.
  ///
  /// In en, this message translates to:
  /// **'theater, cinema, concert hall, nightclub'**
  String get placeTypeHintEntertainment;

  /// No description provided for @placeTypeHintSight.
  ///
  /// In en, this message translates to:
  /// **'monument, viewpoint, castle, square, ruin'**
  String get placeTypeHintSight;

  /// No description provided for @recommendedTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommended time to spend'**
  String get recommendedTimeLabel;

  /// No description provided for @timeToSpendHelp.
  ///
  /// In en, this message translates to:
  /// **'Roughly how long you expect to stay here. Tap to set days, hours, and minutes.'**
  String get timeToSpendHelp;

  /// No description provided for @stopIsFree.
  ///
  /// In en, this message translates to:
  /// **'This stop is free'**
  String get stopIsFree;

  /// No description provided for @freeHelp.
  ///
  /// In en, this message translates to:
  /// **'Toggle on if visiting this place costs nothing.'**
  String get freeHelp;

  /// No description provided for @costLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get costLabel;

  /// No description provided for @costHelp.
  ///
  /// In en, this message translates to:
  /// **'Approximate cost per person, in the itinerary\'s currency.'**
  String get costHelp;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @thoughtsLabel.
  ///
  /// In en, this message translates to:
  /// **'Thoughts'**
  String get thoughtsLabel;

  /// No description provided for @thoughtsHelp.
  ///
  /// In en, this message translates to:
  /// **'Your personal take on this stop — what to expect, what you loved, things to skip, opening tips. Use the toolbar to add bold, italic, headings, or bullet lists.'**
  String get thoughtsHelp;

  /// No description provided for @annotationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Annotations'**
  String get annotationsLabel;

  /// No description provided for @annotationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Short tagged notes (advice, caution, avoid, info) attached to this stop. Useful for warnings or tips.'**
  String get annotationsHelp;

  /// No description provided for @saveChangesButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesButton;

  /// No description provided for @addStopButton.
  ///
  /// In en, this message translates to:
  /// **'Add Stop'**
  String get addStopButton;

  /// No description provided for @deleteStopButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Stop'**
  String get deleteStopButton;

  /// No description provided for @timeToSpendModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to spend'**
  String get timeToSpendModalTitle;

  /// No description provided for @editTransitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transit'**
  String get editTransitTitle;

  /// No description provided for @addTransitTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Transit'**
  String get addTransitTitle;

  /// No description provided for @updateTransitButton.
  ///
  /// In en, this message translates to:
  /// **'Update Transit'**
  String get updateTransitButton;

  /// No description provided for @transportModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get transportModeLabel;

  /// No description provided for @transportModeHelp.
  ///
  /// In en, this message translates to:
  /// **'How you travel on this leg (walk, bus, train, ferry, etc.). Some modes reveal extra fields for line and direction.'**
  String get transportModeHelp;

  /// No description provided for @transitLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line (optional)'**
  String get transitLineLabel;

  /// No description provided for @transitLineHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. The line number or name (e.g. \"Bus 42\", \"M1\").'**
  String get transitLineHelp;

  /// No description provided for @transitDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction (optional)'**
  String get transitDirectionLabel;

  /// No description provided for @transitDirectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Where the line is headed (e.g. \"Northbound\", \"Châtelet\").'**
  String get transitDirectionHelp;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @durationHelp.
  ///
  /// In en, this message translates to:
  /// **'How long this leg takes in hours and minutes.'**
  String get durationHelp;

  /// No description provided for @legCostHelp.
  ///
  /// In en, this message translates to:
  /// **'Approximate cost in the itinerary\'s currency. Disabled when \"Free\" is on.'**
  String get legCostHelp;

  /// No description provided for @hoursLabel.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hoursLabel;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesLabel;

  /// No description provided for @freeLegLabel.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get freeLegLabel;

  /// No description provided for @freeLegHelp.
  ///
  /// In en, this message translates to:
  /// **'Toggle on if this leg costs nothing (walking, included transfer, etc.).'**
  String get freeLegHelp;

  /// No description provided for @legThoughtsLabel.
  ///
  /// In en, this message translates to:
  /// **'Thoughts (optional)'**
  String get legThoughtsLabel;

  /// No description provided for @legThoughtsHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Anything useful to know about this leg — booking tips, transfer instructions, where to sit, ticket cost surprises.'**
  String get legThoughtsHelp;

  /// No description provided for @annotationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get annotationTypeLabel;

  /// No description provided for @annotationTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'Advice: a helpful tip. Caution: be careful. Avoid: don\'t go. Info: a neutral note.'**
  String get annotationTypeHelp;

  /// No description provided for @annotationAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get annotationAdvice;

  /// No description provided for @annotationCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get annotationCaution;

  /// No description provided for @annotationAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get annotationAvoid;

  /// No description provided for @annotationInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get annotationInfo;

  /// No description provided for @annotationContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Content *'**
  String get annotationContentLabel;

  /// No description provided for @annotationContentHelp.
  ///
  /// In en, this message translates to:
  /// **'Describe your advice, caution, warning, or note in one or two sentences.'**
  String get annotationContentHelp;

  /// No description provided for @annotationContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Content is required'**
  String get annotationContentRequired;

  /// No description provided for @editAnnotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit annotation'**
  String get editAnnotationTitle;

  /// No description provided for @addAnnotationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add annotation'**
  String get addAnnotationDialogTitle;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @itineraryChangedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Itinerary changed elsewhere — close and reopen to see the latest order.'**
  String get itineraryChangedElsewhere;

  /// No description provided for @moveStopFull.
  ///
  /// In en, this message translates to:
  /// **'Full {max}/{max}'**
  String moveStopFull(int max);

  /// No description provided for @removeRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove your rating?'**
  String get removeRatingTitle;

  /// No description provided for @removeRatingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your rating will be deleted and the average will update for everyone viewing this itinerary.'**
  String get removeRatingMessage;

  /// No description provided for @rateItineraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate this itinerary'**
  String get rateItineraryTitle;

  /// No description provided for @overallRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Overall *'**
  String get overallRatingLabel;

  /// No description provided for @overallRatingHelp.
  ///
  /// In en, this message translates to:
  /// **'Required. Your overall rating of this itinerary, from 1 to 5 stars.'**
  String get overallRatingHelp;

  /// No description provided for @ratingThanksMessage.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your rating helps others.'**
  String get ratingThanksMessage;

  /// No description provided for @yourImpressionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your impression (optional)'**
  String get yourImpressionLabel;

  /// No description provided for @yourImpressionHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Share what stood out — highlights, regrets, who you\'d recommend it to. Use the toolbar to add bold, italic, headings, or bullet lists.'**
  String get yourImpressionHelp;

  /// No description provided for @removeMyRatingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove my rating'**
  String get removeMyRatingTooltip;

  /// No description provided for @wantToShareMore.
  ///
  /// In en, this message translates to:
  /// **'Want to share more? (optional)'**
  String get wantToShareMore;

  /// No description provided for @safetyLabel.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safetyLabel;

  /// No description provided for @safetyHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. How safe you felt during this trip.'**
  String get safetyHelp;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceLabel;

  /// No description provided for @experienceHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. How enjoyable and memorable the trip was.'**
  String get experienceHelp;

  /// No description provided for @accessibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilityLabel;

  /// No description provided for @accessibilityHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. How accessible the itinerary is (mobility, language, signage).'**
  String get accessibilityHelp;

  /// No description provided for @familyFriendlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family-friendly'**
  String get familyFriendlyLabel;

  /// No description provided for @familyFriendlyHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. How suitable the trip is for families with children.'**
  String get familyFriendlyHelp;

  /// No description provided for @crowdednessLabel.
  ///
  /// In en, this message translates to:
  /// **'Uncrowded'**
  String get crowdednessLabel;

  /// No description provided for @crowdednessHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. How uncrowded and spacious it felt — 5 = pleasantly uncrowded, 1 = overcrowded.'**
  String get crowdednessHelp;

  /// Toggle label to reveal hidden optional fields on the stop/itinerary creation form
  ///
  /// In en, this message translates to:
  /// **'Show optional fields'**
  String get showOptionalFields;

  /// Toggle label to hide optional fields again on the stop/itinerary creation form
  ///
  /// In en, this message translates to:
  /// **'Hide optional fields'**
  String get hideOptionalFields;

  /// No description provided for @transportModeWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get transportModeWalk;

  /// No description provided for @transportModeBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get transportModeBus;

  /// No description provided for @transportModeTram.
  ///
  /// In en, this message translates to:
  /// **'Tram'**
  String get transportModeTram;

  /// No description provided for @transportModeMetro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get transportModeMetro;

  /// No description provided for @transportModeTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get transportModeTrain;

  /// No description provided for @transportModeTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get transportModeTaxi;

  /// No description provided for @transportModeUber.
  ///
  /// In en, this message translates to:
  /// **'Uber'**
  String get transportModeUber;

  /// No description provided for @transportModeBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get transportModeBike;

  /// No description provided for @transportModeFerry.
  ///
  /// In en, this message translates to:
  /// **'Ferry'**
  String get transportModeFerry;

  /// No description provided for @transportModeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get transportModeCar;

  /// No description provided for @transportModeAirplane.
  ///
  /// In en, this message translates to:
  /// **'Airplane'**
  String get transportModeAirplane;

  /// No description provided for @dimensionOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get dimensionOverall;

  /// No description provided for @dimensionOverallDesc.
  ///
  /// In en, this message translates to:
  /// **'General impression'**
  String get dimensionOverallDesc;

  /// No description provided for @dimensionSafetyDesc.
  ///
  /// In en, this message translates to:
  /// **'How safe you felt throughout'**
  String get dimensionSafetyDesc;

  /// No description provided for @dimensionExperienceDesc.
  ///
  /// In en, this message translates to:
  /// **'Quality of the overall experience'**
  String get dimensionExperienceDesc;

  /// No description provided for @dimensionAccessibilityDesc.
  ///
  /// In en, this message translates to:
  /// **'Ease of access for all abilities'**
  String get dimensionAccessibilityDesc;

  /// No description provided for @dimensionFamilyFriendlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Suitability for children and families'**
  String get dimensionFamilyFriendlyDesc;

  /// No description provided for @dimensionCrowdednessDesc.
  ///
  /// In en, this message translates to:
  /// **'How uncrowded and spacious it felt'**
  String get dimensionCrowdednessDesc;

  /// No description provided for @dimensionRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'{label} Rating'**
  String dimensionRatingTitle(String label);

  /// No description provided for @noRatingsYetFor.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet for {label}'**
  String noRatingsYetFor(String label);

  /// No description provided for @basedOnRatings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Based on {count} rating} other{Based on {count} ratings}}'**
  String basedOnRatings(int count);

  /// No description provided for @ratersLabel.
  ///
  /// In en, this message translates to:
  /// **'Raters'**
  String get ratersLabel;

  /// No description provided for @annotationAdviceDesc.
  ///
  /// In en, this message translates to:
  /// **'Something useful or pro-tip.'**
  String get annotationAdviceDesc;

  /// No description provided for @annotationCautionDesc.
  ///
  /// In en, this message translates to:
  /// **'Pay attention — surprises possible.'**
  String get annotationCautionDesc;

  /// No description provided for @annotationAvoidDesc.
  ///
  /// In en, this message translates to:
  /// **'Don\'t do this. Save your time.'**
  String get annotationAvoidDesc;

  /// No description provided for @annotationInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'A neutral fact worth knowing.'**
  String get annotationInfoDesc;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownUser;

  /// No description provided for @timeAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}mo ago'**
  String timeAgoMonths(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String timeAgoDays(int count);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}min ago'**
  String timeAgoMinutes(int count);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @yearsAbbrev.
  ///
  /// In en, this message translates to:
  /// **'y'**
  String get yearsAbbrev;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @transitLabel.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get transitLabel;

  /// No description provided for @noLegsYetTapAdd.
  ///
  /// In en, this message translates to:
  /// **'No legs yet. Tap ＋ to add.'**
  String get noLegsYetTapAdd;

  /// No description provided for @segmentNeedsOneLeg.
  ///
  /// In en, this message translates to:
  /// **'A segment needs at least one leg. Delete the segment instead.'**
  String get segmentNeedsOneLeg;

  /// No description provided for @fromStopName.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromStopName(String name);

  /// No description provided for @toStopName.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String toStopName(String name);

  /// No description provided for @visibilityPublicDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can view.'**
  String get visibilityPublicDesc;

  /// No description provided for @visibilityFollowersDesc.
  ///
  /// In en, this message translates to:
  /// **'Only people who follow you.'**
  String get visibilityFollowersDesc;

  /// No description provided for @visibilityRestrictedDesc.
  ///
  /// In en, this message translates to:
  /// **'Only people you allow.'**
  String get visibilityRestrictedDesc;

  /// No description provided for @visibilityOnlyMeDesc.
  ///
  /// In en, this message translates to:
  /// **'Just you.'**
  String get visibilityOnlyMeDesc;

  /// No description provided for @saveItineraryFirstAllowlist.
  ///
  /// In en, this message translates to:
  /// **'Save the itinerary first, then manage your allowlist from the edit screen.'**
  String get saveItineraryFirstAllowlist;

  /// No description provided for @allowlistLabel.
  ///
  /// In en, this message translates to:
  /// **'Allowlist'**
  String get allowlistLabel;

  /// No description provided for @personCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person} other{{count} people}}'**
  String personCount(int count);

  /// No description provided for @removedFromAllowlist.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} from allowlist'**
  String removedFromAllowlist(String name);

  /// No description provided for @addPeople.
  ///
  /// In en, this message translates to:
  /// **'Add people'**
  String get addPeople;

  /// No description provided for @otherOption.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherOption;

  /// No description provided for @thisItineraryFallback.
  ///
  /// In en, this message translates to:
  /// **'this itinerary'**
  String get thisItineraryFallback;

  /// No description provided for @discardReorderMessage.
  ///
  /// In en, this message translates to:
  /// **'Your reorder will not be saved.'**
  String get discardReorderMessage;

  /// No description provided for @unnamedStop.
  ///
  /// In en, this message translates to:
  /// **'(unnamed)'**
  String get unnamedStop;

  /// No description provided for @transitSegmentsWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 transit segment will be deleted} other{{count} transit segments will be deleted}}'**
  String transitSegmentsWillBeDeleted(int count);

  /// No description provided for @andMoreCount.
  ///
  /// In en, this message translates to:
  /// **'… and {count} more'**
  String andMoreCount(int count);

  /// No description provided for @segmentToWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'→ {name}  —  segment will be deleted'**
  String segmentToWillBeDeleted(String name);

  /// No description provided for @messageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageLabel;

  /// No description provided for @annotationKeepShortHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it short — under 200 characters reads best on small screens.'**
  String get annotationKeepShortHint;

  /// No description provided for @transportModeSection.
  ///
  /// In en, this message translates to:
  /// **'Transport mode'**
  String get transportModeSection;

  /// No description provided for @lineDirectionSection.
  ///
  /// In en, this message translates to:
  /// **'Line & direction'**
  String get lineDirectionSection;

  /// No description provided for @durationCostSection.
  ///
  /// In en, this message translates to:
  /// **'Duration & cost'**
  String get durationCostSection;

  /// No description provided for @allRatersLabel.
  ///
  /// In en, this message translates to:
  /// **'All raters'**
  String get allRatersLabel;

  /// No description provided for @travelersRatedThis.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} traveler rated this} other{{count} travelers rated this}}'**
  String travelersRatedThis(int count);

  /// No description provided for @byDimensionLabel.
  ///
  /// In en, this message translates to:
  /// **'By dimension'**
  String get byDimensionLabel;

  /// No description provided for @notEnoughRatings.
  ///
  /// In en, this message translates to:
  /// **'Not enough ratings'**
  String get notEnoughRatings;

  /// No description provided for @youRatedThis.
  ///
  /// In en, this message translates to:
  /// **'You rated this'**
  String get youRatedThis;

  /// No description provided for @changeButton.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeButton;

  /// No description provided for @hideReview.
  ///
  /// In en, this message translates to:
  /// **'Hide review'**
  String get hideReview;

  /// No description provided for @readReview.
  ///
  /// In en, this message translates to:
  /// **'Read review'**
  String get readReview;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @viewLess.
  ///
  /// In en, this message translates to:
  /// **'view less'**
  String get viewLess;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'... view more'**
  String get viewMore;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image is too large (max 10 MB).'**
  String get imageTooLarge;

  /// No description provided for @couldNotLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not load image. Please try another.'**
  String get couldNotLoadImage;

  /// No description provided for @imageFormatUnsupported.
  ///
  /// In en, this message translates to:
  /// **'{format} images can\'t be opened here. Choose a JPEG, PNG or WebP image.'**
  String imageFormatUnsupported(String format);

  /// No description provided for @imageFormatUnknown.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be opened as an image. Choose a JPEG, PNG or WebP image.'**
  String get imageFormatUnknown;

  /// No description provided for @pinchToZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom · Drag to reposition'**
  String get pinchToZoomHint;

  /// No description provided for @rotateImageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rotate 90°'**
  String get rotateImageTooltip;

  /// No description provided for @addCoverImage.
  ///
  /// In en, this message translates to:
  /// **'Add a cover image'**
  String get addCoverImage;

  /// No description provided for @coverOptionalMapFallback.
  ///
  /// In en, this message translates to:
  /// **'Optional — the map will be used otherwise.'**
  String get coverOptionalMapFallback;

  /// No description provided for @noCoverImage.
  ///
  /// In en, this message translates to:
  /// **'No cover image'**
  String get noCoverImage;

  /// No description provided for @mapTapToPlacePin.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to place a pin'**
  String get mapTapToPlacePin;

  /// No description provided for @mapTapToMovePin.
  ///
  /// In en, this message translates to:
  /// **'Tap elsewhere to move the pin, then tap Confirm'**
  String get mapTapToMovePin;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get mapUseMyLocation;

  /// No description provided for @mapSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places found.'**
  String get mapSearchNoResults;

  /// No description provided for @mapSearchThisArea.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get mapSearchThisArea;

  /// No description provided for @mapUnnamedPlace.
  ///
  /// In en, this message translates to:
  /// **'Unnamed location'**
  String get mapUnnamedPlace;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionDenied;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled'**
  String get locationServiceDisabled;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location'**
  String get locationUnavailable;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locationOpenSettings;

  /// No description provided for @nothingToPreview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to preview yet.'**
  String get nothingToPreview;

  /// No description provided for @rateOverallFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Rate your overall impression. Once you do, you can share more.'**
  String get rateOverallFirstHint;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Discover & share travel itineraries\ncrafted by real explorers'**
  String get splashTagline;

  /// No description provided for @splashMotto.
  ///
  /// In en, this message translates to:
  /// **'Explore the world, one route at a time'**
  String get splashMotto;

  /// No description provided for @tripsPillLabel.
  ///
  /// In en, this message translates to:
  /// **'trips'**
  String get tripsPillLabel;

  /// No description provided for @stopsPillLabel.
  ///
  /// In en, this message translates to:
  /// **'stops'**
  String get stopsPillLabel;

  /// No description provided for @travelledPillLabel.
  ///
  /// In en, this message translates to:
  /// **'travelled'**
  String get travelledPillLabel;

  /// No description provided for @stopFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopFallbackName;

  /// No description provided for @stopWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Stop {n}'**
  String stopWithNumber(int n);

  /// No description provided for @undoLabel.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLabel;

  /// No description provided for @updateYourRating.
  ///
  /// In en, this message translates to:
  /// **'Update your rating'**
  String get updateYourRating;

  /// Label of the side button that adds a parallel stop (alternative) to the same track. The leading '//' is the parallel symbol and must be kept in every locale; only the noun is translated.
  ///
  /// In en, this message translates to:
  /// **'// stop'**
  String get addParallelStopLabel;

  /// No description provided for @aStopFallback.
  ///
  /// In en, this message translates to:
  /// **'A stop'**
  String get aStopFallback;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @noLocationSet.
  ///
  /// In en, this message translates to:
  /// **'No location set'**
  String get noLocationSet;

  /// No description provided for @latitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitudeLabel;

  /// No description provided for @invalidLatitudeError.
  ///
  /// In en, this message translates to:
  /// **'Latitude must be a number between -90 and 90'**
  String get invalidLatitudeError;

  /// No description provided for @invalidLongitudeError.
  ///
  /// In en, this message translates to:
  /// **'Longitude must be a number between -180 and 180'**
  String get invalidLongitudeError;

  /// No description provided for @coordinatesPairRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter both latitude and longitude'**
  String get coordinatesPairRequiredError;

  /// No description provided for @detailsSection.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsSection;

  /// No description provided for @selectLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Select languages'**
  String get selectLanguagesTitle;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @alreadyInItinerary.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in this itinerary.'**
  String alreadyInItinerary(String name);

  /// No description provided for @stopNumberOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Stop {n} of {total}'**
  String stopNumberOfTotal(int n, int total);

  /// No description provided for @shareCaption.
  ///
  /// In en, this message translates to:
  /// **'Check out \"{title}\" on Ntripi — {stops}, {duration}'**
  String shareCaption(String title, String stops, String duration);

  /// No description provided for @shareProfileCaption.
  ///
  /// In en, this message translates to:
  /// **'{name} on Ntripi — see where they\'ve been'**
  String shareProfileCaption(String name);

  /// No description provided for @apiErrorNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in.'**
  String get apiErrorNotAuthenticated;

  /// No description provided for @apiErrorAccountDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deactivated.'**
  String get apiErrorAccountDeactivated;

  /// No description provided for @apiErrorEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Verify your email via Google to do this.'**
  String get apiErrorEmailUnverified;

  /// No description provided for @apiErrorItineraryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Itinerary not found.'**
  String get apiErrorItineraryNotFound;

  /// No description provided for @apiErrorItineraryNotOwner.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to modify this itinerary.'**
  String get apiErrorItineraryNotOwner;

  /// No description provided for @apiErrorIfMatchRequired.
  ///
  /// In en, this message translates to:
  /// **'This change could not be saved — please reload and try again.'**
  String get apiErrorIfMatchRequired;

  /// No description provided for @apiErrorItineraryStale.
  ///
  /// In en, this message translates to:
  /// **'The itinerary was modified — please reload.'**
  String get apiErrorItineraryStale;

  /// No description provided for @apiErrorGoogleTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid Google token.'**
  String get apiErrorGoogleTokenInvalid;

  /// No description provided for @apiErrorGoogleAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'That Google account doesn\'t match this one. Choose the account you signed up with.'**
  String get apiErrorGoogleAccountMismatch;

  /// Server 409 google_email_unverified on Google sign-in: an Ntripi account already uses the address and Google has not verified it, so the Google account is not let in.
  ///
  /// In en, this message translates to:
  /// **'An Ntripi account already uses this email address, and Google hasn\'t verified that it\'s yours. Sign in with your password, or verify the address in your Google account and try again.'**
  String get apiErrorGoogleEmailUnverified;

  /// No description provided for @apiErrorInvalidGrant.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get apiErrorInvalidGrant;

  /// No description provided for @apiErrorStopNotFound.
  ///
  /// In en, this message translates to:
  /// **'Stop not found.'**
  String get apiErrorStopNotFound;

  /// No description provided for @apiErrorTrackNotFound.
  ///
  /// In en, this message translates to:
  /// **'Track not found, or it doesn\'t belong to this itinerary.'**
  String get apiErrorTrackNotFound;

  /// No description provided for @apiErrorSegmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transit segment not found.'**
  String get apiErrorSegmentNotFound;

  /// No description provided for @apiErrorLegNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transport leg not found.'**
  String get apiErrorLegNotFound;

  /// No description provided for @apiErrorItineraryAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this itinerary.'**
  String get apiErrorItineraryAccessDenied;

  /// No description provided for @apiErrorAllowlistRestrictedOnly.
  ///
  /// In en, this message translates to:
  /// **'The allowlist only applies to restricted itineraries.'**
  String get apiErrorAllowlistRestrictedOnly;

  /// No description provided for @apiErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found.'**
  String get apiErrorUserNotFound;

  /// No description provided for @apiErrorAllowlistUserExists.
  ///
  /// In en, this message translates to:
  /// **'This user already has access.'**
  String get apiErrorAllowlistUserExists;

  /// No description provided for @apiErrorAllowlistUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found in the allowlist.'**
  String get apiErrorAllowlistUserNotFound;

  /// No description provided for @apiErrorRankCollision.
  ///
  /// In en, this message translates to:
  /// **'Ordering conflict — please retry.'**
  String get apiErrorRankCollision;

  /// No description provided for @apiErrorAnnotationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Annotation not found.'**
  String get apiErrorAnnotationNotFound;

  /// No description provided for @apiErrorRatingNotFound.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t rated this itinerary.'**
  String get apiErrorRatingNotFound;

  /// No description provided for @apiErrorSegmentAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A segment already connects these two stops.'**
  String get apiErrorSegmentAlreadyExists;

  /// No description provided for @apiErrorIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get apiErrorIncorrectPassword;

  /// No description provided for @apiErrorLoginInvalid.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email/username or password.'**
  String get apiErrorLoginInvalid;

  /// No description provided for @apiErrorCannotFollowSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot follow yourself.'**
  String get apiErrorCannotFollowSelf;

  /// No description provided for @apiErrorNotFollowing.
  ///
  /// In en, this message translates to:
  /// **'You are not following this user.'**
  String get apiErrorNotFollowing;

  /// No description provided for @apiErrorFollowRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Follow request not found.'**
  String get apiErrorFollowRequestNotFound;

  /// No description provided for @apiErrorFollowRequestAlreadyAccepted.
  ///
  /// In en, this message translates to:
  /// **'This follow request has already been accepted.'**
  String get apiErrorFollowRequestAlreadyAccepted;

  /// No description provided for @apiErrorCannotRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'You cannot reject this follow request.'**
  String get apiErrorCannotRejectRequest;

  /// No description provided for @apiErrorAccountPrivate.
  ///
  /// In en, this message translates to:
  /// **'This account is private.'**
  String get apiErrorAccountPrivate;

  /// No description provided for @apiErrorTosRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service to register.'**
  String get apiErrorTosRequired;

  /// No description provided for @apiErrorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get apiErrorUsernameTaken;

  /// No description provided for @apiErrorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get apiErrorEmailTaken;

  /// No description provided for @apiErrorEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This email address can\'t be used to create an account.'**
  String get apiErrorEmailUnavailable;

  /// No description provided for @reportItineraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this itinerary'**
  String get reportItineraryTitle;

  /// No description provided for @reportItineraryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportItineraryTooltip;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonNsfw.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual content'**
  String get reportReasonNsfw;

  /// No description provided for @reportReasonViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence'**
  String get reportReasonViolence;

  /// No description provided for @reportReasonHateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reportReasonHateSpeech;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright infringement'**
  String get reportReasonCopyright;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get reportNotesHint;

  /// No description provided for @reportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmit;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll review this report.'**
  String get reportThanks;

  /// No description provided for @apiErrorReportOwnContent.
  ///
  /// In en, this message translates to:
  /// **'You can\'t report your own content.'**
  String get apiErrorReportOwnContent;

  /// No description provided for @apiErrorReportRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many reports. Please try again later.'**
  String get apiErrorReportRateLimited;

  /// No description provided for @apiErrorPlaceSearchRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used this hour\'s Google searches. Try again later, or paste a Google Maps link.'**
  String get apiErrorPlaceSearchRateLimited;

  /// No description provided for @apiErrorPlaceSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google search isn\'t available right now. You can paste a Google Maps link instead.'**
  String get apiErrorPlaceSearchUnavailable;

  /// No description provided for @imageBlockedNsfw.
  ///
  /// In en, this message translates to:
  /// **'This image appears to contain content that isn\'t allowed.'**
  String get imageBlockedNsfw;

  /// No description provided for @apiErrorImageModerationRejected.
  ///
  /// In en, this message translates to:
  /// **'This image can\'t be uploaded because it may contain prohibited content.'**
  String get apiErrorImageModerationRejected;

  /// No description provided for @suspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended'**
  String get suspendedTitle;

  /// No description provided for @suspendedMessage.
  ///
  /// In en, this message translates to:
  /// **'A moderator has suspended this account for breaking our community guidelines. You can\'t sign in while the suspension is active.'**
  String get suspendedMessage;

  /// No description provided for @suspendedAppealButton.
  ///
  /// In en, this message translates to:
  /// **'Appeal this decision'**
  String get suspendedAppealButton;

  /// No description provided for @suspendedBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get suspendedBackToLogin;

  /// No description provided for @hiddenBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden by a moderator'**
  String get hiddenBannerTitle;

  /// No description provided for @hiddenBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this itinerary. It won\'t appear in the feed, in search, or on its share page. You can appeal from Account status in settings.'**
  String get hiddenBannerMessage;

  /// No description provided for @hiddenReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this review. It won\'t appear on the itinerary or count towards its rating.'**
  String get hiddenReviewMessage;

  /// No description provided for @hiddenProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Only you can see your display name and bio. Other people see your @username instead.'**
  String get hiddenProfileMessage;

  /// No description provided for @accountStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get accountStatusTitle;

  /// No description provided for @violationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No moderation actions on your account.'**
  String get violationsEmpty;

  /// No description provided for @violationHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get violationHidden;

  /// No description provided for @violationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get violationRemoved;

  /// No description provided for @violationWarned.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get violationWarned;

  /// No description provided for @violationBanned.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get violationBanned;

  /// No description provided for @violationOther.
  ///
  /// In en, this message translates to:
  /// **'Moderation action'**
  String get violationOther;

  /// No description provided for @violationLifted.
  ///
  /// In en, this message translates to:
  /// **'Lifted'**
  String get violationLifted;

  /// No description provided for @appealPending.
  ///
  /// In en, this message translates to:
  /// **'Appeal under review'**
  String get appealPending;

  /// No description provided for @appealRejected.
  ///
  /// In en, this message translates to:
  /// **'Appeal rejected'**
  String get appealRejected;

  /// No description provided for @appealRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get appealRestored;

  /// No description provided for @appealReduced.
  ///
  /// In en, this message translates to:
  /// **'Penalty reduced'**
  String get appealReduced;

  /// No description provided for @appealAvailable.
  ///
  /// In en, this message translates to:
  /// **'Appeal available'**
  String get appealAvailable;

  /// No description provided for @appealSubmit.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get appealSubmit;

  /// No description provided for @appealSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Appeal submitted. We\'ll email you the outcome.'**
  String get appealSubmitted;

  /// No description provided for @appealFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal this decision'**
  String get appealFormTitle;

  /// No description provided for @appealFormMessage.
  ///
  /// In en, this message translates to:
  /// **'Explain why you believe this was incorrect. A moderator will review it.'**
  String get appealFormMessage;

  /// No description provided for @appealReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Your explanation'**
  String get appealReasonLabel;

  /// No description provided for @appealReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please explain why you\'re appealing.'**
  String get appealReasonRequired;

  /// No description provided for @appealCooldownUntil.
  ///
  /// In en, this message translates to:
  /// **'You can appeal again after {date}.'**
  String appealCooldownUntil(String date);

  /// No description provided for @apiErrorAppealPending.
  ///
  /// In en, this message translates to:
  /// **'You already have an appeal pending for this item.'**
  String get apiErrorAppealPending;

  /// No description provided for @apiErrorAppealCooldown.
  ///
  /// In en, this message translates to:
  /// **'You can only appeal this item again 30 days after a rejected appeal.'**
  String get apiErrorAppealCooldown;

  /// No description provided for @apiErrorAppealTargetNotFound.
  ///
  /// In en, this message translates to:
  /// **'There is no moderation action to appeal here.'**
  String get apiErrorAppealTargetNotFound;

  /// No description provided for @apiErrorTextModerationRejected.
  ///
  /// In en, this message translates to:
  /// **'This text may violate the community guidelines, so it wasn\'t saved. Please edit it and try again.'**
  String get apiErrorTextModerationRejected;

  /// No description provided for @apiErrorCannotBlockSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t block yourself.'**
  String get apiErrorCannotBlockSelf;

  /// No description provided for @moderationRejectedBecause.
  ///
  /// In en, this message translates to:
  /// **'This text wasn\'t saved because it may contain {reason}. Please edit it and try again.'**
  String moderationRejectedBecause(String reason);

  /// No description provided for @moderationCategoryMinors.
  ///
  /// In en, this message translates to:
  /// **'content involving minors'**
  String get moderationCategoryMinors;

  /// No description provided for @moderationCategorySexual.
  ///
  /// In en, this message translates to:
  /// **'sexual content'**
  String get moderationCategorySexual;

  /// No description provided for @moderationCategoryHate.
  ///
  /// In en, this message translates to:
  /// **'hate speech'**
  String get moderationCategoryHate;

  /// No description provided for @moderationCategoryHarassment.
  ///
  /// In en, this message translates to:
  /// **'harassment'**
  String get moderationCategoryHarassment;

  /// No description provided for @moderationCategoryViolence.
  ///
  /// In en, this message translates to:
  /// **'violent content'**
  String get moderationCategoryViolence;

  /// No description provided for @moderationCategorySelfHarm.
  ///
  /// In en, this message translates to:
  /// **'content about self-harm'**
  String get moderationCategorySelfHarm;

  /// No description provided for @moderationCategoryIllicit.
  ///
  /// In en, this message translates to:
  /// **'illegal activity'**
  String get moderationCategoryIllicit;

  /// No description provided for @reportReasonCsam.
  ///
  /// In en, this message translates to:
  /// **'Child sexual abuse material'**
  String get reportReasonCsam;

  /// No description provided for @reportReasonSexualContent.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual content'**
  String get reportReasonSexualContent;

  /// No description provided for @reportReasonViolenceThreat.
  ///
  /// In en, this message translates to:
  /// **'Violence or threats'**
  String get reportReasonViolenceThreat;

  /// No description provided for @reportContent.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportContent;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report this account'**
  String get reportUser;

  /// No description provided for @reportStop.
  ///
  /// In en, this message translates to:
  /// **'Report this stop'**
  String get reportStop;

  /// No description provided for @reportReview.
  ///
  /// In en, this message translates to:
  /// **'Report this review'**
  String get reportReview;

  /// No description provided for @reportAnnotation.
  ///
  /// In en, this message translates to:
  /// **'Report this annotation'**
  String get reportAnnotation;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockUser;

  /// No description provided for @blockUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Block @{username}?'**
  String blockUserTitle(String username);

  /// No description provided for @blockUserMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see each other\'s trips or profiles, and neither of you can follow the other. They won\'t be told.'**
  String get blockUserMessage;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked accounts'**
  String get blockedUsers;

  /// No description provided for @blockedUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedUsersEmpty;

  /// No description provided for @profileUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Account unavailable'**
  String get profileUnavailableTitle;

  /// No description provided for @profileUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This account doesn\'t exist or is no longer available.'**
  String get profileUnavailableMessage;

  /// No description provided for @itineraryNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You can\'t open this itinerary'**
  String get itineraryNoAccessTitle;

  /// No description provided for @itineraryNoAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Only the people its owner shares it with can open it. If they meant you to see it, ask them to share it with you.'**
  String get itineraryNoAccessMessage;

  /// No description provided for @itineraryUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This itinerary isn\'t available'**
  String get itineraryUnavailableTitle;

  /// No description provided for @itineraryUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted, or the link may be wrong.'**
  String get itineraryUnavailableMessage;

  /// No description provided for @blockedUserRemoved.
  ///
  /// In en, this message translates to:
  /// **'Unblocked @{username}.'**
  String blockedUserRemoved(String username);

  /// No description provided for @blockedUserAdded.
  ///
  /// In en, this message translates to:
  /// **'Blocked @{username}.'**
  String blockedUserAdded(String username);

  /// No description provided for @abuseContact.
  ///
  /// In en, this message translates to:
  /// **'Report abuse'**
  String get abuseContact;

  /// No description provided for @abuseContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email us about harmful content'**
  String get abuseContactSubtitle;

  /// No description provided for @communityGuidelines.
  ///
  /// In en, this message translates to:
  /// **'Community guidelines'**
  String get communityGuidelines;

  /// No description provided for @moderationHintTitle.
  ///
  /// In en, this message translates to:
  /// **'This might read as offensive'**
  String get moderationHintTitle;

  /// No description provided for @moderationHintBody.
  ///
  /// In en, this message translates to:
  /// **'You can post it anyway — this is only a heads-up, not a block.'**
  String get moderationHintBody;

  /// No description provided for @hiddenAppealAction.
  ///
  /// In en, this message translates to:
  /// **'Ask us to review this'**
  String get hiddenAppealAction;

  /// No description provided for @hiddenBannerReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String hiddenBannerReason(String reason);

  /// No description provided for @bugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get bugReportTitle;

  /// No description provided for @bugReportHint.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get bugReportHint;

  /// No description provided for @bugReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get bugReportSubmit;

  /// No description provided for @bugReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll look into it.'**
  String get bugReportThanks;

  /// No description provided for @bugReportAttachmentNotice.
  ///
  /// In en, this message translates to:
  /// **'Your screenshot and device details are attached.'**
  String get bugReportAttachmentNotice;

  /// No description provided for @bugReportCategoryCrash.
  ///
  /// In en, this message translates to:
  /// **'The app froze or closed'**
  String get bugReportCategoryCrash;

  /// No description provided for @bugReportCategoryVisual.
  ///
  /// In en, this message translates to:
  /// **'Something looks wrong'**
  String get bugReportCategoryVisual;

  /// No description provided for @bugReportCategoryData.
  ///
  /// In en, this message translates to:
  /// **'Wrong or missing information'**
  String get bugReportCategoryData;

  /// No description provided for @bugReportCategorySlow.
  ///
  /// In en, this message translates to:
  /// **'Too slow'**
  String get bugReportCategorySlow;

  /// No description provided for @bugReportCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get bugReportCategoryOther;

  /// No description provided for @bugReportNavigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get bugReportNavigate;

  /// No description provided for @bugReportDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get bugReportDraw;

  /// No description provided for @settingsReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get settingsReportBug;

  /// No description provided for @settingsShakeToReport.
  ///
  /// In en, this message translates to:
  /// **'Shake to report'**
  String get settingsShakeToReport;

  /// No description provided for @settingsShakeToReportDetail.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone to report a problem'**
  String get settingsShakeToReportDetail;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.\nFollows, ratings and saves will show up here.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent · {count}'**
  String notificationsCountLabel(int count);

  /// No description provided for @notificationSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get notificationSomeone;

  /// No description provided for @notificationGeneric.
  ///
  /// In en, this message translates to:
  /// **'You have a new notification.'**
  String get notificationGeneric;

  /// No description provided for @notificationTapForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap for details and to appeal'**
  String get notificationTapForDetails;

  /// No description provided for @notificationFollowRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to follow you'**
  String notificationFollowRequest(String name);

  /// No description provided for @notificationNewFollower.
  ///
  /// In en, this message translates to:
  /// **'{name} started following you'**
  String notificationNewFollower(String name);

  /// No description provided for @notificationFollowAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your follow request'**
  String notificationFollowAccepted(String name);

  /// No description provided for @notificationRated.
  ///
  /// In en, this message translates to:
  /// **'{name} rated one of your itineraries'**
  String notificationRated(String name);

  /// No description provided for @notificationSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved one of your itineraries'**
  String notificationSaved(String name);

  /// No description provided for @notificationEditorAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added you as an editor of “{title}”'**
  String notificationEditorAdded(String name, String title);

  /// No description provided for @notificationEditorAddedUntitled.
  ///
  /// In en, this message translates to:
  /// **'{name} added you as an editor of an itinerary'**
  String notificationEditorAddedUntitled(String name);

  /// No description provided for @notificationEditorAddedDetail.
  ///
  /// In en, this message translates to:
  /// **'You can now edit its stops, description and notes'**
  String get notificationEditorAddedDetail;

  /// No description provided for @notificationViewerAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} shared “{title}” with you'**
  String notificationViewerAdded(String name, String title);

  /// No description provided for @notificationViewerAddedUntitled.
  ///
  /// In en, this message translates to:
  /// **'{name} shared an itinerary with you'**
  String notificationViewerAddedUntitled(String name);

  /// No description provided for @notificationViewerAddedDetail.
  ///
  /// In en, this message translates to:
  /// **'You can now open this itinerary'**
  String get notificationViewerAddedDetail;

  /// No description provided for @notificationHidden.
  ///
  /// In en, this message translates to:
  /// **'“{title}” was hidden'**
  String notificationHidden(String title);

  /// No description provided for @notificationHiddenUntitled.
  ///
  /// In en, this message translates to:
  /// **'One of your itineraries was hidden'**
  String get notificationHiddenUntitled;

  /// No description provided for @notificationRemoved.
  ///
  /// In en, this message translates to:
  /// **'“{title}” was removed'**
  String notificationRemoved(String title);

  /// No description provided for @notificationRemovedUntitled.
  ///
  /// In en, this message translates to:
  /// **'One of your itineraries was removed'**
  String get notificationRemovedUntitled;

  /// No description provided for @notificationSettingsOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get notificationSettingsOptionalLabel;

  /// No description provided for @notificationSettingsRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get notificationSettingsRatings;

  /// No description provided for @notificationSettingsRatingsDetail.
  ///
  /// In en, this message translates to:
  /// **'When someone rates your itinerary'**
  String get notificationSettingsRatingsDetail;

  /// No description provided for @notificationSettingsSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get notificationSettingsSaves;

  /// No description provided for @notificationSettingsSavesDetail.
  ///
  /// In en, this message translates to:
  /// **'When someone saves your itinerary'**
  String get notificationSettingsSavesDetail;

  /// No description provided for @notificationSettingsFollowAccepted.
  ///
  /// In en, this message translates to:
  /// **'Follow accepted'**
  String get notificationSettingsFollowAccepted;

  /// No description provided for @notificationSettingsFollowAcceptedDetail.
  ///
  /// In en, this message translates to:
  /// **'When someone accepts your follow request'**
  String get notificationSettingsFollowAcceptedDetail;

  /// No description provided for @notificationSettingsAlwaysOnNote.
  ///
  /// In en, this message translates to:
  /// **'Follow requests and moderation notices are always on. A request you never see can\'t be answered, and you need to know when your content is hidden so you can appeal in time.'**
  String get notificationSettingsAlwaysOnNote;

  /// No description provided for @settingsNotificationsOnCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 on'**
  String settingsNotificationsOnCount(int count);

  /// No description provided for @notificationWarned.
  ///
  /// In en, this message translates to:
  /// **'You\'ve received a moderation warning'**
  String get notificationWarned;

  /// No description provided for @notificationWarnedDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap to see why and to appeal'**
  String get notificationWarnedDetail;

  /// No description provided for @helpCenterFaqLabel.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpCenterFaqLabel;

  /// No description provided for @helpCenterGetHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get helpCenterGetHelpLabel;

  /// No description provided for @helpCenterLegalLabel.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get helpCenterLegalLabel;

  /// No description provided for @helpCenterContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get helpCenterContactSupport;

  /// No description provided for @helpCenterContactSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email us about anything else'**
  String get helpCenterContactSupportSubtitle;

  /// No description provided for @helpCenterGeneralEnquiries.
  ///
  /// In en, this message translates to:
  /// **'General enquiries'**
  String get helpCenterGeneralEnquiries;

  /// No description provided for @helpCenterGeneralEnquiriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Press, partnerships and business'**
  String get helpCenterGeneralEnquiriesSubtitle;

  /// No description provided for @helpCenterFullSite.
  ///
  /// In en, this message translates to:
  /// **'Full help centre'**
  String get helpCenterFullSite;

  /// No description provided for @helpCenterFullSiteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'More guides and answers on ntripi.app'**
  String get helpCenterFullSiteSubtitle;

  /// No description provided for @helpCenterAccountStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See moderation decisions and appeal'**
  String get helpCenterAccountStatusSubtitle;

  /// No description provided for @faqItineraryQ.
  ///
  /// In en, this message translates to:
  /// **'What is an itinerary?'**
  String get faqItineraryQ;

  /// No description provided for @faqItineraryA.
  ///
  /// In en, this message translates to:
  /// **'An itinerary is a trip you build stop by stop — places to eat, sleep, see or pass through, in the order you\'ll visit them. You can keep it to yourself, share it with your followers, or publish it for everyone.'**
  String get faqItineraryA;

  /// No description provided for @faqTracksQ.
  ///
  /// In en, this message translates to:
  /// **'What are parallel stops?'**
  String get faqTracksQ;

  /// No description provided for @faqTracksA.
  ///
  /// In en, this message translates to:
  /// **'Some parts of a trip have more than one good answer. Parallel stops sit side by side at the same point in the journey — two ways to spend the same afternoon. Add one when you want to offer a choice rather than a fixed route.'**
  String get faqTracksA;

  /// No description provided for @faqVisibilityQ.
  ///
  /// In en, this message translates to:
  /// **'Who can see my itinerary?'**
  String get faqVisibilityQ;

  /// No description provided for @faqVisibilityA.
  ///
  /// In en, this message translates to:
  /// **'You choose, for each itinerary. Only me keeps it private and is the default. Followers shows it to the people who follow you. Restricted shows it only to the people you pick. Public puts it in discovery for everyone.'**
  String get faqVisibilityA;

  /// No description provided for @faqRatingsQ.
  ///
  /// In en, this message translates to:
  /// **'How do ratings work?'**
  String get faqRatingsQ;

  /// No description provided for @faqRatingsA.
  ///
  /// In en, this message translates to:
  /// **'An overall score from 1 to 5 is all that\'s required. You can also rate safety, experience, accessibility, how family-friendly it is, and how crowded it felt. Those averages only appear once at least three people have rated an itinerary, so a single opinion never looks like a verdict.'**
  String get faqRatingsA;

  /// No description provided for @faqSaveQ.
  ///
  /// In en, this message translates to:
  /// **'What does saving do?'**
  String get faqSaveQ;

  /// No description provided for @faqSaveA.
  ///
  /// In en, this message translates to:
  /// **'Saving keeps someone else\'s itinerary in your Saved tab so you can find it again. The owner is told that you saved it, but nobody else sees your saved list.'**
  String get faqSaveA;

  /// No description provided for @faqPrivateAccountQ.
  ///
  /// In en, this message translates to:
  /// **'What is a private account?'**
  String get faqPrivateAccountQ;

  /// No description provided for @faqPrivateAccountA.
  ///
  /// In en, this message translates to:
  /// **'With a private account, people have to ask before they can follow you, and you approve or decline each request. Once approved, they can see the itineraries you share with followers.'**
  String get faqPrivateAccountA;

  /// No description provided for @faqBlockReportQ.
  ///
  /// In en, this message translates to:
  /// **'How do I block or report someone?'**
  String get faqBlockReportQ;

  /// No description provided for @faqBlockReportA.
  ///
  /// In en, this message translates to:
  /// **'Open their profile and use the menu in the top corner. Blocking hides you from each other in both directions, and you can undo it any time from Settings. Reporting sends the content to our moderation team and never tells the other person who reported it.'**
  String get faqBlockReportA;

  /// No description provided for @faqStaleEditQ.
  ///
  /// In en, this message translates to:
  /// **'Why was I told the itinerary was modified?'**
  String get faqStaleEditQ;

  /// No description provided for @faqStaleEditA.
  ///
  /// In en, this message translates to:
  /// **'Someone with access — or you, on another device — changed the itinerary while your editor was open. Reload to pull in their version, then make your change again. This is what stops two edits from silently overwriting each other.'**
  String get faqStaleEditA;

  /// No description provided for @reportBugShakeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get reportBugShakeHeadline;

  /// No description provided for @reportBugShakeBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t report a problem from here. Go back to where it happened and shake your phone — we\'ll capture that screen so you can circle exactly what went wrong.'**
  String get reportBugShakeBody;

  /// No description provided for @reportBugStepsLabel.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get reportBugStepsLabel;

  /// No description provided for @reportBugShakeStep1.
  ///
  /// In en, this message translates to:
  /// **'Go back to the screen where the problem happened'**
  String get reportBugShakeStep1;

  /// No description provided for @reportBugShakeStep2.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get reportBugShakeStep2;

  /// No description provided for @reportBugShakeStep3.
  ///
  /// In en, this message translates to:
  /// **'Circle the problem and tell us what went wrong'**
  String get reportBugShakeStep3;

  /// No description provided for @reportBugGestureOff.
  ///
  /// In en, this message translates to:
  /// **'Shake to report is off right now. Turn it on to use the gesture.'**
  String get reportBugGestureOff;

  /// No description provided for @reportBugWebBody.
  ///
  /// In en, this message translates to:
  /// **'Shaking isn\'t available in a browser. Use the button below to send us a report about this page.'**
  String get reportBugWebBody;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Travel itineraries, shared.'**
  String get aboutTagline;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Ntripi is where travellers build trips stop by stop and share what actually worked. Every itinerary is yours until you decide otherwise — keep it private, share it with the people you choose, or publish it for everyone to follow.'**
  String get aboutBody;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} Ntripi'**
  String aboutCopyright(int year);

  /// No description provided for @notificationDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete notification'**
  String get notificationDelete;

  /// No description provided for @notificationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// No description provided for @notificationsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClearAll;

  /// No description provided for @notificationsClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all notifications?'**
  String get notificationsClearAllTitle;

  /// No description provided for @notificationsClearAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Every notification will be removed from your feed. Moderation notices stay on your Account status page.'**
  String get notificationsClearAllMessage;

  /// No description provided for @apiErrorItineraryLocked.
  ///
  /// In en, this message translates to:
  /// **'Someone else is editing this itinerary right now.'**
  String get apiErrorItineraryLocked;

  /// No description provided for @apiErrorEditLockRequired.
  ///
  /// In en, this message translates to:
  /// **'Start editing before saving changes.'**
  String get apiErrorEditLockRequired;

  /// No description provided for @apiErrorEditLockLost.
  ///
  /// In en, this message translates to:
  /// **'Your editing session was taken over. Your changes were not saved.'**
  String get apiErrorEditLockLost;

  /// No description provided for @apiErrorEditorCannotView.
  ///
  /// In en, this message translates to:
  /// **'This person can\'t see this itinerary, so they can\'t edit it.'**
  String get apiErrorEditorCannotView;

  /// No description provided for @apiErrorEditorExists.
  ///
  /// In en, this message translates to:
  /// **'This person can already edit this itinerary.'**
  String get apiErrorEditorExists;

  /// No description provided for @apiErrorEditorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person is not an editor of this itinerary.'**
  String get apiErrorEditorNotFound;

  /// No description provided for @apiErrorEditorIsOwner.
  ///
  /// In en, this message translates to:
  /// **'You already have full edit rights.'**
  String get apiErrorEditorIsOwner;

  /// No description provided for @editorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can edit'**
  String get editorsTitle;

  /// No description provided for @editorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Editors can change the description, stops and notes. Only you can delete the trip, change who can see it, or manage this list.'**
  String get editorsSubtitle;

  /// No description provided for @editorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody else can edit this trip yet.'**
  String get editorsEmpty;

  /// No description provided for @editorsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an editor'**
  String get editorsAdd;

  /// No description provided for @editorsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by username'**
  String get editorsSearchHint;

  /// No description provided for @editorsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove editor?'**
  String get editorsRemoveTitle;

  /// No description provided for @editorsRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to change this trip. Anything they already added stays.'**
  String editorsRemoveMessage(Object name);

  /// No description provided for @editorsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer edit'**
  String editorsRemoved(Object name);

  /// No description provided for @editorsGrantViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Give them access too?'**
  String get editorsGrantViewTitle;

  /// No description provided for @editorsGrantViewMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t see this trip yet. Add them to the people who can view it, so they can edit it.'**
  String editorsGrantViewMessage(Object name);

  /// No description provided for @editorsGrantViewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add and give access'**
  String get editorsGrantViewConfirm;

  /// No description provided for @editorsChangeVisibilityMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t see this trip. Change who can see it first, then add them as an editor.'**
  String editorsChangeVisibilityMessage(Object name);

  /// No description provided for @editorsOpenVisibility.
  ///
  /// In en, this message translates to:
  /// **'Change visibility'**
  String get editorsOpenVisibility;

  /// No description provided for @editorsLeaveRowTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re an editor of this trip'**
  String get editorsLeaveRowTitle;

  /// No description provided for @editorsLeaveRowLabel.
  ///
  /// In en, this message translates to:
  /// **'REMOVE ME AS EDITOR'**
  String get editorsLeaveRowLabel;

  /// No description provided for @editorsLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove me as editor?'**
  String get editorsLeaveTitle;

  /// No description provided for @editorsLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to change this trip any more. Anything you already added stays, and you can still view it. Only the owner can make you an editor again.'**
  String get editorsLeaveMessage;

  /// No description provided for @editorsLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove me'**
  String get editorsLeaveConfirm;

  /// No description provided for @editorsLeft.
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer an editor of this trip'**
  String get editorsLeft;

  /// No description provided for @editLockSomeoneEditing.
  ///
  /// In en, this message translates to:
  /// **'{name} is editing'**
  String editLockSomeoneEditing(Object name);

  /// No description provided for @editLockSomeoneEditingIdle.
  ///
  /// In en, this message translates to:
  /// **'{name} is editing · away'**
  String editLockSomeoneEditingIdle(Object name);

  /// No description provided for @editLockAvailableIn.
  ///
  /// In en, this message translates to:
  /// **'You can take over in {time}'**
  String editLockAvailableIn(Object time);

  /// No description provided for @editLockAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'You can take over now'**
  String get editLockAvailableNow;

  /// No description provided for @editLockTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Take over'**
  String get editLockTakeOver;

  /// No description provided for @editLockYouElsewhere.
  ///
  /// In en, this message translates to:
  /// **'You\'re editing this on another device'**
  String get editLockYouElsewhere;

  /// No description provided for @editLockMoveHere.
  ///
  /// In en, this message translates to:
  /// **'Continue here'**
  String get editLockMoveHere;

  /// No description provided for @editLockMoveHereMessage.
  ///
  /// In en, this message translates to:
  /// **'Your other device will not be able to save. Anything unsaved there stays on that device.'**
  String get editLockMoveHereMessage;

  /// No description provided for @editLockLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Your editing session was taken over'**
  String get editLockLostTitle;

  /// No description provided for @editLockLostMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is editing now, so this change wasn\'t saved. Your text is still here — copy anything you need, or try to take the session back.'**
  String editLockLostMessage(Object name);

  /// No description provided for @editLockLostMessageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Somebody else is editing now, so this change wasn\'t saved. Your text is still here — copy anything you need, or try to take the session back.'**
  String get editLockLostMessageUnknown;

  /// No description provided for @editLockReclaim.
  ///
  /// In en, this message translates to:
  /// **'Try to take it back'**
  String get editLockReclaim;

  /// No description provided for @editModeLeaveAfterSave.
  ///
  /// In en, this message translates to:
  /// **'Saving your changes… You\'ll leave edit mode as soon as they\'re saved.'**
  String get editModeLeaveAfterSave;

  /// No description provided for @editModeStayedAfterFailedSave.
  ///
  /// In en, this message translates to:
  /// **'Your change wasn\'t saved, so you\'re still in edit mode.'**
  String get editModeStayedAfterFailedSave;

  /// No description provided for @editLockReclaimed.
  ///
  /// In en, this message translates to:
  /// **'You\'re editing again'**
  String get editLockReclaimed;

  /// No description provided for @editLockCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy my text'**
  String get editLockCopyText;

  /// No description provided for @editLockCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get editLockCopied;

  /// No description provided for @editLockOwnerCanReclaim.
  ///
  /// In en, this message translates to:
  /// **'You own this trip — you can take over at any time.'**
  String get editLockOwnerCanReclaim;

  /// Link under user-written text (a trip, a stop's notes, a review) that swaps it for a machine translation into the app language.
  ///
  /// In en, this message translates to:
  /// **'See translation'**
  String get translationSeeTranslation;

  /// No description provided for @translationSeeOriginal.
  ///
  /// In en, this message translates to:
  /// **'See original'**
  String get translationSeeOriginal;

  /// Label shown while a machine translation is on screen, followed by ' · ' and translationSeeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Automatically translated'**
  String get translationAutoTranslated;

  /// No description provided for @translationTranslating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translationTranslating;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation isn\'t available right now.'**
  String get translationUnavailable;

  /// No description provided for @translationRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the translation limit. Please try again later.'**
  String get translationRateLimited;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t translate. Check your connection and try again.'**
  String get translationFailed;

  /// Screen-reader label of the small translate icon beside a feed card title that is shown translated.
  ///
  /// In en, this message translates to:
  /// **'Translated title'**
  String get translationTranslatedMarker;

  /// No description provided for @apiErrorTranslationLanguageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Translation into this language isn\'t available.'**
  String get apiErrorTranslationLanguageUnsupported;

  /// Under a text field holding a link, which the server would refuse. match is the exact text found.
  ///
  /// In en, this message translates to:
  /// **'Links can\'t be added here — remove “{match}”.'**
  String textRuleNoLinks(String match);

  /// No description provided for @apiErrorTextContainsLink.
  ///
  /// In en, this message translates to:
  /// **'Links can\'t be added here.'**
  String get apiErrorTextContainsLink;

  /// No description provided for @useAsMapLink.
  ///
  /// In en, this message translates to:
  /// **'Use as this stop\'s Google Maps link'**
  String get useAsMapLink;

  /// Under the sign-up username when it ends like a website address (a real top-level domain after a dot). match is the username.
  ///
  /// In en, this message translates to:
  /// **'A username can\'t look like a website address (“{match}”).'**
  String usernameLooksLikeLink(String match);

  /// Under a field past its cap, and the server's string_too_long answer. limit is the cap in characters.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, one{Too long — {limit} character at most.} other{Too long — {limit} characters at most.}}'**
  String textRuleTooLong(int limit);

  /// A server validation refusal other than a text over its cap — never the server's raw list.
  ///
  /// In en, this message translates to:
  /// **'Something you entered can\'t be saved as it is. Check it and try again.'**
  String get errorInvalidInput;

  /// The trip form's row label for the recommended minimum time to spend, in capitals like the other form labels.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED TIME TO SPEND'**
  String get formLabelRecommendedTime;

  /// Help for a trip's recommended minimum time to spend.
  ///
  /// In en, this message translates to:
  /// **'Optional. The least time this trip needs — what you would tell a friend to set aside. Wherever the trip\'s length shows, this replaces the total worked out from the stops, followed by a +. Set the wheel back to zero to remove it.'**
  String get recommendedTimeHelp;

  /// The trip page's edit-mode row when no recommended time is set.
  ///
  /// In en, this message translates to:
  /// **'Add the recommended time to spend'**
  String get addRecommendedTime;

  /// A trip's length on a chip or card when it is the author's minimum: at least this long. duration is compact, e.g. 3d or 2d 4h.
  ///
  /// In en, this message translates to:
  /// **'{duration}+'**
  String tripLengthAtLeastShort(String duration);

  /// The recommended time to spend, written out: at least this long. duration is spelled out, e.g. 3 days, 4 hours.
  ///
  /// In en, this message translates to:
  /// **'At least {duration}'**
  String recommendedTimeAtLeast(String duration);

  /// A number of days, spelled out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String durationDaysLong(int count);

  /// A number of hours, spelled out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour} other{{count} hours}}'**
  String durationHoursLong(int count);

  /// A number of minutes, spelled out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} minute} other{{count} minutes}}'**
  String durationMinutesLong(int count);

  /// Between the parts of a spelled-out duration: 3 days, 4 hours. Leading and trailing spaces count.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get durationLongSeparator;

  /// Profile editor's Security row and the change-email screen's title.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get changeEmailTitle;

  /// Security row subtitle while a change is in progress. {email} is the new address.
  ///
  /// In en, this message translates to:
  /// **'Changing to {email}'**
  String changeEmailRowPending(String email);

  /// Change-email screen: label above the account's current address.
  ///
  /// In en, this message translates to:
  /// **'Current address'**
  String get changeEmailCurrentLabel;

  /// Change-email screen: what happens when they ask.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email a link to your new address and another to your current one. Your address changes once both are opened, within 24 hours. Every device is then signed out, and you sign in again with the new address.'**
  String get changeEmailIntro;

  /// Change-email screen, under the intro, account linked to Google that has a password: the Google sign-in belongs to the current address and ends with the change (the server clears it), so the password signs in, or Google with the new address.
  ///
  /// In en, this message translates to:
  /// **'Your Google sign-in is tied to your current address and ends with the change. Then sign in with your password, or with Google if the new address is a Google account.'**
  String get changeEmailGoogleEndsWithPassword;

  /// Change-email screen, under the intro, account linked to Google with no password: the Google sign-in ends with the change, so Google with the new address signs in, or the login screen's Forgot password? sets a first password. Quote loginForgotPassword exactly.
  ///
  /// In en, this message translates to:
  /// **'Your Google sign-in is tied to your current address and ends with the change. Then sign in with Google if the new address is a Google account; if it isn\'t, choose a password with “Forgot password?” on the sign-in screen.'**
  String get changeEmailGoogleEndsNoPassword;

  /// Profile editor's Security row and the date-of-birth screen's title. Privacy §11 names it, word for word.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dobCorrectionTitle;

  /// Security row's second line while a correction waits for a moderator. {date} is the date asked for.
  ///
  /// In en, this message translates to:
  /// **'Correction asked for: {date}'**
  String dobCorrectionRowPending(String date);

  /// Date-of-birth screen: label above the account's date.
  ///
  /// In en, this message translates to:
  /// **'On your account'**
  String get dobCorrectionCurrentLabel;

  /// Where the date came from: typed at sign-up or at the terms screen.
  ///
  /// In en, this message translates to:
  /// **'You entered it'**
  String get dobSourceSelf;

  /// Where the date came from: Google's People API at sign-up.
  ///
  /// In en, this message translates to:
  /// **'From your Google account'**
  String get dobSourceGoogle;

  /// Where the date came from: a moderator approved a correction.
  ///
  /// In en, this message translates to:
  /// **'Corrected by a moderator'**
  String get dobSourceCorrected;

  /// Date-of-birth screen: what a correction is. No proof of age is ever asked (the owner's choice).
  ///
  /// In en, this message translates to:
  /// **'If this date is wrong, ask for a correction. A person checks each request, and we never ask for proof of age. If the correction can\'t be confirmed, your account keeps this date.'**
  String get dobCorrectionIntro;

  /// Date-of-birth screen: label above the date picker.
  ///
  /// In en, this message translates to:
  /// **'Correct date'**
  String get dobCorrectionNewLabel;

  /// Date-of-birth screen: send the request to a moderator.
  ///
  /// In en, this message translates to:
  /// **'Ask for the correction'**
  String get dobCorrectionSubmit;

  /// Warning dialog's title before sending a date under the minimum age.
  ///
  /// In en, this message translates to:
  /// **'Younger than {age}?'**
  String dobCorrectionUnderageTitle(int age);

  /// Warning dialog: what a date under the minimum age leads to. The server suspends the account, and deletes it {days} days later unless an appeal is waiting.
  ///
  /// In en, this message translates to:
  /// **'This date makes you younger than {age}, the minimum age for Ntripi. If you send it, a moderator will suspend your account, and it will be deleted with its content {days} days later unless you appeal.'**
  String dobCorrectionUnderageBody(int age, int days);

  /// Warning dialog: send the date under the minimum age all the same.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get dobCorrectionUnderageSend;

  /// Date-of-birth screen: a correction waits for a moderator.
  ///
  /// In en, this message translates to:
  /// **'Correction asked for'**
  String get dobCorrectionPendingTitle;

  /// Date-of-birth screen while a correction waits. {date} is the date asked for.
  ///
  /// In en, this message translates to:
  /// **'A moderator will check the date you asked for: {date}. We\'ll email you the decision.'**
  String dobCorrectionPendingBody(String date);

  /// Date-of-birth screen while a correction under the minimum age waits: what the person confirmed.
  ///
  /// In en, this message translates to:
  /// **'You confirmed that this date makes you younger than {age}: a moderator will suspend your account.'**
  String dobCorrectionPendingUnderage(int age);

  /// Date-of-birth screen: withdraw the waiting request (and its dialog's title and button).
  ///
  /// In en, this message translates to:
  /// **'Withdraw the request'**
  String get dobCorrectionWithdraw;

  /// Withdraw dialog's question. {date} is the date asked for.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your request to change your date of birth to {date}?'**
  String dobCorrectionWithdrawConfirm(String date);

  /// Withdraw dialog: keep the request.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get dobCorrectionKeep;

  /// Snackbar after withdrawing the request.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn'**
  String get dobCorrectionWithdrawn;

  /// Date-of-birth screen, above the form: the last request was approved. {date} is when.
  ///
  /// In en, this message translates to:
  /// **'Your last correction was approved on {date}.'**
  String dobCorrectionLastApproved(String date);

  /// Date-of-birth screen, above the form: the last request was declined. {date} is when.
  ///
  /// In en, this message translates to:
  /// **'Your last request was declined on {date}, so your account kept its date.'**
  String dobCorrectionLastDeclined(String date);

  /// Server 409 dob_not_declared: the account has no date yet (it declares one at the terms screen).
  ///
  /// In en, this message translates to:
  /// **'This account has no date of birth to correct yet.'**
  String get apiErrorDobNotDeclared;

  /// Server 400 dob_same_as_current, and the field's own check.
  ///
  /// In en, this message translates to:
  /// **'This is already the date of birth on your account.'**
  String get apiErrorDobSameAsCurrent;

  /// Server 400 underage_confirmation_required: a date under the minimum age sent without the warning confirmed.
  ///
  /// In en, this message translates to:
  /// **'This date is under the minimum age: confirm the warning first.'**
  String get apiErrorUnderageConfirmationRequired;

  /// Server 429 dob_correction_limited: at most 2 requests in 24 hours.
  ///
  /// In en, this message translates to:
  /// **'A date-of-birth correction can be asked for twice a day. Try again tomorrow.'**
  String get apiErrorDobCorrectionLimited;

  /// Change-email screen: the new address field.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get changeEmailNewLabel;

  /// Change-email screen: switch for someone who lost their old inbox.
  ///
  /// In en, this message translates to:
  /// **'I can no longer open my current address'**
  String get changeEmailLostOld;

  /// Under the switch above: the 7-day wait.
  ///
  /// In en, this message translates to:
  /// **'Then the change happens after 7 days. We tell your current address, and until then the change can be cancelled from there or here.'**
  String get changeEmailLostOldHelp;

  /// Change-email screen: the password asked again.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get changeEmailPasswordLabel;

  /// Change-email screen: the button that asks for the change.
  ///
  /// In en, this message translates to:
  /// **'Send the links'**
  String get changeEmailSubmit;

  /// Change-email screen, account without a password: confirm with Google.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google, so confirm it\'s you with Google.'**
  String get changeEmailGoogleExplain;

  /// Change-email screen: the button that confirms with Google, then asks.
  ///
  /// In en, this message translates to:
  /// **'Confirm with Google and send'**
  String get changeEmailGoogleButton;

  /// Change-email screen, password + Google account: the alternative.
  ///
  /// In en, this message translates to:
  /// **'Or confirm with Google instead of your password.'**
  String get changeEmailGoogleAlternative;

  /// Change-email screen: both addresses must still open their link.
  ///
  /// In en, this message translates to:
  /// **'Waiting for both addresses'**
  String get changeEmailPendingBothTitle;

  /// Under the title above. {email} is the new address.
  ///
  /// In en, this message translates to:
  /// **'Open the link we sent to {email}, and the one we sent to your current address. Both links work for 24 hours.'**
  String changeEmailPendingBothBody(String email);

  /// Status line: the current address approved.
  ///
  /// In en, this message translates to:
  /// **'Approved from your current address'**
  String get changeEmailOldApproved;

  /// Status line: the current address has not approved yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet approved from your current address'**
  String get changeEmailOldWaiting;

  /// Status line: the new address confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed from the new address'**
  String get changeEmailNewConfirmed;

  /// Status line: the new address has not confirmed yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet confirmed from the new address'**
  String get changeEmailNewWaiting;

  /// The 7-day wait. {date} is when the new address gets its link.
  ///
  /// In en, this message translates to:
  /// **'Your address changes on {date}'**
  String changeEmailPendingWaitTitle(String date);

  /// Under the title above. {email} is the new address.
  ///
  /// In en, this message translates to:
  /// **'We told your current address. Unless the change is cancelled, we\'ll email a link to {email} then; open it to finish.'**
  String changeEmailPendingWaitBody(String email);

  /// The wait is over and the new address has its link.
  ///
  /// In en, this message translates to:
  /// **'One last step'**
  String get changeEmailPendingLinkSentTitle;

  /// Under the title above. {email} is the new address.
  ///
  /// In en, this message translates to:
  /// **'We emailed a link to {email}. Open it within 24 hours to finish the change.'**
  String changeEmailPendingLinkSentBody(String email);

  /// Button: cancel the change in progress.
  ///
  /// In en, this message translates to:
  /// **'Cancel this change'**
  String get changeEmailCancel;

  /// Confirm dialog before cancelling. {email} is the new address.
  ///
  /// In en, this message translates to:
  /// **'Cancel the change to {email}? You can ask again, twice a day at most.'**
  String changeEmailCancelConfirm(String email);

  /// Confirm dialog's other button: keep the change going.
  ///
  /// In en, this message translates to:
  /// **'Keep the change'**
  String get changeEmailKeep;

  /// Snackbar after a cancel.
  ///
  /// In en, this message translates to:
  /// **'The change was cancelled.'**
  String get changeEmailCancelled;

  /// Change-email screen: the server answered email_unavailable (never says why).
  ///
  /// In en, this message translates to:
  /// **'This email address can\'t be used.'**
  String get changeEmailUnavailable;

  /// API error email_same_as_current.
  ///
  /// In en, this message translates to:
  /// **'This is already your email address.'**
  String get apiErrorEmailSameAsCurrent;

  /// API error email_change_limited.
  ///
  /// In en, this message translates to:
  /// **'You can ask for an email change twice a day and change it once a day. Please try again tomorrow.'**
  String get apiErrorEmailChangeLimited;

  /// Change-email screen, account without a password: this device cannot run Google sign-in. The web app (Google's web button) still works. {address} is the web app's host and path, written as text.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available on this device. You can still change your email address in the web app, at {address}.'**
  String googleSignInUnavailableChangeEmailInBrowser(String address);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
