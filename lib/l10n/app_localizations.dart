import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Translator'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @darkThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark'**
  String get darkThemeSubtitle;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @translateWithAi.
  ///
  /// In en, this message translates to:
  /// **'Translate with AI'**
  String get translateWithAi;

  /// No description provided for @translateWithAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get instant definitions and organize into folders.'**
  String get translateWithAiSubtitle;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @wordOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'WORD OF THE DAY'**
  String get wordOfTheDay;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @folders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get folders;

  /// No description provided for @organize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organize;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloud;

  /// No description provided for @recentWords.
  ///
  /// In en, this message translates to:
  /// **'Recent Words'**
  String get recentWords;

  /// No description provided for @cloudSynced.
  ///
  /// In en, this message translates to:
  /// **'Cloud Synced'**
  String get cloudSynced;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noFoldersYet.
  ///
  /// In en, this message translates to:
  /// **'No folders yet.'**
  String get noFoldersYet;

  /// No description provided for @termCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 term} other{{count} terms}}'**
  String termCount(int count);

  /// No description provided for @latestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} latest'**
  String latestCount(int count);

  /// No description provided for @noSavedWordsYet.
  ///
  /// In en, this message translates to:
  /// **'No saved words yet.'**
  String get noSavedWordsYet;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Instant Translation'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Translate text, voice, and documents across multiple languages instantly and accurately.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Smart Vocabulary'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Save words, create flashcards, and expand your vocabulary effectively with smart tools.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Learn & Connect'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Communicate seamlessly anywhere in the world and master new languages with ease.'**
  String get onboardingDesc3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @audioSynthesisUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio synthesis unavailable'**
  String get audioSynthesisUnavailable;

  /// No description provided for @failedToPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Failed to play audio'**
  String get failedToPlayAudio;

  /// No description provided for @quitSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit this session?'**
  String get quitSessionTitle;

  /// No description provided for @quitSessionContent.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this session won’t be saved.'**
  String get quitSessionContent;

  /// No description provided for @keepPracticing.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get keepPracticing;

  /// No description provided for @quitSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Quit session'**
  String get quitSessionAction;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @loadingCards.
  ///
  /// In en, this message translates to:
  /// **'Loading cards'**
  String get loadingCards;

  /// No description provided for @couldNotLoadCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your cards'**
  String get couldNotLoadCardsTitle;

  /// No description provided for @couldNotLoadCardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get couldNotLoadCardsMessage;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noCardsToPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'No cards to practice yet'**
  String get noCardsToPracticeTitle;

  /// No description provided for @noCardsToPracticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Save words to a folder and they’ll show up here as flashcards.'**
  String get noCardsToPracticeMessage;

  /// No description provided for @openVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Open vocabulary'**
  String get openVocabulary;

  /// No description provided for @sessionSummary.
  ///
  /// In en, this message translates to:
  /// **'Session summary'**
  String get sessionSummary;

  /// No description provided for @exitSession.
  ///
  /// In en, this message translates to:
  /// **'Exit session'**
  String get exitSession;

  /// No description provided for @revealed.
  ///
  /// In en, this message translates to:
  /// **'REVEALED'**
  String get revealed;

  /// No description provided for @definition.
  ///
  /// In en, this message translates to:
  /// **'DEFINITION'**
  String get definition;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'MEANING'**
  String get meaning;

  /// No description provided for @noDefinitionRecorded.
  ///
  /// In en, this message translates to:
  /// **'No definition recorded'**
  String get noDefinitionRecorded;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'OTHER'**
  String get other;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE'**
  String get example;

  /// No description provided for @vocabulary.
  ///
  /// In en, this message translates to:
  /// **'VOCABULARY'**
  String get vocabulary;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @againUpper.
  ///
  /// In en, this message translates to:
  /// **'AGAIN'**
  String get againUpper;

  /// No description provided for @gotItUpper.
  ///
  /// In en, this message translates to:
  /// **'GOT IT'**
  String get gotItUpper;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cardProgress.
  ///
  /// In en, this message translates to:
  /// **'Card {current} of {total}'**
  String cardProgress(int current, int total);

  /// No description provided for @strongSession.
  ///
  /// In en, this message translates to:
  /// **'Strong session'**
  String get strongSession;

  /// No description provided for @cardsInTime.
  ///
  /// In en, this message translates to:
  /// **'{cardsCount, plural, =1{1 card} other{{cardsCount} cards}} in {time}'**
  String cardsInTime(int cardsCount, String time);

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @toReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get toReview;

  /// No description provided for @trickyTerms.
  ///
  /// In en, this message translates to:
  /// **'Tricky terms'**
  String get trickyTerms;

  /// No description provided for @accuracySemantics.
  ///
  /// In en, this message translates to:
  /// **'Accuracy {accuracy} percent'**
  String accuracySemantics(int accuracy);

  /// No description provided for @accuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'accuracy'**
  String get accuracyLabel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @reviewTrickyTerms.
  ///
  /// In en, this message translates to:
  /// **'Review {count} tricky {count, plural, =1{term} other{terms}}'**
  String reviewTrickyTerms(int count);

  /// No description provided for @pronounceWord.
  ///
  /// In en, this message translates to:
  /// **'Pronounce word'**
  String get pronounceWord;

  /// No description provided for @aiTranslator.
  ///
  /// In en, this message translates to:
  /// **'AI Translator'**
  String get aiTranslator;

  /// No description provided for @emptyHintSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a word or phrase to translate with AI.'**
  String get emptyHintSubtitle;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'SUGGESTIONS'**
  String get suggestions;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter word or phrase…'**
  String get inputHint;

  /// No description provided for @clearInput.
  ///
  /// In en, this message translates to:
  /// **'Clear input'**
  String get clearInput;

  /// No description provided for @swapLanguages.
  ///
  /// In en, this message translates to:
  /// **'Swap languages'**
  String get swapLanguages;

  /// No description provided for @translationCopied.
  ///
  /// In en, this message translates to:
  /// **'Translation copied to clipboard'**
  String get translationCopied;

  /// No description provided for @synthesizingSpeech.
  ///
  /// In en, this message translates to:
  /// **'Synthesizing speech for \"{word}\"...'**
  String synthesizingSpeech(String word);

  /// No description provided for @failedToGenerateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate speech.'**
  String get failedToGenerateSpeech;

  /// No description provided for @errorPlayingAudio.
  ///
  /// In en, this message translates to:
  /// **'Error playing audio: {error}'**
  String errorPlayingAudio(String error);

  /// No description provided for @pronounceTranslation.
  ///
  /// In en, this message translates to:
  /// **'Pronounce translation'**
  String get pronounceTranslation;

  /// No description provided for @copyTranslation.
  ///
  /// In en, this message translates to:
  /// **'Copy translation'**
  String get copyTranslation;

  /// No description provided for @meanings.
  ///
  /// In en, this message translates to:
  /// **'MEANINGS'**
  String get meanings;

  /// No description provided for @exampleSentence.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE SENTENCE'**
  String get exampleSentence;

  /// No description provided for @savingToVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Saving to vocabulary…'**
  String get savingToVocabulary;

  /// No description provided for @saveToVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Save to vocabulary'**
  String get saveToVocabulary;

  /// No description provided for @savedLocallyToFolder.
  ///
  /// In en, this message translates to:
  /// **'Saved locally to \"{folderName}\"'**
  String savedLocallyToFolder(String folderName);

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String failedToSave(String error);

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translating;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @activeAccount.
  ///
  /// In en, this message translates to:
  /// **'Active account'**
  String get activeAccount;

  /// No description provided for @deactivatedAccount.
  ///
  /// In en, this message translates to:
  /// **'Deactivated account'**
  String get deactivatedAccount;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profileCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get profileCurrentPasswordHint;

  /// No description provided for @profilePleaseEnterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get profilePleaseEnterCurrentPassword;

  /// No description provided for @profileUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get profileUpdatePassword;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get profilePasswordChanged;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpAndSupport;

  /// No description provided for @helpSupportMessage.
  ///
  /// In en, this message translates to:
  /// **'For assistance, contact support@smarttranslator.com or check the FAQ.'**
  String get helpSupportMessage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your privacy is important to us. All translations are securely processed.'**
  String get privacyPolicyMessage;

  /// No description provided for @faqAndContact.
  ///
  /// In en, this message translates to:
  /// **'FAQ and contact'**
  String get faqAndContact;

  /// No description provided for @termsAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get termsAndPrivacy;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get noNewNotifications;

  /// No description provided for @numberOfTerms.
  ///
  /// In en, this message translates to:
  /// **'Number of terms'**
  String get numberOfTerms;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutTitle;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ll need to sign in again to use Smart Translator.'**
  String get logOutMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account and its data will be permanently deleted. You will have 5 seconds to undo this after confirming.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account and all data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountUndoMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted in 5 seconds.'**
  String get deleteAccountUndoMessage;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @accountDeletionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Account deletion cancelled.'**
  String get accountDeletionCancelled;

  /// No description provided for @noTermsYet.
  ///
  /// In en, this message translates to:
  /// **'No terms yet'**
  String get noTermsYet;

  /// No description provided for @noTermsYetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a term here or save one from a translation.'**
  String get noTermsYetSubtitle;

  /// No description provided for @addTerm.
  ///
  /// In en, this message translates to:
  /// **'Add term'**
  String get addTerm;

  /// No description provided for @practiceFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice {folderName}'**
  String practiceFolderTitle(String folderName);

  /// No description provided for @termsReadyForReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 term ready for review} other{{count} terms ready for review}}'**
  String termsReadyForReview(int count);

  /// No description provided for @savedWordToFolder.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{word}\" to \"{folderName}\"'**
  String savedWordToFolder(String word, String folderName);

  /// No description provided for @couldNotSaveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Could not save to \"{folderName}\": {error}'**
  String couldNotSaveToFolder(String folderName, String error);

  /// No description provided for @deleteSyncedTermTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete synced term?'**
  String get deleteSyncedTermTitle;

  /// No description provided for @deleteSyncedTermMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{word}\" will be removed from the cloud. Its local copy will stay in your folders and can be synced again.'**
  String deleteSyncedTermMessage(String word);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @syncedVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Synced vocabulary'**
  String get syncedVocabulary;

  /// No description provided for @syncWithCloud.
  ///
  /// In en, this message translates to:
  /// **'Sync with cloud'**
  String get syncWithCloud;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noSyncedTerms.
  ///
  /// In en, this message translates to:
  /// **'No synced terms'**
  String get noSyncedTerms;

  /// No description provided for @noSyncedTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate words or phrases to save them to the cloud.'**
  String get noSyncedTermsSubtitle;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\".'**
  String noResultsSubtitle(String query);

  /// No description provided for @saveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Save to folder'**
  String get saveToFolder;

  /// No description provided for @wordCopied.
  ///
  /// In en, this message translates to:
  /// **'\"{word}\" copied to clipboard'**
  String wordCopied(String word);

  /// No description provided for @synthesizingSpeechGeneric.
  ///
  /// In en, this message translates to:
  /// **'Synthesizing speech...'**
  String get synthesizingSpeechGeneric;

  /// No description provided for @copyWord.
  ///
  /// In en, this message translates to:
  /// **'Copy word'**
  String get copyWord;

  /// No description provided for @definitionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 definition} other{{count} definitions}}'**
  String definitionCount(int count);

  /// No description provided for @exampleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 example} other{{count} examples}}'**
  String exampleCount(int count);

  /// No description provided for @definitions.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get definitions;

  /// No description provided for @noDefinitionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No definitions available for this word.'**
  String get noDefinitionsAvailable;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examples;

  /// No description provided for @noExamplesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No examples available for this word.'**
  String get noExamplesAvailable;

  /// No description provided for @pronounce.
  ///
  /// In en, this message translates to:
  /// **'Pronounce'**
  String get pronounce;

  /// No description provided for @pronounceExample.
  ///
  /// In en, this message translates to:
  /// **'Pronounce example'**
  String get pronounceExample;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @renameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get renameFolder;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get deleteFolderTitle;

  /// No description provided for @deleteFolderMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{folderName}\" will be deleted. Terms that also belong to other folders are kept.'**
  String deleteFolderMessage(String folderName);

  /// No description provided for @noFoldersYetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a folder to organize your vocabulary.'**
  String get noFoldersYetSubtitle;

  /// No description provided for @createFolder.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get createFolder;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @yourVocabularyFolders.
  ///
  /// In en, this message translates to:
  /// **'Your vocabulary folders'**
  String get yourVocabularyFolders;

  /// No description provided for @yourVocabularyFoldersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create folders to organize your words.'**
  String get yourVocabularyFoldersSubtitle;

  /// No description provided for @loadFolders.
  ///
  /// In en, this message translates to:
  /// **'Load folders'**
  String get loadFolders;

  /// No description provided for @addToFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to {folderName}'**
  String addToFolderTitle(String folderName);

  /// No description provided for @sourceLanguageTermLabel.
  ///
  /// In en, this message translates to:
  /// **'Source Language (Term)'**
  String get sourceLanguageTermLabel;

  /// No description provided for @removeDefinition.
  ///
  /// In en, this message translates to:
  /// **'Remove definition'**
  String get removeDefinition;

  /// No description provided for @addDefinition.
  ///
  /// In en, this message translates to:
  /// **'Add definition'**
  String get addDefinition;

  /// No description provided for @wordRequired.
  ///
  /// In en, this message translates to:
  /// **'Word *'**
  String get wordRequired;

  /// No description provided for @wordHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. sister'**
  String get wordHint;

  /// No description provided for @definitionLabel.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get definitionLabel;

  /// No description provided for @definitionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. A female sibling'**
  String get definitionHint;

  /// No description provided for @exampleSentenceField.
  ///
  /// In en, this message translates to:
  /// **'Example sentence'**
  String get exampleSentenceField;

  /// No description provided for @exampleTranslation.
  ///
  /// In en, this message translates to:
  /// **'Example translation'**
  String get exampleTranslation;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @folderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNameHint;

  /// No description provided for @createFolderToStoreWord.
  ///
  /// In en, this message translates to:
  /// **'Create a folder to store this word.'**
  String get createFolderToStoreWord;

  /// No description provided for @alreadySavedHere.
  ///
  /// In en, this message translates to:
  /// **'Already saved here'**
  String get alreadySavedHere;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @practiceDeck.
  ///
  /// In en, this message translates to:
  /// **'Practice Deck'**
  String get practiceDeck;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @syncedOnlineSuccess.
  ///
  /// In en, this message translates to:
  /// **'Synced \"{word}\" online successfully'**
  String syncedOnlineSuccess(String word);

  /// No description provided for @syncFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error} (Server might be waking up, please retry)'**
  String syncFailedRetry(String error);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @tapToSync.
  ///
  /// In en, this message translates to:
  /// **'Tap to sync'**
  String get tapToSync;

  /// No description provided for @syncStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync status: {status}'**
  String syncStatusLabel(String status);

  /// No description provided for @deleteLocally.
  ///
  /// In en, this message translates to:
  /// **'Delete locally'**
  String get deleteLocally;

  /// No description provided for @folderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String folderCount(int count);

  /// No description provided for @wordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String wordCount(int count);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Showing saved data.'**
  String get offlineMessage;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @wakingUp.
  ///
  /// In en, this message translates to:
  /// **'Waking up…'**
  String get wakingUp;

  /// No description provided for @wakeServer.
  ///
  /// In en, this message translates to:
  /// **'Wake server'**
  String get wakeServer;

  /// No description provided for @serverStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Server status: {status}'**
  String serverStatusLabel(String status);

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @kurdishSorani.
  ///
  /// In en, this message translates to:
  /// **'Kurdish Sorani'**
  String get kurdishSorani;

  /// No description provided for @kurdishKurmanji.
  ///
  /// In en, this message translates to:
  /// **'Kurdish Kurmanji'**
  String get kurdishKurmanji;

  /// No description provided for @kurdishBadini.
  ///
  /// In en, this message translates to:
  /// **'Kurdish Badini'**
  String get kurdishBadini;

  /// No description provided for @dutch.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get dutch;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnexpected;

  /// No description provided for @errorServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Server is waking up or unreachable. Please try again in a moment.'**
  String get errorServerUnreachable;

  /// No description provided for @errorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'Bad request. Please check your input.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired or unauthorized. Please log in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Access forbidden.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Resource not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict occurred. Resource already exists.'**
  String get errorConflict;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get errorTooManyRequests;

  /// No description provided for @errorGatewayTimeout.
  ///
  /// In en, this message translates to:
  /// **'Gateway timeout. Please try again later.'**
  String get errorGatewayTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network.'**
  String get errorNoConnection;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue exploring languages'**
  String get signInSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @pleaseEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail;

  /// No description provided for @validEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validEmailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @pleaseEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterYourPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up to get started with Smart Translator'**
  String get signUpSubtitle;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get pleaseEnterFullName;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get passwordLowercase;

  /// No description provided for @passwordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get passwordUppercase;

  /// No description provided for @passwordNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get passwordNumber;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get enterConfirmPassword;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @accountCreatedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Please sign in.'**
  String get accountCreatedSignIn;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmail;

  /// No description provided for @verificationCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a {count}-digit verification code to\n{email}'**
  String verificationCodeSent(int count, String email);

  /// No description provided for @pleaseEnterAllCodeDigits.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 6 digits'**
  String get pleaseEnterAllCodeDigits;

  /// No description provided for @accountVerifiedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Account created and verified successfully! Please sign in.'**
  String get accountVerifiedSignIn;

  /// No description provided for @verificationCodeResent.
  ///
  /// In en, this message translates to:
  /// **'Verification code resent to your email!'**
  String get verificationCodeResent;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyCode;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didntReceiveCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendInSeconds(int seconds);

  /// No description provided for @loadingUsername.
  ///
  /// In en, this message translates to:
  /// **'Loading username'**
  String get loadingUsername;

  /// No description provided for @mistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get mistake;

  /// No description provided for @timeMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String timeMinutesSeconds(int minutes, int seconds);

  /// No description provided for @timeSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String timeSeconds(int seconds);

  /// No description provided for @clipboardMeanings.
  ///
  /// In en, this message translates to:
  /// **'Meanings: {meanings}'**
  String clipboardMeanings(String meanings);

  /// No description provided for @clipboardExample.
  ///
  /// In en, this message translates to:
  /// **'Example: {example}'**
  String clipboardExample(String example);

  /// No description provided for @clipboardTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation: {translation}'**
  String clipboardTranslation(String translation);

  /// No description provided for @failedToCreateFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to create folder: {error}'**
  String failedToCreateFolder(String error);

  /// No description provided for @failedToRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to rename folder: {error}'**
  String failedToRenameFolder(String error);

  /// No description provided for @failedToDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete folder: {error}'**
  String failedToDeleteFolder(String error);

  /// No description provided for @failedToSaveTermToFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to save term to folder: {error}'**
  String failedToSaveTermToFolder(String error);

  /// No description provided for @failedToRemoveTerm.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove term: {error}'**
  String failedToRemoveTerm(String error);

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile.'**
  String get failedToUpdateProfile;

  /// No description provided for @cloudDeletedLocalStatusUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Deleted the cloud copy, but could not update the local sync status: {error}'**
  String cloudDeletedLocalStatusUpdateFailed(String error);

  /// No description provided for @homeTodayWord.
  ///
  /// In en, this message translates to:
  /// **'Today’s word'**
  String get homeTodayWord;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate what people mean, not what they say.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeTryIdiom.
  ///
  /// In en, this message translates to:
  /// **'Try “{phrase}”'**
  String homeTryIdiom(String phrase);

  /// No description provided for @homeWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Words saved'**
  String get homeWordsLabel;

  /// No description provided for @homeTranslateTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meanings, not word swaps'**
  String get homeTranslateTileSubtitle;

  /// No description provided for @homeFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get homeFlashcards;

  /// No description provided for @homePhrasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Phrases that aren’t what they sound like'**
  String get homePhrasesTitle;

  /// No description provided for @homePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your words are ready'**
  String get homePracticeTitle;

  /// No description provided for @homePracticeBody.
  ///
  /// In en, this message translates to:
  /// **'Flip through what you’ve saved and mark the tricky ones.'**
  String get homePracticeBody;

  /// No description provided for @homePracticeCta.
  ///
  /// In en, this message translates to:
  /// **'Practice {count, plural, =1{1 word} other{{count} words}}'**
  String homePracticeCta(int count);

  /// No description provided for @homeFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get homeFaqTitle;

  /// No description provided for @homeFaq1Q.
  ///
  /// In en, this message translates to:
  /// **'Why isn’t the translation literal?'**
  String get homeFaq1Q;

  /// No description provided for @homeFaq1A.
  ///
  /// In en, this message translates to:
  /// **'Smart Translator asks AI for the meaning behind a phrase, so “fat cat” comes back as a rich, powerful person instead of a word-for-word swap.'**
  String get homeFaq1A;

  /// No description provided for @homeFaq2Q.
  ///
  /// In en, this message translates to:
  /// **'Does it work offline?'**
  String get homeFaq2Q;

  /// No description provided for @homeFaq2A.
  ///
  /// In en, this message translates to:
  /// **'Saved words, folders and practice work offline. Translating, pronouncing and syncing need a connection.'**
  String get homeFaq2A;

  /// No description provided for @homeFaq3Q.
  ///
  /// In en, this message translates to:
  /// **'Why does the server say “Waking up”?'**
  String get homeFaq3Q;

  /// No description provided for @homeFaq3A.
  ///
  /// In en, this message translates to:
  /// **'The server sleeps when it hasn’t been used for a while. The first request can take about a minute. Tap the status pill to wake it.'**
  String get homeFaq3A;

  /// No description provided for @homeFaq4Q.
  ///
  /// In en, this message translates to:
  /// **'What does “Synced” mean?'**
  String get homeFaq4Q;

  /// No description provided for @homeFaq4A.
  ///
  /// In en, this message translates to:
  /// **'Synced words are also saved to your account in the cloud. Words marked “Tap to sync” are only on this device.'**
  String get homeFaq4A;

  /// No description provided for @homeFaq5Q.
  ///
  /// In en, this message translates to:
  /// **'Is my data private?'**
  String get homeFaq5Q;

  /// No description provided for @homeFaq5A.
  ///
  /// In en, this message translates to:
  /// **'Your words stay on this device until you sync them. Sign-in tokens are kept in secure storage, and logging out clears local data.'**
  String get homeFaq5A;

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get activeDays;

  /// No description provided for @activeDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total} active days'**
  String activeDaysCount(int current, int total);

  /// No description provided for @practiced.
  ///
  /// In en, this message translates to:
  /// **'Practiced'**
  String get practiced;

  /// No description provided for @syncedTermExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Term already exists'**
  String get syncedTermExistsTitle;

  /// No description provided for @syncedTermExistsMessage.
  ///
  /// In en, this message translates to:
  /// **'This term already exists. Do you want to replace it?'**
  String get syncedTermExistsMessage;

  /// No description provided for @keepLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get keepLocalOnly;

  /// No description provided for @updateSyncedTerm.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get updateSyncedTerm;

  /// No description provided for @syncedTermUpdated.
  ///
  /// In en, this message translates to:
  /// **'The synced term was updated.'**
  String get syncedTermUpdated;

  /// No description provided for @practiceFailedToPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Failed to play audio'**
  String get practiceFailedToPlayAudio;

  /// No description provided for @practiceCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load flashcards'**
  String get practiceCouldNotLoad;

  /// No description provided for @practiceRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get practiceRetry;

  /// No description provided for @practiceWordAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {word}'**
  String practiceWordAdded(String word);

  /// No description provided for @practiceDeckIncomplete.
  ///
  /// In en, this message translates to:
  /// **'DECK INCOMPLETE'**
  String get practiceDeckIncomplete;

  /// No description provided for @practiceNotEnoughTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough terms yet'**
  String get practiceNotEnoughTermsTitle;

  /// No description provided for @practiceNotEnoughTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Save at least {requiredCount} terms to practice flashcards. You currently have '**
  String practiceNotEnoughTermsPrefix(int requiredCount);

  /// No description provided for @practiceNotEnoughTermsSaved.
  ///
  /// In en, this message translates to:
  /// **'{savedCount} saved'**
  String practiceNotEnoughTermsSaved(int savedCount);

  /// No description provided for @practiceReadinessMilestone.
  ///
  /// In en, this message translates to:
  /// **'Readiness Milestone'**
  String get practiceReadinessMilestone;

  /// No description provided for @practiceTermsSavedProgress.
  ///
  /// In en, this message translates to:
  /// **'{savedCount} / {requiredCount} TERMS SAVED'**
  String practiceTermsSavedProgress(int savedCount, int requiredCount);

  /// No description provided for @practiceMoreToUnlock.
  ///
  /// In en, this message translates to:
  /// **'{remaining} more to unlock practice mode'**
  String practiceMoreToUnlock(int remaining);

  /// No description provided for @practiceTranslateWord.
  ///
  /// In en, this message translates to:
  /// **'Translate a Word'**
  String get practiceTranslateWord;

  /// No description provided for @practiceBrowseVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Browse Vocabulary Library'**
  String get practiceBrowseVocabulary;

  /// No description provided for @practiceQuickAddRecommended.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD RECOMMENDED'**
  String get practiceQuickAddRecommended;

  /// No description provided for @practiceProTipLabel.
  ///
  /// In en, this message translates to:
  /// **'PRO TIP'**
  String get practiceProTipLabel;

  /// No description provided for @practiceProTipBody.
  ///
  /// In en, this message translates to:
  /// **'Save terms instantly while translating, or import premade packs directly from your word lists to start spaced repetition!'**
  String get practiceProTipBody;

  /// No description provided for @practiceEndSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'End this session?'**
  String get practiceEndSessionTitle;

  /// No description provided for @practiceEndSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this session won’t be saved.'**
  String get practiceEndSessionMessage;

  /// No description provided for @practiceKeepPracticing.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get practiceKeepPracticing;

  /// No description provided for @practiceEndSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get practiceEndSession;

  /// No description provided for @practiceVocabularyDrill.
  ///
  /// In en, this message translates to:
  /// **'VOCABULARY DRILL'**
  String get practiceVocabularyDrill;

  /// No description provided for @practiceAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get practiceAgain;

  /// No description provided for @practiceAgainUpper.
  ///
  /// In en, this message translates to:
  /// **'AGAIN'**
  String get practiceAgainUpper;

  /// No description provided for @practiceGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get practiceGotIt;

  /// No description provided for @practiceGotItUpper.
  ///
  /// In en, this message translates to:
  /// **'GOT IT'**
  String get practiceGotItUpper;

  /// No description provided for @practiceIntervalOneMin.
  ///
  /// In en, this message translates to:
  /// **'+1 min'**
  String get practiceIntervalOneMin;

  /// No description provided for @practiceIntervalThreeDays.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get practiceIntervalThreeDays;

  /// No description provided for @practiceTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to flip definition'**
  String get practiceTapToFlip;

  /// No description provided for @practiceRevealed.
  ///
  /// In en, this message translates to:
  /// **'REVEALED'**
  String get practiceRevealed;

  /// No description provided for @practiceTapToFlipBack.
  ///
  /// In en, this message translates to:
  /// **'Tap card to flip back'**
  String get practiceTapToFlipBack;

  /// No description provided for @practiceExampleInContext.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE IN CONTEXT'**
  String get practiceExampleInContext;

  /// No description provided for @practiceHeadlineHigh.
  ///
  /// In en, this message translates to:
  /// **'Exemplary Focus!'**
  String get practiceHeadlineHigh;

  /// No description provided for @practiceHeadlineMid.
  ///
  /// In en, this message translates to:
  /// **'Solid Progress!'**
  String get practiceHeadlineMid;

  /// No description provided for @practiceHeadlineLow.
  ///
  /// In en, this message translates to:
  /// **'Keep Going!'**
  String get practiceHeadlineLow;

  /// No description provided for @practiceSessionAccomplished.
  ///
  /// In en, this message translates to:
  /// **'SESSION ACCOMPLISHED'**
  String get practiceSessionAccomplished;

  /// No description provided for @practiceAccuracy.
  ///
  /// In en, this message translates to:
  /// **'ACCURACY'**
  String get practiceAccuracy;

  /// No description provided for @practiceStreakExtended.
  ///
  /// In en, this message translates to:
  /// **'Streak Extended!'**
  String get practiceStreakExtended;

  /// No description provided for @practiceStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days} consecutive days learned'**
  String practiceStreakDays(int days);

  /// No description provided for @practiceToReview.
  ///
  /// In en, this message translates to:
  /// **'To Review'**
  String get practiceToReview;

  /// No description provided for @practiceReviewing.
  ///
  /// In en, this message translates to:
  /// **'REVIEWING'**
  String get practiceReviewing;

  /// No description provided for @practiceTermsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Term} other{{count} Terms}}'**
  String practiceTermsCount(int count);

  /// No description provided for @practiceDuration.
  ///
  /// In en, this message translates to:
  /// **'DURATION'**
  String get practiceDuration;

  /// No description provided for @practiceXpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP EARNED'**
  String get practiceXpEarned;

  /// No description provided for @practiceXpValue.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String practiceXpValue(int xp);

  /// No description provided for @practiceTrickyTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'TRICKY TERMS IN THIS SET'**
  String get practiceTrickyTermsTitle;

  /// No description provided for @practiceItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String practiceItemsCount(int count);

  /// No description provided for @practiceReviewMistakes.
  ///
  /// In en, this message translates to:
  /// **'Review Mistakes'**
  String get practiceReviewMistakes;

  /// No description provided for @practiceMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get practiceMissed;

  /// No description provided for @practiceSlowTag.
  ///
  /// In en, this message translates to:
  /// **'Slow ({seconds}s)'**
  String practiceSlowTag(String seconds);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @sortOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original Format'**
  String get sortOriginal;

  /// No description provided for @sortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical (A-Z)'**
  String get sortAlphabetical;

  /// No description provided for @sortReverseAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical (Z-A)'**
  String get sortReverseAlphabetical;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get sortOldest;

  /// No description provided for @displayFormat.
  ///
  /// In en, this message translates to:
  /// **'Display Format'**
  String get displayFormat;

  /// No description provided for @originalFormat.
  ///
  /// In en, this message translates to:
  /// **'Original Format'**
  String get originalFormat;

  /// No description provided for @compactFormat.
  ///
  /// In en, this message translates to:
  /// **'Compact Format'**
  String get compactFormat;

  /// No description provided for @sortAndFormat.
  ///
  /// In en, this message translates to:
  /// **'Sort & Format'**
  String get sortAndFormat;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue exploring languages'**
  String get authSignInSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEmailHint;

  /// No description provided for @authPleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authPleaseEnterEmail;

  /// No description provided for @authPleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get authPleaseEnterValidEmail;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authPleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPleaseEnterPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccountPrompt;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up to get started with Smart Translator'**
  String get authRegisterSubtitle;

  /// No description provided for @authPleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get authPleaseEnterFullName;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get authFullNameHint;

  /// No description provided for @authCreatePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get authCreatePasswordHint;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authPleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get authPleaseConfirmPassword;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authAccountCreatedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Please sign in.'**
  String get authAccountCreatedSignIn;

  /// No description provided for @authAlreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccountPrompt;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we will send you a 6-digit reset code'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a 6-digit reset code has been sent.'**
  String get authResetCodeSent;

  /// No description provided for @authSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get authSendResetCode;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your email and choose a new password'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authPleaseEnterResetCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit reset code'**
  String get authPleaseEnterResetCode;

  /// No description provided for @authResetCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset Code'**
  String get authResetCodeLabel;

  /// No description provided for @authResetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authResetCodeHint;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPasswordLabel;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get authNewPasswordHint;

  /// No description provided for @authPleaseEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get authPleaseEnterNewPassword;

  /// No description provided for @authConfirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get authConfirmNewPasswordLabel;

  /// No description provided for @authConfirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get authConfirmNewPasswordHint;

  /// No description provided for @authPleaseConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get authPleaseConfirmNewPassword;

  /// No description provided for @authPasswordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully! Please sign in.'**
  String get authPasswordResetSuccess;

  /// No description provided for @authResendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Reset Code'**
  String get authResendResetCode;

  /// No description provided for @authResendCodeCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authResendCodeCountdown(int seconds);

  /// No description provided for @authCreatePasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please create a password'**
  String get authCreatePasswordEmpty;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long'**
  String get authPasswordMinLength;

  /// No description provided for @authPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get authPasswordUppercase;

  /// No description provided for @authPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get authPasswordLowercase;

  /// No description provided for @authPasswordDigit.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one digit'**
  String get authPasswordDigit;

  /// No description provided for @authPasswordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get authPasswordSpecial;

  /// No description provided for @authPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long (max 72 bytes)'**
  String get authPasswordTooLong;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authAccountLinkRequired.
  ///
  /// In en, this message translates to:
  /// **'This email already belongs to an account. Sign in with that account, then use Profile to link Google.'**
  String get authAccountLinkRequired;

  /// No description provided for @authSocialLinked.
  ///
  /// In en, this message translates to:
  /// **'Social account linked successfully.'**
  String get authSocialLinked;

  /// No description provided for @profileSocialAccounts.
  ///
  /// In en, this message translates to:
  /// **'Social accounts'**
  String get profileSocialAccounts;

  /// No description provided for @profileLinkGoogle.
  ///
  /// In en, this message translates to:
  /// **'Link Google'**
  String get profileLinkGoogle;

  /// No description provided for @profileLinkGoogleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Google to sign in to this account'**
  String get profileLinkGoogleSubtitle;

  /// No description provided for @profileGoogleLinked.
  ///
  /// In en, this message translates to:
  /// **'Google Linked'**
  String get profileGoogleLinked;

  /// No description provided for @profileGoogleLinkedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Google account is linked'**
  String get profileGoogleLinkedSubtitle;

  /// No description provided for @profileEmailLinked.
  ///
  /// In en, this message translates to:
  /// **'Email Verified'**
  String get profileEmailLinked;

  /// No description provided for @profileEmailLinkedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your email address is linked and verified'**
  String get profileEmailLinkedSubtitle;

  /// No description provided for @profileEmailUnverifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to verify your email address'**
  String get profileEmailUnverifiedSubtitle;

  /// No description provided for @profileLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get profileLinked;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;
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
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
