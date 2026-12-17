// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get required => 'مطلوب';

  @override
  String get retry => 'حاوِل';

  @override
  String get dismiss => 'إغلاق';

  @override
  String get ok => 'حسنًا';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get back => 'رجوع';

  @override
  String get navSearch => 'بحث';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navItineraries => 'المسارات';

  @override
  String get navFeed => 'اكتشف';

  @override
  String get navSaved => 'المحفوظات';

  @override
  String get saveItineraryTooltip => 'حفظ المسار';

  @override
  String get unsaveItineraryTooltip => 'إزالة من المحفوظات';

  @override
  String get savedItinerariesTitle => 'المحفوظات';

  @override
  String get noSavedItinerariesYet =>
      'لا توجد مسارات محفوظة بعد. المس علامة الحفظ على أي مسار لتحتفظ به هنا.';

  @override
  String get searchSavedHint => 'ابحث في المحفوظات…';

  @override
  String get savedSearchNoResults => 'لا يوجد مسار محفوظ يطابق بحثك.';

  @override
  String get feedTitle => 'اكتشف';

  @override
  String get feedTabTop => 'الأفضل';

  @override
  String get feedTabRecent => 'الأحدث';

  @override
  String get feedEmpty => 'لا توجد مسارات عامة بعد. عُد قريبًا!';

  @override
  String get feedTopEmpty => 'لا توجد رحلات مقيّمة كافية بعد — جرّب الأحدث.';

  @override
  String get offlineBanner =>
      'أنت غير متصل بالإنترنت! قد لا تتوفر بعض الميزات.';

  @override
  String get offlineActionTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get offlineActionMessage =>
      'لا يمكن إجراء تعديلات دون اتصال بالإنترنت. يرجى إعادة الاتصال والمحاولة مجددًا.';

  @override
  String get downloadBanner => 'لتجربة أفضل، نزّل تطبيق Ntripi.';

  @override
  String get downloadBannerButton => 'تنزيل';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لمواصلة رحلتك';

  @override
  String get signInToOpenTrip =>
      'سجّل الدخول أو أنشئ حسابًا مجانيًا لفتح المسار الذي أُرسل إليك.';

  @override
  String get signInToOpenProfile =>
      'سجّل الدخول أو أنشئ حسابًا مجانيًا لفتح الملف الشخصي الذي أُرسل إليك.';

  @override
  String get loginEmailLabel => 'البريد الإلكتروني أو اسم المستخدم';

  @override
  String get loginEmailHelp =>
      'سجّل الدخول بالبريد الإلكتروني الذي سجّلت به، أو باسم المستخدم الخاص بك بصيغة @username.';

  @override
  String get loginEmailHint => 'you@example.com أو @username';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginPasswordHelp =>
      'كلمة مرور حسابك. اضغط على أيقونة العين لإظهارها أو إخفائها.';

  @override
  String get loginForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get loginSignIn => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟ ';

  @override
  String get loginSignUp => 'إنشاء حساب';

  @override
  String get loginOrWithEmail => 'أو بالبريد الإلكتروني';

  @override
  String loginContinueWithProvider(String provider) {
    return 'تسجيل الدخول باستخدام $provider';
  }

  @override
  String googleSignInUnavailableLogin(String address) {
    return 'تسجيل الدخول باستخدام Google غير متاح على هذا الجهاز. سجّل الدخول ببريدك الإلكتروني وكلمة المرور، أو باستخدام Google من متصفح، على العنوان $address.';
  }

  @override
  String get googleSignInUnavailableVerify =>
      'تسجيل الدخول باستخدام Google غير متاح على هذا الجهاز. استخدم رسالة التأكيد بدلًا من ذلك.';

  @override
  String get googleSignInUnavailableUsePassword =>
      'تسجيل الدخول باستخدام Google غير متاح على هذا الجهاز. استخدم كلمة المرور بدلًا من ذلك.';

  @override
  String googleSignInUnavailableDeleteInBrowser(String address) {
    return 'تسجيل الدخول باستخدام Google غير متاح على هذا الجهاز. لا يزال بإمكانك حذف حسابك من متصفح، على العنوان $address.';
  }

  @override
  String get googleSignInInterrupted =>
      'انقطع تسجيل الدخول باستخدام Google. يرجى التحقق من الشبكة والمحاولة مجددًا.';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle =>
      'انضم إلى آلاف المستكشفين الذين يشاركون رحلاتهم';

  @override
  String get registerDisplayName => 'الاسم المعروض';

  @override
  String get registerDisplayNameHelp =>
      'كيف يظهر اسمك للآخرين. حتى 50 حرفًا، بأي لغة ومع الرموز التعبيرية. إذا تُرك فارغًا يُستخدم @username.';

  @override
  String get registerDisplayNameHint => 'اسمك';

  @override
  String get registerUsername => 'اسم المستخدم *';

  @override
  String get registerUsernameHelp =>
      'معرّفك @ الفريد. أحرف لاتينية صغيرة وأرقام وشرطات سفلية فقط. لا يمكن تغييره لاحقًا.';

  @override
  String get registerUsernameHint => 'yourhandle';

  @override
  String get registerDob => 'تاريخ الميلاد *';

  @override
  String get registerDobHelp =>
      'Ntripi مخصّصة لمن بلغوا 16 عامًا فأكثر. نطلبه مرة واحدة، ولا يظهر إطلاقًا في ملفك الشخصي، ولا يراه المستخدمون الآخرون.';

  @override
  String get registerDobHint => 'اختر تاريخ ميلادك';

  @override
  String get registerDobRequired => 'تاريخ ميلادك مطلوب.';

  @override
  String registerDobTooYoung(int age) {
    return 'يجب ألّا يقل عمرك عن $age عامًا لاستخدام Ntripi.';
  }

  @override
  String get dobPickerHelp => 'اختر تاريخ ميلادك';

  @override
  String get dobFromGoogle => 'مأخوذ من حسابك على Google';

  @override
  String get googleConsentDobLabel => 'تاريخ الميلاد';

  @override
  String get acceptTermsDobPrompt =>
      'نحتاج أيضًا إلى تاريخ ميلادك. Ntripi مخصّصة لمن بلغوا 16 عامًا فأكثر.';

  @override
  String get errorUnderage => 'يجب ألّا يقل عمرك عن 16 عامًا لاستخدام Ntripi.';

  @override
  String get errorDobRequired => 'يلزم تاريخ ميلاد للمتابعة.';

  @override
  String get registerEmail => 'البريد الإلكتروني *';

  @override
  String get registerEmailHelp =>
      'يُستخدم لتسجيل الدخول واستعادة حسابك. لن نعرضه للعامة أبدًا.';

  @override
  String get registerEmailHint => 'you@example.com';

  @override
  String get registerEmailRequired => 'البريد الإلكتروني مطلوب.';

  @override
  String get registerEmailInvalid => 'يرجى إدخال بريد إلكتروني صالح.';

  @override
  String get registerPassword => 'كلمة المرور *';

  @override
  String get registerPasswordHelp => '8 أحرف على الأقل مع رقم واحد على الأقل.';

  @override
  String get registerPasswordHint => '8 أحرف على الأقل';

  @override
  String get registerPasswordRequired => 'كلمة المرور مطلوبة.';

  @override
  String get registerPasswordTooShort => 'يجب ألا تقل عن 8 أحرف.';

  @override
  String get registerPasswordNoDigit => 'يجب أن تحتوي على رقم واحد على الأقل.';

  @override
  String get passwordTooLong =>
      'كلمة المرور طويلة جدًا — الحد الأقصى 72 حرفًا (أقل عند استخدام حروف غير لاتينية).';

  @override
  String get registerConfirmPassword => 'تأكيد كلمة المرور *';

  @override
  String get registerConfirmPasswordHelp =>
      'اكتب كلمة المرور مرة أخرى للتأكد من تطابقها.';

  @override
  String get registerConfirmRequired => 'يرجى تأكيد كلمة المرور.';

  @override
  String get registerConfirmMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get registerTosAgree => 'أوافق على ';

  @override
  String get registerTos => 'شروط الخدمة';

  @override
  String get registerTosComma => '، و';

  @override
  String get registerGuidelines => 'إرشادات المجتمع';

  @override
  String get registerTosAnd => ' و';

  @override
  String get registerPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get registerTosSuffix => '. ';

  @override
  String get registerTosProhibited =>
      'أدرك أنّ المحتوى المخالف والسلوك المسيء ممنوعان منعًا باتًّا.';

  @override
  String get registerTosHelp =>
      'يجب أن توافق على شروط الخدمة وإرشادات المجتمع وسياسة الخصوصية لإنشاء حساب. اضغط على الروابط المميّزة لقراءتها.';

  @override
  String get registerTosRequired => 'يجب قبول شروط الخدمة وإرشادات المجتمع.';

  @override
  String get registerTosTitle => 'شروط الخدمة';

  @override
  String get registerGuidelinesTitle => 'إرشادات المجتمع';

  @override
  String get legalDocLoadFailed =>
      'تعذّر تحميل هذا المستند. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get legalDocOpenInBrowser => 'افتحه في المتصفح';

  @override
  String get googleTosTitle => 'خطوة أخيرة';

  @override
  String get googleTosSubtitle =>
      'أنت بصدد إنشاء حساب جديد على Ntripi. يرجى قبول شروطنا للاستمرار.';

  @override
  String get googleTosAccept => 'أوافق وأستمر';

  @override
  String get acceptTermsTitle => 'تغيّرت شروطنا';

  @override
  String get acceptTermsBody =>
      'حدّثنا شروط الاستخدام وإرشادات المجتمع وسياسة الخصوصية. يرجى قراءتها وقبولها لمواصلة استخدام Ntripi.';

  @override
  String get acceptTermsButton => 'أوافق وأستمر';

  @override
  String get registerCreateAccount => 'إنشاء الحساب';

  @override
  String get registerAlreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get registerSignIn => 'تسجيل الدخول';

  @override
  String get followers => 'المتابِعون';

  @override
  String get following => 'يتابِع';

  @override
  String get latestTrip => 'أحدث رحلة';

  @override
  String get whereIveBeen => 'الأماكن التي زرتها';

  @override
  String get noStopsYet => 'لا توجد محطات بعد';

  @override
  String get addFirstStop => 'إضافة أول محطة';

  @override
  String get addStopHintTitle => 'أضف محطاتك';

  @override
  String get addStopHintMessage => 'لإضافة محطات، اضغط على تعديل ✎ في الأعلى.';

  @override
  String get addCoverHintMessage =>
      'لإضافة صورة غلاف، اضغط على هذا الزر في الأعلى.';

  @override
  String get longPressEditHintTitle => 'اضغط مطولًا للتعديل';

  @override
  String get longPressEditHintMessage =>
      'اضغط مطولًا على أي جزء من مسارك — الغلاف أو تنويه أو محطة — لتعديله مباشرة.';

  @override
  String get addProfilePhoto => 'أضف صورة الملف الشخصي';

  @override
  String get addAvatarHintMessage =>
      'لإضافة صورة الملف الشخصي، اضغط على هذا الزر في الأعلى.';

  @override
  String stopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطة',
      many: '$count محطة',
      few: '$count محطات',
      two: 'محطتان',
      one: 'محطة واحدة',
      zero: 'لا توجد محطات',
    );
    return '$_temp0';
  }

  @override
  String get expand => 'توسيع';

  @override
  String get tapToSeeStops => 'اضغط لعرض المحطات';

  @override
  String get coverImageSection => 'صورة الغلاف';

  @override
  String get coverImageUrlLabel => 'رابط صورة الغلاف';

  @override
  String get uploadCoverImage => 'رفع صورة الغلاف';

  @override
  String followRequestsBannerTitle(int count) {
    return 'طلبات المتابعة ($count)';
  }

  @override
  String get tapToReview => 'اضغط للمراجعة';

  @override
  String get editProfileTooltip => 'تعديل الملف الشخصي';

  @override
  String get openProfileTooltip => 'عرض الملف الشخصي';

  @override
  String get settingsTooltip => 'الإعدادات';

  @override
  String get shareProfileTooltip => 'مشاركة الملف الشخصي';

  @override
  String get couldNotLoadItineraries => 'تعذّر تحميل المسارات.';

  @override
  String get whereTheyveBeen => 'الأماكن التي زاروها';

  @override
  String get itinerariesSectionHeader => 'المسارات';

  @override
  String get noPublicItinerariesYet => 'لا توجد مسارات عامة بعد.';

  @override
  String get accountIsPrivateTitle => 'هذا الحساب خاص';

  @override
  String get followRequestSentTitle => 'تم إرسال الطلب';

  @override
  String get followRequestPendingMessage =>
      'بعد قبول طلبك، ستتمكن من رؤية المسارات والمحطات وخريطة الرحلات.';

  @override
  String followToSeeMessage(String handle) {
    return 'تابِع $handle لرؤية المسارات والمحطات وخريطة الرحلات.';
  }

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get uploadPhoto => 'رفع صورة';

  @override
  String get identitySection => 'الهوية';

  @override
  String get displayNameLabel => 'الاسم المعروض';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get bioLabel => 'نبذة';

  @override
  String get bioHelpMessage =>
      'وصف قصير. يدعم ماركداون **الغامق** والرموز التعبيرية.';

  @override
  String get addBioLabel => 'إضافة نبذة';

  @override
  String get avatarUrlLabel => 'رابط الصورة الرمزية';

  @override
  String get travelIdentitySection => 'هوية السفر';

  @override
  String get passportLabel => 'جواز السفر';

  @override
  String get livesInLabel => 'يقيم في';

  @override
  String get languagesLabel => 'اللغات';

  @override
  String maxLanguagesReached(int count) {
    return 'يمكنك إضافة $count لغة كحد أقصى.';
  }

  @override
  String get privacySection => 'الخصوصية';

  @override
  String get securitySection => 'الأمان';

  @override
  String get dangerZoneSection => 'منطقة الخطر';

  @override
  String get privateAccountLabel => 'حساب خاص';

  @override
  String get privateAccountSubtitle =>
      'يجب على الأشخاص طلب متابعتك لرؤية مساراتك.';

  @override
  String get switchToPublicTitle => 'التبديل إلى حساب عام؟';

  @override
  String switchToPublicMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لديك $count طلب متابعة معلّق. التبديل إلى العام سيقبلها جميعًا تلقائيًا. هل تريد الاستمرار؟',
      many:
          'لديك $count طلب متابعة معلّقًا. التبديل إلى العام سيقبلها جميعًا تلقائيًا. هل تريد الاستمرار؟',
      few:
          'لديك $count طلبات متابعة معلّقة. التبديل إلى العام سيقبلها جميعًا تلقائيًا. هل تريد الاستمرار؟',
      two:
          'لديك طلبا متابعة معلّقان. التبديل إلى العام سيقبلهما تلقائيًا. هل تريد الاستمرار؟',
      one:
          'لديك طلب متابعة واحد معلّق. التبديل إلى العام سيقبله تلقائيًا. هل تريد الاستمرار؟',
      zero: 'ليس لديك طلبات متابعة معلّقة. هل تريد الاستمرار؟',
    );
    return '$_temp0';
  }

  @override
  String get switchToPublicButton => 'التبديل إلى عام';

  @override
  String get planFirstJourney => 'خطط لرحلتك الأولى';

  @override
  String get planFirstJourneyHint =>
      'أضف محطات ومقاطع تنقّل وملاحظات. شاركها مع أصدقائك أو احتفظ بها خاصة.';

  @override
  String get createItinerary => 'إنشاء مسار';

  @override
  String get needInspiration => 'هل تحتاج إلى إلهام؟';

  @override
  String get browseForIdeas => 'تصفّح رحلات المجتمع للحصول على أفكار.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotificationsOn => 'مفعّلة';

  @override
  String get settingsNotificationsOff => 'متوقفة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsSoundEffects => 'المؤثرات الصوتية';

  @override
  String get settingsSoundEffectsDetail =>
      'تشغيل أصوات قصيرة عند تنفيذ الإجراءات في التطبيق';

  @override
  String get settingsHaptics => 'الاهتزاز';

  @override
  String get settingsHapticsDetail => 'الاهتزاز مع الأصوات والإجراءات الرئيسية';

  @override
  String get settingsSupport => 'الدعم';

  @override
  String get settingsHelpCenter => 'مركز المساعدة';

  @override
  String get settingsAbout => 'حول Ntripi';

  @override
  String get settingsTerms => 'الشروط والخصوصية';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج';

  @override
  String get logoutConfirmMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get logoutConfirmButton => 'تسجيل الخروج';

  @override
  String get languagePickerTitle => 'اللغة';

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
  String get themePickerTitle => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get followRequestsTitle => 'طلبات المتابعة';

  @override
  String get noRequests => 'لا توجد طلبات معلّقة';

  @override
  String requestsCountLabel(int count) {
    return 'الطلبات · $count';
  }

  @override
  String get acceptButton => 'قبول';

  @override
  String get rejectButton => 'رفض';

  @override
  String followersTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متابِع',
      many: '$count متابِعًا',
      few: '$count متابِعين',
      two: 'متابِعان',
      one: 'متابِع واحد',
      zero: 'المتابِعون',
    );
    return '$_temp0';
  }

  @override
  String followingTabLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يتابِع $count شخص',
      many: 'يتابِع $count شخصًا',
      few: 'يتابِع $count أشخاص',
      two: 'يتابِع شخصين',
      one: 'يتابِع شخصًا واحدًا',
      zero: 'يتابِع',
    );
    return '$_temp0';
  }

  @override
  String followRequestsSectionLabel(int count) {
    return 'طلبات المتابعة · $count';
  }

  @override
  String get allFollowersSection => 'جميع المتابِعين';

  @override
  String get noFollowersYet => 'لا يوجد متابِعون بعد.';

  @override
  String get notFollowingAnyone => 'لا يتابع أحدًا بعد.';

  @override
  String get peopleYouFollow => 'الأشخاص الذين تتابعهم';

  @override
  String get confirmButton => 'تأكيد';

  @override
  String get searchPeoplePlaceholder => 'ابحث عن أشخاص…';

  @override
  String get searchForPeople => 'ابحث عن أشخاص لمتابعتهم';

  @override
  String get noUsersFound => 'لم يُعثر على مستخدمين.';

  @override
  String searchResultsCount(int count) {
    return 'النتائج · $count';
  }

  @override
  String followerCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متابِع',
      many: '$count متابِعًا',
      few: '$count متابِعين',
      two: 'متابِعان',
      one: 'متابِع واحد',
      zero: 'لا متابعين',
    );
    return '$_temp0';
  }

  @override
  String get searchUsersHelp =>
      'اعثر على الأشخاص عبر اسم المستخدم @ أو الاسم المعروض. اضغط على نتيجة لعرض الملف الشخصي.';

  @override
  String get myItineraries => 'مساراتي';

  @override
  String get noItinerariesYet => 'لا توجد مسارات بعد.';

  @override
  String get tapToCreateFirst => 'اضغط + لإنشاء رحلتك الأولى.';

  @override
  String get itinerariesScopeAll => 'الكل';

  @override
  String get itinerariesScopeMine => 'مساراتي';

  @override
  String get itinerariesScopeShared => 'مشتركة معي';

  @override
  String get sharedItinerariesEmpty => 'لا توجد رحلات مشتركة معك.';

  @override
  String get sharedItinerariesEmptyHint =>
      'عندما يضيفك أحدهم محرّرًا، تظهر رحلته هنا.';

  @override
  String get editorBadgeLabel => 'محرّر';

  @override
  String get deleteItineraryTitle => 'حذف المسار هذا؟';

  @override
  String get deleteItineraryMessage =>
      'ستُحذف نهائيًا جميع المحطات والتنويهات ومقاطع التنقّل والتقييمات وروابط المشاركة. لا يمكن التراجع عن هذا.';

  @override
  String get deleteItineraryButton => 'حذف المسار';

  @override
  String get newItinerary => 'مسار جديد';

  @override
  String get editItinerary => 'تعديل المسار';

  @override
  String get coverImageLabel => 'صورة الغلاف';

  @override
  String get coverImageHelp =>
      'صورة بمقاس 1200×630 تظهر على بطاقة المسار ومعاينات الروابط. اسحب داخل مربع الاقتصاص لتغيير الموضع.';

  @override
  String get itineraryTitleLabel => 'العنوان *';

  @override
  String get itineraryTitleHint => 'مثال: 10 أيام في كيوتو وأوساكا';

  @override
  String get itineraryTitleHelp =>
      'اسم قصير وواضح لهذه الرحلة. يظهر على بطاقة المسار ومعاينات المشاركة.';

  @override
  String get itineraryTitleRequired => 'العنوان مطلوب';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get descriptionHelp =>
      'اختياري. ملخّص للرحلة. استخدم شريط الأدوات لجعل النص غامقًا أو مائلًا، وإضافة عناوين، وإنشاء قوائم نقطية أو مرقّمة. انتقل إلى تبويب المعاينة لرؤية الشكل النهائي للقرّاء.';

  @override
  String get addDescriptionLabel => 'إضافة وصف';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get currencyHelp =>
      'العملة الافتراضية لجميع تكاليف المحطات والتنقّل في المسار هذا.';

  @override
  String get visibilityLabel => 'الظهور';

  @override
  String get visibilityHelp =>
      'عام: يمكن لأي شخص العرض. المتابِعون: فقط من يتابعونك. مقيّد: فقط المستخدمون في قائمة السماح أدناه. أنا فقط: خاص بك.';

  @override
  String get visibilityPublic => 'عام';

  @override
  String get visibilityFollowers => 'المتابِعون';

  @override
  String get visibilityRestricted => 'مقيّد';

  @override
  String get visibilityOnlyMe => 'أنا فقط';

  @override
  String get formSectionBasics => 'الأساسيات';

  @override
  String get formLabelCurrency => 'العملة';

  @override
  String get formLabelWhoCanSee => 'من يمكنه رؤية هذا؟';

  @override
  String get formSectionDangerZone => 'منطقة الخطر';

  @override
  String get formLabelDeleteItinerary => 'حذف المسار';

  @override
  String get formDeleteItineraryHint => 'اكتب العنوان للتأكيد';

  @override
  String get currencySearchHint => 'ابحث عن عملة…';

  @override
  String get bestTimeToVisit => 'أفضل وقت للسفر';

  @override
  String get addBestTimeToVisit => 'إضافة أفضل وقت للسفر';

  @override
  String get formLabelBestTime => 'أفضل وقت للسفر';

  @override
  String get periodNotSet => 'غير محدّد';

  @override
  String get periodSectionMonths => 'أفضل الأشهر';

  @override
  String get periodSectionWindows => 'الفترات';

  @override
  String get periodSectionWeekdays => 'أيام الأسبوع';

  @override
  String get periodSectionWhy => 'لماذا هذا الوقت؟';

  @override
  String get periodMonthsHelp =>
      'اختر كل شهر يستحق السفر فيه. تندمج الأشهر المتجاورة في فترة واحدة.';

  @override
  String get periodNoMonthsSelected => 'لم تختر أي شهر بعد';

  @override
  String get periodExactDays => 'أيام محدّدة';

  @override
  String get periodStartsOn => 'يبدأ في';

  @override
  String get periodEndsOn => 'ينتهي في';

  @override
  String get periodWholeMonth => 'الشهر كامل';

  @override
  String get periodWeekdays => 'أيام العمل';

  @override
  String get periodWeekends => 'عطلة نهاية الأسبوع';

  @override
  String get periodWhyHint => 'مثال: أزهار الكرز، طقس معتدل، ازدحام أقل';

  @override
  String get periodClear => 'مسح';

  @override
  String get periodClearConfirmTitle => 'مسح أفضل وقت للسفر؟';

  @override
  String get periodClearConfirmMessage =>
      'ستُزال الأشهر والأيام المحدّدة وأيام الأسبوع والملاحظة التي اخترتها.';

  @override
  String currenciesLoadFailed(String error) {
    return 'فشل تحميل العملات: $error';
  }

  @override
  String get deleteItineraryFormTitle => 'حذف المسار';

  @override
  String deleteItineraryFormMessage(String title) {
    return 'سيؤدي هذا إلى حذف \"$title\" وجميع محطاته نهائيًا. اكتب العنوان للتأكيد.';
  }

  @override
  String get followButton => 'متابعة';

  @override
  String get followingButton => 'متابَع';

  @override
  String get requestedButton => 'تم الطلب';

  @override
  String unfollowTitle(String username) {
    return 'إلغاء متابعة @$username؟';
  }

  @override
  String get unfollowMessage =>
      'ستفقد الوصول إلى المسارات التي يشاركها هذا الحساب مع متابِعيه.';

  @override
  String get unfollowConfirm => 'إلغاء المتابعة';

  @override
  String get unfollowKeep => 'إبقاء المتابعة';

  @override
  String unfollowedSnackbar(String username) {
    return 'ألغيت متابعة @$username';
  }

  @override
  String get cancelRequestTitle => 'إلغاء الطلب؟';

  @override
  String cancelRequestMessage(String username) {
    return 'هل تريد إلغاء طلب متابعة @$username؟';
  }

  @override
  String get cancelRequestConfirm => 'إلغاء الطلب';

  @override
  String get cancelRequestKeep => 'إبقاء';

  @override
  String get declineRequestTitle => 'رفض الطلب؟';

  @override
  String declineRequestMessage(String username) {
    return 'هل تريد رفض طلب متابعة @$username؟ يمكن لهذا الشخص إرسال طلب جديد لاحقًا.';
  }

  @override
  String get declineRequestConfirm => 'رفض';

  @override
  String get removeFollower => 'إزالة المتابِع';

  @override
  String get removeFollowerButton => 'إزالة';

  @override
  String removeFollowerTitle(String username) {
    return 'إزالة @$username من متابِعيك؟';
  }

  @override
  String get removeFollowerMessagePrivate =>
      'لن يُبلَّغ بذلك. سيفقد الوصول إلى المسارات التي تشاركها مع متابِعيك، وسيحتاج إلى إرسال طلب جديد ليتابعك مجددًا.';

  @override
  String get removeFollowerMessagePublic =>
      'لن يُبلَّغ بذلك. سيفقد الوصول إلى المسارات التي تشاركها مع متابِعيك، لكن يمكنه متابعتك مجددًا — احظره لمنع ذلك.';

  @override
  String removeFollowerSemantics(String username) {
    return 'إزالة @$username من متابِعيك';
  }

  @override
  String removedFollowerSnackbar(String username) {
    return 'أُزيل @$username من متابِعيك.';
  }

  @override
  String unfollowSemantics(String username) {
    return 'إلغاء متابعة @$username';
  }

  @override
  String get undoButton => 'تراجع';

  @override
  String couldNotUndo(String error) {
    return 'تعذّر التراجع: $error';
  }

  @override
  String get errorNoInternet =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مجددًا.';

  @override
  String get errorGenericRetry => 'حدث خطأ. يرجى المحاولة مجددًا.';

  @override
  String get errorGeneric => 'حدث خطأ.';

  @override
  String get fieldHelpTooltip => 'ما هذا؟';

  @override
  String typeToConfirmInstruction(String text) {
    return 'اكتب \"$text\" للتأكيد:';
  }

  @override
  String get daysLabel => 'ي';

  @override
  String get noneOption => 'بدون';

  @override
  String get discardButton => 'تجاهل';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get discardChangesMessage => 'لن يتم حفظ تغييراتك.';

  @override
  String get keepEditingButton => 'مواصلة التعديل';

  @override
  String get orderSavedMessage => 'تم حفظ الترتيب';

  @override
  String get segmentSelectBothStops => 'اختر محطة الانطلاق ومحطة الوصول.';

  @override
  String get segmentStopsMustDiffer => 'يجب أن تختلف محطتا الانطلاق والوصول.';

  @override
  String get segmentAddLegFirst => 'أضف مرحلة واحدة على الأقل قبل الحفظ.';

  @override
  String get segmentAlreadyExistsTitle => 'المقطع موجود بالفعل';

  @override
  String get segmentAlreadyExistsMessage =>
      'يوجد مقطع يربط بين هاتين المحطتين بالفعل. ماذا تريد أن تفعل؟';

  @override
  String get segmentJoin => 'دمج';

  @override
  String get segmentReplace => 'استبدال';

  @override
  String get segmentFromStopLabel => 'محطة الانطلاق';

  @override
  String get segmentToStopLabel => 'محطة الوصول';

  @override
  String get visibilityScreenTitle => 'من يمكنه رؤية هذا؟';

  @override
  String get visibilityAddPerson => 'إضافة شخص';

  @override
  String get visibilitySearchByUsername => 'ابحث باسم المستخدم…';

  @override
  String get couldNotLoadRatings => 'تعذّر تحميل التقييمات';

  @override
  String get stopNotFound => 'المحطة غير موجودة.';

  @override
  String get mapPickLocationTitle => 'اختيار الموقع';

  @override
  String get mapConfirmLocation => 'تأكيد الموقع';

  @override
  String get stopCostHint => 'مثال: 20';

  @override
  String get ratingsTitle => 'التقييمات';

  @override
  String get noRatingsYet => 'لا توجد تقييمات بعد';

  @override
  String get ratingsOverallLabel => 'التقييم العام';

  @override
  String get rateThisTrip => 'قيّم هذه الرحلة';

  @override
  String get editYourItinerary => 'عدّل مسارك';

  @override
  String get deletedUser => 'مستخدم محذوف';

  @override
  String get annotationContentHint => 'ما الذي ينبغي للمسافرين معرفته؟';

  @override
  String get countryPickerTitle => 'اختر البلد';

  @override
  String get countrySearchHint => 'ابحث عن بلد…';

  @override
  String get countryNoneClear => 'بدون / مسح';

  @override
  String get languageSearchHint => 'ابحث عن لغة…';

  @override
  String get coverChangeButton => 'تغيير';

  @override
  String get coverEditCropButton => 'تعديل الاقتصاص';

  @override
  String get coverAdjustTitle => 'ضبط صورة الغلاف';

  @override
  String get mdBoldTooltip => 'غامق';

  @override
  String get mdItalicTooltip => 'مائل';

  @override
  String get mdHeading1Tooltip => 'عنوان 1';

  @override
  String get mdHeading2Tooltip => 'عنوان 2';

  @override
  String get mdBulletListTooltip => 'قائمة نقطية';

  @override
  String get mdNumberedListTooltip => 'قائمة مرقّمة';

  @override
  String get mdEditTab => 'تحرير';

  @override
  String get mdPreviewTab => 'معاينة';

  @override
  String get legCostHint => 'مثال: 12.50';

  @override
  String get addLegButton => 'إضافة مرحلة';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get reorderOrphanTitle => 'حفظ إعادة الترتيب؟';

  @override
  String reorderOrphanMessage(int count, String segments) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'سيُحذف $count مقطع تنقّل لأن محطاتها لن تكون في ممرات متجاورة:\n\n$segments',
      many:
          'سيُحذف $count مقطع تنقّل لأن محطاتها لن تكون في ممرات متجاورة:\n\n$segments',
      few:
          'ستُحذف $count مقاطع تنقّل لأن محطاتها لن تكون في ممرات متجاورة:\n\n$segments',
      two:
          'سيُحذف مقطعا تنقّل لأن محطاتهما لن تكون في ممرات متجاورة:\n\n$segments',
      one:
          'سيُحذف مقطع تنقّل واحد لأن محطتيه لن تكونا في ممرين متجاورين:\n\n$segments',
      zero: 'لن يُحذف أي مقطع تنقّل:\n\n$segments',
    );
    return '$_temp0';
  }

  @override
  String get loadingLabel => 'جارٍ التحميل…';

  @override
  String get usernameRequired => 'اسم المستخدم مطلوب';

  @override
  String get usernameTooShort => 'يجب ألا يقل اسم المستخدم عن 4 أحرف';

  @override
  String get usernameTooLong => 'لا يمكن أن يتجاوز اسم المستخدم 30 حرفًا';

  @override
  String get usernameInvalidFormat =>
      'أحرف وأرقام ونقاط وشرطات سفلية فقط. يجب أن يبدأ بحرف وينتهي بحرف أو رقم.';

  @override
  String get usernameConsecutiveSpecial =>
      'لا يمكن تكرار النقاط أو الشرطات السفلية على التوالي';

  @override
  String get displayNameTooLong => 'لا يمكن أن يتجاوز الاسم المعروض 50 حرفًا';

  @override
  String get verifyEmailTitle => 'أكّد بريدك الإلكتروني';

  @override
  String get verifyEmailMessage =>
      'أكّد بريدك الإلكتروني لتتمكن من إنشاء الرحلات والتقييم ومتابعة الأشخاص.';

  @override
  String get verifyEmailButton => 'التأكيد عبر Google';

  @override
  String get emailVerifiedSuccess => 'تم تأكيد البريد الإلكتروني — أنت جاهز!';

  @override
  String get resendVerificationButton => 'إعادة إرسال رسالة التأكيد';

  @override
  String get verifyEmailGoogleUnverified =>
      'لم تؤكّد Google عنوان البريد الإلكتروني هذا. يرجى تأكيده في حساب Google الخاص بك والمحاولة مجددًا، أو استخدام رسالة التأكيد بدلًا من ذلك.';

  @override
  String get verificationEmailSent =>
      'أُرسلت رسالة التأكيد — تحقق من بريدك الوارد.';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريد حسابك الإلكتروني وسنرسل لك رابطًا لتعيين كلمة مرور جديدة.';

  @override
  String get forgotPasswordEmailLabel => 'البريد الإلكتروني';

  @override
  String get forgotPasswordSubmit => 'إرسال رابط إعادة التعيين';

  @override
  String get forgotPasswordSentTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get forgotPasswordSentBody =>
      'إذا كان هناك حساب بهذا البريد، فقد أرسلنا رابط إعادة تعيين كلمة المرور. تحقق من بريدك الوارد ومجلد الرسائل غير المرغوب فيها. نرسل رابطين على الأكثر في الساعة وخمسة في اليوم.';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordSubtitle =>
      'أدخل كلمة المرور الحالية ثم اختر واحدة جديدة. تغييرها يسجّل خروجك من جميع الأجهزة الأخرى.';

  @override
  String get changePasswordCurrentLabel => 'كلمة المرور الحالية';

  @override
  String get changePasswordNewLabel => 'كلمة المرور الجديدة';

  @override
  String get changePasswordConfirmLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get changePasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get changePasswordSameAsOld =>
      'يجب أن تختلف كلمة المرور الجديدة عن الحالية.';

  @override
  String get changePasswordSubmit => 'تغيير كلمة المرور';

  @override
  String get changePasswordConfirmMessage =>
      'سيؤدي هذا إلى تسجيل خروجك من جميع أجهزتك الأخرى. هل تريد الاستمرار؟';

  @override
  String get changePasswordSuccess =>
      'تم تغيير كلمة المرور. تم تسجيل الخروج من الأجهزة الأخرى.';

  @override
  String get backToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get speaksLabel => 'يتحدث';

  @override
  String get removeButton => 'إزالة';

  @override
  String get doneTooltip => 'تم';

  @override
  String get addButton => 'إضافة';

  @override
  String get deleteButton => 'حذف';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountConfirmTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountConfirmMessage =>
      'سيتم إخفاء هوية حسابك ومساراتك ومتابعاتك وتقييماتك أو حذفها وفقًا لسياسة الخصوصية. سيتم تسجيل خروجك فورًا. لا يمكن التراجع عن هذا.';

  @override
  String get deleteAccountRequiredText => 'حذف حسابي';

  @override
  String get deleteAccountConfirmLabel => 'حذف حسابي';

  @override
  String get deleteAccountPasswordError =>
      'كلمة المرور غير صحيحة. يرجى المحاولة مجددًا.';

  @override
  String get deleteAccountGenericError => 'حدث خطأ ما. يرجى المحاولة مجددًا.';

  @override
  String get deleteAccountCannotUndo => 'لا يمكن التراجع عن هذا';

  @override
  String get deleteAccountWillRemove => 'حذف حسابك سيزيل نهائيًا:';

  @override
  String get deleteAccountBullet1 => 'ملفك الشخصي وجميع بياناتك الشخصية';

  @override
  String get deleteAccountBullet2 => 'جميع مساراتك ومحطاتك';

  @override
  String get deleteAccountBullet3 => 'علاقات المتابعة الخاصة بك';

  @override
  String get deleteAccountNote =>
      'التقييمات التي منحتها لمسارات أخرى ستُحفظ بشكل مجهول كبيانات مجتمعية.';

  @override
  String get deleteAccountEnterPassword => 'أدخل كلمة المرور للتأكيد';

  @override
  String get deleteAccountEnterPasswordError =>
      'الرجاء إدخال كلمة المرور للاستمرار.';

  @override
  String get deleteAccountPasswordLabel => 'كلمة المرور';

  @override
  String get deleteAccountPasswordHelpTitle => 'تأكيد كلمة المرور';

  @override
  String get deleteAccountPasswordHelpMessage =>
      'أعد إدخال كلمة المرور لتأكيد الحذف. حذف الحساب نهائي ولا يمكن التراجع عنه.';

  @override
  String get deleteAccountButton => 'حذف حسابي';

  @override
  String get deleteAccountGoogleExplain =>
      'يستخدم هذا الحساب تسجيل الدخول عبر Google. أعد المصادقة عبر Google لتأكيد الحذف.';

  @override
  String get deleteAccountGoogleButton => 'المصادقة عبر Google';

  @override
  String get deleteAccountOrDivider => 'أو';

  @override
  String get deleteAccountGoogleAlternative =>
      'تفضّل استخدام Google؟ أعد المصادقة عبر Google بدلاً من ذلك.';

  @override
  String get deleteAnnotationTitle => 'حذف التنويه؟';

  @override
  String get deleteAnnotationMessage =>
      'سيؤدي هذا إلى إزالة هذا التنويه نهائيًا من المسار.';

  @override
  String get deleteAnnotationStopMessage => 'سيُزال هذا التنويه نهائيًا.';

  @override
  String get removeTransitTitle => 'إزالة التنقّل بين المحطتين؟';

  @override
  String get removeTransitMessage =>
      'سيتم مسح الاتصال بين هاتين المحطتين. يمكنك إضافة واحد جديد لاحقًا.';

  @override
  String get shareTooltip => 'مشاركة';

  @override
  String get shareCopyLink => 'نسخ الرابط';

  @override
  String get shareLinkCopied => 'تم نسخ الرابط';

  @override
  String get shareVia => 'مشاركة عبر…';

  @override
  String get editDetailsTooltip => 'تعديل التفاصيل والصورة';

  @override
  String get descriptionSection => 'الوصف';

  @override
  String get annotationsSection => 'التنويهات';

  @override
  String get addAnnotationButton => 'إضافة تنويه';

  @override
  String get noAnnotationsYet => 'لا توجد تنويهات بعد.';

  @override
  String get stopsList => 'قائمة المحطات';

  @override
  String get editStopsButton => 'تعديل المحطات';

  @override
  String get arrangeStops => 'ترتيب المحطات';

  @override
  String get arrangeHint =>
      'اسحب محطة أو انقر عليها، ثم اختر مكانها: بين ممرين لتكون في ممر خاص بها، أو على ممر لتكون بديلًا فيه. اسحب رقمًا لنقل ممره بالكامل.';

  @override
  String arrangeMovingStop(String name) {
    return 'نقل $name — انقر على مكانها الجديد';
  }

  @override
  String arrangeMovingTrack(int number) {
    return 'نقل الممر $number — انقر على مكانه الجديد';
  }

  @override
  String get arrangeNewTrackHere => 'ممر جديد هنا';

  @override
  String get arrangeAddAsAlternative => 'إضافة كبديل';

  @override
  String arrangeMoveStop(String name) {
    return 'نقل $name';
  }

  @override
  String arrangeMoveTrack(int number) {
    return 'نقل الممر $number';
  }

  @override
  String get orderByDistance => 'ترتيب حسب المسافة';

  @override
  String get orderByDistanceWorking => 'جارٍ حساب الترتيب…';

  @override
  String orderByDistanceStartsAt(String name) {
    return 'يبدأ من $name، وتبقى في المقدمة.';
  }

  @override
  String orderByDistanceEndsAt(String name) {
    return 'ينتهي عند $name، وتبقى في آخر المسار.';
  }

  @override
  String get orderByDistanceStartTitle => 'أين ينبغي أن يبدأ المسار؟';

  @override
  String orderByDistanceStartAtFirst(String name) {
    return 'عند $name';
  }

  @override
  String get orderByDistanceStartAtFirstHint => 'تبقى المحطة الأولى';

  @override
  String get orderByDistanceStartAnywhere => 'حيث يناسب أكثر';

  @override
  String orderByDistanceWouldStartAt(String name) {
    return 'سيبدأ من $name';
  }

  @override
  String get orderByDistanceEndTitle => 'أين ينبغي أن ينتهي المسار؟';

  @override
  String orderByDistanceEndAtLast(String name) {
    return 'عند $name';
  }

  @override
  String get orderByDistanceEndAtLastHint => 'تبقى المحطة الأخيرة';

  @override
  String get orderByDistanceEndAnywhere => 'حيث يناسب أكثر';

  @override
  String orderByDistanceWouldEndAt(String name) {
    return 'سينتهي عند $name';
  }

  @override
  String get orderByDistanceLegsTitle => 'مقاطع التنقّل';

  @override
  String get orderByDistanceKeepLegs => 'إبقاء المحطات المترابطة معًا';

  @override
  String get orderByDistanceKeepLegsHint => 'لا يُحذف أي مقطع تنقّل';

  @override
  String get orderByDistanceBreakLegs =>
      'حذف مقاطع تنقّل للحصول على ترتيب أفضل';

  @override
  String get orderByDistanceNoChange => 'بهذه الاختيارات يبقى الترتيب كما هو.';

  @override
  String get orderByDistanceSuggest => 'اقتراح';

  @override
  String get orderByDistanceAlreadyInOrder =>
      'الممرات مرتبة حسب المسافة بالفعل.';

  @override
  String orderByDistanceTooFewLocated(int located, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      located,
      locale: localeName,
      other:
          '$located ممر فقط من $total يحمل موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
      many:
          '$located ممرًا فقط من $total يحمل موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
      few:
          '$located ممرات فقط من $total تحمل موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
      two:
          'ممران فقط من $total يحملان موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
      one:
          'ممر واحد فقط من $total يحمل موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
      zero:
          'لا يحمل أي من الممرات الـ$total موقعًا محفوظًا، لذا لا يمكن ترتيبها حسب المسافة.',
    );
    return '$_temp0';
  }

  @override
  String get suggestedOrderTitle => 'الترتيب المقترح';

  @override
  String suggestedOrderMoved(int moved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      moved,
      locale: localeName,
      other: 'يتحرك $moved ممر من $total',
      many: 'يتحرك $moved ممرًا من $total',
      few: 'تتحرك $moved ممرات من $total',
      two: 'يتحرك ممران من $total',
      one: 'يتحرك ممر واحد من $total',
      zero: 'لا يتحرك أي ممر من $total',
    );
    return '$_temp0';
  }

  @override
  String suggestedOrderUnmeasured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ممر بلا موقع محفوظ، ويبقى كل منها بعد الممر الذي يسبقه.',
      many: '$count ممرًا بلا موقع محفوظ، ويبقى كل منها بعد الممر الذي يسبقه.',
      few: '$count ممرات بلا موقع محفوظ، ويبقى كل منها بعد الممر الذي يسبقه.',
      two: 'ممران بلا موقع محفوظ، ويبقى كل منهما بعد الممر الذي يسبقه.',
      one: 'ممر واحد بلا موقع محفوظ، ويبقى بعد الممر الذي يسبقه.',
      zero: 'لا يوجد ممر بلا موقع محفوظ.',
    );
    return '$_temp0';
  }

  @override
  String arrangeWasNumber(int number) {
    return 'كان $number';
  }

  @override
  String get addStopTooltip => 'إضافة محطة';

  @override
  String get mapSection => 'الخريطة';

  @override
  String get openInMaps => 'فتح في تطبيق الخرائط';

  @override
  String get otherMapsApp => 'تطبيق خرائط آخر';

  @override
  String get openRouteInMaps => 'فتح الاتجاهات في خرائط Google';

  @override
  String routeTruncated(int count) {
    return 'يمكن لخرائط Google عرض أول $count محطة فقط';
  }

  @override
  String get routeFromMyLocation => 'من موقعي';

  @override
  String get routeFromMyLocationHint =>
      'الاتجاهات من مكانك الحالي عبر محطات المسار';

  @override
  String get routeFromFirstStop => 'من المحطة الأولى';

  @override
  String get routeFromFirstStopHint =>
      'المسار وحده، من محطته الأولى إلى الأخيرة';

  @override
  String get openStreetMapContributors => 'مساهمو OpenStreetMap';

  @override
  String get poweredByOSM => 'مدعوم من OpenStreetMap';

  @override
  String get noStopsYetTapPlus => 'لا توجد محطات بعد. اضغط + لإضافة واحدة.';

  @override
  String get communityRating => 'المجتمع';

  @override
  String ratingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا تقييمات',
    );
    return '$_temp0';
  }

  @override
  String get yourRating => 'تقييمك';

  @override
  String get rateIt => 'قيّمه';

  @override
  String deleteOrphanSegmentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف مقاطع التنقّل؟',
      many: 'حذف مقاطع التنقّل؟',
      few: 'حذف مقاطع التنقّل؟',
      two: 'حذف مقطعي التنقّل؟',
      one: 'حذف مقطع التنقّل؟',
      zero: 'حذف مقاطع التنقّل؟',
    );
    return '$_temp0';
  }

  @override
  String deleteOrphanSegmentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'هناك $count مقطع تنقّل يربط بين هاتين المحطتين. إضافة محطة بينهما ستخفيها لأن المحطتين لن تكونا متجاورتين. هل تريد حذف المقاطع والاستمرار؟',
      many:
          'هناك $count مقطع تنقّل يربط بين هاتين المحطتين. إضافة محطة بينهما ستخفيها لأن المحطتين لن تكونا متجاورتين. هل تريد حذف المقاطع والاستمرار؟',
      few:
          'هناك $count مقاطع تنقّل تربط بين هاتين المحطتين. إضافة محطة بينهما ستخفيها لأن المحطتين لن تكونا متجاورتين. هل تريد حذف المقاطع والاستمرار؟',
      two:
          'هناك مقطعا تنقّل يربطان بين هاتين المحطتين. إضافة محطة بينهما ستخفيهما لأن المحطتين لن تكونا متجاورتين. هل تريد حذف المقطعين والاستمرار؟',
      one:
          'هناك مقطع تنقّل واحد يربط بين هاتين المحطتين. إضافة محطة بينهما ستخفيه لأن المحطتين لن تكونا متجاورتين. هل تريد حذف المقطع والاستمرار؟',
      zero: 'لا توجد مقاطع تنقّل بين هاتين المحطتين. هل تريد الاستمرار؟',
    );
    return '$_temp0';
  }

  @override
  String get deleteAndContinue => 'الحذف والاستمرار';

  @override
  String get notSet => 'غير محدد';

  @override
  String get stopDetailsView => 'تفاصيل المحطة';

  @override
  String get editStopTitle => 'تعديل المحطة';

  @override
  String get addStopTitle => 'إضافة محطة';

  @override
  String get editStopTooltip => 'تعديل المحطة';

  @override
  String get duplicateStopTitle => 'محطة مكررة';

  @override
  String duplicateStopMessage(String name) {
    return '$name موجودة بالفعل في المسار هذا. هل تريد إضافتها مرة أخرى على أي حال؟';
  }

  @override
  String get addAnyway => 'الإضافة على أي حال';

  @override
  String get itineraryUpdatedTitle => 'تم تحديث المسار من مكان آخر';

  @override
  String get itineraryUpdatedMessage =>
      'تم تعديل المسار هذا من جهاز آخر. ارجع وأعد التحميل لرؤية أحدث نسخة.';

  @override
  String get goBack => 'رجوع';

  @override
  String get deleteStopTitle => 'حذف هذه المحطة؟';

  @override
  String get deleteStopMessage =>
      'سيؤدي هذا إلى إزالة المحطة وتنويهاتها وأي مقاطع تنقّل متصلة بها. لا يمكن التراجع عن هذا.';

  @override
  String get viewOnlyTitle => 'عرض فقط';

  @override
  String get viewOnlyMessage => 'اضغط على زر التعديل لإجراء تغييرات.';

  @override
  String get searchForPlaceLabel => 'ابحث عن مكان';

  @override
  String get searchAPlaceHelpTitle => 'البحث عن مكان';

  @override
  String get searchAPlaceHelpMessage =>
      'اكتب اسم مكان أو مطعم أو معلم، ثم اضغط بحث. اختر نتيجة لملء العنوان والإحداثيات أدناه — والاسم أيضًا إن لم تكن قد كتبته.';

  @override
  String get searchPlaceHintText => 'مثال: برج إيفل، باريس';

  @override
  String get stopDetailsSectionLabel => 'تفاصيل المحطة';

  @override
  String get placeNameLabel => 'اسم المكان';

  @override
  String get placeNameHelp => 'اسم المكان أو المطعم أو المعلم أو المحطة.';

  @override
  String get placeNameRequired => 'اسم المكان مطلوب';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get addressHelp => 'عنوان الشارع أو وصف المنطقة. اختياري.';

  @override
  String get mapLinkLabel => 'رابط خرائط Google';

  @override
  String get mapLinkHint => 'الصق رابط خرائط Google';

  @override
  String get mapLinkInvalid => 'أدخل رابط خرائط Google صالحًا';

  @override
  String get mapLinkPaste => 'لصق';

  @override
  String get mapLinkClear => 'مسح';

  @override
  String get locationModeCoordinates => 'الإحداثيات';

  @override
  String get locationModeGoogleMaps => 'خرائط Google';

  @override
  String get linkPreviewOpensInMaps => 'يفتح في خرائط Google';

  @override
  String get linkPreviewLoading => 'جارٍ تحميل المعاينة…';

  @override
  String get linkPreviewTitleCopied => 'تم نسخ العنوان';

  @override
  String get linkPreviewMapMobileOnly =>
      'معاينة الخريطة متوفّرة في تطبيق الجوال';

  @override
  String get googleMapsSearchHelpTitle => 'البحث في خرائط Google';

  @override
  String get googleMapsSearchHelpMessage =>
      'تبحث Ntripi في OpenStreetMap أولًا. وإن لم يكن المكان موجودًا فيه، فابحث في خرائط Google. ولا تحفظ Ntripi من مكان Google إلا مُعرّفه لدى Google وكلمات بحثك، لذا اكتب اسم المحطة بنفسك.';

  @override
  String get placeSearchButton => 'بحث';

  @override
  String get placeSearchNoResults => 'لم يُعثر على أماكن في OpenStreetMap.';

  @override
  String get searchOnGoogleMaps => 'البحث في خرائط Google';

  @override
  String get googleMapsPlaceLabel => 'مكان من خرائط Google';

  @override
  String googlePlaceSearchedAs(String query) {
    return 'بُحث عن: «$query»';
  }

  @override
  String get googlePlaceChange => 'تغيير';

  @override
  String get googlePlaceMissing =>
      'لم تعد Google تعثر على هذا المكان. ابحث عنه مجددًا.';

  @override
  String get googlePlaceSearchAgain => 'البحث مجددًا';

  @override
  String get mapLinkShortLinkHint =>
      'لا يمكن أن يظهر الرابط المختصر على خريطة المسار. ابحث عن المكان أعلاه لإظهاره عليها.';

  @override
  String get placeCreditOpenStreetMap =>
      'بيانات المكان © المساهمون في OpenStreetMap';

  @override
  String tripMapStopsNotShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطة ليست على الخريطة',
      many: '$count محطة ليست على الخريطة',
      few: '$count محطات ليست على الخريطة',
      two: 'محطتان ليستا على الخريطة',
      one: 'محطة واحدة ليست على الخريطة',
      zero: 'لا توجد محطات خارج الخريطة',
    );
    return '$_temp0';
  }

  @override
  String get tripMapEmpty => 'لا توجد محطات على الخريطة بعد';

  @override
  String get coordinatesHelp =>
      'موقع هذه المحطة على الخريطة. اضغط على \"التحديد على الخريطة\" لتعيينه أو تعديله.';

  @override
  String get pickOnMap => 'التحديد على الخريطة';

  @override
  String get placeTypeLabel => 'نوع المكان';

  @override
  String get placeTypeHelp =>
      'نوع هذا المكان (مثل مأكل ومشرب، مبيت، مَعلَم). يُستخدم للتصفية ولأيقونة الخريطة.';

  @override
  String get selectPlaceType => 'اختر نوع المكان';

  @override
  String get placeTypeEatDrink => 'مأكل ومشرب';

  @override
  String get placeTypeSleep => 'مبيت';

  @override
  String get placeTypePray => 'عبادة';

  @override
  String get placeTypeLearnSee => 'تعلّم ومشاهدة';

  @override
  String get placeTypeBuy => 'تسوّق';

  @override
  String get placeTypePlayWatch => 'لعب ومشاهدة';

  @override
  String get placeTypeNature => 'طبيعة';

  @override
  String get placeTypeTransport => 'نقل';

  @override
  String get placeTypeHealBathe => 'استشفاء واستحمام';

  @override
  String get placeTypeEntertainment => 'ترفيه';

  @override
  String get placeTypeSight => 'مَعلَم';

  @override
  String get placeTypeHintEatDrink => 'مقهى، مطعم، بار، مخبز، عربة طعام';

  @override
  String get placeTypeHintSleep => 'فندق، نُزل، مخيّم، بيت ضيافة';

  @override
  String get placeTypeHintPray => 'كنيسة، مسجد، معبد، كنيس، مزار';

  @override
  String get placeTypeHintLearnSee => 'متحف، معرض، مكتبة، أكواريوم، مرصد';

  @override
  String get placeTypeHintBuy => 'متجر، سوق، مركز تسوق، بوتيك، بسطة';

  @override
  String get placeTypeHintPlayWatch =>
      'ملعب، صالة رياضية، حلبة، ملعب تنس، بولينغ';

  @override
  String get placeTypeHintNature => 'شاطئ، حديقة، غابة، جبل، شلال';

  @override
  String get placeTypeHintTransport =>
      'مطار، محطة قطار، موقف حافلات، محطة عبّارات';

  @override
  String get placeTypeHintHealBathe =>
      'منتجع صحي، ينبوع حار، مسبح، ساونا، حمّام';

  @override
  String get placeTypeHintEntertainment => 'مسرح، سينما، قاعة حفلات، ملهى ليلي';

  @override
  String get placeTypeHintSight => 'نصب تذكاري، نقطة مشاهدة، قلعة، ساحة، أطلال';

  @override
  String get recommendedTimeLabel => 'مدة الزيارة الموصى بها';

  @override
  String get timeToSpendHelp =>
      'المدة التقريبية التي تتوقع قضاءها هنا. اضغط لتعيين الأيام والساعات والدقائق.';

  @override
  String get stopIsFree => 'هذه المحطة مجانية';

  @override
  String get freeHelp =>
      'فعّل الخيار إذا كانت زيارة هذا المكان لا تكلّف شيئًا.';

  @override
  String get costLabel => 'التكلفة';

  @override
  String get costHelp => 'التكلفة التقريبية للشخص الواحد، بعملة المسار.';

  @override
  String get enterValidNumber => 'أدخل رقمًا صالحًا';

  @override
  String get thoughtsLabel => 'انطباعات';

  @override
  String get thoughtsHelp =>
      'رأيك الشخصي في هذه المحطة — ماذا تتوقع، وما أعجبك، وما يمكن تخطيه، ونصائح المواعيد. استخدم شريط الأدوات لإضافة نص غامق أو مائل أو عناوين أو قوائم نقطية.';

  @override
  String get annotationsLabel => 'التنويهات';

  @override
  String get annotationsHelp =>
      'ملاحظات قصيرة مصنّفة (نصيحة، احترس، تجنّب، معلومة) مرفقة بهذه المحطة. مفيدة للتحذيرات أو النصائح.';

  @override
  String get saveChangesButton => 'حفظ التغييرات';

  @override
  String get addStopButton => 'إضافة محطة';

  @override
  String get deleteStopButton => 'حذف المحطة';

  @override
  String get timeToSpendModalTitle => 'مدة الزيارة';

  @override
  String get editTransitTitle => 'تعديل التنقّل';

  @override
  String get addTransitTitle => 'إضافة تنقّل';

  @override
  String get updateTransitButton => 'تحديث التنقّل';

  @override
  String get transportModeLabel => 'الوسيلة';

  @override
  String get transportModeHelp =>
      'كيف تتنقل في هذه المرحلة (سيرًا، حافلة، قطار، عبّارة، إلخ). بعض الوسائل تُظهر حقولًا إضافية للخط والاتجاه.';

  @override
  String get transitLineLabel => 'الخط (اختياري)';

  @override
  String get transitLineHelp =>
      'اختياري. رقم الخط أو اسمه (مثل \"حافلة 42\"، \"M1\").';

  @override
  String get transitDirectionLabel => 'الاتجاه (اختياري)';

  @override
  String get transitDirectionHelp =>
      'اختياري. وجهة الخط (مثل \"شمالًا\"، \"شاتليه\").';

  @override
  String get durationLabel => 'المدة';

  @override
  String get durationHelp => 'كم تستغرق هذه المرحلة بالساعات والدقائق.';

  @override
  String get legCostHelp =>
      'التكلفة التقريبية بعملة المسار. يُعطَّل عند تفعيل \"مجاني\".';

  @override
  String get hoursLabel => 'س';

  @override
  String get minutesLabel => 'د';

  @override
  String get freeLegLabel => 'مجاني';

  @override
  String get freeLegHelp =>
      'فعّل الخيار إذا كانت هذه المرحلة لا تكلّف شيئًا (مشي، نقل مشمول، إلخ).';

  @override
  String get legThoughtsLabel => 'انطباعات (اختياري)';

  @override
  String get legThoughtsHelp =>
      'اختياري. أي شيء مفيد معرفته عن هذه المرحلة — نصائح الحجز، تعليمات التبديل، أين تجلس، مفاجآت أسعار التذاكر.';

  @override
  String get annotationTypeLabel => 'النوع';

  @override
  String get annotationTypeHelp =>
      'نصيحة: معلومة مفيدة. احترس: كن حذرًا. تجنّب: لا تذهب. معلومة: ملاحظة محايدة.';

  @override
  String get annotationAdvice => 'نصيحة';

  @override
  String get annotationCaution => 'احترس';

  @override
  String get annotationAvoid => 'تجنّب';

  @override
  String get annotationInfo => 'معلومة';

  @override
  String get annotationContentLabel => 'المحتوى *';

  @override
  String get annotationContentHelp =>
      'صف نصيحتك أو تحذيرك أو ملاحظتك في جملة أو جملتين.';

  @override
  String get annotationContentRequired => 'المحتوى مطلوب';

  @override
  String get editAnnotationTitle => 'تعديل التنويه';

  @override
  String get addAnnotationDialogTitle => 'إضافة تنويه';

  @override
  String get saveButton => 'حفظ';

  @override
  String get itineraryChangedElsewhere =>
      'تغيّر المسار من مكان آخر — أغلق وأعد الفتح لرؤية أحدث ترتيب.';

  @override
  String moveStopFull(int max) {
    return 'ممتلئ $max/$max';
  }

  @override
  String get removeRatingTitle => 'إزالة تقييمك؟';

  @override
  String get removeRatingMessage =>
      'سيُحذف تقييمك وسيتم تحديث المتوسط لجميع من يشاهد المسار هذا.';

  @override
  String get rateItineraryTitle => 'قيّم المسار هذا';

  @override
  String get overallRatingLabel => 'التقييم العام *';

  @override
  String get overallRatingHelp =>
      'مطلوب. تقييمك العام للمسار هذا، من نجمة إلى 5 نجوم.';

  @override
  String get ratingThanksMessage => 'شكرًا! تقييمك يساعد الآخرين.';

  @override
  String get yourImpressionLabel => 'انطباعك (اختياري)';

  @override
  String get yourImpressionHelp =>
      'اختياري. شارك ما لفت انتباهك — أبرز اللحظات، وما ندمت عليه، ولمن توصي به. استخدم شريط الأدوات لإضافة نص غامق أو مائل أو عناوين أو قوائم نقطية.';

  @override
  String get removeMyRatingTooltip => 'إزالة تقييمي';

  @override
  String get wantToShareMore => 'هل تريد مشاركة المزيد؟ (اختياري)';

  @override
  String get safetyLabel => 'السلامة';

  @override
  String get safetyHelp => 'اختياري. مدى شعورك بالأمان خلال هذه الرحلة.';

  @override
  String get experienceLabel => 'التجربة';

  @override
  String get experienceHelp => 'اختياري. مدى متعة الرحلة وتميّزها.';

  @override
  String get accessibilityLabel => 'سهولة الوصول';

  @override
  String get accessibilityHelp =>
      'اختياري. مدى سهولة الوصول في المسار (التنقل، اللغة، اللافتات).';

  @override
  String get familyFriendlyLabel => 'مناسب للعائلات';

  @override
  String get familyFriendlyHelp =>
      'اختياري. مدى ملاءمة الرحلة للعائلات ذات الأطفال.';

  @override
  String get crowdednessLabel => 'غير مزدحم';

  @override
  String get crowdednessHelp =>
      'اختياري. مدى الشعور بقلة الازدحام والرحابة — 5 = غير مزدحم على نحو مريح، 1 = مكتظ.';

  @override
  String get showOptionalFields => 'إظهار الحقول الاختيارية';

  @override
  String get hideOptionalFields => 'إخفاء الحقول الاختيارية';

  @override
  String get transportModeWalk => 'سيرًا';

  @override
  String get transportModeBus => 'حافلة';

  @override
  String get transportModeTram => 'ترام';

  @override
  String get transportModeMetro => 'مترو';

  @override
  String get transportModeTrain => 'قطار';

  @override
  String get transportModeTaxi => 'تاكسي';

  @override
  String get transportModeUber => 'أوبر';

  @override
  String get transportModeBike => 'دراجة';

  @override
  String get transportModeFerry => 'عبّارة';

  @override
  String get transportModeCar => 'سيارة';

  @override
  String get transportModeAirplane => 'طائرة';

  @override
  String get dimensionOverall => 'عام';

  @override
  String get dimensionOverallDesc => 'الانطباع العام';

  @override
  String get dimensionSafetyDesc => 'مدى شعورك بالأمان طوال الرحلة';

  @override
  String get dimensionExperienceDesc => 'جودة التجربة الإجمالية';

  @override
  String get dimensionAccessibilityDesc => 'سهولة الوصول لجميع القدرات';

  @override
  String get dimensionFamilyFriendlyDesc => 'الملاءمة للأطفال والعائلات';

  @override
  String get dimensionCrowdednessDesc => 'مدى الشعور بقلة الازدحام والرحابة';

  @override
  String dimensionRatingTitle(String label) {
    return 'تقييم $label';
  }

  @override
  String noRatingsYetFor(String label) {
    return 'لا توجد تقييمات لـ $label بعد';
  }

  @override
  String basedOnRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استنادًا إلى $count تقييم',
      many: 'استنادًا إلى $count تقييمًا',
      few: 'استنادًا إلى $count تقييمات',
      two: 'استنادًا إلى تقييمين',
      one: 'استنادًا إلى تقييم واحد',
      zero: 'لا توجد تقييمات بعد',
    );
    return '$_temp0';
  }

  @override
  String get ratersLabel => 'المقيّمون';

  @override
  String get annotationAdviceDesc => 'شيء مفيد أو نصيحة من خبير.';

  @override
  String get annotationCautionDesc => 'انتبه — قد تكون هناك مفاجآت.';

  @override
  String get annotationAvoidDesc => 'لا تفعل هذا. وفّر وقتك.';

  @override
  String get annotationInfoDesc => 'حقيقة محايدة تستحق المعرفة.';

  @override
  String get unknownUser => 'غير معروف';

  @override
  String timeAgoMonths(int count) {
    return 'قبل $count شهر';
  }

  @override
  String timeAgoDays(int count) {
    return 'قبل $count يوم';
  }

  @override
  String timeAgoHours(int count) {
    return 'قبل $count ساعة';
  }

  @override
  String timeAgoMinutes(int count) {
    return 'قبل $count دقيقة';
  }

  @override
  String get timeJustNow => 'الآن';

  @override
  String get yearsAbbrev => 'سنة';

  @override
  String get timeLabel => 'الوقت';

  @override
  String get transitLabel => 'التنقّل';

  @override
  String get noLegsYetTapAdd => 'لا توجد مراحل بعد. اضغط ＋ للإضافة.';

  @override
  String get segmentNeedsOneLeg =>
      'يحتاج المقطع إلى مرحلة واحدة على الأقل. احذف المقطع بدلاً من ذلك.';

  @override
  String fromStopName(String name) {
    return 'من $name';
  }

  @override
  String toStopName(String name) {
    return 'إلى $name';
  }

  @override
  String get visibilityPublicDesc => 'يمكن لأي شخص لديه الرابط العرض.';

  @override
  String get visibilityFollowersDesc => 'فقط الأشخاص الذين يتابعونك.';

  @override
  String get visibilityRestrictedDesc => 'فقط الأشخاص الذين تسمح لهم.';

  @override
  String get visibilityOnlyMeDesc => 'أنت فقط.';

  @override
  String get saveItineraryFirstAllowlist =>
      'احفظ المسار أولاً، ثم أدر قائمة السماح من شاشة التعديل.';

  @override
  String get allowlistLabel => 'قائمة السماح';

  @override
  String personCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: 'لا أحد',
    );
    return '$_temp0';
  }

  @override
  String removedFromAllowlist(String name) {
    return 'أُزيل $name من قائمة السماح';
  }

  @override
  String get addPeople => 'إضافة أشخاص';

  @override
  String get otherOption => 'أخرى';

  @override
  String get thisItineraryFallback => 'المسار هذا';

  @override
  String get discardReorderMessage => 'لن يتم حفظ إعادة الترتيب.';

  @override
  String get unnamedStop => '(بدون اسم)';

  @override
  String transitSegmentsWillBeDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُحذف $count مقطع تنقّل',
      many: 'سيُحذف $count مقطع تنقّل',
      few: 'ستُحذف $count مقاطع تنقّل',
      two: 'سيُحذف مقطعا تنقّل',
      one: 'سيُحذف مقطع تنقّل واحد',
      zero: 'لن يُحذف أي مقطع تنقّل',
    );
    return '$_temp0';
  }

  @override
  String andMoreCount(int count) {
    return '… و$count أخرى';
  }

  @override
  String segmentToWillBeDeleted(String name) {
    return '← $name  —  سيُحذف المقطع';
  }

  @override
  String get messageLabel => 'الرسالة';

  @override
  String get annotationKeepShortHint =>
      'اجعله قصيرًا — أقل من 200 حرف يُقرأ بشكل أفضل على الشاشات الصغيرة.';

  @override
  String get transportModeSection => 'وسيلة النقل';

  @override
  String get lineDirectionSection => 'الخط والاتجاه';

  @override
  String get durationCostSection => 'المدة والتكلفة';

  @override
  String get allRatersLabel => 'جميع المقيّمين';

  @override
  String travelersRatedThis(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قيّمه $count مسافر',
      many: 'قيّمه $count مسافرًا',
      few: 'قيّمه $count مسافرين',
      two: 'قيّمه مسافران',
      one: 'قيّمه مسافر واحد',
      zero: 'لم يقيّمه أي مسافر بعد',
    );
    return '$_temp0';
  }

  @override
  String get byDimensionLabel => 'حسب البُعد';

  @override
  String get notEnoughRatings => 'لا توجد تقييمات كافية';

  @override
  String get youRatedThis => 'قيّمت هذا';

  @override
  String get changeButton => 'تغيير';

  @override
  String get hideReview => 'إخفاء المراجعة';

  @override
  String get readReview => 'قراءة المراجعة';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String get viewLess => 'عرض أقل';

  @override
  String get viewMore => '... عرض المزيد';

  @override
  String get imageTooLarge => 'الصورة كبيرة جدًا (الحد الأقصى 10 ميغابايت).';

  @override
  String get couldNotLoadImage => 'تعذّر تحميل الصورة. يرجى تجربة أخرى.';

  @override
  String imageFormatUnsupported(String format) {
    return 'لا يمكن فتح صور $format هنا. اختر صورة بصيغة JPEG أو PNG أو WebP.';
  }

  @override
  String get imageFormatUnknown =>
      'لا يمكن فتح هذا الملف كصورة. اختر صورة بصيغة JPEG أو PNG أو WebP.';

  @override
  String get pinchToZoomHint => 'اقرص للتكبير · اسحب لتغيير الموضع';

  @override
  String get rotateImageTooltip => 'تدوير 90°';

  @override
  String get addCoverImage => 'أضف صورة غلاف';

  @override
  String get coverOptionalMapFallback =>
      'اختياري — ستُستخدم الخريطة بدلاً منها.';

  @override
  String get noCoverImage => 'لا توجد صورة غلاف';

  @override
  String get mapTapToPlacePin => 'اضغط على الخريطة لوضع دبوس';

  @override
  String get mapTapToMovePin => 'اضغط في مكان آخر لنقل الدبوس، ثم اضغط تأكيد';

  @override
  String get mapMyLocation => 'موقعي';

  @override
  String get mapUseMyLocation => 'استخدام موقعي';

  @override
  String get mapSearchNoResults => 'لم يُعثر على أماكن.';

  @override
  String get mapSearchThisArea => 'البحث في هذه المنطقة';

  @override
  String get mapUnnamedPlace => 'موقع بدون اسم';

  @override
  String get locationPermissionDenied => 'تم رفض إذن الوصول إلى الموقع';

  @override
  String get locationServiceDisabled => 'خدمات تحديد الموقع معطّلة';

  @override
  String get locationUnavailable => 'تعذّر الحصول على موقعك';

  @override
  String get locationOpenSettings => 'فتح الإعدادات';

  @override
  String get nothingToPreview => 'لا شيء للمعاينة بعد.';

  @override
  String get rateOverallFirstHint =>
      'قيّم انطباعك العام. بعد ذلك يمكنك مشاركة المزيد.';

  @override
  String get splashTagline =>
      'اكتشف وشارك مسارات الرحلات\nالتي أعدّها مستكشفون حقيقيون';

  @override
  String get splashMotto => 'استكشف العالم، رحلة تلو الأخرى';

  @override
  String get tripsPillLabel => 'رحلات';

  @override
  String get stopsPillLabel => 'محطات';

  @override
  String get travelledPillLabel => 'مقطوعة';

  @override
  String get stopFallbackName => 'محطة';

  @override
  String stopWithNumber(int n) {
    return 'محطة $n';
  }

  @override
  String get undoLabel => 'تراجع';

  @override
  String get updateYourRating => 'حدّث تقييمك';

  @override
  String get addParallelStopLabel => '// محطة';

  @override
  String get aStopFallback => 'محطة';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get noLocationSet => 'لم يُحدد موقع';

  @override
  String get latitudeLabel => 'خط العرض';

  @override
  String get longitudeLabel => 'خط الطول';

  @override
  String get invalidLatitudeError => 'يجب أن يكون خط العرض رقمًا بين -90 و90';

  @override
  String get invalidLongitudeError =>
      'يجب أن يكون خط الطول رقمًا بين -180 و180';

  @override
  String get coordinatesPairRequiredError => 'أدخل خط العرض وخط الطول معًا';

  @override
  String get detailsSection => 'التفاصيل';

  @override
  String get selectLanguagesTitle => 'اختر اللغات';

  @override
  String get done => 'تم';

  @override
  String alreadyInItinerary(String name) {
    return '$name موجودة بالفعل في المسار هذا.';
  }

  @override
  String stopNumberOfTotal(int n, int total) {
    return 'المحطة $n من $total';
  }

  @override
  String shareCaption(String title, String stops, String duration) {
    return 'اطّلع على \"$title\" على Ntripi — $stops، $duration';
  }

  @override
  String shareProfileCaption(String name) {
    return '$name على Ntripi — اطّلع على الأماكن المُزارة';
  }

  @override
  String get apiErrorNotAuthenticated => 'لم تسجّل الدخول.';

  @override
  String get apiErrorAccountDeactivated => 'تم تعطيل حسابك.';

  @override
  String get apiErrorEmailUnverified =>
      'أكّد بريدك الإلكتروني عبر Google للقيام بذلك.';

  @override
  String get apiErrorItineraryNotFound => 'المسار غير موجود.';

  @override
  String get apiErrorItineraryNotOwner => 'ليست لديك صلاحية تعديل المسار هذا.';

  @override
  String get apiErrorIfMatchRequired =>
      'تعذّر حفظ هذا التغيير — يرجى إعادة التحميل والمحاولة مجددًا.';

  @override
  String get apiErrorItineraryStale => 'تم تعديل المسار — يرجى إعادة التحميل.';

  @override
  String get apiErrorGoogleTokenInvalid => 'رمز Google غير صالح.';

  @override
  String get apiErrorGoogleAccountMismatch =>
      'حساب Google هذا لا يطابق هذا الحساب. اختر الحساب الذي سجّلت به.';

  @override
  String get apiErrorGoogleEmailUnverified =>
      'هناك حساب على Ntripi يستخدم عنوان البريد الإلكتروني هذا بالفعل، ولم تؤكّد Google أنه يخصّك. يرجى تسجيل الدخول بكلمة المرور، أو تأكيد العنوان في حساب Google الخاص بك والمحاولة مجددًا.';

  @override
  String get apiErrorInvalidGrant => 'انتهت جلستك. يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorStopNotFound => 'المحطة غير موجودة.';

  @override
  String get apiErrorTrackNotFound =>
      'الممر غير موجود، أو لا ينتمي إلى المسار هذا.';

  @override
  String get apiErrorSegmentNotFound => 'مقطع التنقّل غير موجود.';

  @override
  String get apiErrorLegNotFound => 'مرحلة النقل غير موجودة.';

  @override
  String get apiErrorItineraryAccessDenied => 'لا يمكنك الوصول إلى المسار هذا.';

  @override
  String get apiErrorAllowlistRestrictedOnly =>
      'تنطبق قائمة السماح على المسارات المقيّدة فقط.';

  @override
  String get apiErrorUserNotFound => 'المستخدم غير موجود.';

  @override
  String get apiErrorAllowlistUserExists =>
      'هذا المستخدم لديه صلاحية الوصول بالفعل.';

  @override
  String get apiErrorAllowlistUserNotFound =>
      'المستخدم غير موجود في قائمة السماح.';

  @override
  String get apiErrorRankCollision =>
      'تعارض في الترتيب — يرجى المحاولة مجددًا.';

  @override
  String get apiErrorAnnotationNotFound => 'التنويه غير موجود.';

  @override
  String get apiErrorRatingNotFound => 'لم تقيّم المسار هذا.';

  @override
  String get apiErrorSegmentAlreadyExists =>
      'يوجد مقطع يربط بين هاتين المحطتين بالفعل.';

  @override
  String get apiErrorIncorrectPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get apiErrorLoginInvalid =>
      'البريد الإلكتروني/اسم المستخدم أو كلمة المرور غير صحيحة.';

  @override
  String get apiErrorCannotFollowSelf => 'لا يمكنك متابعة نفسك.';

  @override
  String get apiErrorNotFollowing => 'أنت لا تتابع هذا المستخدم.';

  @override
  String get apiErrorFollowRequestNotFound => 'طلب المتابعة غير موجود.';

  @override
  String get apiErrorFollowRequestAlreadyAccepted =>
      'تم قبول طلب المتابعة هذا بالفعل.';

  @override
  String get apiErrorCannotRejectRequest => 'لا يمكنك رفض طلب المتابعة هذا.';

  @override
  String get apiErrorAccountPrivate => 'هذا الحساب خاص.';

  @override
  String get apiErrorTosRequired => 'يجب قبول شروط الخدمة للتسجيل.';

  @override
  String get apiErrorUsernameTaken => 'اسم المستخدم هذا مستخدم بالفعل.';

  @override
  String get apiErrorEmailTaken => 'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get apiErrorEmailUnavailable =>
      'لا يمكن استخدام عنوان البريد الإلكتروني هذا لإنشاء حساب.';

  @override
  String get reportItineraryTitle => 'الإبلاغ عن هذا المسار';

  @override
  String get reportItineraryTooltip => 'إبلاغ';

  @override
  String get reportReasonSpam => 'محتوى مزعج';

  @override
  String get reportReasonNsfw => 'عُري أو محتوى جنسي';

  @override
  String get reportReasonViolence => 'عنف';

  @override
  String get reportReasonHateSpeech => 'خطاب كراهية';

  @override
  String get reportReasonHarassment => 'تحرّش';

  @override
  String get reportReasonCopyright => 'انتهاك حقوق النشر';

  @override
  String get reportReasonOther => 'أخرى';

  @override
  String get reportNotesHint => 'أضف تفاصيل (اختياري)';

  @override
  String get reportSubmit => 'إرسال البلاغ';

  @override
  String get reportThanks => 'شكرًا. سنراجع هذا البلاغ.';

  @override
  String get apiErrorReportOwnContent =>
      'لا يمكنك الإبلاغ عن المحتوى الخاص بك.';

  @override
  String get apiErrorReportRateLimited =>
      'عدد كبير جدًا من البلاغات. يُرجى المحاولة لاحقًا.';

  @override
  String get apiErrorPlaceSearchRateLimited =>
      'لقد استنفدت عمليات البحث في Google لهذه الساعة. حاوِل لاحقًا، أو الصق رابط خرائط Google.';

  @override
  String get apiErrorPlaceSearchUnavailable =>
      'البحث في Google غير متاح حاليًا. يمكنك لصق رابط خرائط Google بدلًا من ذلك.';

  @override
  String get imageBlockedNsfw =>
      'يبدو أن هذه الصورة تحتوي على محتوى غير مسموح به.';

  @override
  String get apiErrorImageModerationRejected =>
      'تعذّر رفع هذه الصورة لأنها قد تحتوي على محتوى محظور.';

  @override
  String get suspendedTitle => 'تم تعليق حسابك';

  @override
  String get suspendedMessage =>
      'قام أحد المشرفين بتعليق هذا الحساب لمخالفته إرشادات المجتمع. لا يمكنك تسجيل الدخول أثناء سريان التعليق.';

  @override
  String get suspendedAppealButton => 'الاعتراض على القرار';

  @override
  String get suspendedBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get hiddenBannerTitle => 'مخفي بواسطة مشرف';

  @override
  String get hiddenBannerMessage =>
      'أنت وحدك من يرى هذا المسار. لن يظهر في الموجز ولا في البحث ولا في صفحة المشاركة. يمكنك الاعتراض من حالة الحساب في الإعدادات.';

  @override
  String get hiddenReviewMessage =>
      'أنت وحدك من يرى هذا التقييم. لن يظهر في المسار ولن يُحتسب ضمن تقييمه.';

  @override
  String get hiddenProfileMessage =>
      'أنت وحدك من يرى اسمك المعروض ونبذتك. يرى الآخرون اسم المستخدم الخاص بك بدلاً منهما.';

  @override
  String get accountStatusTitle => 'حالة الحساب';

  @override
  String get violationsEmpty => 'لا توجد إجراءات إشراف على حسابك.';

  @override
  String get violationHidden => 'مخفي';

  @override
  String get violationRemoved => 'تمت إزالته';

  @override
  String get violationWarned => 'تحذير';

  @override
  String get violationBanned => 'تعليق';

  @override
  String get violationOther => 'إجراء إشراف';

  @override
  String get violationLifted => 'تم رفعه';

  @override
  String get appealPending => 'الاعتراض قيد المراجعة';

  @override
  String get appealRejected => 'تم رفض الاعتراض';

  @override
  String get appealRestored => 'تمت الاستعادة';

  @override
  String get appealReduced => 'تم تخفيف العقوبة';

  @override
  String get appealAvailable => 'يمكن الاعتراض';

  @override
  String get appealSubmit => 'اعتراض';

  @override
  String get appealSubmitted =>
      'تم إرسال الاعتراض. سنرسل إليك النتيجة عبر البريد الإلكتروني.';

  @override
  String get appealFormTitle => 'الاعتراض على هذا القرار';

  @override
  String get appealFormMessage =>
      'اشرح سبب اعتقادك بأن هذا القرار غير صحيح. سيقوم أحد المشرفين بمراجعته.';

  @override
  String get appealReasonLabel => 'شرحك';

  @override
  String get appealReasonRequired => 'يُرجى شرح سبب اعتراضك.';

  @override
  String appealCooldownUntil(String date) {
    return 'يمكنك الاعتراض مجددًا بعد $date.';
  }

  @override
  String get apiErrorAppealPending =>
      'لديك اعتراض قيد المراجعة على هذا العنصر بالفعل.';

  @override
  String get apiErrorAppealCooldown =>
      'يمكنك الاعتراض على هذا العنصر مجددًا بعد 30 يومًا من رفض الاعتراض.';

  @override
  String get apiErrorAppealTargetNotFound =>
      'لا يوجد إجراء إشراف للاعتراض عليه هنا.';

  @override
  String get apiErrorTextModerationRejected =>
      'قد يخالف هذا النص إرشادات المجتمع، لذلك لم يُحفظ. يُرجى تعديله والمحاولة مرة أخرى.';

  @override
  String get apiErrorCannotBlockSelf => 'لا يمكنك حظر نفسك.';

  @override
  String moderationRejectedBecause(String reason) {
    return 'لم يُحفظ هذا النص لأنه قد يتضمن $reason. يُرجى تعديله والمحاولة مرة أخرى.';
  }

  @override
  String get moderationCategoryMinors => 'محتوى يتعلق بالقاصرين';

  @override
  String get moderationCategorySexual => 'محتوى جنسي';

  @override
  String get moderationCategoryHate => 'خطاب كراهية';

  @override
  String get moderationCategoryHarassment => 'تحرّشًا';

  @override
  String get moderationCategoryViolence => 'محتوى عنيف';

  @override
  String get moderationCategorySelfHarm => 'محتوى عن إيذاء النفس';

  @override
  String get moderationCategoryIllicit => 'نشاطًا غير قانوني';

  @override
  String get reportReasonCsam => 'مواد اعتداء جنسي على الأطفال';

  @override
  String get reportReasonSexualContent => 'عري أو محتوى جنسي';

  @override
  String get reportReasonViolenceThreat => 'عنف أو تهديدات';

  @override
  String get reportContent => 'إبلاغ';

  @override
  String get reportUser => 'الإبلاغ عن هذا الحساب';

  @override
  String get reportStop => 'الإبلاغ عن هذه المحطة';

  @override
  String get reportReview => 'الإبلاغ عن هذه المراجعة';

  @override
  String get reportAnnotation => 'الإبلاغ عن هذا التنويه';

  @override
  String get blockUser => 'حظر';

  @override
  String get unblockUser => 'إلغاء الحظر';

  @override
  String blockUserTitle(String username) {
    return 'حظر @$username؟';
  }

  @override
  String get blockUserMessage =>
      'لن يرى أيٌّ منكما خطوط سير الآخر أو ملفه الشخصي، ولن يتمكن أيٌّ منكما من متابعة الآخر. ولن يُبلَّغ بذلك.';

  @override
  String get blockedUsers => 'الحسابات المحظورة';

  @override
  String get blockedUsersEmpty => 'لم تحظر أي حساب.';

  @override
  String get profileUnavailableTitle => 'الحساب غير متاح';

  @override
  String get profileUnavailableMessage =>
      'هذا الحساب غير موجود أو لم يعد متاحًا.';

  @override
  String get itineraryNoAccessTitle => 'لا يمكنك فتح المسار هذا';

  @override
  String get itineraryNoAccessMessage =>
      'لا يستطيع فتحه إلا الأشخاص الذين يشاركه مالكه معهم. إن كان يقصد أن تراه، فاطلب منه أن يشاركه معك.';

  @override
  String get itineraryUnavailableTitle => 'المسار هذا غير متاح';

  @override
  String get itineraryUnavailableMessage =>
      'ربما حُذف، أو ربما يكون الرابط خاطئًا.';

  @override
  String blockedUserRemoved(String username) {
    return 'أُلغي حظر @$username.';
  }

  @override
  String blockedUserAdded(String username) {
    return 'حُظر @$username.';
  }

  @override
  String get abuseContact => 'الإبلاغ عن إساءة';

  @override
  String get abuseContactSubtitle => 'راسلنا بشأن المحتوى الضار';

  @override
  String get communityGuidelines => 'إرشادات المجتمع';

  @override
  String get moderationHintTitle => 'قد يُفهم هذا النص على أنه مسيء';

  @override
  String get moderationHintBody =>
      'يمكنك نشره على أي حال — هذا تنبيه فقط وليس منعًا.';

  @override
  String get hiddenAppealAction => 'طلب إعادة النظر';

  @override
  String hiddenBannerReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get bugReportTitle => 'الإبلاغ عن مشكلة';

  @override
  String get bugReportHint => 'ما الذي حدث؟';

  @override
  String get bugReportSubmit => 'إرسال البلاغ';

  @override
  String get bugReportThanks => 'شكرًا. سنتحقق من ذلك.';

  @override
  String get bugReportAttachmentNotice =>
      'سيتم إرفاق لقطة الشاشة وتفاصيل جهازك.';

  @override
  String get bugReportCategoryCrash => 'توقف التطبيق أو أُغلق';

  @override
  String get bugReportCategoryVisual => 'هناك خلل في العرض';

  @override
  String get bugReportCategoryData => 'معلومات خاطئة أو ناقصة';

  @override
  String get bugReportCategorySlow => 'بطيء جدًا';

  @override
  String get bugReportCategoryOther => 'شيء آخر';

  @override
  String get bugReportNavigate => 'تصفّح';

  @override
  String get bugReportDraw => 'رسم';

  @override
  String get settingsReportBug => 'الإبلاغ عن خلل';

  @override
  String get settingsShakeToReport => 'الهزّ للإبلاغ';

  @override
  String get settingsShakeToReportDetail => 'هزّ هاتفك للإبلاغ عن مشكلة';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty =>
      'لا يوجد شيء بعد.\nستظهر هنا المتابعات والتقييمات وعمليات الحفظ.';

  @override
  String notificationsCountLabel(int count) {
    return 'الأحدث · $count';
  }

  @override
  String get notificationSomeone => 'شخص ما';

  @override
  String get notificationGeneric => 'لديك إشعار جديد.';

  @override
  String get notificationTapForDetails => 'اضغط للتفاصيل ولتقديم تظلّم';

  @override
  String notificationFollowRequest(String name) {
    return 'طلب $name متابعتك';
  }

  @override
  String notificationNewFollower(String name) {
    return 'بدأ $name بمتابعتك';
  }

  @override
  String notificationFollowAccepted(String name) {
    return 'قبل $name طلب متابعتك';
  }

  @override
  String notificationRated(String name) {
    return 'قيّم $name أحد مسارات رحلاتك';
  }

  @override
  String notificationSaved(String name) {
    return 'حفظ $name أحد مسارات رحلاتك';
  }

  @override
  String notificationEditorAdded(String name, String title) {
    return 'أضافك $name كمحرّر لمسار «$title»';
  }

  @override
  String notificationEditorAddedUntitled(String name) {
    return 'أضافك $name كمحرّر لأحد المسارات';
  }

  @override
  String get notificationEditorAddedDetail =>
      'يمكنك الآن تعديل محطاته ووصفه وملاحظاته';

  @override
  String notificationViewerAdded(String name, String title) {
    return 'شارك $name معك مسار «$title»';
  }

  @override
  String notificationViewerAddedUntitled(String name) {
    return 'شارك $name معك أحد المسارات';
  }

  @override
  String get notificationViewerAddedDetail => 'يمكنك الآن فتح هذا المسار';

  @override
  String notificationHidden(String title) {
    return 'تم إخفاء «$title»';
  }

  @override
  String get notificationHiddenUntitled => 'تم إخفاء أحد مسارات رحلاتك';

  @override
  String notificationRemoved(String title) {
    return 'تمت إزالة «$title»';
  }

  @override
  String get notificationRemovedUntitled => 'تمت إزالة أحد مسارات رحلاتك';

  @override
  String get notificationSettingsOptionalLabel => 'اختياري';

  @override
  String get notificationSettingsRatings => 'التقييمات';

  @override
  String get notificationSettingsRatingsDetail =>
      'عندما يقيّم أحدهم مسار رحلتك';

  @override
  String get notificationSettingsSaves => 'الحفظ';

  @override
  String get notificationSettingsSavesDetail => 'عندما يحفظ أحدهم مسار رحلتك';

  @override
  String get notificationSettingsFollowAccepted => 'قبول الطلب';

  @override
  String get notificationSettingsFollowAcceptedDetail =>
      'عندما يقبل أحدهم طلب متابعتك';

  @override
  String get notificationSettingsAlwaysOnNote =>
      'تبقى طلبات المتابعة وإشعارات الإشراف مفعّلة دائمًا. الطلب الذي لا تراه لا يمكن الرد عليه، وتحتاج إلى معرفة وقت إخفاء محتواك لتتمكن من التظلّم في الوقت المناسب.';

  @override
  String settingsNotificationsOnCount(int count) {
    return '$count من 3 مفعّلة';
  }

  @override
  String get notificationWarned => 'لقد تلقيت تحذيرًا من الإشراف';

  @override
  String get notificationWarnedDetail => 'اضغط لمعرفة السبب ولتقديم تظلّم';

  @override
  String get helpCenterFaqLabel => 'أسئلة شائعة';

  @override
  String get helpCenterGetHelpLabel => 'الحصول على مساعدة';

  @override
  String get helpCenterLegalLabel => 'الشؤون القانونية';

  @override
  String get helpCenterContactSupport => 'التواصل مع الدعم';

  @override
  String get helpCenterContactSupportSubtitle => 'راسلنا بشأن أي أمر آخر';

  @override
  String get helpCenterGeneralEnquiries => 'الاستفسارات العامة';

  @override
  String get helpCenterGeneralEnquiriesSubtitle =>
      'الصحافة والشراكات والأمور التجارية';

  @override
  String get helpCenterFullSite => 'مركز المساعدة الكامل';

  @override
  String get helpCenterFullSiteSubtitle =>
      'مزيد من الأدلّة والإجابات على ntripi.app';

  @override
  String get helpCenterAccountStatusSubtitle =>
      'اطّلع على قرارات الإشراف وقدّم تظلّمًا';

  @override
  String get faqItineraryQ => 'ما هو المسار؟';

  @override
  String get faqItineraryA =>
      'المسار رحلة تبنيها محطة بعد محطة — أماكن للأكل والنوم والمشاهدة أو مجرد المرور، بالترتيب الذي ستزورها به. يمكنك الاحتفاظ به لنفسك، أو مشاركته مع متابعيك، أو نشره للجميع.';

  @override
  String get faqTracksQ => 'ما هي المحطات المتوازية؟';

  @override
  String get faqTracksA =>
      'بعض أجزاء الرحلة تحتمل أكثر من إجابة جيدة. المحطات المتوازية تقف جنبًا إلى جنب عند النقطة نفسها من الرحلة — طريقتان لقضاء الظهيرة ذاتها. أضف واحدة عندما تريد تقديم خيار بدلًا من مسار ثابت.';

  @override
  String get faqVisibilityQ => 'من يمكنه رؤية مساري؟';

  @override
  String get faqVisibilityA =>
      'أنت من يقرّر، ولكل مسار على حدة. «أنا فقط» يبقيه خاصًا وهو الخيار الافتراضي. «المتابعون» يعرضه لمن يتابعونك. «مقيّد» يعرضه فقط لمن تختارهم. «عام» يضعه في الاستكشاف أمام الجميع.';

  @override
  String get faqRatingsQ => 'كيف تعمل التقييمات؟';

  @override
  String get faqRatingsA =>
      'المطلوب فقط تقييم عام من 1 إلى 5. ويمكنك أيضًا تقييم الأمان والتجربة وسهولة الوصول ومدى ملاءمته للعائلات ومقدار الازدحام. لا تظهر هذه المتوسطات إلا بعد أن يقيّم المسارَ ثلاثة أشخاص على الأقل، حتى لا يبدو رأي واحد وكأنه حُكم نهائي.';

  @override
  String get faqSaveQ => 'ما فائدة الحفظ؟';

  @override
  String get faqSaveA =>
      'الحفظ يبقي مسار شخص آخر في تبويب «المحفوظات» لديك لتعود إليه لاحقًا. يُبلَّغ صاحب المسار بأنك حفظته، لكن لا أحد غيرك يرى قائمة محفوظاتك.';

  @override
  String get faqPrivateAccountQ => 'ما هو الحساب الخاص؟';

  @override
  String get faqPrivateAccountA =>
      'في الحساب الخاص، على الآخرين أن يطلبوا المتابعة أولًا، وأنت من يقبل كل طلب أو يرفضه. وبعد القبول يمكنهم رؤية المسارات التي تشاركها مع متابعيك.';

  @override
  String get faqBlockReportQ => 'كيف أحظر شخصًا أو أبلّغ عنه؟';

  @override
  String get faqBlockReportA =>
      'افتح ملفه الشخصي واستخدم القائمة في الأعلى. الحظر يُخفيكما عن بعضكما في الاتجاهين، ويمكنك التراجع عنه في أي وقت من الإعدادات. أما الإبلاغ فيُرسل المحتوى إلى فريق الإشراف لدينا، ولا يُخبر الطرف الآخر أبدًا بهوية المُبلِّغ.';

  @override
  String get faqStaleEditQ => 'لماذا ظهرت لي رسالة بأن المسار قد عُدِّل؟';

  @override
  String get faqStaleEditA =>
      'قام شخص لديه صلاحية — أو أنت نفسك من جهاز آخر — بتعديل المسار بينما كان المحرّر مفتوحًا لديك. أعِد التحميل لجلب نسخته، ثم أعِد إجراء تعديلك. هذا ما يمنع تعديلين من إلغاء أحدهما الآخر دون أن يشعر أحد.';

  @override
  String get reportBugShakeHeadline => 'هُزّ هاتفك';

  @override
  String get reportBugShakeBody =>
      'لا تُبلِّغ عن مشكلة من هنا. عُد إلى المكان الذي حدثت فيه وهُزّ هاتفك — سنلتقط تلك الشاشة لتتمكن من تحديد ما اختلّ بالضبط.';

  @override
  String get reportBugStepsLabel => 'طريقة العمل';

  @override
  String get reportBugShakeStep1 => 'عُد إلى الشاشة التي حدثت فيها المشكلة';

  @override
  String get reportBugShakeStep2 => 'هُزّ هاتفك';

  @override
  String get reportBugShakeStep3 => 'حدِّد المشكلة بدائرة وأخبرنا بما حدث';

  @override
  String get reportBugGestureOff =>
      'خاصية الهزّ للإبلاغ مُعطَّلة حاليًا. فعِّلها لاستخدام هذه الإيماءة.';

  @override
  String get reportBugWebBody =>
      'الهزّ غير متاح في المتصفح. استخدم الزر أدناه لإرسال بلاغ لنا عن هذه الصفحة.';

  @override
  String get aboutTagline => 'مسارات سفر، تُشارَك.';

  @override
  String get aboutBody =>
      'Ntripi هو المكان الذي يبني فيه المسافرون رحلاتهم محطة بعد محطة ويشاركون ما نجح فعلًا. كل مسار يظل ملكك إلى أن تقرّر غير ذلك — أبقِه خاصًا، أو شاركه مع من تختار، أو انشره ليتبعه الجميع.';

  @override
  String get aboutVersion => 'الإصدار';

  @override
  String get aboutWebsite => 'الموقع الإلكتروني';

  @override
  String get aboutLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String aboutCopyright(int year) {
    return '© $year Ntripi';
  }

  @override
  String get notificationDelete => 'حذف الإشعار';

  @override
  String get notificationDeleted => 'تم حذف الإشعار';

  @override
  String get notificationsClearAll => 'مسح الكل';

  @override
  String get notificationsClearAllTitle => 'مسح كل الإشعارات؟';

  @override
  String get notificationsClearAllMessage =>
      'ستُزال كل الإشعارات من قائمتك. تبقى إشعارات الإشراف في صفحة حالة الحساب.';

  @override
  String get apiErrorItineraryLocked => 'شخص آخر يحرّر هذا المسار الآن.';

  @override
  String get apiErrorEditLockRequired => 'ابدأ التحرير قبل حفظ التغييرات.';

  @override
  String get apiErrorEditLockLost =>
      'تم الاستيلاء على جلسة التحرير الخاصة بك. لم تُحفَظ تغييراتك.';

  @override
  String get apiErrorEditorCannotView =>
      'لا يمكن لهذا الشخص رؤية هذا المسار، لذا لا يمكنه تحريره.';

  @override
  String get apiErrorEditorExists => 'يمكن لهذا الشخص تحرير هذا المسار بالفعل.';

  @override
  String get apiErrorEditorNotFound => 'هذا الشخص ليس محرّرًا لهذا المسار.';

  @override
  String get apiErrorEditorIsOwner => 'لديك بالفعل كامل صلاحيات التحرير.';

  @override
  String get editorsTitle => 'من يمكنه التحرير';

  @override
  String get editorsSubtitle =>
      'يمكن للمحرّرين تغيير الوصف والمحطات والملاحظات. وحدك يمكنك حذف الرحلة أو تغيير من يراها أو إدارة هذه القائمة.';

  @override
  String get editorsEmpty => 'لا أحد غيرك يمكنه تحرير هذه الرحلة بعد.';

  @override
  String get editorsAdd => 'إضافة محرّر';

  @override
  String get editorsSearchHint => 'ابحث باسم المستخدم';

  @override
  String get editorsRemoveTitle => 'إزالة المحرّر؟';

  @override
  String editorsRemoveMessage(Object name) {
    return 'لن يتمكّن $name من تغيير هذه الرحلة بعد الآن. ويبقى ما أضافه سابقًا.';
  }

  @override
  String editorsRemoved(Object name) {
    return 'لم يعد $name قادرًا على التحرير';
  }

  @override
  String get editorsGrantViewTitle => 'منحه إمكانية الاطّلاع أيضًا؟';

  @override
  String editorsGrantViewMessage(Object name) {
    return 'لا يستطيع $name رؤية هذه الرحلة بعد. أضِفه إلى من يمكنهم الاطّلاع عليها كي يتمكّن من تحريرها.';
  }

  @override
  String get editorsGrantViewConfirm => 'إضافة ومنح الاطّلاع';

  @override
  String editorsChangeVisibilityMessage(Object name) {
    return 'لا يستطيع $name رؤية هذه الرحلة. غيّر أولًا من يمكنه رؤيتها، ثم أضِفه محرّرًا.';
  }

  @override
  String get editorsOpenVisibility => 'تغيير من يمكنه الاطّلاع';

  @override
  String get editorsLeaveRowTitle => 'أنت محرّر لهذه الرحلة';

  @override
  String get editorsLeaveRowLabel => 'إزالتي من المحرّرين';

  @override
  String get editorsLeaveTitle => 'إزالتي من المحرّرين؟';

  @override
  String get editorsLeaveMessage =>
      'لن تتمكّن من تغيير هذه الرحلة بعد الآن. ويبقى ما أضفته سابقًا، وسيظل بإمكانك الاطّلاع عليها. وحده المالك يمكنه إعادتك محرّرًا.';

  @override
  String get editorsLeaveConfirm => 'إزالتي';

  @override
  String get editorsLeft => 'لم تعد محرّرًا لهذه الرحلة';

  @override
  String editLockSomeoneEditing(Object name) {
    return '$name يحرّر الآن';
  }

  @override
  String editLockSomeoneEditingIdle(Object name) {
    return '$name يحرّر · غير نشِط';
  }

  @override
  String editLockAvailableIn(Object time) {
    return 'يمكنك الاستلام خلال $time';
  }

  @override
  String get editLockAvailableNow => 'يمكنك الاستلام الآن';

  @override
  String get editLockTakeOver => 'استلام التحرير';

  @override
  String get editLockYouElsewhere => 'أنت تحرّر هذا على جهاز آخر';

  @override
  String get editLockMoveHere => 'المتابعة هنا';

  @override
  String get editLockMoveHereMessage =>
      'لن يتمكّن جهازك الآخر من الحفظ. ويبقى ما لم يُحفَظ هناك على ذلك الجهاز.';

  @override
  String get editLockLostTitle => 'تم الاستيلاء على جلسة التحرير';

  @override
  String editLockLostMessage(Object name) {
    return 'يحرّر $name الآن، لذا لم يُحفَظ هذا التغيير. نصّك ما زال هنا — انسخ ما تحتاجه، أو حاوِل استعادة الجلسة.';
  }

  @override
  String get editLockLostMessageUnknown =>
      'يحرّر شخص آخر الآن، لذا لم يُحفَظ هذا التغيير. نصّك ما زال هنا — انسخ ما تحتاجه، أو حاوِل استعادة الجلسة.';

  @override
  String get editLockReclaim => 'محاولة الاستعادة';

  @override
  String get editModeLeaveAfterSave =>
      'جارٍ حفظ تغييراتك… ستخرج من وضع التحرير فور حفظها.';

  @override
  String get editModeStayedAfterFailedSave =>
      'لم يُحفَظ تغييرك، لذا ما زلت في وضع التحرير.';

  @override
  String get editLockReclaimed => 'عُدتَ إلى التحرير';

  @override
  String get editLockCopyText => 'نسخ نصّي';

  @override
  String get editLockCopied => 'تم النسخ';

  @override
  String get editLockOwnerCanReclaim => 'هذه رحلتك — يمكنك الاستلام في أي وقت.';

  @override
  String get translationSeeTranslation => 'عرض الترجمة';

  @override
  String get translationSeeOriginal => 'عرض النص الأصلي';

  @override
  String get translationAutoTranslated => 'مترجم آليًا';

  @override
  String get translationTranslating => 'جارٍ الترجمة…';

  @override
  String get translationUnavailable => 'الترجمة غير متاحة حاليًا.';

  @override
  String get translationRateLimited =>
      'لقد بلغت حد الترجمة. يُرجى المحاولة لاحقًا.';

  @override
  String get translationFailed =>
      'تعذّرت الترجمة. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get translationTranslatedMarker => 'عنوان مترجم';

  @override
  String get apiErrorTranslationLanguageUnsupported =>
      'الترجمة إلى هذه اللغة غير متاحة.';

  @override
  String textRuleNoLinks(String match) {
    return 'لا يمكن إضافة روابط هنا — احذف «$match».';
  }

  @override
  String get apiErrorTextContainsLink => 'لا يمكن إضافة روابط هنا.';

  @override
  String get useAsMapLink => 'استخدمه رابطًا لخرائط Google لهذه المحطة';

  @override
  String usernameLooksLikeLink(String match) {
    return 'لا يمكن أن يبدو اسم المستخدم كعنوان موقع إلكتروني («$match»).';
  }

  @override
  String textRuleTooLong(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'طويل جدًا — $limit حرف على الأكثر.',
      many: 'طويل جدًا — $limit حرفًا على الأكثر.',
      few: 'طويل جدًا — $limit أحرف على الأكثر.',
      two: 'طويل جدًا — حرفان على الأكثر.',
      one: 'طويل جدًا — حرف واحد على الأكثر.',
      zero: 'طويل جدًا — $limit حرف على الأكثر.',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidInput =>
      'لا يمكن حفظ بعض ما أدخلته كما هو. يرجى التحقق منه والمحاولة مجددًا.';

  @override
  String get formLabelRecommendedTime => 'مدة الزيارة الموصى بها';

  @override
  String get recommendedTimeHelp =>
      'اختياري. أقل وقت يحتاجه هذا المسار — ما كنت ستنصح صديقًا بتخصيصه له. أينما ظهرت مدة المسار، يحلّ محل المجموع المحسوب من المحطات، متبوعًا بكلمة «فأكثر». أعِد العجلة إلى الصفر لإزالته.';

  @override
  String get addRecommendedTime => 'إضافة مدة الزيارة الموصى بها';

  @override
  String tripLengthAtLeastShort(String duration) {
    return '$duration فأكثر';
  }

  @override
  String recommendedTimeAtLeast(String duration) {
    return '$duration على الأقل';
  }

  @override
  String durationDaysLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String durationHoursLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get durationLongSeparator => ' و';

  @override
  String get changeEmailTitle => 'البريد الإلكتروني';

  @override
  String changeEmailRowPending(String email) {
    return 'جارٍ التغيير إلى $email';
  }

  @override
  String get changeEmailCurrentLabel => 'العنوان الحالي';

  @override
  String get changeEmailIntro =>
      'سنرسل رابطًا إلى عنوانك الجديد وآخر إلى عنوانك الحالي. يتغيّر عنوانك بعد فتح الرابطين، خلال 24 ساعة. ثم يُسجَّل الخروج من كل الأجهزة، وتسجّل الدخول مجددًا بالعنوان الجديد.';

  @override
  String get changeEmailGoogleEndsWithPassword =>
      'تسجيل دخولك باستخدام Google مرتبط بعنوانك الحالي وينتهي مع التغيير. بعدها سجّل الدخول بكلمة المرور، أو باستخدام Google إن كان العنوان الجديد حساب Google.';

  @override
  String get changeEmailGoogleEndsNoPassword =>
      'تسجيل دخولك باستخدام Google مرتبط بعنوانك الحالي وينتهي مع التغيير. بعدها سجّل الدخول باستخدام Google إن كان العنوان الجديد حساب Google؛ وإلا فاختر كلمة مرور عبر «هل نسيت كلمة المرور؟» في شاشة تسجيل الدخول.';

  @override
  String get dobCorrectionTitle => 'تاريخ الميلاد';

  @override
  String dobCorrectionRowPending(String date) {
    return 'طُلب تصحيح: $date';
  }

  @override
  String get dobCorrectionCurrentLabel => 'في حسابك';

  @override
  String get dobSourceSelf => 'أدخلته بنفسك';

  @override
  String get dobSourceGoogle => 'من حسابك على Google';

  @override
  String get dobSourceCorrected => 'صحّحه مشرف';

  @override
  String get dobCorrectionIntro =>
      'إن كان هذا التاريخ خاطئًا، فاطلب تصحيحه. يراجع شخصٌ كل طلب، ولا نطلب أبدًا إثباتًا للسن. وإن تعذّر تأكيد التصحيح، يحتفظ حسابك بهذا التاريخ.';

  @override
  String get dobCorrectionNewLabel => 'التاريخ الصحيح';

  @override
  String get dobCorrectionSubmit => 'طلب التصحيح';

  @override
  String dobCorrectionUnderageTitle(int age) {
    return 'أصغر من $age عامًا؟';
  }

  @override
  String dobCorrectionUnderageBody(int age, int days) {
    return 'يجعلك هذا التاريخ أصغر من $age عامًا، وهو الحد الأدنى للعمر على Ntripi. إن أرسلته، سيعلّق أحد المشرفين حسابك، وسيُحذف مع محتواه بعد $days يومًا ما لم تعترض على القرار.';
  }

  @override
  String get dobCorrectionUnderageSend => 'إرسال على أي حال';

  @override
  String get dobCorrectionPendingTitle => 'طُلب التصحيح';

  @override
  String dobCorrectionPendingBody(String date) {
    return 'سيراجع أحد المشرفين التاريخ الذي طلبته: $date. وسنرسل إليك القرار بالبريد الإلكتروني.';
  }

  @override
  String dobCorrectionPendingUnderage(int age) {
    return 'أكّدت أن هذا التاريخ يجعلك أصغر من $age عامًا: سيعلّق أحد المشرفين حسابك.';
  }

  @override
  String get dobCorrectionWithdraw => 'سحب الطلب';

  @override
  String dobCorrectionWithdrawConfirm(String date) {
    return 'أتسحب طلب تغيير تاريخ ميلادك إلى $date؟';
  }

  @override
  String get dobCorrectionKeep => 'الإبقاء عليه';

  @override
  String get dobCorrectionWithdrawn => 'سُحب الطلب';

  @override
  String dobCorrectionLastApproved(String date) {
    return 'قُبل آخر تصحيح لك في $date.';
  }

  @override
  String dobCorrectionLastDeclined(String date) {
    return 'رُفض آخر طلب لك في $date، فاحتفظ حسابك بتاريخه.';
  }

  @override
  String get apiErrorDobNotDeclared =>
      'لا يملك هذا الحساب بعدُ تاريخ ميلاد لتصحيحه.';

  @override
  String get apiErrorDobSameAsCurrent =>
      'هذا هو تاريخ الميلاد الموجود في حسابك أصلًا.';

  @override
  String get apiErrorUnderageConfirmationRequired =>
      'هذا التاريخ دون الحد الأدنى للعمر: أكّد التحذير أولًا.';

  @override
  String get apiErrorDobCorrectionLimited =>
      'يمكن طلب تصحيح تاريخ الميلاد مرتين في اليوم. حاول مجددًا غدًا.';

  @override
  String get changeEmailNewLabel => 'البريد الإلكتروني الجديد';

  @override
  String get changeEmailLostOld => 'لم يعد بإمكاني فتح عنواني الحالي';

  @override
  String get changeEmailLostOldHelp =>
      'عندئذٍ يتم التغيير بعد 7 أيام. نُعلم عنوانك الحالي، وحتى ذلك الحين يمكن إلغاء التغيير من هناك أو من هنا.';

  @override
  String get changeEmailPasswordLabel => 'كلمة المرور';

  @override
  String get changeEmailSubmit => 'أرسل الروابط';

  @override
  String get changeEmailGoogleExplain =>
      'تسجّل الدخول عبر Google، فأكّد هويتك عبر Google.';

  @override
  String get changeEmailGoogleButton => 'أكّد عبر Google وأرسل';

  @override
  String get changeEmailGoogleAlternative =>
      'أو أكّد عبر Google بدلًا من كلمة المرور.';

  @override
  String get changeEmailPendingBothTitle => 'في انتظار العنوانين';

  @override
  String changeEmailPendingBothBody(String email) {
    return 'افتح الرابط الذي أرسلناه إلى $email، والرابط الذي أرسلناه إلى عنوانك الحالي. يعمل الرابطان لمدة 24 ساعة.';
  }

  @override
  String get changeEmailOldApproved => 'تمت الموافقة من عنوانك الحالي';

  @override
  String get changeEmailOldWaiting => 'لم تتم الموافقة بعد من عنوانك الحالي';

  @override
  String get changeEmailNewConfirmed => 'تم التأكيد من العنوان الجديد';

  @override
  String get changeEmailNewWaiting => 'لم يتم التأكيد بعد من العنوان الجديد';

  @override
  String changeEmailPendingWaitTitle(String date) {
    return 'يتغيّر عنوانك في $date';
  }

  @override
  String changeEmailPendingWaitBody(String email) {
    return 'أعلمنا عنوانك الحالي. ما لم يُلغَ التغيير، سنرسل حينها رابطًا إلى $email؛ افتحه لإتمام التغيير.';
  }

  @override
  String get changeEmailPendingLinkSentTitle => 'خطوة أخيرة';

  @override
  String changeEmailPendingLinkSentBody(String email) {
    return 'أرسلنا رابطًا إلى $email. افتحه خلال 24 ساعة لإتمام التغيير.';
  }

  @override
  String get changeEmailCancel => 'ألغِ هذا التغيير';

  @override
  String changeEmailCancelConfirm(String email) {
    return 'إلغاء التغيير إلى $email؟ يمكنك طلبه مجددًا، مرتين في اليوم على الأكثر.';
  }

  @override
  String get changeEmailKeep => 'أبقِ التغيير';

  @override
  String get changeEmailCancelled => 'أُلغي التغيير.';

  @override
  String get changeEmailUnavailable => 'لا يمكن استخدام هذا البريد الإلكتروني.';

  @override
  String get apiErrorEmailSameAsCurrent => 'هذا بريدك الإلكتروني بالفعل.';

  @override
  String get apiErrorEmailChangeLimited =>
      'يمكنك طلب تغيير البريد الإلكتروني مرتين في اليوم وتغييره مرة واحدة في اليوم. حاول مجددًا غدًا.';

  @override
  String googleSignInUnavailableChangeEmailInBrowser(String address) {
    return 'تسجيل الدخول عبر Google غير متاح على هذا الجهاز. ومع ذلك يمكنك تغيير بريدك الإلكتروني من تطبيق الويب، على $address.';
  }
}
