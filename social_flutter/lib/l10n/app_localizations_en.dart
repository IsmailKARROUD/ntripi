// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get required => 'Required';

  @override
  String get retry => 'Retry';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get ok => 'OK';

  @override
  String get seeAll => 'See all';

  @override
  String get back => 'Back';

  @override
  String get navSearch => 'Search';

  @override
  String get navProfile => 'Profile';

  @override
  String get navItineraries => 'Itineraries';

  @override
  String get navFeed => 'Feed';

  @override
  String get navSaved => 'Saved';

  @override
  String get saveItineraryTooltip => 'Save itinerary';

  @override
  String get unsaveItineraryTooltip => 'Remove from saved';

  @override
  String get savedItinerariesTitle => 'Saved';

  @override
  String get noSavedItinerariesYet =>
      'No saved itineraries yet. Tap the bookmark on any itinerary to keep it here.';

  @override
  String get searchSavedHint => 'Search saved…';

  @override
  String get savedSearchNoResults => 'No saved itineraries match your search.';

  @override
  String get feedTitle => 'Discover';

  @override
  String get feedTabTop => 'Top';

  @override
  String get feedTabRecent => 'Recent';

  @override
  String get feedEmpty => 'No public itineraries yet. Check back soon!';

  @override
  String get feedTopEmpty => 'Not enough rated trips yet — check Recent.';

  @override
  String get offlineBanner =>
      'You\'re Offline! Some features may be unavailable.';

  @override
  String get offlineActionTitle => 'You\'re offline';

  @override
  String get offlineActionMessage =>
      'Changes can\'t be made without an internet connection. Reconnect and try again.';

  @override
  String get downloadBanner =>
      'For a better experience, download the Ntripi app.';

  @override
  String get downloadBannerButton => 'Download';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue your journey';

  @override
  String get signInToOpenTrip =>
      'Sign in or create a free account to open the trip you were sent.';

  @override
  String get signInToOpenProfile =>
      'Sign in or create a free account to open the profile you were sent.';

  @override
  String get loginEmailLabel => 'Email or username';

  @override
  String get loginEmailHelp =>
      'Sign in with the email you registered with, or your @username handle.';

  @override
  String get loginEmailHint => 'you@example.com or @username';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHelp =>
      'Your account password. Tap the eye icon to show or hide it.';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginSignIn => 'Sign In';

  @override
  String get loginNoAccount => 'Don\'t have an account? ';

  @override
  String get loginSignUp => 'Sign up';

  @override
  String get loginOrWithEmail => 'or sign in with email';

  @override
  String loginContinueWithProvider(String provider) {
    return 'Continue with $provider';
  }

  @override
  String googleSignInUnavailableLogin(String address) {
    return 'Google sign-in isn\'t available on this device. Sign in with your email and password, or with Google in a browser at $address.';
  }

  @override
  String get googleSignInUnavailableVerify =>
      'Google sign-in isn\'t available on this device. Use the verification email instead.';

  @override
  String get googleSignInUnavailableUsePassword =>
      'Google sign-in isn\'t available on this device. Use your password instead.';

  @override
  String googleSignInUnavailableDeleteInBrowser(String address) {
    return 'Google sign-in isn\'t available on this device. You can still delete your account in a browser, at $address.';
  }

  @override
  String get googleSignInInterrupted =>
      'Google sign-in was interrupted. Check your connection and try again.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerSubtitle => 'Join thousands of explorers sharing routes';

  @override
  String get registerDisplayName => 'Display Name';

  @override
  String get registerDisplayNameHelp =>
      'How your name appears to others. Up to 50 characters, any language and emoji. Falls back to @username if blank.';

  @override
  String get registerDisplayNameHint => 'Your name';

  @override
  String get registerUsername => 'Username *';

  @override
  String get registerUsernameHelp =>
      'Your unique @handle. Lowercase letters, digits, and underscores only. This cannot be changed later.';

  @override
  String get registerUsernameHint => 'yourhandle';

  @override
  String get registerDob => 'Date of Birth *';

  @override
  String get registerDobHelp =>
      'Ntripi is for people aged 16 and over. We ask once, we never show it on your profile, and other users never see it.';

  @override
  String get registerDobHint => 'Select your date of birth';

  @override
  String get registerDobRequired => 'Your date of birth is required.';

  @override
  String registerDobTooYoung(int age) {
    return 'You must be at least $age to use Ntripi.';
  }

  @override
  String get dobPickerHelp => 'Select your date of birth';

  @override
  String get dobFromGoogle => 'Taken from your Google account';

  @override
  String get googleConsentDobLabel => 'Date of birth';

  @override
  String get acceptTermsDobPrompt =>
      'We also need your date of birth. Ntripi is for people aged 16 and over.';

  @override
  String get errorUnderage => 'You must be at least 16 to use Ntripi.';

  @override
  String get errorDobRequired => 'A date of birth is required to continue.';

  @override
  String get registerEmail => 'Email *';

  @override
  String get registerEmailHelp =>
      'Used to sign in and recover your account. We never display it publicly.';

  @override
  String get registerEmailHint => 'you@example.com';

  @override
  String get registerEmailRequired => 'Email is required.';

  @override
  String get registerEmailInvalid => 'Please enter a valid email.';

  @override
  String get registerPassword => 'Password *';

  @override
  String get registerPasswordHelp =>
      'At least 8 characters with at least one digit.';

  @override
  String get registerPasswordHint => 'Min. 8 characters';

  @override
  String get registerPasswordRequired => 'Password is required.';

  @override
  String get registerPasswordTooShort => 'Must be at least 8 characters.';

  @override
  String get registerPasswordNoDigit => 'Must contain at least one digit.';

  @override
  String get passwordTooLong =>
      'Password is too long — up to 72 characters (fewer with non-Latin letters).';

  @override
  String get registerConfirmPassword => 'Confirm Password *';

  @override
  String get registerConfirmPasswordHelp =>
      'Type your password again to make sure it matches.';

  @override
  String get registerConfirmRequired => 'Please confirm your password.';

  @override
  String get registerConfirmMismatch => 'Passwords do not match.';

  @override
  String get registerTosAgree => 'I agree to the ';

  @override
  String get registerTos => 'Terms of Service';

  @override
  String get registerTosComma => ', ';

  @override
  String get registerGuidelines => 'Community Guidelines';

  @override
  String get registerTosAnd => ' and ';

  @override
  String get registerPrivacyPolicy => 'Privacy Policy';

  @override
  String get registerTosSuffix => '. ';

  @override
  String get registerTosProhibited =>
      'I understand that objectionable content and abusive behavior are strictly prohibited.';

  @override
  String get registerTosHelp =>
      'You must agree to the Terms of Service, Community Guidelines and Privacy Policy to create an account. Tap the highlighted links to read them.';

  @override
  String get registerTosRequired =>
      'You must accept the Terms of Service and Community Guidelines.';

  @override
  String get registerTosTitle => 'Terms of Service';

  @override
  String get registerGuidelinesTitle => 'Community Guidelines';

  @override
  String get legalDocLoadFailed =>
      'We couldn\'t load this document. Check your connection and try again.';

  @override
  String get legalDocOpenInBrowser => 'Open in browser';

  @override
  String get googleTosTitle => 'One more step';

  @override
  String get googleTosSubtitle =>
      'You\'re creating a new Ntripi account. Please accept our terms to continue.';

  @override
  String get googleTosAccept => 'Accept and continue';

  @override
  String get acceptTermsTitle => 'Our terms have changed';

  @override
  String get acceptTermsBody =>
      'We\'ve updated our Terms of Service, Community Guidelines and Privacy Policy. Please read and accept them to keep using Ntripi.';

  @override
  String get acceptTermsButton => 'Accept and continue';

  @override
  String get registerCreateAccount => 'Create Account';

  @override
  String get registerAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get registerSignIn => 'Sign in';

  @override
  String get followers => 'Followers';

  @override
  String get following => 'Following';

  @override
  String get latestTrip => 'LATEST TRIP';

  @override
  String get whereIveBeen => 'WHERE I\'VE BEEN';

  @override
  String get noStopsYet => 'No stops yet';

  @override
  String get addFirstStop => 'Add first stop';

  @override
  String get addStopHintTitle => 'Add your stops';

  @override
  String get addStopHintMessage => 'To add stops, tap Edit ✎ at the top.';

  @override
  String get addCoverHintMessage =>
      'To add a cover image, tap this button at the top.';

  @override
  String get longPressEditHintTitle => 'Press and hold to edit';

  @override
  String get longPressEditHintMessage =>
      'Press and hold any part of your trip — the cover, a note, a stop — to edit it straight away.';

  @override
  String get addProfilePhoto => 'Add a profile photo';

  @override
  String get addAvatarHintMessage =>
      'To add a profile photo, tap this button at the top.';

  @override
  String stopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '$count stop',
    );
    return '$_temp0';
  }

  @override
  String get expand => 'Expand';

  @override
  String get tapToSeeStops => 'Tap to see stops';

  @override
  String get coverImageSection => 'Cover image';

  @override
  String get coverImageUrlLabel => 'Cover image URL';

  @override
  String get uploadCoverImage => 'Upload cover image';

  @override
  String followRequestsBannerTitle(int count) {
    return 'Follow Requests ($count)';
  }

  @override
  String get tapToReview => 'Tap to review';

  @override
  String get editProfileTooltip => 'Edit profile';

  @override
  String get openProfileTooltip => 'View profile';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get shareProfileTooltip => 'Share profile';

  @override
  String get couldNotLoadItineraries => 'Could not load itineraries.';

  @override
  String get whereTheyveBeen => 'WHERE THEY\'VE BEEN';

  @override
  String get itinerariesSectionHeader => 'ITINERARIES';

  @override
  String get noPublicItinerariesYet => 'No public itineraries yet.';

  @override
  String get accountIsPrivateTitle => 'This account is private';

  @override
  String get followRequestSentTitle => 'Request sent';

  @override
  String get followRequestPendingMessage =>
      'Once they accept your request, you\'ll see their itineraries, stops and travel map.';

  @override
  String followToSeeMessage(String handle) {
    return 'Follow $handle to see their itineraries, stops and travel map.';
  }

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get uploadPhoto => 'Upload photo';

  @override
  String get identitySection => 'Identity';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get usernameLabel => 'Username';

  @override
  String get bioLabel => 'BIO';

  @override
  String get bioHelpMessage =>
      'A short description. Supports **bold** markdown and emoji.';

  @override
  String get addBioLabel => 'Add a bio';

  @override
  String get avatarUrlLabel => 'Avatar URL';

  @override
  String get travelIdentitySection => 'Travel identity';

  @override
  String get passportLabel => 'Passport';

  @override
  String get livesInLabel => 'Lives in';

  @override
  String get languagesLabel => 'Languages';

  @override
  String maxLanguagesReached(int count) {
    return 'You can add up to $count languages.';
  }

  @override
  String get privacySection => 'Privacy';

  @override
  String get securitySection => 'Security';

  @override
  String get dangerZoneSection => 'Danger zone';

  @override
  String get privateAccountLabel => 'Private account';

  @override
  String get privateAccountSubtitle =>
      'People must request to follow you to see your itineraries.';

  @override
  String get switchToPublicTitle => 'Switch to public?';

  @override
  String switchToPublicMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $count pending follow requests. Switching to public will automatically accept all of them. Continue?',
      one:
          'You have 1 pending follow request. Switching to public will automatically accept it. Continue?',
    );
    return '$_temp0';
  }

  @override
  String get switchToPublicButton => 'Switch to public';

  @override
  String get planFirstJourney => 'Plan your first journey';

  @override
  String get planFirstJourneyHint =>
      'Add stops, transit segments and notes. Share it with friends or keep it private.';

  @override
  String get createItinerary => 'Create itinerary';

  @override
  String get needInspiration => 'Need inspiration?';

  @override
  String get browseForIdeas => 'Explore the community feed for ideas.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsNotificationsOff => 'Off';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsSoundEffectsDetail =>
      'Play short sounds for actions in the app';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsDetail =>
      'Vibrate along with sounds and key actions';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsHelpCenter => 'Help center';

  @override
  String get settingsAbout => 'About Ntripi';

  @override
  String get settingsTerms => 'Terms & Privacy';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get logoutConfirmTitle => 'Log out';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String get logoutConfirmButton => 'Log out';

  @override
  String get languagePickerTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageChinese => '简体中文';

  @override
  String get themePickerTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get followRequestsTitle => 'Follow Requests';

  @override
  String get noRequests => 'No pending requests';

  @override
  String requestsCountLabel(int count) {
    return 'Requests · $count';
  }

  @override
  String get acceptButton => 'Accept';

  @override
  String get rejectButton => 'Reject';

  @override
  String followersTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Followers',
      zero: 'Followers',
    );
    return '$_temp0';
  }

  @override
  String followingTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Following',
      zero: 'Following',
    );
    return '$_temp0';
  }

  @override
  String followRequestsSectionLabel(int count) {
    return 'Follow requests · $count';
  }

  @override
  String get allFollowersSection => 'All followers';

  @override
  String get noFollowersYet => 'No followers yet.';

  @override
  String get notFollowingAnyone => 'Not following anyone yet.';

  @override
  String get peopleYouFollow => 'People you follow';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get searchPeoplePlaceholder => 'Search people…';

  @override
  String get searchForPeople => 'Search for people to follow';

  @override
  String get noUsersFound => 'No users found.';

  @override
  String searchResultsCount(int count) {
    return 'Results · $count';
  }

  @override
  String followerCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '$count follower',
    );
    return '$_temp0';
  }

  @override
  String get searchUsersHelp =>
      'Find people by their @username or by their display name. Tap a result to view their profile.';

  @override
  String get myItineraries => 'My Itineraries';

  @override
  String get noItinerariesYet => 'No itineraries yet.';

  @override
  String get tapToCreateFirst => 'Tap + to create your first trip.';

  @override
  String get itinerariesScopeAll => 'All';

  @override
  String get itinerariesScopeMine => 'Mine';

  @override
  String get itinerariesScopeShared => 'Shared';

  @override
  String get sharedItinerariesEmpty => 'No trips shared with you.';

  @override
  String get sharedItinerariesEmptyHint =>
      'When someone adds you as an editor, their trip appears here.';

  @override
  String get editorBadgeLabel => 'Editor';

  @override
  String get deleteItineraryTitle => 'Delete this itinerary?';

  @override
  String get deleteItineraryMessage =>
      'All stops, annotations, segments, ratings, and shared links will be permanently destroyed. This cannot be undone.';

  @override
  String get deleteItineraryButton => 'Delete itinerary';

  @override
  String get newItinerary => 'New Itinerary';

  @override
  String get editItinerary => 'Edit Itinerary';

  @override
  String get coverImageLabel => 'Cover image';

  @override
  String get coverImageHelp =>
      'A 1200×630 image shown on the itinerary card and link previews. Drag inside the crop box to reposition.';

  @override
  String get itineraryTitleLabel => 'Title *';

  @override
  String get itineraryTitleHint => 'e.g. 10 days in Kyoto & Osaka';

  @override
  String get itineraryTitleHelp =>
      'A short, clear name for this trip. Shown on the itinerary card and share previews.';

  @override
  String get itineraryTitleRequired => 'Title is required';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get descriptionHelp =>
      'Optional. A summary of the trip. Use the toolbar to make text bold or italic, add headings, and create bullet or numbered lists. Switch to the Preview tab to see how it will look to readers.';

  @override
  String get addDescriptionLabel => 'Add a description';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get currencyHelp =>
      'Default currency for all stop costs and transport costs in this itinerary.';

  @override
  String get visibilityLabel => 'Visibility';

  @override
  String get visibilityHelp =>
      'Public: anyone can view. Followers: only people who follow you. Restricted: only the users you allowlist below. Only me: private to you.';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityFollowers => 'Followers';

  @override
  String get visibilityRestricted => 'Restricted';

  @override
  String get visibilityOnlyMe => 'Only me';

  @override
  String get formSectionBasics => 'BASICS';

  @override
  String get formLabelCurrency => 'CURRENCY';

  @override
  String get formLabelWhoCanSee => 'WHO CAN SEE THIS?';

  @override
  String get formSectionDangerZone => 'DANGER ZONE';

  @override
  String get formLabelDeleteItinerary => 'DELETE ITINERARY';

  @override
  String get formDeleteItineraryHint => 'Type the title to confirm';

  @override
  String get currencySearchHint => 'Search currency…';

  @override
  String get bestTimeToVisit => 'Best time to visit';

  @override
  String get addBestTimeToVisit => 'Add the best time to visit';

  @override
  String get formLabelBestTime => 'BEST TIME TO VISIT';

  @override
  String get periodNotSet => 'Not set';

  @override
  String get periodSectionMonths => 'BEST MONTHS';

  @override
  String get periodSectionWindows => 'WINDOWS';

  @override
  String get periodSectionWeekdays => 'DAYS OF THE WEEK';

  @override
  String get periodSectionWhy => 'WHY THIS TIME?';

  @override
  String get periodMonthsHelp =>
      'Tap every month worth travelling in. Neighbouring months join into one window.';

  @override
  String get periodNoMonthsSelected => 'No months picked yet';

  @override
  String get periodExactDays => 'Exact days';

  @override
  String get periodStartsOn => 'Starts on';

  @override
  String get periodEndsOn => 'Ends on';

  @override
  String get periodWholeMonth => 'Whole month';

  @override
  String get periodWeekdays => 'Weekdays';

  @override
  String get periodWeekends => 'Weekends';

  @override
  String get periodWhyHint => 'e.g. cherry blossom, mild weather, fewer crowds';

  @override
  String get periodClear => 'Clear';

  @override
  String get periodClearConfirmTitle => 'Clear the best time?';

  @override
  String get periodClearConfirmMessage =>
      'The months, exact days, weekdays and note you picked will all be removed.';

  @override
  String currenciesLoadFailed(String error) {
    return 'Failed to load currencies: $error';
  }

  @override
  String get deleteItineraryFormTitle => 'Delete itinerary';

  @override
  String deleteItineraryFormMessage(String title) {
    return 'This will permanently delete \"$title\" and all its stops. Type the title to confirm.';
  }

  @override
  String get followButton => 'Follow';

  @override
  String get followingButton => 'Following';

  @override
  String get requestedButton => 'Requested';

  @override
  String unfollowTitle(String username) {
    return 'Unfollow @$username?';
  }

  @override
  String get unfollowMessage =>
      'You\'ll lose access to trips they share with followers.';

  @override
  String get unfollowConfirm => 'Unfollow';

  @override
  String get unfollowKeep => 'Stay following';

  @override
  String unfollowedSnackbar(String username) {
    return 'Unfollowed @$username';
  }

  @override
  String get cancelRequestTitle => 'Cancel request?';

  @override
  String cancelRequestMessage(String username) {
    return 'Cancel your follow request to @$username?';
  }

  @override
  String get cancelRequestConfirm => 'Cancel request';

  @override
  String get cancelRequestKeep => 'Keep';

  @override
  String get declineRequestTitle => 'Decline request?';

  @override
  String declineRequestMessage(String username) {
    return 'Decline @$username\'s follow request? They can send a new one later.';
  }

  @override
  String get declineRequestConfirm => 'Decline';

  @override
  String get removeFollower => 'Remove follower';

  @override
  String get removeFollowerButton => 'Remove';

  @override
  String removeFollowerTitle(String username) {
    return 'Remove @$username from your followers?';
  }

  @override
  String get removeFollowerMessagePrivate =>
      'They won\'t be told. They\'ll lose access to trips you share with followers, and would have to send a new request to follow you again.';

  @override
  String get removeFollowerMessagePublic =>
      'They won\'t be told. They\'ll lose access to trips you share with followers, but can follow you again — block them to prevent that.';

  @override
  String removeFollowerSemantics(String username) {
    return 'Remove @$username from your followers';
  }

  @override
  String removedFollowerSnackbar(String username) {
    return 'Removed @$username from your followers.';
  }

  @override
  String unfollowSemantics(String username) {
    return 'Unfollow @$username';
  }

  @override
  String get undoButton => 'UNDO';

  @override
  String couldNotUndo(String error) {
    return 'Could not undo: $error';
  }

  @override
  String get errorNoInternet =>
      'No internet connection. Please check your network and try again.';

  @override
  String get errorGenericRetry => 'An error occurred. Please try again.';

  @override
  String get errorGeneric => 'An error occurred.';

  @override
  String get fieldHelpTooltip => 'What is this?';

  @override
  String typeToConfirmInstruction(String text) {
    return 'Type \"$text\" to confirm:';
  }

  @override
  String get daysLabel => 'd';

  @override
  String get noneOption => 'None';

  @override
  String get discardButton => 'Discard';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'Your changes will not be saved.';

  @override
  String get keepEditingButton => 'Keep editing';

  @override
  String get orderSavedMessage => 'Order saved';

  @override
  String get segmentSelectBothStops => 'Select both a From and a To stop.';

  @override
  String get segmentStopsMustDiffer => 'From and To stops must differ.';

  @override
  String get segmentAddLegFirst => 'Add at least one leg before saving.';

  @override
  String get segmentAlreadyExistsTitle => 'Segment already exists';

  @override
  String get segmentAlreadyExistsMessage =>
      'A segment already connects these two stops. What do you want to do?';

  @override
  String get segmentJoin => 'Join';

  @override
  String get segmentReplace => 'Replace';

  @override
  String get segmentFromStopLabel => 'From Stop';

  @override
  String get segmentToStopLabel => 'To Stop';

  @override
  String get visibilityScreenTitle => 'Who can see this?';

  @override
  String get visibilityAddPerson => 'Add person';

  @override
  String get visibilitySearchByUsername => 'Search by username…';

  @override
  String get couldNotLoadRatings => 'Could not load ratings';

  @override
  String get stopNotFound => 'Stop not found.';

  @override
  String get mapPickLocationTitle => 'Pick Location';

  @override
  String get mapConfirmLocation => 'Confirm Location';

  @override
  String get stopCostHint => 'e.g. 20';

  @override
  String get ratingsTitle => 'Ratings';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get ratingsOverallLabel => 'OVERALL';

  @override
  String get rateThisTrip => 'Rate this trip';

  @override
  String get editYourItinerary => 'Edit your itinerary';

  @override
  String get deletedUser => 'Deleted User';

  @override
  String get annotationContentHint => 'What should travelers know?';

  @override
  String get countryPickerTitle => 'Select country';

  @override
  String get countrySearchHint => 'Search countries…';

  @override
  String get countryNoneClear => 'None / Clear';

  @override
  String get languageSearchHint => 'Search languages…';

  @override
  String get coverChangeButton => 'Change';

  @override
  String get coverEditCropButton => 'Edit crop';

  @override
  String get coverAdjustTitle => 'Adjust cover photo';

  @override
  String get mdBoldTooltip => 'Bold';

  @override
  String get mdItalicTooltip => 'Italic';

  @override
  String get mdHeading1Tooltip => 'Heading 1';

  @override
  String get mdHeading2Tooltip => 'Heading 2';

  @override
  String get mdBulletListTooltip => 'Bullet list';

  @override
  String get mdNumberedListTooltip => 'Numbered list';

  @override
  String get mdEditTab => 'Edit';

  @override
  String get mdPreviewTab => 'Preview';

  @override
  String get legCostHint => 'e.g. 12.50';

  @override
  String get addLegButton => 'Add leg';

  @override
  String get totalLabel => 'Total';

  @override
  String get reorderOrphanTitle => 'Save reorder?';

  @override
  String reorderOrphanMessage(int count, String segments) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transit segments will be deleted because their stops will no longer be in adjacent tracks:\n\n$segments',
      one:
          '$count transit segment will be deleted because its stops will no longer be in adjacent tracks:\n\n$segments',
    );
    return '$_temp0';
  }

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get usernameRequired => 'Username is required';

  @override
  String get usernameTooShort => 'Username must be at least 4 characters';

  @override
  String get usernameTooLong => 'Username cannot exceed 30 characters';

  @override
  String get usernameInvalidFormat =>
      'Letters, numbers, periods and underscores only. Must start with a letter, end with a letter or number.';

  @override
  String get usernameConsecutiveSpecial =>
      'Cannot have consecutive periods or underscores';

  @override
  String get displayNameTooLong => 'Display name cannot exceed 50 characters';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailMessage =>
      'Verify your email to unlock creating trips, rating, and following people.';

  @override
  String get verifyEmailButton => 'Verify with Google';

  @override
  String get emailVerifiedSuccess => 'Email verified — you\'re all set!';

  @override
  String get resendVerificationButton => 'Resend verification email';

  @override
  String get verifyEmailGoogleUnverified =>
      'Google hasn\'t verified this email address. Verify it in your Google account and try again, or use the verification email instead.';

  @override
  String get verificationEmailSent =>
      'Verification email sent — check your inbox.';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your account email and we\'ll send you a link to set a new password.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Send reset link';

  @override
  String get forgotPasswordSentTitle => 'Check your email';

  @override
  String get forgotPasswordSentBody =>
      'If an account exists for that email, we\'ve sent a password reset link. Check your inbox and spam folder. We send at most two links an hour and five a day.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Enter your current password, then choose a new one. Changing it signs out every other device.';

  @override
  String get changePasswordCurrentLabel => 'Current password';

  @override
  String get changePasswordNewLabel => 'New password';

  @override
  String get changePasswordConfirmLabel => 'Confirm new password';

  @override
  String get changePasswordMismatch => 'Passwords don\'t match.';

  @override
  String get changePasswordSameAsOld =>
      'New password must differ from the current one.';

  @override
  String get changePasswordSubmit => 'Change password';

  @override
  String get changePasswordConfirmMessage =>
      'This signs you out on all your other devices. Continue?';

  @override
  String get changePasswordSuccess =>
      'Password changed. Other devices were signed out.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get speaksLabel => 'Speaks';

  @override
  String get removeButton => 'Remove';

  @override
  String get doneTooltip => 'Done';

  @override
  String get addButton => 'Add';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'Your account, itineraries, follows, and ratings will be anonymized or deleted per our privacy policy. You will be signed out immediately. This cannot be undone.';

  @override
  String get deleteAccountRequiredText => 'DELETE MY ACCOUNT';

  @override
  String get deleteAccountConfirmLabel => 'Delete my account';

  @override
  String get deleteAccountPasswordError =>
      'Incorrect password. Please try again.';

  @override
  String get deleteAccountGenericError =>
      'Something went wrong. Please try again.';

  @override
  String get deleteAccountCannotUndo => 'This cannot be undone';

  @override
  String get deleteAccountWillRemove =>
      'Deleting your account will permanently remove:';

  @override
  String get deleteAccountBullet1 => 'Your profile and all personal data';

  @override
  String get deleteAccountBullet2 => 'All your itineraries and stops';

  @override
  String get deleteAccountBullet3 => 'Your follow relationships';

  @override
  String get deleteAccountNote =>
      'Ratings you gave to other itineraries will be kept anonymously as community data.';

  @override
  String get deleteAccountEnterPassword => 'Enter your password to confirm';

  @override
  String get deleteAccountEnterPasswordError =>
      'Please enter your password to continue.';

  @override
  String get deleteAccountPasswordLabel => 'Password';

  @override
  String get deleteAccountPasswordHelpTitle => 'Confirm password';

  @override
  String get deleteAccountPasswordHelpMessage =>
      'Re-enter your password to confirm deletion. Account deletion is permanent and cannot be undone.';

  @override
  String get deleteAccountButton => 'Delete My Account';

  @override
  String get deleteAccountGoogleExplain =>
      'This account uses Google Sign-In. Re-authenticate with Google to confirm deletion.';

  @override
  String get deleteAccountGoogleButton => 'Continue with Google';

  @override
  String get deleteAccountOrDivider => 'OR';

  @override
  String get deleteAccountGoogleAlternative =>
      'Prefer Google? Re-authenticate with Google instead.';

  @override
  String get deleteAnnotationTitle => 'Delete annotation?';

  @override
  String get deleteAnnotationMessage =>
      'This will permanently remove this annotation from the itinerary.';

  @override
  String get deleteAnnotationStopMessage =>
      'This annotation will be permanently removed.';

  @override
  String get removeTransitTitle => 'Remove transit between stops?';

  @override
  String get removeTransitMessage =>
      'The connection between these two stops will be cleared. You can add a new one later.';

  @override
  String get shareTooltip => 'Share';

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareLinkCopied => 'Link copied';

  @override
  String get shareVia => 'Share via…';

  @override
  String get editDetailsTooltip => 'Edit details & image';

  @override
  String get descriptionSection => 'Description';

  @override
  String get annotationsSection => 'Annotations';

  @override
  String get addAnnotationButton => 'Add annotation';

  @override
  String get noAnnotationsYet => 'No annotations yet.';

  @override
  String get stopsList => 'Stop list';

  @override
  String get editStopsButton => 'Edit stops';

  @override
  String get arrangeStops => 'Arrange stops';

  @override
  String get arrangeHint =>
      'Drag or tap a stop, then pick where it goes: between tracks for a track of its own, or onto a track as an alternative. Drag a number to move its whole track.';

  @override
  String arrangeMovingStop(String name) {
    return 'Moving $name — tap where it goes';
  }

  @override
  String arrangeMovingTrack(int number) {
    return 'Moving track $number — tap where it goes';
  }

  @override
  String get arrangeNewTrackHere => 'New track here';

  @override
  String get arrangeAddAsAlternative => 'Add as alternative';

  @override
  String arrangeMoveStop(String name) {
    return 'Move $name';
  }

  @override
  String arrangeMoveTrack(int number) {
    return 'Move track $number';
  }

  @override
  String get orderByDistance => 'Order by distance';

  @override
  String get orderByDistanceWorking => 'Working out an order…';

  @override
  String orderByDistanceStartsAt(String name) {
    return 'Starts at $name, which stays first.';
  }

  @override
  String orderByDistanceEndsAt(String name) {
    return 'Ends at $name, which stays last.';
  }

  @override
  String get orderByDistanceStartTitle => 'Where should the trip start?';

  @override
  String orderByDistanceStartAtFirst(String name) {
    return 'At $name';
  }

  @override
  String get orderByDistanceStartAtFirstHint => 'It stays the first stop';

  @override
  String get orderByDistanceStartAnywhere => 'Wherever fits best';

  @override
  String orderByDistanceWouldStartAt(String name) {
    return 'Would start at $name';
  }

  @override
  String get orderByDistanceEndTitle => 'Where should the trip end?';

  @override
  String orderByDistanceEndAtLast(String name) {
    return 'At $name';
  }

  @override
  String get orderByDistanceEndAtLastHint => 'It stays the last stop';

  @override
  String get orderByDistanceEndAnywhere => 'Wherever fits best';

  @override
  String orderByDistanceWouldEndAt(String name) {
    return 'Would end at $name';
  }

  @override
  String get orderByDistanceLegsTitle => 'Transit segments';

  @override
  String get orderByDistanceKeepLegs => 'Keep linked stops together';

  @override
  String get orderByDistanceKeepLegsHint => 'No transit segment is deleted';

  @override
  String get orderByDistanceBreakLegs =>
      'Delete transit segments for a better order';

  @override
  String get orderByDistanceNoChange =>
      'With these choices, the order stays as it is.';

  @override
  String get orderByDistanceSuggest => 'Suggest';

  @override
  String get orderByDistanceAlreadyInOrder =>
      'The tracks are already in order by distance.';

  @override
  String orderByDistanceTooFewLocated(int located, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      located,
      locale: localeName,
      other:
          'Only $located of $total tracks have a saved location, so they can\'t be ordered by distance.',
      one:
          'Only 1 of $total tracks has a saved location, so they can\'t be ordered by distance.',
      zero:
          'None of the $total tracks has a saved location, so they can\'t be ordered by distance.',
    );
    return '$_temp0';
  }

  @override
  String get suggestedOrderTitle => 'Suggested order';

  @override
  String suggestedOrderMoved(int moved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      moved,
      locale: localeName,
      other: '$moved of $total tracks move',
      one: '1 of $total tracks moves',
    );
    return '$_temp0';
  }

  @override
  String suggestedOrderUnmeasured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tracks have no saved location and stay after the track before them.',
      one: '1 track has no saved location and stays after the track before it.',
    );
    return '$_temp0';
  }

  @override
  String arrangeWasNumber(int number) {
    return 'was $number';
  }

  @override
  String get addStopTooltip => 'Add stop';

  @override
  String get mapSection => 'Map';

  @override
  String get openInMaps => 'Open in maps';

  @override
  String get otherMapsApp => 'Other maps app';

  @override
  String get openRouteInMaps => 'Open route in Google Maps';

  @override
  String routeTruncated(int count) {
    return 'Google Maps can only show the first $count stops';
  }

  @override
  String get routeFromMyLocation => 'From my location';

  @override
  String get routeFromMyLocationHint =>
      'Directions from where you are now, through the trip\'s stops';

  @override
  String get routeFromFirstStop => 'From the first stop';

  @override
  String get routeFromFirstStopHint =>
      'Just the trip, from its first stop to its last';

  @override
  String get openStreetMapContributors => 'OpenStreetMap contributors';

  @override
  String get poweredByOSM => 'Powered by OpenStreetMap';

  @override
  String get noStopsYetTapPlus => 'No stops yet. Tap + to add one.';

  @override
  String get communityRating => 'Community';

  @override
  String ratingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0';
  }

  @override
  String get yourRating => 'Your rating';

  @override
  String get rateIt => 'Rate it';

  @override
  String deleteOrphanSegmentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete transit segments?',
      one: 'Delete transit segment?',
    );
    return '$_temp0';
  }

  @override
  String deleteOrphanSegmentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are $count transit segments connecting these two stops. Adding a stop between them will hide them because the stops will no longer be adjacent. Delete the segments and continue?',
      one:
          'There is 1 transit segment connecting these two stops. Adding a stop between them will hide it because the stops will no longer be adjacent. Delete the segment and continue?',
    );
    return '$_temp0';
  }

  @override
  String get deleteAndContinue => 'Delete & continue';

  @override
  String get notSet => 'Not set';

  @override
  String get stopDetailsView => 'Stop Details';

  @override
  String get editStopTitle => 'Edit Stop';

  @override
  String get addStopTitle => 'Add Stop';

  @override
  String get editStopTooltip => 'Edit stop';

  @override
  String get duplicateStopTitle => 'Duplicate stop';

  @override
  String duplicateStopMessage(String name) {
    return '$name is already in this itinerary. Add it again anyway?';
  }

  @override
  String get addAnyway => 'Add anyway';

  @override
  String get itineraryUpdatedTitle => 'Itinerary updated elsewhere';

  @override
  String get itineraryUpdatedMessage =>
      'This itinerary was edited from another device. Go back and reload to see the latest version.';

  @override
  String get goBack => 'Go back';

  @override
  String get deleteStopTitle => 'Delete this stop?';

  @override
  String get deleteStopMessage =>
      'This will remove the stop, its annotations, and any transit segments connected to it. This cannot be undone.';

  @override
  String get viewOnlyTitle => 'View only';

  @override
  String get viewOnlyMessage => 'Tap the Edit button to make changes.';

  @override
  String get searchForPlaceLabel => 'Search for a place';

  @override
  String get searchAPlaceHelpTitle => 'Search a place';

  @override
  String get searchAPlaceHelpMessage =>
      'Type a place, restaurant or landmark name, then press Search. Pick a result to fill in the address and coordinates below — and the name, if you haven\'t typed one.';

  @override
  String get searchPlaceHintText => 'e.g. Eiffel Tower, Paris';

  @override
  String get stopDetailsSectionLabel => 'Stop details';

  @override
  String get placeNameLabel => 'Place name';

  @override
  String get placeNameHelp =>
      'Name of the place, restaurant, landmark, or stop.';

  @override
  String get placeNameRequired => 'Place name is required';

  @override
  String get addressLabel => 'Address';

  @override
  String get addressHelp => 'Street address or area description. Optional.';

  @override
  String get mapLinkLabel => 'Google Maps link';

  @override
  String get mapLinkHint => 'Paste a Google Maps link';

  @override
  String get mapLinkInvalid => 'Enter a valid Google Maps link';

  @override
  String get mapLinkPaste => 'Paste';

  @override
  String get mapLinkClear => 'Clear';

  @override
  String get locationModeCoordinates => 'Coordinates';

  @override
  String get locationModeGoogleMaps => 'Google Maps';

  @override
  String get linkPreviewOpensInMaps => 'Opens in Google Maps';

  @override
  String get linkPreviewLoading => 'Loading preview…';

  @override
  String get linkPreviewTitleCopied => 'Title copied';

  @override
  String get linkPreviewMapMobileOnly =>
      'Map preview available in the mobile app';

  @override
  String get googleMapsSearchHelpTitle => 'Search Google Maps';

  @override
  String get googleMapsSearchHelpMessage =>
      'Ntripi searches OpenStreetMap first. If the place isn\'t there, search Google Maps. For a Google place, Ntripi keeps only Google\'s ID for it and your search words, so type the stop\'s name yourself.';

  @override
  String get placeSearchButton => 'Search';

  @override
  String get placeSearchNoResults => 'No places found on OpenStreetMap.';

  @override
  String get searchOnGoogleMaps => 'Search on Google Maps';

  @override
  String get googleMapsPlaceLabel => 'Google Maps place';

  @override
  String googlePlaceSearchedAs(String query) {
    return 'Searched: “$query”';
  }

  @override
  String get googlePlaceChange => 'Change';

  @override
  String get googlePlaceMissing =>
      'Google can\'t find this place anymore. Search for it again.';

  @override
  String get googlePlaceSearchAgain => 'Search again';

  @override
  String get mapLinkShortLinkHint =>
      'A short link can\'t appear on the trip\'s map. Search for the place above to put it there.';

  @override
  String get placeCreditOpenStreetMap =>
      'Place data © OpenStreetMap contributors';

  @override
  String tripMapStopsNotShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops aren\'t on the map',
      one: '1 stop isn\'t on the map',
    );
    return '$_temp0';
  }

  @override
  String get tripMapEmpty => 'No stops on the map yet';

  @override
  String get coordinatesHelp =>
      'The map location for this stop. Tap \"Pick on map\" to set or adjust it.';

  @override
  String get pickOnMap => 'Pick on map';

  @override
  String get placeTypeLabel => 'Place type';

  @override
  String get placeTypeHelp =>
      'What kind of place this is (e.g. eat & drink, sleep, sight). Used for filtering and the map icon.';

  @override
  String get selectPlaceType => 'Select place type';

  @override
  String get placeTypeEatDrink => 'Eat & Drink';

  @override
  String get placeTypeSleep => 'Sleep';

  @override
  String get placeTypePray => 'Pray';

  @override
  String get placeTypeLearnSee => 'Learn & See';

  @override
  String get placeTypeBuy => 'Buy';

  @override
  String get placeTypePlayWatch => 'Play & Watch';

  @override
  String get placeTypeNature => 'Nature';

  @override
  String get placeTypeTransport => 'Transport';

  @override
  String get placeTypeHealBathe => 'Heal & Bathe';

  @override
  String get placeTypeEntertainment => 'Entertainment';

  @override
  String get placeTypeSight => 'Sight';

  @override
  String get placeTypeHintEatDrink =>
      'cafe, restaurant, bar, bakery, food truck';

  @override
  String get placeTypeHintSleep => 'hotel, hostel, campsite, inn, lodge';

  @override
  String get placeTypeHintPray => 'church, mosque, temple, synagogue, shrine';

  @override
  String get placeTypeHintLearnSee =>
      'museum, gallery, library, aquarium, observatory';

  @override
  String get placeTypeHintBuy => 'shop, market, mall, boutique, stall';

  @override
  String get placeTypeHintPlayWatch =>
      'stadium, gym, arena, court, bowling alley';

  @override
  String get placeTypeHintNature => 'beach, park, forest, mountain, waterfall';

  @override
  String get placeTypeHintTransport =>
      'airport, train station, bus stop, ferry terminal';

  @override
  String get placeTypeHintHealBathe =>
      'spa, hot spring, pool, sauna, bathhouse';

  @override
  String get placeTypeHintEntertainment =>
      'theater, cinema, concert hall, nightclub';

  @override
  String get placeTypeHintSight => 'monument, viewpoint, castle, square, ruin';

  @override
  String get recommendedTimeLabel => 'Recommended time to spend';

  @override
  String get timeToSpendHelp =>
      'Roughly how long you expect to stay here. Tap to set days, hours, and minutes.';

  @override
  String get stopIsFree => 'This stop is free';

  @override
  String get freeHelp => 'Toggle on if visiting this place costs nothing.';

  @override
  String get costLabel => 'Cost';

  @override
  String get costHelp =>
      'Approximate cost per person, in the itinerary\'s currency.';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get thoughtsLabel => 'Thoughts';

  @override
  String get thoughtsHelp =>
      'Your personal take on this stop — what to expect, what you loved, things to skip, opening tips. Use the toolbar to add bold, italic, headings, or bullet lists.';

  @override
  String get annotationsLabel => 'Annotations';

  @override
  String get annotationsHelp =>
      'Short tagged notes (advice, caution, avoid, info) attached to this stop. Useful for warnings or tips.';

  @override
  String get saveChangesButton => 'Save Changes';

  @override
  String get addStopButton => 'Add Stop';

  @override
  String get deleteStopButton => 'Delete Stop';

  @override
  String get timeToSpendModalTitle => 'Time to spend';

  @override
  String get editTransitTitle => 'Edit Transit';

  @override
  String get addTransitTitle => 'Add Transit';

  @override
  String get updateTransitButton => 'Update Transit';

  @override
  String get transportModeLabel => 'Mode';

  @override
  String get transportModeHelp =>
      'How you travel on this leg (walk, bus, train, ferry, etc.). Some modes reveal extra fields for line and direction.';

  @override
  String get transitLineLabel => 'Line (optional)';

  @override
  String get transitLineHelp =>
      'Optional. The line number or name (e.g. \"Bus 42\", \"M1\").';

  @override
  String get transitDirectionLabel => 'Direction (optional)';

  @override
  String get transitDirectionHelp =>
      'Optional. Where the line is headed (e.g. \"Northbound\", \"Châtelet\").';

  @override
  String get durationLabel => 'Duration';

  @override
  String get durationHelp => 'How long this leg takes in hours and minutes.';

  @override
  String get legCostHelp =>
      'Approximate cost in the itinerary\'s currency. Disabled when \"Free\" is on.';

  @override
  String get hoursLabel => 'h';

  @override
  String get minutesLabel => 'min';

  @override
  String get freeLegLabel => 'Free';

  @override
  String get freeLegHelp =>
      'Toggle on if this leg costs nothing (walking, included transfer, etc.).';

  @override
  String get legThoughtsLabel => 'Thoughts (optional)';

  @override
  String get legThoughtsHelp =>
      'Optional. Anything useful to know about this leg — booking tips, transfer instructions, where to sit, ticket cost surprises.';

  @override
  String get annotationTypeLabel => 'Type';

  @override
  String get annotationTypeHelp =>
      'Advice: a helpful tip. Caution: be careful. Avoid: don\'t go. Info: a neutral note.';

  @override
  String get annotationAdvice => 'Advice';

  @override
  String get annotationCaution => 'Caution';

  @override
  String get annotationAvoid => 'Avoid';

  @override
  String get annotationInfo => 'Info';

  @override
  String get annotationContentLabel => 'Content *';

  @override
  String get annotationContentHelp =>
      'Describe your advice, caution, warning, or note in one or two sentences.';

  @override
  String get annotationContentRequired => 'Content is required';

  @override
  String get editAnnotationTitle => 'Edit annotation';

  @override
  String get addAnnotationDialogTitle => 'Add annotation';

  @override
  String get saveButton => 'Save';

  @override
  String get itineraryChangedElsewhere =>
      'Itinerary changed elsewhere — close and reopen to see the latest order.';

  @override
  String moveStopFull(int max) {
    return 'Full $max/$max';
  }

  @override
  String get removeRatingTitle => 'Remove your rating?';

  @override
  String get removeRatingMessage =>
      'Your rating will be deleted and the average will update for everyone viewing this itinerary.';

  @override
  String get rateItineraryTitle => 'Rate this itinerary';

  @override
  String get overallRatingLabel => 'Overall *';

  @override
  String get overallRatingHelp =>
      'Required. Your overall rating of this itinerary, from 1 to 5 stars.';

  @override
  String get ratingThanksMessage => 'Thanks! Your rating helps others.';

  @override
  String get yourImpressionLabel => 'Your impression (optional)';

  @override
  String get yourImpressionHelp =>
      'Optional. Share what stood out — highlights, regrets, who you\'d recommend it to. Use the toolbar to add bold, italic, headings, or bullet lists.';

  @override
  String get removeMyRatingTooltip => 'Remove my rating';

  @override
  String get wantToShareMore => 'Want to share more? (optional)';

  @override
  String get safetyLabel => 'Safety';

  @override
  String get safetyHelp => 'Optional. How safe you felt during this trip.';

  @override
  String get experienceLabel => 'Experience';

  @override
  String get experienceHelp =>
      'Optional. How enjoyable and memorable the trip was.';

  @override
  String get accessibilityLabel => 'Accessibility';

  @override
  String get accessibilityHelp =>
      'Optional. How accessible the itinerary is (mobility, language, signage).';

  @override
  String get familyFriendlyLabel => 'Family-friendly';

  @override
  String get familyFriendlyHelp =>
      'Optional. How suitable the trip is for families with children.';

  @override
  String get crowdednessLabel => 'Uncrowded';

  @override
  String get crowdednessHelp =>
      'Optional. How uncrowded and spacious it felt — 5 = pleasantly uncrowded, 1 = overcrowded.';

  @override
  String get showOptionalFields => 'Show optional fields';

  @override
  String get hideOptionalFields => 'Hide optional fields';

  @override
  String get transportModeWalk => 'Walk';

  @override
  String get transportModeBus => 'Bus';

  @override
  String get transportModeTram => 'Tram';

  @override
  String get transportModeMetro => 'Metro';

  @override
  String get transportModeTrain => 'Train';

  @override
  String get transportModeTaxi => 'Taxi';

  @override
  String get transportModeUber => 'Uber';

  @override
  String get transportModeBike => 'Bike';

  @override
  String get transportModeFerry => 'Ferry';

  @override
  String get transportModeCar => 'Car';

  @override
  String get transportModeAirplane => 'Airplane';

  @override
  String get dimensionOverall => 'Overall';

  @override
  String get dimensionOverallDesc => 'General impression';

  @override
  String get dimensionSafetyDesc => 'How safe you felt throughout';

  @override
  String get dimensionExperienceDesc => 'Quality of the overall experience';

  @override
  String get dimensionAccessibilityDesc => 'Ease of access for all abilities';

  @override
  String get dimensionFamilyFriendlyDesc =>
      'Suitability for children and families';

  @override
  String get dimensionCrowdednessDesc => 'How uncrowded and spacious it felt';

  @override
  String dimensionRatingTitle(String label) {
    return '$label Rating';
  }

  @override
  String noRatingsYetFor(String label) {
    return 'No ratings yet for $label';
  }

  @override
  String basedOnRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count ratings',
      one: 'Based on $count rating',
    );
    return '$_temp0';
  }

  @override
  String get ratersLabel => 'Raters';

  @override
  String get annotationAdviceDesc => 'Something useful or pro-tip.';

  @override
  String get annotationCautionDesc => 'Pay attention — surprises possible.';

  @override
  String get annotationAvoidDesc => 'Don\'t do this. Save your time.';

  @override
  String get annotationInfoDesc => 'A neutral fact worth knowing.';

  @override
  String get unknownUser => 'Unknown';

  @override
  String timeAgoMonths(int count) {
    return '${count}mo ago';
  }

  @override
  String timeAgoDays(int count) {
    return '${count}d ago';
  }

  @override
  String timeAgoHours(int count) {
    return '${count}h ago';
  }

  @override
  String timeAgoMinutes(int count) {
    return '${count}min ago';
  }

  @override
  String get timeJustNow => 'Just now';

  @override
  String get yearsAbbrev => 'y';

  @override
  String get timeLabel => 'Time';

  @override
  String get transitLabel => 'Transit';

  @override
  String get noLegsYetTapAdd => 'No legs yet. Tap ＋ to add.';

  @override
  String get segmentNeedsOneLeg =>
      'A segment needs at least one leg. Delete the segment instead.';

  @override
  String fromStopName(String name) {
    return 'From $name';
  }

  @override
  String toStopName(String name) {
    return 'To $name';
  }

  @override
  String get visibilityPublicDesc => 'Anyone with the link can view.';

  @override
  String get visibilityFollowersDesc => 'Only people who follow you.';

  @override
  String get visibilityRestrictedDesc => 'Only people you allow.';

  @override
  String get visibilityOnlyMeDesc => 'Just you.';

  @override
  String get saveItineraryFirstAllowlist =>
      'Save the itinerary first, then manage your allowlist from the edit screen.';

  @override
  String get allowlistLabel => 'Allowlist';

  @override
  String personCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '$count person',
    );
    return '$_temp0';
  }

  @override
  String removedFromAllowlist(String name) {
    return 'Removed $name from allowlist';
  }

  @override
  String get addPeople => 'Add people';

  @override
  String get otherOption => 'Other';

  @override
  String get thisItineraryFallback => 'this itinerary';

  @override
  String get discardReorderMessage => 'Your reorder will not be saved.';

  @override
  String get unnamedStop => '(unnamed)';

  @override
  String transitSegmentsWillBeDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transit segments will be deleted',
      one: '1 transit segment will be deleted',
    );
    return '$_temp0';
  }

  @override
  String andMoreCount(int count) {
    return '… and $count more';
  }

  @override
  String segmentToWillBeDeleted(String name) {
    return '→ $name  —  segment will be deleted';
  }

  @override
  String get messageLabel => 'Message';

  @override
  String get annotationKeepShortHint =>
      'Keep it short — under 200 characters reads best on small screens.';

  @override
  String get transportModeSection => 'Transport mode';

  @override
  String get lineDirectionSection => 'Line & direction';

  @override
  String get durationCostSection => 'Duration & cost';

  @override
  String get allRatersLabel => 'All raters';

  @override
  String travelersRatedThis(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travelers rated this',
      one: '$count traveler rated this',
    );
    return '$_temp0';
  }

  @override
  String get byDimensionLabel => 'By dimension';

  @override
  String get notEnoughRatings => 'Not enough ratings';

  @override
  String get youRatedThis => 'You rated this';

  @override
  String get changeButton => 'Change';

  @override
  String get hideReview => 'Hide review';

  @override
  String get readReview => 'Read review';

  @override
  String get notesLabel => 'Notes';

  @override
  String get viewLess => 'view less';

  @override
  String get viewMore => '... view more';

  @override
  String get imageTooLarge => 'Image is too large (max 10 MB).';

  @override
  String get couldNotLoadImage => 'Could not load image. Please try another.';

  @override
  String imageFormatUnsupported(String format) {
    return '$format images can\'t be opened here. Choose a JPEG, PNG or WebP image.';
  }

  @override
  String get imageFormatUnknown =>
      'This file can\'t be opened as an image. Choose a JPEG, PNG or WebP image.';

  @override
  String get pinchToZoomHint => 'Pinch to zoom · Drag to reposition';

  @override
  String get rotateImageTooltip => 'Rotate 90°';

  @override
  String get addCoverImage => 'Add a cover image';

  @override
  String get coverOptionalMapFallback =>
      'Optional — the map will be used otherwise.';

  @override
  String get noCoverImage => 'No cover image';

  @override
  String get mapTapToPlacePin => 'Tap the map to place a pin';

  @override
  String get mapTapToMovePin =>
      'Tap elsewhere to move the pin, then tap Confirm';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapUseMyLocation => 'Use my location';

  @override
  String get mapSearchNoResults => 'No places found.';

  @override
  String get mapSearchThisArea => 'Search this area';

  @override
  String get mapUnnamedPlace => 'Unnamed location';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get locationServiceDisabled => 'Location services are disabled';

  @override
  String get locationUnavailable => 'Couldn\'t get your location';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get nothingToPreview => 'Nothing to preview yet.';

  @override
  String get rateOverallFirstHint =>
      'Rate your overall impression. Once you do, you can share more.';

  @override
  String get splashTagline =>
      'Discover & share travel itineraries\ncrafted by real explorers';

  @override
  String get splashMotto => 'Explore the world, one route at a time';

  @override
  String get tripsPillLabel => 'trips';

  @override
  String get stopsPillLabel => 'stops';

  @override
  String get travelledPillLabel => 'travelled';

  @override
  String get stopFallbackName => 'Stop';

  @override
  String stopWithNumber(int n) {
    return 'Stop $n';
  }

  @override
  String get undoLabel => 'Undo';

  @override
  String get updateYourRating => 'Update your rating';

  @override
  String get addParallelStopLabel => '// stop';

  @override
  String get aStopFallback => 'A stop';

  @override
  String get locationLabel => 'Location';

  @override
  String get noLocationSet => 'No location set';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get invalidLatitudeError =>
      'Latitude must be a number between -90 and 90';

  @override
  String get invalidLongitudeError =>
      'Longitude must be a number between -180 and 180';

  @override
  String get coordinatesPairRequiredError =>
      'Enter both latitude and longitude';

  @override
  String get detailsSection => 'Details';

  @override
  String get selectLanguagesTitle => 'Select languages';

  @override
  String get done => 'Done';

  @override
  String alreadyInItinerary(String name) {
    return '$name is already in this itinerary.';
  }

  @override
  String stopNumberOfTotal(int n, int total) {
    return 'Stop $n of $total';
  }

  @override
  String shareCaption(String title, String stops, String duration) {
    return 'Check out \"$title\" on Ntripi — $stops, $duration';
  }

  @override
  String shareProfileCaption(String name) {
    return '$name on Ntripi — see where they\'ve been';
  }

  @override
  String get apiErrorNotAuthenticated => 'You are not signed in.';

  @override
  String get apiErrorAccountDeactivated => 'Your account has been deactivated.';

  @override
  String get apiErrorEmailUnverified =>
      'Verify your email via Google to do this.';

  @override
  String get apiErrorItineraryNotFound => 'Itinerary not found.';

  @override
  String get apiErrorItineraryNotOwner =>
      'You don\'t have permission to modify this itinerary.';

  @override
  String get apiErrorIfMatchRequired =>
      'This change could not be saved — please reload and try again.';

  @override
  String get apiErrorItineraryStale =>
      'The itinerary was modified — please reload.';

  @override
  String get apiErrorGoogleTokenInvalid => 'Invalid Google token.';

  @override
  String get apiErrorGoogleAccountMismatch =>
      'That Google account doesn\'t match this one. Choose the account you signed up with.';

  @override
  String get apiErrorGoogleEmailUnverified =>
      'An Ntripi account already uses this email address, and Google hasn\'t verified that it\'s yours. Sign in with your password, or verify the address in your Google account and try again.';

  @override
  String get apiErrorInvalidGrant =>
      'Your session expired. Please sign in again.';

  @override
  String get apiErrorStopNotFound => 'Stop not found.';

  @override
  String get apiErrorTrackNotFound =>
      'Track not found, or it doesn\'t belong to this itinerary.';

  @override
  String get apiErrorSegmentNotFound => 'Transit segment not found.';

  @override
  String get apiErrorLegNotFound => 'Transport leg not found.';

  @override
  String get apiErrorItineraryAccessDenied =>
      'You don\'t have access to this itinerary.';

  @override
  String get apiErrorAllowlistRestrictedOnly =>
      'The allowlist only applies to restricted itineraries.';

  @override
  String get apiErrorUserNotFound => 'User not found.';

  @override
  String get apiErrorAllowlistUserExists => 'This user already has access.';

  @override
  String get apiErrorAllowlistUserNotFound =>
      'User not found in the allowlist.';

  @override
  String get apiErrorRankCollision => 'Ordering conflict — please retry.';

  @override
  String get apiErrorAnnotationNotFound => 'Annotation not found.';

  @override
  String get apiErrorRatingNotFound => 'You haven\'t rated this itinerary.';

  @override
  String get apiErrorSegmentAlreadyExists =>
      'A segment already connects these two stops.';

  @override
  String get apiErrorIncorrectPassword => 'Incorrect password.';

  @override
  String get apiErrorLoginInvalid => 'Incorrect email/username or password.';

  @override
  String get apiErrorCannotFollowSelf => 'You cannot follow yourself.';

  @override
  String get apiErrorNotFollowing => 'You are not following this user.';

  @override
  String get apiErrorFollowRequestNotFound => 'Follow request not found.';

  @override
  String get apiErrorFollowRequestAlreadyAccepted =>
      'This follow request has already been accepted.';

  @override
  String get apiErrorCannotRejectRequest =>
      'You cannot reject this follow request.';

  @override
  String get apiErrorAccountPrivate => 'This account is private.';

  @override
  String get apiErrorTosRequired =>
      'You must accept the Terms of Service to register.';

  @override
  String get apiErrorUsernameTaken => 'This username is already taken.';

  @override
  String get apiErrorEmailTaken => 'An account with this email already exists.';

  @override
  String get apiErrorEmailUnavailable =>
      'This email address can\'t be used to create an account.';

  @override
  String get reportItineraryTitle => 'Report this itinerary';

  @override
  String get reportItineraryTooltip => 'Report';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonNsfw => 'Nudity or sexual content';

  @override
  String get reportReasonViolence => 'Violence';

  @override
  String get reportReasonHateSpeech => 'Hate speech';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonCopyright => 'Copyright infringement';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNotesHint => 'Add details (optional)';

  @override
  String get reportSubmit => 'Submit report';

  @override
  String get reportThanks => 'Thanks. We\'ll review this report.';

  @override
  String get apiErrorReportOwnContent => 'You can\'t report your own content.';

  @override
  String get apiErrorReportRateLimited =>
      'Too many reports. Please try again later.';

  @override
  String get apiErrorPlaceSearchRateLimited =>
      'You\'ve used this hour\'s Google searches. Try again later, or paste a Google Maps link.';

  @override
  String get apiErrorPlaceSearchUnavailable =>
      'Google search isn\'t available right now. You can paste a Google Maps link instead.';

  @override
  String get imageBlockedNsfw =>
      'This image appears to contain content that isn\'t allowed.';

  @override
  String get apiErrorImageModerationRejected =>
      'This image can\'t be uploaded because it may contain prohibited content.';

  @override
  String get suspendedTitle => 'Your account is suspended';

  @override
  String get suspendedMessage =>
      'A moderator has suspended this account for breaking our community guidelines. You can\'t sign in while the suspension is active.';

  @override
  String get suspendedAppealButton => 'Appeal this decision';

  @override
  String get suspendedBackToLogin => 'Back to sign in';

  @override
  String get hiddenBannerTitle => 'Hidden by a moderator';

  @override
  String get hiddenBannerMessage =>
      'Only you can see this itinerary. It won\'t appear in the feed, in search, or on its share page. You can appeal from Account status in settings.';

  @override
  String get hiddenReviewMessage =>
      'Only you can see this review. It won\'t appear on the itinerary or count towards its rating.';

  @override
  String get hiddenProfileMessage =>
      'Only you can see your display name and bio. Other people see your @username instead.';

  @override
  String get accountStatusTitle => 'Account status';

  @override
  String get violationsEmpty => 'No moderation actions on your account.';

  @override
  String get violationHidden => 'Hidden';

  @override
  String get violationRemoved => 'Removed';

  @override
  String get violationWarned => 'Warning';

  @override
  String get violationBanned => 'Suspension';

  @override
  String get violationOther => 'Moderation action';

  @override
  String get violationLifted => 'Lifted';

  @override
  String get appealPending => 'Appeal under review';

  @override
  String get appealRejected => 'Appeal rejected';

  @override
  String get appealRestored => 'Restored';

  @override
  String get appealReduced => 'Penalty reduced';

  @override
  String get appealAvailable => 'Appeal available';

  @override
  String get appealSubmit => 'Appeal';

  @override
  String get appealSubmitted =>
      'Appeal submitted. We\'ll email you the outcome.';

  @override
  String get appealFormTitle => 'Appeal this decision';

  @override
  String get appealFormMessage =>
      'Explain why you believe this was incorrect. A moderator will review it.';

  @override
  String get appealReasonLabel => 'Your explanation';

  @override
  String get appealReasonRequired => 'Please explain why you\'re appealing.';

  @override
  String appealCooldownUntil(String date) {
    return 'You can appeal again after $date.';
  }

  @override
  String get apiErrorAppealPending =>
      'You already have an appeal pending for this item.';

  @override
  String get apiErrorAppealCooldown =>
      'You can only appeal this item again 30 days after a rejected appeal.';

  @override
  String get apiErrorAppealTargetNotFound =>
      'There is no moderation action to appeal here.';

  @override
  String get apiErrorTextModerationRejected =>
      'This text may violate the community guidelines, so it wasn\'t saved. Please edit it and try again.';

  @override
  String get apiErrorCannotBlockSelf => 'You can\'t block yourself.';

  @override
  String moderationRejectedBecause(String reason) {
    return 'This text wasn\'t saved because it may contain $reason. Please edit it and try again.';
  }

  @override
  String get moderationCategoryMinors => 'content involving minors';

  @override
  String get moderationCategorySexual => 'sexual content';

  @override
  String get moderationCategoryHate => 'hate speech';

  @override
  String get moderationCategoryHarassment => 'harassment';

  @override
  String get moderationCategoryViolence => 'violent content';

  @override
  String get moderationCategorySelfHarm => 'content about self-harm';

  @override
  String get moderationCategoryIllicit => 'illegal activity';

  @override
  String get reportReasonCsam => 'Child sexual abuse material';

  @override
  String get reportReasonSexualContent => 'Nudity or sexual content';

  @override
  String get reportReasonViolenceThreat => 'Violence or threats';

  @override
  String get reportContent => 'Report';

  @override
  String get reportUser => 'Report this account';

  @override
  String get reportStop => 'Report this stop';

  @override
  String get reportReview => 'Report this review';

  @override
  String get reportAnnotation => 'Report this annotation';

  @override
  String get blockUser => 'Block';

  @override
  String get unblockUser => 'Unblock';

  @override
  String blockUserTitle(String username) {
    return 'Block @$username?';
  }

  @override
  String get blockUserMessage =>
      'You won\'t see each other\'s trips or profiles, and neither of you can follow the other. They won\'t be told.';

  @override
  String get blockedUsers => 'Blocked accounts';

  @override
  String get blockedUsersEmpty => 'You haven\'t blocked anyone.';

  @override
  String get profileUnavailableTitle => 'Account unavailable';

  @override
  String get profileUnavailableMessage =>
      'This account doesn\'t exist or is no longer available.';

  @override
  String get itineraryNoAccessTitle => 'You can\'t open this itinerary';

  @override
  String get itineraryNoAccessMessage =>
      'Only the people its owner shares it with can open it. If they meant you to see it, ask them to share it with you.';

  @override
  String get itineraryUnavailableTitle => 'This itinerary isn\'t available';

  @override
  String get itineraryUnavailableMessage =>
      'It may have been deleted, or the link may be wrong.';

  @override
  String blockedUserRemoved(String username) {
    return 'Unblocked @$username.';
  }

  @override
  String blockedUserAdded(String username) {
    return 'Blocked @$username.';
  }

  @override
  String get abuseContact => 'Report abuse';

  @override
  String get abuseContactSubtitle => 'Email us about harmful content';

  @override
  String get communityGuidelines => 'Community guidelines';

  @override
  String get moderationHintTitle => 'This might read as offensive';

  @override
  String get moderationHintBody =>
      'You can post it anyway — this is only a heads-up, not a block.';

  @override
  String get hiddenAppealAction => 'Ask us to review this';

  @override
  String hiddenBannerReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get bugReportTitle => 'Report a problem';

  @override
  String get bugReportHint => 'What went wrong?';

  @override
  String get bugReportSubmit => 'Send report';

  @override
  String get bugReportThanks => 'Thanks. We\'ll look into it.';

  @override
  String get bugReportAttachmentNotice =>
      'Your screenshot and device details are attached.';

  @override
  String get bugReportCategoryCrash => 'The app froze or closed';

  @override
  String get bugReportCategoryVisual => 'Something looks wrong';

  @override
  String get bugReportCategoryData => 'Wrong or missing information';

  @override
  String get bugReportCategorySlow => 'Too slow';

  @override
  String get bugReportCategoryOther => 'Something else';

  @override
  String get bugReportNavigate => 'Navigate';

  @override
  String get bugReportDraw => 'Draw';

  @override
  String get settingsReportBug => 'Report a bug';

  @override
  String get settingsShakeToReport => 'Shake to report';

  @override
  String get settingsShakeToReportDetail =>
      'Shake your phone to report a problem';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty =>
      'Nothing here yet.\nFollows, ratings and saves will show up here.';

  @override
  String notificationsCountLabel(int count) {
    return 'Recent · $count';
  }

  @override
  String get notificationSomeone => 'Someone';

  @override
  String get notificationGeneric => 'You have a new notification.';

  @override
  String get notificationTapForDetails => 'Tap for details and to appeal';

  @override
  String notificationFollowRequest(String name) {
    return '$name asked to follow you';
  }

  @override
  String notificationNewFollower(String name) {
    return '$name started following you';
  }

  @override
  String notificationFollowAccepted(String name) {
    return '$name accepted your follow request';
  }

  @override
  String notificationRated(String name) {
    return '$name rated one of your itineraries';
  }

  @override
  String notificationSaved(String name) {
    return '$name saved one of your itineraries';
  }

  @override
  String notificationEditorAdded(String name, String title) {
    return '$name added you as an editor of “$title”';
  }

  @override
  String notificationEditorAddedUntitled(String name) {
    return '$name added you as an editor of an itinerary';
  }

  @override
  String get notificationEditorAddedDetail =>
      'You can now edit its stops, description and notes';

  @override
  String notificationViewerAdded(String name, String title) {
    return '$name shared “$title” with you';
  }

  @override
  String notificationViewerAddedUntitled(String name) {
    return '$name shared an itinerary with you';
  }

  @override
  String get notificationViewerAddedDetail => 'You can now open this itinerary';

  @override
  String notificationHidden(String title) {
    return '“$title” was hidden';
  }

  @override
  String get notificationHiddenUntitled => 'One of your itineraries was hidden';

  @override
  String notificationRemoved(String title) {
    return '“$title” was removed';
  }

  @override
  String get notificationRemovedUntitled =>
      'One of your itineraries was removed';

  @override
  String get notificationSettingsOptionalLabel => 'Optional';

  @override
  String get notificationSettingsRatings => 'Ratings';

  @override
  String get notificationSettingsRatingsDetail =>
      'When someone rates your itinerary';

  @override
  String get notificationSettingsSaves => 'Saves';

  @override
  String get notificationSettingsSavesDetail =>
      'When someone saves your itinerary';

  @override
  String get notificationSettingsFollowAccepted => 'Follow accepted';

  @override
  String get notificationSettingsFollowAcceptedDetail =>
      'When someone accepts your follow request';

  @override
  String get notificationSettingsAlwaysOnNote =>
      'Follow requests and moderation notices are always on. A request you never see can\'t be answered, and you need to know when your content is hidden so you can appeal in time.';

  @override
  String settingsNotificationsOnCount(int count) {
    return '$count of 3 on';
  }

  @override
  String get notificationWarned => 'You\'ve received a moderation warning';

  @override
  String get notificationWarnedDetail => 'Tap to see why and to appeal';

  @override
  String get helpCenterFaqLabel => 'Common questions';

  @override
  String get helpCenterGetHelpLabel => 'Get help';

  @override
  String get helpCenterLegalLabel => 'Legal';

  @override
  String get helpCenterContactSupport => 'Contact support';

  @override
  String get helpCenterContactSupportSubtitle => 'Email us about anything else';

  @override
  String get helpCenterGeneralEnquiries => 'General enquiries';

  @override
  String get helpCenterGeneralEnquiriesSubtitle =>
      'Press, partnerships and business';

  @override
  String get helpCenterFullSite => 'Full help centre';

  @override
  String get helpCenterFullSiteSubtitle =>
      'More guides and answers on ntripi.app';

  @override
  String get helpCenterAccountStatusSubtitle =>
      'See moderation decisions and appeal';

  @override
  String get faqItineraryQ => 'What is an itinerary?';

  @override
  String get faqItineraryA =>
      'An itinerary is a trip you build stop by stop — places to eat, sleep, see or pass through, in the order you\'ll visit them. You can keep it to yourself, share it with your followers, or publish it for everyone.';

  @override
  String get faqTracksQ => 'What are parallel stops?';

  @override
  String get faqTracksA =>
      'Some parts of a trip have more than one good answer. Parallel stops sit side by side at the same point in the journey — two ways to spend the same afternoon. Add one when you want to offer a choice rather than a fixed route.';

  @override
  String get faqVisibilityQ => 'Who can see my itinerary?';

  @override
  String get faqVisibilityA =>
      'You choose, for each itinerary. Only me keeps it private and is the default. Followers shows it to the people who follow you. Restricted shows it only to the people you pick. Public puts it in discovery for everyone.';

  @override
  String get faqRatingsQ => 'How do ratings work?';

  @override
  String get faqRatingsA =>
      'An overall score from 1 to 5 is all that\'s required. You can also rate safety, experience, accessibility, how family-friendly it is, and how crowded it felt. Those averages only appear once at least three people have rated an itinerary, so a single opinion never looks like a verdict.';

  @override
  String get faqSaveQ => 'What does saving do?';

  @override
  String get faqSaveA =>
      'Saving keeps someone else\'s itinerary in your Saved tab so you can find it again. The owner is told that you saved it, but nobody else sees your saved list.';

  @override
  String get faqPrivateAccountQ => 'What is a private account?';

  @override
  String get faqPrivateAccountA =>
      'With a private account, people have to ask before they can follow you, and you approve or decline each request. Once approved, they can see the itineraries you share with followers.';

  @override
  String get faqBlockReportQ => 'How do I block or report someone?';

  @override
  String get faqBlockReportA =>
      'Open their profile and use the menu in the top corner. Blocking hides you from each other in both directions, and you can undo it any time from Settings. Reporting sends the content to our moderation team and never tells the other person who reported it.';

  @override
  String get faqStaleEditQ => 'Why was I told the itinerary was modified?';

  @override
  String get faqStaleEditA =>
      'Someone with access — or you, on another device — changed the itinerary while your editor was open. Reload to pull in their version, then make your change again. This is what stops two edits from silently overwriting each other.';

  @override
  String get reportBugShakeHeadline => 'Shake your phone';

  @override
  String get reportBugShakeBody =>
      'Don\'t report a problem from here. Go back to where it happened and shake your phone — we\'ll capture that screen so you can circle exactly what went wrong.';

  @override
  String get reportBugStepsLabel => 'How it works';

  @override
  String get reportBugShakeStep1 =>
      'Go back to the screen where the problem happened';

  @override
  String get reportBugShakeStep2 => 'Shake your phone';

  @override
  String get reportBugShakeStep3 =>
      'Circle the problem and tell us what went wrong';

  @override
  String get reportBugGestureOff =>
      'Shake to report is off right now. Turn it on to use the gesture.';

  @override
  String get reportBugWebBody =>
      'Shaking isn\'t available in a browser. Use the button below to send us a report about this page.';

  @override
  String get aboutTagline => 'Travel itineraries, shared.';

  @override
  String get aboutBody =>
      'Ntripi is where travellers build trips stop by stop and share what actually worked. Every itinerary is yours until you decide otherwise — keep it private, share it with the people you choose, or publish it for everyone to follow.';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String aboutCopyright(int year) {
    return '© $year Ntripi';
  }

  @override
  String get notificationDelete => 'Delete notification';

  @override
  String get notificationDeleted => 'Notification deleted';

  @override
  String get notificationsClearAll => 'Clear all';

  @override
  String get notificationsClearAllTitle => 'Clear all notifications?';

  @override
  String get notificationsClearAllMessage =>
      'Every notification will be removed from your feed. Moderation notices stay on your Account status page.';

  @override
  String get apiErrorItineraryLocked =>
      'Someone else is editing this itinerary right now.';

  @override
  String get apiErrorEditLockRequired => 'Start editing before saving changes.';

  @override
  String get apiErrorEditLockLost =>
      'Your editing session was taken over. Your changes were not saved.';

  @override
  String get apiErrorEditorCannotView =>
      'This person can\'t see this itinerary, so they can\'t edit it.';

  @override
  String get apiErrorEditorExists =>
      'This person can already edit this itinerary.';

  @override
  String get apiErrorEditorNotFound =>
      'This person is not an editor of this itinerary.';

  @override
  String get apiErrorEditorIsOwner => 'You already have full edit rights.';

  @override
  String get editorsTitle => 'Who can edit';

  @override
  String get editorsSubtitle =>
      'Editors can change the description, stops and notes. Only you can delete the trip, change who can see it, or manage this list.';

  @override
  String get editorsEmpty => 'Nobody else can edit this trip yet.';

  @override
  String get editorsAdd => 'Add an editor';

  @override
  String get editorsSearchHint => 'Search by username';

  @override
  String get editorsRemoveTitle => 'Remove editor?';

  @override
  String editorsRemoveMessage(Object name) {
    return '$name will no longer be able to change this trip. Anything they already added stays.';
  }

  @override
  String editorsRemoved(Object name) {
    return '$name can no longer edit';
  }

  @override
  String get editorsGrantViewTitle => 'Give them access too?';

  @override
  String editorsGrantViewMessage(Object name) {
    return '$name can\'t see this trip yet. Add them to the people who can view it, so they can edit it.';
  }

  @override
  String get editorsGrantViewConfirm => 'Add and give access';

  @override
  String editorsChangeVisibilityMessage(Object name) {
    return '$name can\'t see this trip. Change who can see it first, then add them as an editor.';
  }

  @override
  String get editorsOpenVisibility => 'Change visibility';

  @override
  String get editorsLeaveRowTitle => 'You\'re an editor of this trip';

  @override
  String get editorsLeaveRowLabel => 'REMOVE ME AS EDITOR';

  @override
  String get editorsLeaveTitle => 'Remove me as editor?';

  @override
  String get editorsLeaveMessage =>
      'You won\'t be able to change this trip any more. Anything you already added stays, and you can still view it. Only the owner can make you an editor again.';

  @override
  String get editorsLeaveConfirm => 'Remove me';

  @override
  String get editorsLeft => 'You\'re no longer an editor of this trip';

  @override
  String editLockSomeoneEditing(Object name) {
    return '$name is editing';
  }

  @override
  String editLockSomeoneEditingIdle(Object name) {
    return '$name is editing · away';
  }

  @override
  String editLockAvailableIn(Object time) {
    return 'You can take over in $time';
  }

  @override
  String get editLockAvailableNow => 'You can take over now';

  @override
  String get editLockTakeOver => 'Take over';

  @override
  String get editLockYouElsewhere => 'You\'re editing this on another device';

  @override
  String get editLockMoveHere => 'Continue here';

  @override
  String get editLockMoveHereMessage =>
      'Your other device will not be able to save. Anything unsaved there stays on that device.';

  @override
  String get editLockLostTitle => 'Your editing session was taken over';

  @override
  String editLockLostMessage(Object name) {
    return '$name is editing now, so this change wasn\'t saved. Your text is still here — copy anything you need, or try to take the session back.';
  }

  @override
  String get editLockLostMessageUnknown =>
      'Somebody else is editing now, so this change wasn\'t saved. Your text is still here — copy anything you need, or try to take the session back.';

  @override
  String get editLockReclaim => 'Try to take it back';

  @override
  String get editModeLeaveAfterSave =>
      'Saving your changes… You\'ll leave edit mode as soon as they\'re saved.';

  @override
  String get editModeStayedAfterFailedSave =>
      'Your change wasn\'t saved, so you\'re still in edit mode.';

  @override
  String get editLockReclaimed => 'You\'re editing again';

  @override
  String get editLockCopyText => 'Copy my text';

  @override
  String get editLockCopied => 'Copied';

  @override
  String get editLockOwnerCanReclaim =>
      'You own this trip — you can take over at any time.';

  @override
  String get translationSeeTranslation => 'See translation';

  @override
  String get translationSeeOriginal => 'See original';

  @override
  String get translationAutoTranslated => 'Automatically translated';

  @override
  String get translationTranslating => 'Translating…';

  @override
  String get translationUnavailable =>
      'Translation isn\'t available right now.';

  @override
  String get translationRateLimited =>
      'You\'ve reached the translation limit. Please try again later.';

  @override
  String get translationFailed =>
      'Couldn\'t translate. Check your connection and try again.';

  @override
  String get translationTranslatedMarker => 'Translated title';

  @override
  String get apiErrorTranslationLanguageUnsupported =>
      'Translation into this language isn\'t available.';

  @override
  String textRuleNoLinks(String match) {
    return 'Links can\'t be added here — remove “$match”.';
  }

  @override
  String get apiErrorTextContainsLink => 'Links can\'t be added here.';

  @override
  String get useAsMapLink => 'Use as this stop\'s Google Maps link';

  @override
  String usernameLooksLikeLink(String match) {
    return 'A username can\'t look like a website address (“$match”).';
  }

  @override
  String textRuleTooLong(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Too long — $limit characters at most.',
      one: 'Too long — $limit character at most.',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidInput =>
      'Something you entered can\'t be saved as it is. Check it and try again.';

  @override
  String get formLabelRecommendedTime => 'RECOMMENDED TIME TO SPEND';

  @override
  String get recommendedTimeHelp =>
      'Optional. The least time this trip needs — what you would tell a friend to set aside. Wherever the trip\'s length shows, this replaces the total worked out from the stops, followed by a +. Set the wheel back to zero to remove it.';

  @override
  String get addRecommendedTime => 'Add the recommended time to spend';

  @override
  String tripLengthAtLeastShort(String duration) {
    return '$duration+';
  }

  @override
  String recommendedTimeAtLeast(String duration) {
    return 'At least $duration';
  }

  @override
  String durationDaysLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String durationHoursLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String get durationLongSeparator => ', ';

  @override
  String get changeEmailTitle => 'Email address';

  @override
  String changeEmailRowPending(String email) {
    return 'Changing to $email';
  }

  @override
  String get changeEmailCurrentLabel => 'Current address';

  @override
  String get changeEmailIntro =>
      'We\'ll email a link to your new address and another to your current one. Your address changes once both are opened, within 24 hours. Every device is then signed out, and you sign in again with the new address.';

  @override
  String get changeEmailGoogleEndsWithPassword =>
      'Your Google sign-in is tied to your current address and ends with the change. Then sign in with your password, or with Google if the new address is a Google account.';

  @override
  String get changeEmailGoogleEndsNoPassword =>
      'Your Google sign-in is tied to your current address and ends with the change. Then sign in with Google if the new address is a Google account; if it isn\'t, choose a password with “Forgot password?” on the sign-in screen.';

  @override
  String get dobCorrectionTitle => 'Date of birth';

  @override
  String dobCorrectionRowPending(String date) {
    return 'Correction asked for: $date';
  }

  @override
  String get dobCorrectionCurrentLabel => 'On your account';

  @override
  String get dobSourceSelf => 'You entered it';

  @override
  String get dobSourceGoogle => 'From your Google account';

  @override
  String get dobSourceCorrected => 'Corrected by a moderator';

  @override
  String get dobCorrectionIntro =>
      'If this date is wrong, ask for a correction. A person checks each request, and we never ask for proof of age. If the correction can\'t be confirmed, your account keeps this date.';

  @override
  String get dobCorrectionNewLabel => 'Correct date';

  @override
  String get dobCorrectionSubmit => 'Ask for the correction';

  @override
  String dobCorrectionUnderageTitle(int age) {
    return 'Younger than $age?';
  }

  @override
  String dobCorrectionUnderageBody(int age, int days) {
    return 'This date makes you younger than $age, the minimum age for Ntripi. If you send it, a moderator will suspend your account, and it will be deleted with its content $days days later unless you appeal.';
  }

  @override
  String get dobCorrectionUnderageSend => 'Send anyway';

  @override
  String get dobCorrectionPendingTitle => 'Correction asked for';

  @override
  String dobCorrectionPendingBody(String date) {
    return 'A moderator will check the date you asked for: $date. We\'ll email you the decision.';
  }

  @override
  String dobCorrectionPendingUnderage(int age) {
    return 'You confirmed that this date makes you younger than $age: a moderator will suspend your account.';
  }

  @override
  String get dobCorrectionWithdraw => 'Withdraw the request';

  @override
  String dobCorrectionWithdrawConfirm(String date) {
    return 'Withdraw your request to change your date of birth to $date?';
  }

  @override
  String get dobCorrectionKeep => 'Keep it';

  @override
  String get dobCorrectionWithdrawn => 'Request withdrawn';

  @override
  String dobCorrectionLastApproved(String date) {
    return 'Your last correction was approved on $date.';
  }

  @override
  String dobCorrectionLastDeclined(String date) {
    return 'Your last request was declined on $date, so your account kept its date.';
  }

  @override
  String get apiErrorDobNotDeclared =>
      'This account has no date of birth to correct yet.';

  @override
  String get apiErrorDobSameAsCurrent =>
      'This is already the date of birth on your account.';

  @override
  String get apiErrorUnderageConfirmationRequired =>
      'This date is under the minimum age: confirm the warning first.';

  @override
  String get apiErrorDobCorrectionLimited =>
      'A date-of-birth correction can be asked for twice a day. Try again tomorrow.';

  @override
  String get changeEmailNewLabel => 'New email address';

  @override
  String get changeEmailLostOld => 'I can no longer open my current address';

  @override
  String get changeEmailLostOldHelp =>
      'Then the change happens after 7 days. We tell your current address, and until then the change can be cancelled from there or here.';

  @override
  String get changeEmailPasswordLabel => 'Your password';

  @override
  String get changeEmailSubmit => 'Send the links';

  @override
  String get changeEmailGoogleExplain =>
      'You sign in with Google, so confirm it\'s you with Google.';

  @override
  String get changeEmailGoogleButton => 'Confirm with Google and send';

  @override
  String get changeEmailGoogleAlternative =>
      'Or confirm with Google instead of your password.';

  @override
  String get changeEmailPendingBothTitle => 'Waiting for both addresses';

  @override
  String changeEmailPendingBothBody(String email) {
    return 'Open the link we sent to $email, and the one we sent to your current address. Both links work for 24 hours.';
  }

  @override
  String get changeEmailOldApproved => 'Approved from your current address';

  @override
  String get changeEmailOldWaiting =>
      'Not yet approved from your current address';

  @override
  String get changeEmailNewConfirmed => 'Confirmed from the new address';

  @override
  String get changeEmailNewWaiting => 'Not yet confirmed from the new address';

  @override
  String changeEmailPendingWaitTitle(String date) {
    return 'Your address changes on $date';
  }

  @override
  String changeEmailPendingWaitBody(String email) {
    return 'We told your current address. Unless the change is cancelled, we\'ll email a link to $email then; open it to finish.';
  }

  @override
  String get changeEmailPendingLinkSentTitle => 'One last step';

  @override
  String changeEmailPendingLinkSentBody(String email) {
    return 'We emailed a link to $email. Open it within 24 hours to finish the change.';
  }

  @override
  String get changeEmailCancel => 'Cancel this change';

  @override
  String changeEmailCancelConfirm(String email) {
    return 'Cancel the change to $email? You can ask again, twice a day at most.';
  }

  @override
  String get changeEmailKeep => 'Keep the change';

  @override
  String get changeEmailCancelled => 'The change was cancelled.';

  @override
  String get changeEmailUnavailable => 'This email address can\'t be used.';

  @override
  String get apiErrorEmailSameAsCurrent =>
      'This is already your email address.';

  @override
  String get apiErrorEmailChangeLimited =>
      'You can ask for an email change twice a day and change it once a day. Please try again tomorrow.';

  @override
  String googleSignInUnavailableChangeEmailInBrowser(String address) {
    return 'Google sign-in isn\'t available on this device. You can still change your email address in the web app, at $address.';
  }
}
