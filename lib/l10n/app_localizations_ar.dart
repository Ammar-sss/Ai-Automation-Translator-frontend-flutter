// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المترجم الذكي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get language => 'اللغة';

  @override
  String get darkTheme => 'الوضع الداكن';

  @override
  String get darkThemeSubtitle => 'التبديل بين الوضع الفاتح والداكن';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get spanish => 'الإسبانية';

  @override
  String get french => 'الفرنسية';

  @override
  String get german => 'الألمانية';

  @override
  String get chinese => 'الصينية';

  @override
  String get arabic => 'العربية';

  @override
  String get translateWithAi => 'ترجم باستخدام الذكاء الاصطناعي';

  @override
  String get translateWithAiSubtitle =>
      'احصل على تعريفات فورية ونظّمها في مجلدات.';

  @override
  String get start => 'ابدأ';

  @override
  String get wordOfTheDay => 'كلمة اليوم';

  @override
  String get translate => 'ترجمة';

  @override
  String get folders => 'المجلدات';

  @override
  String get organize => 'تنظيم';

  @override
  String get synced => 'متزامن';

  @override
  String get cloud => 'السحابة';

  @override
  String get recentWords => 'الكلمات الأخيرة';

  @override
  String get cloudSynced => 'متزامن سحابياً';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noFoldersYet => 'لا توجد مجلدات بعد.';

  @override
  String termCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة',
      many: '$count كلمة',
      few: '$count كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: '0 كلمات',
    );
    return '$_temp0';
  }

  @override
  String latestCount(int count) {
    return 'آخر $count';
  }

  @override
  String get noSavedWordsYet => 'لا توجد كلمات محفوظة بعد.';

  @override
  String get onboardingTitle1 => 'ترجمة فورية';

  @override
  String get onboardingDesc1 =>
      'ترجم النصوص والصوت والمستندات عبر لغات متعددة فوراً وبدقة عالية.';

  @override
  String get onboardingTitle2 => 'مفردات ذكية';

  @override
  String get onboardingDesc2 =>
      'احفظ الكلمات وأنشئ بطاقات تعليمية ووسّع مفرداتك بفعالية باستخدام أدوات ذكية.';

  @override
  String get onboardingTitle3 => 'تعلّم وتواصل';

  @override
  String get onboardingDesc3 =>
      'تواصل بسلاسة في أي مكان في العالم وأتقن لغات جديدة بكل سهولة.';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get audioSynthesisUnavailable => 'تشغيل الصوت غير متاح';

  @override
  String get failedToPlayAudio => 'تعذّر تشغيل الصوت';

  @override
  String get quitSessionTitle => 'إنهاء هذه الجلسة؟';

  @override
  String get quitSessionContent => 'لن يتم حفظ تقدمك في هذه الجلسة.';

  @override
  String get keepPracticing => 'مواصلة التدريب';

  @override
  String get quitSessionAction => 'إنهاء الجلسة';

  @override
  String get practice => 'تدريب';

  @override
  String get loadingCards => 'جارٍ تحميل البطاقات';

  @override
  String get couldNotLoadCardsTitle => 'تعذّر تحميل البطاقات';

  @override
  String get couldNotLoadCardsMessage =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get noCardsToPracticeTitle => 'لا توجد بطاقات للتدريب بعد';

  @override
  String get noCardsToPracticeMessage =>
      'احفظ الكلمات في مجلد وستظهر هنا كبطاقات تعليمية.';

  @override
  String get openVocabulary => 'فتح المفردات';

  @override
  String get sessionSummary => 'ملخص الجلسة';

  @override
  String get exitSession => 'الخروج من الجلسة';

  @override
  String get revealed => 'تم الكشف';

  @override
  String get definition => 'التعريف';

  @override
  String get meaning => 'المعنى';

  @override
  String get noDefinitionRecorded => 'لا يوجد تعريف مسجل';

  @override
  String get other => 'أخرى';

  @override
  String get example => 'مثال';

  @override
  String get vocabulary => 'المفردات';

  @override
  String get again => 'مرة أخرى';

  @override
  String get gotIt => 'أتقنتها';

  @override
  String get againUpper => 'مرة أخرى';

  @override
  String get gotItUpper => 'أتقنتها';

  @override
  String levelLabel(int level) {
    return 'المستوى $level';
  }

  @override
  String get close => 'إغلاق';

  @override
  String cardProgress(int current, int total) {
    return 'بطاقة $current من $total';
  }

  @override
  String get strongSession => 'جلسة رائعة';

  @override
  String cardsInTime(int cardsCount, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      cardsCount,
      locale: localeName,
      other: '$cardsCount بطاقة',
      many: '$cardsCount بطاقة',
      few: '$cardsCount بطاقات',
      two: 'بطاقتان',
      one: 'بطاقة واحدة',
      zero: '0 بطاقات',
    );
    return '$_temp0 في $time';
  }

  @override
  String get mastered => 'تم إتقانها';

  @override
  String get toReview => 'للمراجعة';

  @override
  String get trickyTerms => 'كلمات صعبة';

  @override
  String accuracySemantics(int accuracy) {
    return 'الدقة $accuracy بالمئة';
  }

  @override
  String get accuracyLabel => 'الدقة';

  @override
  String get done => 'تم';

  @override
  String reviewTrickyTerms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة صعبة',
      many: '$count كلمة صعبة',
      few: '$count كلمات صعبة',
      two: 'كلمتين صعبتين',
      one: 'كلمة صعبة واحدة',
      zero: '0 كلمات صعبة',
    );
    return 'مراجعة $_temp0';
  }

  @override
  String get pronounceWord => 'نطق الكلمة';

  @override
  String get aiTranslator => 'المترجم الذكي';

  @override
  String get emptyHintSubtitle =>
      'أدخل كلمة أو عبارة للترجمة باستخدام الذكاء الاصطناعي.';

  @override
  String get suggestions => 'اقتراحات';

  @override
  String get inputHint => 'أدخل كلمة أو عبارة…';

  @override
  String get clearInput => 'مسح الإدخال';

  @override
  String get swapLanguages => 'تبديل اللغتين';

  @override
  String get translationCopied => 'تم نسخ الترجمة إلى الحافظة';

  @override
  String synthesizingSpeech(String word) {
    return 'جارٍ تحويل \"$word\" إلى صوت...';
  }

  @override
  String get failedToGenerateSpeech => 'تعذّر إنشاء الصوت.';

  @override
  String errorPlayingAudio(String error) {
    return 'خطأ في تشغيل الصوت: $error';
  }

  @override
  String get pronounceTranslation => 'نطق الترجمة';

  @override
  String get copyTranslation => 'نسخ الترجمة';

  @override
  String get meanings => 'المعاني';

  @override
  String get exampleSentence => 'جملة مثال';

  @override
  String get savingToVocabulary => 'جارٍ الحفظ في المفردات…';

  @override
  String get saveToVocabulary => 'حفظ في المفردات';

  @override
  String savedLocallyToFolder(String folderName) {
    return 'تم الحفظ محلياً في \"$folderName\"';
  }

  @override
  String failedToSave(String error) {
    return 'فشل الحفظ: $error';
  }

  @override
  String get translating => 'جارٍ الترجمة…';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get enterYourName => 'أدخل اسمك';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get activeAccount => 'حساب نشط';

  @override
  String get deactivatedAccount => 'حساب معطّل';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String get profileChangePassword => 'تغيير كلمة المرور';

  @override
  String get profileCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get profileCurrentPasswordHint => 'أدخل كلمة المرور الحالية';

  @override
  String get profilePleaseEnterCurrentPassword =>
      'يرجى إدخال كلمة المرور الحالية';

  @override
  String get profileUpdatePassword => 'تحديث كلمة المرور';

  @override
  String get profilePasswordChanged => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get helpAndSupport => 'المساعدة والدعم';

  @override
  String get helpSupportMessage =>
      'للمساعدة، تواصل مع support@smarttranslator.com أو راجع الأسئلة الشائعة.';

  @override
  String get ok => 'حسناً';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyMessage =>
      'خصوصيتك مهمة بالنسبة لنا. تتم معالجة جميع الترجمات بشكل آمن.';

  @override
  String get faqAndContact => 'الأسئلة الشائعة والتواصل';

  @override
  String get termsAndPrivacy => 'الشروط والخصوصية';

  @override
  String get support => 'الدعم';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNewNotifications => 'لا توجد إشعارات جديدة';

  @override
  String get numberOfTerms => 'عدد المصطلحات';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get logOutTitle => 'تسجيل الخروج؟';

  @override
  String get logOutMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لاستخدام المترجم الذكي.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف الحساب؟';

  @override
  String get deleteAccountMessage =>
      'سيتم حذف حسابك وبياناته نهائياً. سيكون لديك 5 ثوانٍ للتراجع بعد التأكيد.';

  @override
  String get deleteAccountSubtitle => 'حذف الحساب وجميع البيانات نهائياً';

  @override
  String get deleteAccountUndoMessage => 'سيتم حذف حسابك خلال 5 ثوانٍ.';

  @override
  String get undo => 'تراجع';

  @override
  String get accountDeletionCancelled => 'تم إلغاء حذف الحساب.';

  @override
  String get noTermsYet => 'لا توجد مصطلحات بعد';

  @override
  String get noTermsYetSubtitle => 'أضف مصطلحاً هنا أو احفظه من الترجمة.';

  @override
  String get addTerm => 'إضافة مصطلح';

  @override
  String practiceFolderTitle(String folderName) {
    return 'تدريب: $folderName';
  }

  @override
  String termsReadyForReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصطلح جاهز للمراجعة',
      many: '$count مصطلحاً جاهزاً للمراجعة',
      few: '$count مصطلحات جاهزة للمراجعة',
      two: 'مصطلحان جاهزان للمراجعة',
      one: 'مصطلح واحد جاهز للمراجعة',
      zero: '0 مصطلحات جاهزة للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String savedWordToFolder(String word, String folderName) {
    return 'تم حفظ \"$word\" في \"$folderName\"';
  }

  @override
  String couldNotSaveToFolder(String folderName, String error) {
    return 'تعذّر الحفظ في \"$folderName\": $error';
  }

  @override
  String get deleteSyncedTermTitle => 'حذف المصطلح المتزامن؟';

  @override
  String deleteSyncedTermMessage(String word) {
    return 'ستتم إزالة \"$word\" من السحابة. ستبقى النسخة المحلية في مجلداتك ويمكن مزامنتها مرة أخرى.';
  }

  @override
  String get delete => 'حذف';

  @override
  String get syncedVocabulary => 'المفردات المتزامنة';

  @override
  String get syncWithCloud => 'مزامنة مع السحابة';

  @override
  String get search => 'بحث';

  @override
  String get clear => 'مسح';

  @override
  String get noSyncedTerms => 'لا توجد مصطلحات متزامنة';

  @override
  String get noSyncedTermsSubtitle => 'ترجم كلمات أو عبارات لحفظها في السحابة.';

  @override
  String get refresh => 'تحديث';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String noResultsSubtitle(String query) {
    return 'لا يوجد ما يطابق \"$query\".';
  }

  @override
  String get saveToFolder => 'حفظ في مجلد';

  @override
  String wordCopied(String word) {
    return 'تم نسخ \"$word\" إلى الحافظة';
  }

  @override
  String get synthesizingSpeechGeneric => 'جارٍ تحويل النص إلى صوت...';

  @override
  String get copyWord => 'نسخ الكلمة';

  @override
  String definitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعريف',
      many: '$count تعريفاً',
      few: '$count تعريفات',
      two: 'تعريفان',
      one: 'تعريف واحد',
      zero: '0 تعريفات',
    );
    return '$_temp0';
  }

  @override
  String exampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مثال',
      many: '$count مثالاً',
      few: '$count أمثلة',
      two: 'مثالان',
      one: 'مثال واحد',
      zero: '0 أمثلة',
    );
    return '$_temp0';
  }

  @override
  String get definitions => 'التعريفات';

  @override
  String get noDefinitionsAvailable => 'لا توجد تعريفات متاحة لهذه الكلمة.';

  @override
  String get examples => 'أمثلة';

  @override
  String get noExamplesAvailable => 'لا توجد أمثلة متاحة لهذه الكلمة.';

  @override
  String get pronounce => 'نطق';

  @override
  String get pronounceExample => 'نطق المثال';

  @override
  String get newFolder => 'مجلد جديد';

  @override
  String get create => 'إنشاء';

  @override
  String get renameFolder => 'إعادة تسمية المجلد';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get deleteFolderTitle => 'حذف المجلد؟';

  @override
  String deleteFolderMessage(String folderName) {
    return 'سيتم حذف \"$folderName\". ستبقى المصطلحات التي تنتمي إلى مجلدات أخرى محفوظة.';
  }

  @override
  String get noFoldersYetSubtitle => 'أنشئ مجلداً لتنظيم مفرداتك.';

  @override
  String get createFolder => 'إنشاء مجلد';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get error => 'خطأ';

  @override
  String get yourVocabularyFolders => 'مجلدات مفرداتك';

  @override
  String get yourVocabularyFoldersSubtitle => 'أنشئ مجلدات لتنظيم كلماتك.';

  @override
  String get loadFolders => 'تحميل المجلدات';

  @override
  String addToFolderTitle(String folderName) {
    return 'إضافة إلى $folderName';
  }

  @override
  String get sourceLanguageTermLabel => 'لغة المصدر (الكلمة)';

  @override
  String get removeDefinition => 'إزالة التعريف';

  @override
  String get addDefinition => 'إضافة تعريف';

  @override
  String get wordRequired => 'الكلمة *';

  @override
  String get wordHint => 'مثال: أخت';

  @override
  String get definitionLabel => 'التعريف';

  @override
  String get definitionHint => 'مثال: شقيقة أنثى';

  @override
  String get exampleSentenceField => 'Example sentence';

  @override
  String get exampleTranslation => 'ترجمة المثال';

  @override
  String get add => 'إضافة';

  @override
  String get folderNameHint => 'اسم المجلد';

  @override
  String get createFolderToStoreWord => 'أنشئ مجلداً لحفظ هذه الكلمة.';

  @override
  String get alreadySavedHere => 'محفوظة هنا بالفعل';

  @override
  String get more => 'المزيد';

  @override
  String get practiceDeck => 'مجموعة التدريب';

  @override
  String get remove => 'إزالة';

  @override
  String syncedOnlineSuccess(String word) {
    return 'تمت مزامنة \"$word\" عبر الإنترنت بنجاح';
  }

  @override
  String syncFailedRetry(String error) {
    return 'فشلت المزامنة: $error (قد يكون الخادم في وضع الاستيقاظ، يرجى المحاولة مجدداً)';
  }

  @override
  String get syncing => 'جارٍ المزامنة…';

  @override
  String get failed => 'فشل';

  @override
  String get tapToSync => 'اضغط للمزامنة';

  @override
  String syncStatusLabel(String status) {
    return 'حالة المزامنة: $status';
  }

  @override
  String get deleteLocally => 'حذف محلياً';

  @override
  String folderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجلد',
      many: '$count مجلداً',
      few: '$count مجلدات',
      two: 'مجلدان',
      one: 'مجلد واحد',
      zero: '0 مجلدات',
    );
    return '$_temp0';
  }

  @override
  String wordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة',
      many: '$count كلمة',
      few: '$count كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: '0 كلمات',
    );
    return '$_temp0';
  }

  @override
  String get home => 'الرئيسية';

  @override
  String get account => 'الحساب';

  @override
  String get userFallback => 'مستخدم';

  @override
  String get offlineMessage =>
      'أنت غير متصل بالإنترنت. يتم عرض البيانات المحفوظة.';

  @override
  String get offline => 'غير متصل';

  @override
  String get online => 'متصل';

  @override
  String get wakingUp => 'جارٍ التشغيل…';

  @override
  String get wakeServer => 'تشغيل الخادم';

  @override
  String serverStatusLabel(String status) {
    return 'حالة الخادم: $status';
  }

  @override
  String get italian => 'الإيطالية';

  @override
  String get russian => 'الروسية';

  @override
  String get kurdishSorani => 'الكردية السورانية';

  @override
  String get kurdishKurmanji => 'الكردية الكرمانجية';

  @override
  String get kurdishBadini => 'الكردية البادينية';

  @override
  String get dutch => 'الهولندية';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get errorServerUnreachable =>
      'الخادم في وضع الاستيقاظ أو تعذّر الوصول إليه. يرجى المحاولة بعد قليل.';

  @override
  String get errorBadRequest => 'طلب غير صالح. يرجى التحقق من المدخلات.';

  @override
  String get errorUnauthorized =>
      'انتهت الجلسة أو غير مصرح لك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorForbidden => 'تم رفض الوصول.';

  @override
  String get errorNotFound => 'المورد غير موجود.';

  @override
  String get errorConflict => 'حدث تعارض. المورد موجود بالفعل.';

  @override
  String get errorTooManyRequests => 'طلبات كثيرة جداً. يرجى المحاولة لاحقاً.';

  @override
  String get errorGatewayTimeout => 'انتهت مهلة البوابة. يرجى المحاولة لاحقاً.';

  @override
  String get errorServer => 'خطأ في الخادم. يرجى المحاولة لاحقاً.';

  @override
  String get errorNoConnection =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة.';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get signInSubtitle => 'Sign in to continue exploring languages';

  @override
  String get email => 'Email';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get pleaseEnterYourEmail => 'Please enter your email';

  @override
  String get validEmailAddress => 'Please enter a valid email address';

  @override
  String get password => 'Password';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get pleaseEnterYourPassword => 'Please enter your password';

  @override
  String get login => 'Log in';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get signUpSubtitle => 'Sign up to get started with Smart Translator';

  @override
  String get pleaseEnterFullName => 'Please enter your full name';

  @override
  String get createPassword => 'Create a password';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordLowercase =>
      'Password must contain at least one lowercase letter';

  @override
  String get passwordUppercase =>
      'Password must contain at least one uppercase letter';

  @override
  String get passwordNumber => 'Password must contain at least one number';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get enterConfirmPassword => 'Confirm your password';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get accountCreatedSignIn =>
      'Account created successfully! Please sign in.';

  @override
  String get verifyEmail => 'Verify email';

  @override
  String verificationCodeSent(int count, String email) {
    return 'We sent a $count-digit verification code to\n$email';
  }

  @override
  String get pleaseEnterAllCodeDigits => 'Please enter all 6 digits';

  @override
  String get accountVerifiedSignIn =>
      'Account created and verified successfully! Please sign in.';

  @override
  String get verificationCodeResent =>
      'Verification code resent to your email!';

  @override
  String get verifyCode => 'Verify code';

  @override
  String get didntReceiveCode => 'Didn\'t receive the code?';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendInSeconds(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get loadingUsername => 'Loading username';

  @override
  String get mistake => 'Mistake';

  @override
  String timeMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String timeSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String clipboardMeanings(String meanings) {
    return 'Meanings: $meanings';
  }

  @override
  String clipboardExample(String example) {
    return 'Example: $example';
  }

  @override
  String clipboardTranslation(String translation) {
    return 'Translation: $translation';
  }

  @override
  String failedToCreateFolder(String error) {
    return 'Failed to create folder: $error';
  }

  @override
  String failedToRenameFolder(String error) {
    return 'Failed to rename folder: $error';
  }

  @override
  String failedToDeleteFolder(String error) {
    return 'Failed to delete folder: $error';
  }

  @override
  String failedToSaveTermToFolder(String error) {
    return 'Failed to save term to folder: $error';
  }

  @override
  String failedToRemoveTerm(String error) {
    return 'Failed to remove term: $error';
  }

  @override
  String get failedToUpdateProfile => 'Failed to update profile.';

  @override
  String cloudDeletedLocalStatusUpdateFailed(String error) {
    return 'Deleted the cloud copy, but could not update the local sync status: $error';
  }

  @override
  String get homeTodayWord => 'كلمة اليوم';

  @override
  String get homeHeroSubtitle => 'ترجم ما يقصده الناس، لا ما يقولونه.';

  @override
  String homeTryIdiom(String phrase) {
    return 'جرب “$phrase”';
  }

  @override
  String get homeWordsLabel => 'الكلمات المحفوظة';

  @override
  String get homeTranslateTileSubtitle => 'المعاني وليست الترجمة الحرفية';

  @override
  String get homeFlashcards => 'البطاقات التعليمية';

  @override
  String get homePhrasesTitle => 'عبارات لا تعني ما تبدو عليه';

  @override
  String get homePracticeTitle => 'كلماتك جاهزة';

  @override
  String get homePracticeBody => 'تصفّح ما حفظته وحدد الكلمات الصعبة.';

  @override
  String homePracticeCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة',
      one: 'كلمة واحدة',
    );
    return 'تدرب على $_temp0';
  }

  @override
  String get homeFaqTitle => 'الأسئلة الشائعة';

  @override
  String get homeFaq1Q => 'لماذا ليست الترجمة حرفية؟';

  @override
  String get homeFaq1A =>
      'يطلب المترجم الذكي من الذكاء الاصطناعي المعنى الكامن وراء العبارة، بحيث تتحول عبارات مثل \"fat cat\" إلى شخص غني وقوي بدلاً من ترجمة كلمة بكلمة.';

  @override
  String get homeFaq2Q => 'هل يعمل بدون إنترنت؟';

  @override
  String get homeFaq2A =>
      'الكلمات المحفوظة والمجلدات والتدريب تعمل بدون إنترنت. الترجمة والنطق والمزامنة تحتاج إلى اتصال.';

  @override
  String get homeFaq3Q => 'لماذا يقول الخادم \"جارٍ التشغيل\"؟';

  @override
  String get homeFaq3A =>
      'ينام الخادم عندما لا يتم استخدامه لفترة. قد يستغرق الطلب الأول حوالي دقيقة. اضغط على شريط الحالة لتشغيله.';

  @override
  String get homeFaq4Q => 'ماذا تعني كلمة \"متزامن\"؟';

  @override
  String get homeFaq4A =>
      'الكلمات المتزامنة محفوظة أيضاً في حسابك السحابي. الكلمات التي تحمل علامة \"اضغط للمزامنة\" موجودة على هذا الجهاز فقط.';

  @override
  String get homeFaq5Q => 'هل بياناتي خاصة؟';

  @override
  String get homeFaq5A =>
      'تبقى كلماتك على هذا الجهاز حتى تقوم بمزامنتها. يتم الاحتفاظ برموز تسجيل الدخول في التخزين الآمن، ويؤدي تسجيل الخروج إلى مسح البيانات المحلية.';

  @override
  String get activeDays => 'أيام النشاط';

  @override
  String activeDaysCount(int current, int total) {
    return '$current/$total أيام النشاط';
  }

  @override
  String get practiced => 'تم التدريب';

  @override
  String get syncedTermExistsTitle => 'المصطلح موجود بالفعل';

  @override
  String get syncedTermExistsMessage =>
      'هذا المصطلح موجود بالفعل. هل تريد استبداله؟';

  @override
  String get keepLocalOnly => 'لا';

  @override
  String get updateSyncedTerm => 'نعم';

  @override
  String get syncedTermUpdated => 'تم تحديث المصطلح المتزامن.';

  @override
  String get practiceFailedToPlayAudio => 'تعذّر تشغيل الصوت';

  @override
  String get practiceCouldNotLoad => 'تعذّر تحميل البطاقات التعليمية';

  @override
  String get practiceRetry => 'إعادة المحاولة';

  @override
  String practiceWordAdded(String word) {
    return 'تمت إضافة $word';
  }

  @override
  String get practiceDeckIncomplete => 'المجموعة غير مكتملة';

  @override
  String get practiceNotEnoughTermsTitle => 'لا توجد كلمات كافية بعد';

  @override
  String practiceNotEnoughTermsPrefix(int requiredCount) {
    return 'احفظ ما لا يقل عن $requiredCount كلمات للتدرب بالبطاقات التعليمية. لديك حالياً ';
  }

  @override
  String practiceNotEnoughTermsSaved(int savedCount) {
    return '$savedCount محفوظة';
  }

  @override
  String get practiceReadinessMilestone => 'مستوى الجاهزية';

  @override
  String practiceTermsSavedProgress(int savedCount, int requiredCount) {
    return '$savedCount / $requiredCount كلمات محفوظة';
  }

  @override
  String practiceMoreToUnlock(int remaining) {
    return 'تبقّى $remaining لفتح وضع التدريب';
  }

  @override
  String get practiceTranslateWord => 'ترجم كلمة';

  @override
  String get practiceBrowseVocabulary => 'تصفح مكتبة المفردات';

  @override
  String get practiceQuickAddRecommended => 'إضافة سريعة مقترحة';

  @override
  String get practiceProTipLabel => 'نصيحة';

  @override
  String get practiceProTipBody =>
      'احفظ الكلمات فوراً أثناء الترجمة، أو استورد مجموعات جاهزة مباشرة من قوائم كلماتك لبدء التكرار المتباعد!';

  @override
  String get practiceEndSessionTitle => 'إنهاء هذه الجلسة؟';

  @override
  String get practiceEndSessionMessage => 'لن يتم حفظ تقدمك في هذه الجلسة.';

  @override
  String get practiceKeepPracticing => 'مواصلة التدريب';

  @override
  String get practiceEndSession => 'إنهاء الجلسة';

  @override
  String get practiceVocabularyDrill => 'تدريب المفردات';

  @override
  String get practiceAgain => 'مرة أخرى';

  @override
  String get practiceAgainUpper => 'مرة أخرى';

  @override
  String get practiceGotIt => 'أتقنتها';

  @override
  String get practiceGotItUpper => 'أتقنتها';

  @override
  String get practiceIntervalOneMin => '+1 دقيقة';

  @override
  String get practiceIntervalThreeDays => '3 أيام';

  @override
  String get practiceTapToFlip => 'اضغط في أي مكان لقلب البطاقة وإظهار المعنى';

  @override
  String get practiceRevealed => 'مكشوفة';

  @override
  String get practiceTapToFlipBack => 'اضغط على البطاقة للعودة';

  @override
  String get practiceExampleInContext => 'مثال في السياق';

  @override
  String get practiceHeadlineHigh => 'تركيز ممتاز!';

  @override
  String get practiceHeadlineMid => 'تقدم رائع!';

  @override
  String get practiceHeadlineLow => 'واصل التقدم!';

  @override
  String get practiceSessionAccomplished => 'اكتملت الجلسة';

  @override
  String get practiceAccuracy => 'الدقة';

  @override
  String get practiceStreakExtended => 'تم تمديد السلسلة!';

  @override
  String practiceStreakDays(int days) {
    return '$days أيام متتالية من التعلم';
  }

  @override
  String get practiceToReview => 'للمراجعة';

  @override
  String get practiceReviewing => 'قيد المراجعة';

  @override
  String practiceTermsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمات',
      one: 'كلمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get practiceDuration => 'المدة';

  @override
  String get practiceXpEarned => 'نقاط الخبرة';

  @override
  String practiceXpValue(int xp) {
    return '+$xp XP';
  }

  @override
  String get practiceTrickyTermsTitle => 'الكلمات الصعبة في هذه المجموعة';

  @override
  String practiceItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get practiceReviewMistakes => 'مراجعة الأخطاء';

  @override
  String get practiceMissed => 'فائتة';

  @override
  String practiceSlowTag(String seconds) {
    return 'بطيئة ($secondsث)';
  }

  @override
  String get filterAll => 'الكل';

  @override
  String get sort => 'ترتيب';

  @override
  String get sortBy => 'الترتيب حسب';

  @override
  String get sortOriginal => 'النسق الأصلي';

  @override
  String get sortAlphabetical => 'الأبجدي (أ - ي)';

  @override
  String get sortReverseAlphabetical => 'الأبجدي (ي - أ)';

  @override
  String get sortNewest => 'الأحدث أولاً';

  @override
  String get sortOldest => 'الأقدم أولاً';

  @override
  String get displayFormat => 'طريقة العرض';

  @override
  String get originalFormat => 'النسق الأصلي';

  @override
  String get compactFormat => 'نسق مدمج';

  @override
  String get sortAndFormat => 'الترتيب والعرض';

  @override
  String get authWelcomeBack => 'مرحباً بعودتك!';

  @override
  String get authSignInSubtitle => 'سجّل الدخول لمواصلة استكشاف اللغات';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get authPleaseEnterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get authPleaseEnterValidEmail => 'يرجى إدخال عنوان بريد إلكتروني صالح';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authPleaseEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get authForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authNoAccountPrompt => 'ليس لديك حساب؟';

  @override
  String get authRegister => 'إنشاء حساب';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authRegisterSubtitle => 'سجّل للبدء باستخدام المترجم الذكي';

  @override
  String get authPleaseEnterFullName => 'يرجى إدخال اسمك الكامل';

  @override
  String get authFullNameLabel => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'أدخل اسمك الكامل';

  @override
  String get authCreatePasswordHint => 'أنشئ كلمة مرور';

  @override
  String get authConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'أكّد كلمة المرور';

  @override
  String get authPleaseConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get authPasswordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authAccountCreatedSignIn =>
      'تم إنشاء الحساب بنجاح! يرجى تسجيل الدخول.';

  @override
  String get authAlreadyHaveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get authForgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get authForgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل إليك رمز إعادة تعيين مكوّناً من 6 أرقام';

  @override
  String get authResetCodeSent =>
      'إذا كان هناك حساب مرتبط بهذا البريد، فسيتم إرسال رمز إعادة تعيين مكوّن من 6 أرقام.';

  @override
  String get authSendResetCode => 'إرسال رمز إعادة التعيين';

  @override
  String get authResetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetPasswordSubtitle =>
      'أدخل الرمز المكوّن من 6 أرقام الذي أُرسل إلى بريدك الإلكتروني واختر كلمة مرور جديدة';

  @override
  String get authPleaseEnterResetCode =>
      'يرجى إدخال رمز إعادة التعيين المكوّن من 6 أرقام';

  @override
  String get authResetCodeLabel => 'رمز إعادة التعيين';

  @override
  String get authResetCodeHint => 'رمز من 6 أرقام';

  @override
  String get authNewPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get authNewPasswordHint => 'أدخل كلمة المرور الجديدة';

  @override
  String get authPleaseEnterNewPassword => 'يرجى إدخال كلمة مرور جديدة';

  @override
  String get authConfirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get authConfirmNewPasswordHint => 'أعد إدخال كلمة المرور الجديدة';

  @override
  String get authPleaseConfirmNewPassword => 'يرجى تأكيد كلمة المرور الجديدة';

  @override
  String get authPasswordResetSuccess =>
      'تمت إعادة تعيين كلمة المرور بنجاح! يرجى تسجيل الدخول.';

  @override
  String get authResendResetCode => 'إعادة إرسال رمز التعيين';

  @override
  String authResendCodeCountdown(int seconds) {
    return 'إعادة إرسال الرمز خلال $seconds ث';
  }

  @override
  String get authCreatePasswordEmpty => 'يرجى إنشاء كلمة مرور';

  @override
  String get authPasswordMinLength => 'يجب ألا تقل كلمة المرور عن 8 أحرف';

  @override
  String get authPasswordUppercase =>
      'يجب أن تحتوي كلمة المرور على حرف كبير واحد على الأقل';

  @override
  String get authPasswordLowercase =>
      'يجب أن تحتوي كلمة المرور على حرف صغير واحد على الأقل';

  @override
  String get authPasswordDigit =>
      'يجب أن تحتوي كلمة المرور على رقم واحد على الأقل';

  @override
  String get authPasswordSpecial =>
      'يجب أن تحتوي كلمة المرور على رمز خاص واحد على الأقل';

  @override
  String get authPasswordTooLong =>
      'كلمة المرور طويلة جداً (الحد الأقصى 72 بايت)';

  @override
  String get authOr => 'أو';

  @override
  String get authContinueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get authAccountLinkRequired =>
      'هذا البريد الإلكتروني مرتبط بحساب بالفعل. سجّل الدخول إلى ذلك الحساب، ثم اربط Google من الملف الشخصي.';

  @override
  String get authSocialLinked => 'تم ربط الحساب الاجتماعي بنجاح.';

  @override
  String get profileSocialAccounts => 'الحسابات الاجتماعية';

  @override
  String get profileLinkGoogle => 'ربط Google';

  @override
  String get profileLinkGoogleSubtitle =>
      'استخدم Google لتسجيل الدخول إلى هذا الحساب';

  @override
  String get profileGoogleLinked => 'Google مرتبط';

  @override
  String get profileGoogleLinkedSubtitle => 'حساب Google الخاص بك مرتبط';

  @override
  String get profileEmailLinked => 'البريد الإلكتروني مؤكد';

  @override
  String get profileEmailLinkedSubtitle => 'عنوان بريدك الإلكتروني مرتبط ومؤكد';

  @override
  String get profileEmailUnverifiedSubtitle => 'انقر لتأكيد بريدك الإلكتروني';

  @override
  String get profileLinked => 'مرتبط';

  @override
  String get profileVerified => 'مؤكد';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';
}
