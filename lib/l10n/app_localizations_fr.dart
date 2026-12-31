// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Traducteur Intelligent';

  @override
  String get settings => 'Paramètres';

  @override
  String get preferences => 'Préférences';

  @override
  String get language => 'Langue';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get darkThemeSubtitle => 'Basculer entre clair et sombre';

  @override
  String get selectLanguage => 'Sélectionner la langue';

  @override
  String get english => 'Anglais';

  @override
  String get spanish => 'Espagnol';

  @override
  String get french => 'Français';

  @override
  String get german => 'Allemand';

  @override
  String get chinese => 'Chinois';

  @override
  String get arabic => 'Arabe';

  @override
  String get translateWithAi => 'Translate with AI';

  @override
  String get translateWithAiSubtitle =>
      'Get instant definitions and organize into folders.';

  @override
  String get start => 'Start';

  @override
  String get wordOfTheDay => 'WORD OF THE DAY';

  @override
  String get translate => 'Translate';

  @override
  String get folders => 'Folders';

  @override
  String get organize => 'Organize';

  @override
  String get synced => 'Synced';

  @override
  String get cloud => 'Cloud';

  @override
  String get recentWords => 'Recent Words';

  @override
  String get cloudSynced => 'Cloud Synced';

  @override
  String get viewAll => 'View all';

  @override
  String get noFoldersYet => 'No folders yet.';

  @override
  String termCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terms',
      one: '1 term',
    );
    return '$_temp0';
  }

  @override
  String latestCount(int count) {
    return '$count latest';
  }

  @override
  String get noSavedWordsYet => 'No saved words yet.';

  @override
  String get onboardingTitle1 => 'Instant Translation';

  @override
  String get onboardingDesc1 =>
      'Translate text, voice, and documents across multiple languages instantly and accurately.';

  @override
  String get onboardingTitle2 => 'Smart Vocabulary';

  @override
  String get onboardingDesc2 =>
      'Save words, create flashcards, and expand your vocabulary effectively with smart tools.';

  @override
  String get onboardingTitle3 => 'Learn & Connect';

  @override
  String get onboardingDesc3 =>
      'Communicate seamlessly anywhere in the world and master new languages with ease.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String get audioSynthesisUnavailable => 'Audio synthesis unavailable';

  @override
  String get failedToPlayAudio => 'Failed to play audio';

  @override
  String get quitSessionTitle => 'Quit this session?';

  @override
  String get quitSessionContent =>
      'Your progress in this session won’t be saved.';

  @override
  String get keepPracticing => 'Keep practicing';

  @override
  String get quitSessionAction => 'Quit session';

  @override
  String get practice => 'Practice';

  @override
  String get loadingCards => 'Loading cards';

  @override
  String get couldNotLoadCardsTitle => 'Couldn’t load your cards';

  @override
  String get couldNotLoadCardsMessage => 'Check your connection and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noCardsToPracticeTitle => 'No cards to practice yet';

  @override
  String get noCardsToPracticeMessage =>
      'Save words to a folder and they’ll show up here as flashcards.';

  @override
  String get openVocabulary => 'Open vocabulary';

  @override
  String get sessionSummary => 'Session summary';

  @override
  String get exitSession => 'Exit session';

  @override
  String get revealed => 'REVEALED';

  @override
  String get definition => 'DEFINITION';

  @override
  String get meaning => 'MEANING';

  @override
  String get noDefinitionRecorded => 'No definition recorded';

  @override
  String get other => 'OTHER';

  @override
  String get example => 'EXAMPLE';

  @override
  String get vocabulary => 'VOCABULARY';

  @override
  String get again => 'Again';

  @override
  String get gotIt => 'Got it';

  @override
  String get againUpper => 'AGAIN';

  @override
  String get gotItUpper => 'GOT IT';

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get close => 'Close';

  @override
  String cardProgress(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get strongSession => 'Strong session';

  @override
  String cardsInTime(int cardsCount, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      cardsCount,
      locale: localeName,
      other: '$cardsCount cards',
      one: '1 card',
    );
    return '$_temp0 in $time';
  }

  @override
  String get mastered => 'Mastered';

  @override
  String get toReview => 'To review';

  @override
  String get trickyTerms => 'Tricky terms';

  @override
  String accuracySemantics(int accuracy) {
    return 'Accuracy $accuracy percent';
  }

  @override
  String get accuracyLabel => 'accuracy';

  @override
  String get done => 'Done';

  @override
  String reviewTrickyTerms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'terms',
      one: 'term',
    );
    return 'Review $count tricky $_temp0';
  }

  @override
  String get pronounceWord => 'Pronounce word';

  @override
  String get aiTranslator => 'AI Translator';

  @override
  String get emptyHintSubtitle =>
      'Enter a word or phrase to translate with AI.';

  @override
  String get suggestions => 'SUGGESTIONS';

  @override
  String get inputHint => 'Enter word or phrase…';

  @override
  String get clearInput => 'Clear input';

  @override
  String get swapLanguages => 'Swap languages';

  @override
  String get translationCopied => 'Translation copied to clipboard';

  @override
  String synthesizingSpeech(String word) {
    return 'Synthesizing speech for \"$word\"...';
  }

  @override
  String get failedToGenerateSpeech => 'Failed to generate speech.';

  @override
  String errorPlayingAudio(String error) {
    return 'Error playing audio: $error';
  }

  @override
  String get pronounceTranslation => 'Pronounce translation';

  @override
  String get copyTranslation => 'Copy translation';

  @override
  String get meanings => 'MEANINGS';

  @override
  String get exampleSentence => 'EXAMPLE SENTENCE';

  @override
  String get savingToVocabulary => 'Saving to vocabulary…';

  @override
  String get saveToVocabulary => 'Save to vocabulary';

  @override
  String savedLocallyToFolder(String folderName) {
    return 'Saved locally to \"$folderName\"';
  }

  @override
  String failedToSave(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get translating => 'Translating…';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get fullName => 'Full name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get activeAccount => 'Active account';

  @override
  String get deactivatedAccount => 'Deactivated account';

  @override
  String get profile => 'Profile';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get profileChangePassword => 'Modifier le mot de passe';

  @override
  String get profileCurrentPassword => 'Mot de passe actuel';

  @override
  String get profileCurrentPasswordHint =>
      'Saisissez votre mot de passe actuel';

  @override
  String get profilePleaseEnterCurrentPassword =>
      'Veuillez saisir votre mot de passe actuel';

  @override
  String get profileUpdatePassword => 'Mettre à jour le mot de passe';

  @override
  String get profilePasswordChanged =>
      'Le mot de passe a été modifié avec succès.';

  @override
  String get helpAndSupport => 'Help & support';

  @override
  String get helpSupportMessage =>
      'For assistance, contact support@smarttranslator.com or check the FAQ.';

  @override
  String get ok => 'OK';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyMessage =>
      'Your privacy is important to us. All translations are securely processed.';

  @override
  String get faqAndContact => 'FAQ and contact';

  @override
  String get termsAndPrivacy => 'Terms and privacy';

  @override
  String get support => 'Support';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNewNotifications => 'No new notifications';

  @override
  String get numberOfTerms => 'Number of terms';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutTitle => 'Log out?';

  @override
  String get logOutMessage =>
      'You’ll need to sign in again to use Smart Translator.';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountTitle => 'Delete Account?';

  @override
  String get deleteAccountMessage =>
      'Your account and its data will be permanently deleted. You will have 5 seconds to undo this after confirming.';

  @override
  String get deleteAccountSubtitle => 'Permanently delete account and all data';

  @override
  String get deleteAccountUndoMessage =>
      'Your account will be deleted in 5 seconds.';

  @override
  String get undo => 'Undo';

  @override
  String get accountDeletionCancelled => 'Account deletion cancelled.';

  @override
  String get noTermsYet => 'No terms yet';

  @override
  String get noTermsYetSubtitle =>
      'Add a term here or save one from a translation.';

  @override
  String get addTerm => 'Add term';

  @override
  String practiceFolderTitle(String folderName) {
    return 'Practice $folderName';
  }

  @override
  String termsReadyForReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terms ready for review',
      one: '1 term ready for review',
    );
    return '$_temp0';
  }

  @override
  String savedWordToFolder(String word, String folderName) {
    return 'Saved \"$word\" to \"$folderName\"';
  }

  @override
  String couldNotSaveToFolder(String folderName, String error) {
    return 'Could not save to \"$folderName\": $error';
  }

  @override
  String get deleteSyncedTermTitle => 'Delete synced term?';

  @override
  String deleteSyncedTermMessage(String word) {
    return '\"$word\" will be removed from the cloud. Its local copy will stay in your folders and can be synced again.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get syncedVocabulary => 'Synced vocabulary';

  @override
  String get syncWithCloud => 'Sync with cloud';

  @override
  String get search => 'Search';

  @override
  String get clear => 'Clear';

  @override
  String get noSyncedTerms => 'No synced terms';

  @override
  String get noSyncedTermsSubtitle =>
      'Translate words or phrases to save them to the cloud.';

  @override
  String get refresh => 'Refresh';

  @override
  String get noResults => 'No results';

  @override
  String noResultsSubtitle(String query) {
    return 'Nothing matches \"$query\".';
  }

  @override
  String get saveToFolder => 'Save to folder';

  @override
  String wordCopied(String word) {
    return '\"$word\" copied to clipboard';
  }

  @override
  String get synthesizingSpeechGeneric => 'Synthesizing speech...';

  @override
  String get copyWord => 'Copy word';

  @override
  String definitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count definitions',
      one: '1 definition',
    );
    return '$_temp0';
  }

  @override
  String exampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count examples',
      one: '1 example',
    );
    return '$_temp0';
  }

  @override
  String get definitions => 'Definitions';

  @override
  String get noDefinitionsAvailable =>
      'No definitions available for this word.';

  @override
  String get examples => 'Examples';

  @override
  String get noExamplesAvailable => 'No examples available for this word.';

  @override
  String get pronounce => 'Pronounce';

  @override
  String get pronounceExample => 'Pronounce example';

  @override
  String get newFolder => 'New folder';

  @override
  String get create => 'Create';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get rename => 'Rename';

  @override
  String get deleteFolderTitle => 'Delete folder?';

  @override
  String deleteFolderMessage(String folderName) {
    return '\"$folderName\" will be deleted. Terms that also belong to other folders are kept.';
  }

  @override
  String get noFoldersYetSubtitle =>
      'Create a folder to organize your vocabulary.';

  @override
  String get createFolder => 'Create folder';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get error => 'Error';

  @override
  String get yourVocabularyFolders => 'Your vocabulary folders';

  @override
  String get yourVocabularyFoldersSubtitle =>
      'Create folders to organize your words.';

  @override
  String get loadFolders => 'Load folders';

  @override
  String addToFolderTitle(String folderName) {
    return 'Add to $folderName';
  }

  @override
  String get sourceLanguageTermLabel => 'Langue source (terme)';

  @override
  String get removeDefinition => 'Supprimer la définition';

  @override
  String get addDefinition => 'Ajouter une définition';

  @override
  String get wordRequired => 'Word *';

  @override
  String get wordHint => 'e.g. sister';

  @override
  String get definitionLabel => 'Definition';

  @override
  String get definitionHint => 'e.g. A female sibling';

  @override
  String get exampleSentenceField => 'Example sentence';

  @override
  String get exampleTranslation => 'Example translation';

  @override
  String get add => 'Add';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get createFolderToStoreWord => 'Create a folder to store this word.';

  @override
  String get alreadySavedHere => 'Already saved here';

  @override
  String get more => 'More';

  @override
  String get practiceDeck => 'Practice Deck';

  @override
  String get remove => 'Remove';

  @override
  String syncedOnlineSuccess(String word) {
    return 'Synced \"$word\" online successfully';
  }

  @override
  String syncFailedRetry(String error) {
    return 'Sync failed: $error (Server might be waking up, please retry)';
  }

  @override
  String get syncing => 'Syncing…';

  @override
  String get failed => 'Failed';

  @override
  String get tapToSync => 'Tap to sync';

  @override
  String syncStatusLabel(String status) {
    return 'Sync status: $status';
  }

  @override
  String get deleteLocally => 'Delete locally';

  @override
  String folderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String wordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get home => 'Home';

  @override
  String get account => 'Account';

  @override
  String get userFallback => 'User';

  @override
  String get offlineMessage => 'You’re offline. Showing saved data.';

  @override
  String get offline => 'Offline';

  @override
  String get online => 'Online';

  @override
  String get wakingUp => 'Waking up…';

  @override
  String get wakeServer => 'Wake server';

  @override
  String serverStatusLabel(String status) {
    return 'Server status: $status';
  }

  @override
  String get italian => 'Italian';

  @override
  String get russian => 'Russian';

  @override
  String get kurdishSorani => 'Kurdish Sorani';

  @override
  String get kurdishKurmanji => 'Kurdish Kurmanji';

  @override
  String get kurdishBadini => 'Kurdish Badini';

  @override
  String get dutch => 'Dutch';

  @override
  String get errorUnexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String get errorServerUnreachable =>
      'Server is waking up or unreachable. Please try again in a moment.';

  @override
  String get errorBadRequest => 'Bad request. Please check your input.';

  @override
  String get errorUnauthorized =>
      'Session expired or unauthorized. Please log in again.';

  @override
  String get errorForbidden => 'Access forbidden.';

  @override
  String get errorNotFound => 'Resource not found.';

  @override
  String get errorConflict => 'Conflict occurred. Resource already exists.';

  @override
  String get errorTooManyRequests =>
      'Too many requests. Please try again later.';

  @override
  String get errorGatewayTimeout => 'Gateway timeout. Please try again later.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String get errorNoConnection =>
      'No internet connection. Please check your network.';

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
  String get homeTodayWord => 'Today’s word';

  @override
  String get homeHeroSubtitle =>
      'Translate what people mean, not what they say.';

  @override
  String homeTryIdiom(String phrase) {
    return 'Try “$phrase”';
  }

  @override
  String get homeWordsLabel => 'Words saved';

  @override
  String get homeTranslateTileSubtitle => 'Meanings, not word swaps';

  @override
  String get homeFlashcards => 'Flashcards';

  @override
  String get homePhrasesTitle => 'Phrases that aren’t what they sound like';

  @override
  String get homePracticeTitle => 'Your words are ready';

  @override
  String get homePracticeBody =>
      'Flip through what you’ve saved and mark the tricky ones.';

  @override
  String homePracticeCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Practice $_temp0';
  }

  @override
  String get homeFaqTitle => 'Questions';

  @override
  String get homeFaq1Q => 'Why isn’t the translation literal?';

  @override
  String get homeFaq1A =>
      'Smart Translator asks AI for the meaning behind a phrase, so “fat cat” comes back as a rich, powerful person instead of a word-for-word swap.';

  @override
  String get homeFaq2Q => 'Does it work offline?';

  @override
  String get homeFaq2A =>
      'Saved words, folders and practice work offline. Translating, pronouncing and syncing need a connection.';

  @override
  String get homeFaq3Q => 'Why does the server say “Waking up”?';

  @override
  String get homeFaq3A =>
      'The server sleeps when it hasn’t been used for a while. The first request can take about a minute. Tap the status pill to wake it.';

  @override
  String get homeFaq4Q => 'What does “Synced” mean?';

  @override
  String get homeFaq4A =>
      'Synced words are also saved to your account in the cloud. Words marked “Tap to sync” are only on this device.';

  @override
  String get homeFaq5Q => 'Is my data private?';

  @override
  String get homeFaq5A =>
      'Your words stay on this device until you sync them. Sign-in tokens are kept in secure storage, and logging out clears local data.';

  @override
  String get activeDays => 'Active days';

  @override
  String activeDaysCount(int current, int total) {
    return '$current/$total active days';
  }

  @override
  String get practiced => 'Pratiqué';

  @override
  String get syncedTermExistsTitle => 'Le terme existe déjà';

  @override
  String get syncedTermExistsMessage =>
      'Ce terme existe déjà. Voulez-vous le remplacer ?';

  @override
  String get keepLocalOnly => 'Non';

  @override
  String get updateSyncedTerm => 'Oui';

  @override
  String get syncedTermUpdated => 'Le terme synchronisé a été mis à jour.';

  @override
  String get practiceFailedToPlayAudio => 'Failed to play audio';

  @override
  String get practiceCouldNotLoad => 'Could not load flashcards';

  @override
  String get practiceRetry => 'Retry';

  @override
  String practiceWordAdded(String word) {
    return 'Added $word';
  }

  @override
  String get practiceDeckIncomplete => 'DECK INCOMPLETE';

  @override
  String get practiceNotEnoughTermsTitle => 'Not enough terms yet';

  @override
  String practiceNotEnoughTermsPrefix(int requiredCount) {
    return 'Save at least $requiredCount terms to practice flashcards. You currently have ';
  }

  @override
  String practiceNotEnoughTermsSaved(int savedCount) {
    return '$savedCount saved';
  }

  @override
  String get practiceReadinessMilestone => 'Readiness Milestone';

  @override
  String practiceTermsSavedProgress(int savedCount, int requiredCount) {
    return '$savedCount / $requiredCount TERMS SAVED';
  }

  @override
  String practiceMoreToUnlock(int remaining) {
    return '$remaining more to unlock practice mode';
  }

  @override
  String get practiceTranslateWord => 'Translate a Word';

  @override
  String get practiceBrowseVocabulary => 'Browse Vocabulary Library';

  @override
  String get practiceQuickAddRecommended => 'QUICK ADD RECOMMENDED';

  @override
  String get practiceProTipLabel => 'PRO TIP';

  @override
  String get practiceProTipBody =>
      'Save terms instantly while translating, or import premade packs directly from your word lists to start spaced repetition!';

  @override
  String get practiceEndSessionTitle => 'End this session?';

  @override
  String get practiceEndSessionMessage =>
      'Your progress in this session won’t be saved.';

  @override
  String get practiceKeepPracticing => 'Keep practicing';

  @override
  String get practiceEndSession => 'End session';

  @override
  String get practiceVocabularyDrill => 'VOCABULARY DRILL';

  @override
  String get practiceAgain => 'Again';

  @override
  String get practiceAgainUpper => 'AGAIN';

  @override
  String get practiceGotIt => 'Got it';

  @override
  String get practiceGotItUpper => 'GOT IT';

  @override
  String get practiceIntervalOneMin => '+1 min';

  @override
  String get practiceIntervalThreeDays => '3 days';

  @override
  String get practiceTapToFlip => 'Tap anywhere to flip definition';

  @override
  String get practiceRevealed => 'REVEALED';

  @override
  String get practiceTapToFlipBack => 'Tap card to flip back';

  @override
  String get practiceExampleInContext => 'EXAMPLE IN CONTEXT';

  @override
  String get practiceHeadlineHigh => 'Exemplary Focus!';

  @override
  String get practiceHeadlineMid => 'Solid Progress!';

  @override
  String get practiceHeadlineLow => 'Keep Going!';

  @override
  String get practiceSessionAccomplished => 'SESSION ACCOMPLISHED';

  @override
  String get practiceAccuracy => 'ACCURACY';

  @override
  String get practiceStreakExtended => 'Streak Extended!';

  @override
  String practiceStreakDays(int days) {
    return '$days consecutive days learned';
  }

  @override
  String get practiceToReview => 'To Review';

  @override
  String get practiceReviewing => 'REVIEWING';

  @override
  String practiceTermsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Terms',
      one: '1 Term',
    );
    return '$_temp0';
  }

  @override
  String get practiceDuration => 'DURATION';

  @override
  String get practiceXpEarned => 'XP EARNED';

  @override
  String practiceXpValue(int xp) {
    return '+$xp XP';
  }

  @override
  String get practiceTrickyTermsTitle => 'TRICKY TERMS IN THIS SET';

  @override
  String practiceItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get practiceReviewMistakes => 'Review Mistakes';

  @override
  String get practiceMissed => 'Missed';

  @override
  String practiceSlowTag(String seconds) {
    return 'Slow (${seconds}s)';
  }

  @override
  String get filterAll => 'All';

  @override
  String get sort => 'Trier';

  @override
  String get sortBy => 'Trier par';

  @override
  String get sortOriginal => 'Format original';

  @override
  String get sortAlphabetical => 'Alphabétique (A-Z)';

  @override
  String get sortReverseAlphabetical => 'Alphabétique (Z-A)';

  @override
  String get sortNewest => 'Plus récents';

  @override
  String get sortOldest => 'Plus anciens';

  @override
  String get displayFormat => 'Format d\'affichage';

  @override
  String get originalFormat => 'Format original';

  @override
  String get compactFormat => 'Format compact';

  @override
  String get sortAndFormat => 'Trier et format';

  @override
  String get authWelcomeBack => 'Welcome Back!';

  @override
  String get authSignInSubtitle => 'Sign in to continue exploring languages';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailHint => 'Enter your email';

  @override
  String get authPleaseEnterEmail => 'Please enter your email';

  @override
  String get authPleaseEnterValidEmail => 'Please enter a valid email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authPleaseEnterPassword => 'Please enter your password';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authLogin => 'Login';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authRegister => 'Register';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authRegisterSubtitle =>
      'Sign up to get started with Smart Translator';

  @override
  String get authPleaseEnterFullName => 'Please enter your full name';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authFullNameHint => 'Enter your full name';

  @override
  String get authCreatePasswordHint => 'Create a password';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authConfirmPasswordHint => 'Confirm your password';

  @override
  String get authPleaseConfirmPassword => 'Please confirm your password';

  @override
  String get authPasswordsDoNotMatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get authAccountCreatedSignIn =>
      'Account created successfully! Please sign in.';

  @override
  String get authAlreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get authForgotPasswordTitle => 'Forgot Password';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your email address and we will send you a 6-digit reset code';

  @override
  String get authResetCodeSent =>
      'If an account exists for that email, a 6-digit reset code has been sent.';

  @override
  String get authSendResetCode => 'Send Reset Code';

  @override
  String get authResetPasswordTitle => 'Reset Password';

  @override
  String get authResetPasswordSubtitle =>
      'Enter the 6-digit code sent to your email and choose a new password';

  @override
  String get authPleaseEnterResetCode => 'Please enter the 6-digit reset code';

  @override
  String get authResetCodeLabel => 'Reset Code';

  @override
  String get authResetCodeHint => '6-digit code';

  @override
  String get authNewPasswordLabel => 'Nouveau mot de passe';

  @override
  String get authNewPasswordHint => 'Saisissez un nouveau mot de passe';

  @override
  String get authPleaseEnterNewPassword =>
      'Veuillez saisir un nouveau mot de passe';

  @override
  String get authConfirmNewPasswordLabel => 'Confirmer le nouveau mot de passe';

  @override
  String get authConfirmNewPasswordHint =>
      'Saisissez à nouveau le nouveau mot de passe';

  @override
  String get authPleaseConfirmNewPassword =>
      'Veuillez confirmer votre nouveau mot de passe';

  @override
  String get authPasswordResetSuccess =>
      'Password reset successfully! Please sign in.';

  @override
  String get authResendResetCode => 'Resend Reset Code';

  @override
  String authResendCodeCountdown(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get authCreatePasswordEmpty => 'Please create a password';

  @override
  String get authPasswordMinLength =>
      'Le mot de passe doit comporter au moins 8 caractères';

  @override
  String get authPasswordUppercase =>
      'Le mot de passe doit contenir au moins une majuscule';

  @override
  String get authPasswordLowercase =>
      'Le mot de passe doit contenir au moins une minuscule';

  @override
  String get authPasswordDigit =>
      'Le mot de passe doit contenir au moins un chiffre';

  @override
  String get authPasswordSpecial =>
      'Le mot de passe doit contenir au moins un caractère spécial';

  @override
  String get authPasswordTooLong =>
      'Le mot de passe est trop long (72 octets maximum)';

  @override
  String get authOr => 'or';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authAccountLinkRequired =>
      'This email already belongs to an account. Sign in with that account, then use Profile to link Google.';

  @override
  String get authSocialLinked => 'Social account linked successfully.';

  @override
  String get profileSocialAccounts => 'Social accounts';

  @override
  String get profileLinkGoogle => 'Link Google';

  @override
  String get profileLinkGoogleSubtitle =>
      'Use Google to sign in to this account';

  @override
  String get profileGoogleLinked => 'Google Linked';

  @override
  String get profileGoogleLinkedSubtitle => 'Your Google account is linked';

  @override
  String get profileEmailLinked => 'Email Verified';

  @override
  String get profileEmailLinkedSubtitle =>
      'Your email address is linked and verified';

  @override
  String get profileEmailUnverifiedSubtitle =>
      'Tap to verify your email address';

  @override
  String get profileLinked => 'Linked';

  @override
  String get profileVerified => 'Verified';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';
}
