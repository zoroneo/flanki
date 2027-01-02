// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navDecks => 'Decks';

  @override
  String get navBrowser => 'Browser';

  @override
  String get navGrammar => 'Grammar';

  @override
  String get navExams => 'Exams';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchDecks => 'Search decks...';

  @override
  String get studyNow => 'Study Now';

  @override
  String get customStudy => 'Custom Study';

  @override
  String get addNewDeck => 'Add New Deck';

  @override
  String get importApkg => 'Import .apkg';

  @override
  String get syncAnkiWeb => 'Sync AnkiWeb';

  @override
  String get sync => 'Sync';

  @override
  String get dueCards => 'Due';

  @override
  String dueCardsCount(int count) {
    return '$count Due';
  }

  @override
  String get newCards => 'New';

  @override
  String newCardsCount(int count) {
    return '$count New';
  }

  @override
  String navDecksWithCount(int count) {
    return 'Decks ($count)';
  }

  @override
  String browserCardsCount(int count) {
    return '($count)';
  }

  @override
  String get settingsRetentionRecommendation =>
      '85% - 90% recommended for optimal retention vs. review load';

  @override
  String storageBreakdownCards(int count, String size) {
    return '$count cards ($size)';
  }

  @override
  String storageBreakdownFiles(int count, String size) {
    return '$count files ($size)';
  }

  @override
  String get totalCards => 'Total Cards';

  @override
  String get noDecksFound =>
      'No decks found. Create one or import from AnkiWeb!';

  @override
  String get syncing => 'Syncing...';

  @override
  String get syncCompleted => 'Sync completed successfully';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get settingsTitle => 'Settings & Configuration';

  @override
  String get accountAndSync => 'ACCOUNT & SYNC';

  @override
  String get loginToSyncHint =>
      'Log in to sync cards and progress with the cloud.';

  @override
  String get readyToSync => 'Ready to sync';

  @override
  String syncedAt(String time) {
    return 'Synced at: $time';
  }

  @override
  String get logout => 'Log out';

  @override
  String get connectAnkiWeb => 'Connect AnkiWeb Account';

  @override
  String get connectAnkiWebSubtitle =>
      'Two-way sync for flashcards and learning progress with Anki servers.';

  @override
  String get appPreferences => 'APP PREFERENCES';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Choose app display language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageSystem => 'System';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Theme and visual customization';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get spacedRepetitionAlgorithm => 'SPACED REPETITION ENGINE';

  @override
  String get enableFsrs => 'Enable FSRS v5';

  @override
  String get fsrsSubtitle =>
      'Optimized retention algorithm based on Difficulty, Stability, and Retrievability.';

  @override
  String get aboutSection => 'ABOUT FLANKI';

  @override
  String get appVersion => 'App Version';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get searchLicensesPlaceholder => 'Search packages...';

  @override
  String thirdPartyLicenses(int count) {
    return 'Third-Party Packages ($count)';
  }

  @override
  String get noLicensesFound => 'No matching packages found';

  @override
  String get licenseCopied => 'License copied to clipboard';

  @override
  String get searchCardsPlaceholder => 'Search questions, answers, or tags...';

  @override
  String get filterAll => 'All';

  @override
  String get filterDue => 'Due';

  @override
  String get filterNew => 'New';

  @override
  String get filterFlagged => 'Flagged';

  @override
  String get filterSuspended => 'Suspended';

  @override
  String get noCardsFound => 'No cards found';

  @override
  String cardsCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get loadMoreCards => 'Load more cards';

  @override
  String get ratingAgain => 'Again';

  @override
  String get ratingHard => 'Hard';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingEasy => 'Easy';

  @override
  String get studyCompleteTitle => 'Great job! You finished';

  @override
  String studyCompleteDesc(int count) {
    return 'Completed $count cards in this session with FSRS algorithm.';
  }

  @override
  String get backToDecks => 'Back to decks';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLoginButton => 'Log in';

  @override
  String get authSuccess => 'Logged in successfully!';

  @override
  String get authFailed => 'Login failed. Please check your credentials.';

  @override
  String get statsTitle => 'Stats & Progress';

  @override
  String get retentionRate => 'RETENTION RATE';

  @override
  String get targetReached => 'Target reached';

  @override
  String targetSuffix(String rate) {
    return '/ $rate target';
  }

  @override
  String get reviewedToday => 'Reviewed today';

  @override
  String get reviewedDiff => 'Cards reviewed';

  @override
  String get studyTime => 'Study time';

  @override
  String get studyTimePerCard => '~15s per card';

  @override
  String get studyHistory => 'Study history';

  @override
  String streakDays(int days) {
    return '$days day streak';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get studyQuestion => 'QUESTION';

  @override
  String get studyAnswer => 'ANSWER';

  @override
  String get tapToFlip => 'Show Answer';

  @override
  String cardsRemaining(int count) {
    return 'Cards left: $count';
  }

  @override
  String get studyAgain => 'Study again';

  @override
  String get cardActionTitle => 'Card Options';

  @override
  String get flagSelector => 'Flag card';

  @override
  String get buryCard => 'Bury card';

  @override
  String get suspendCard => 'Suspend';

  @override
  String get editCardContent => 'Edit card content';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get cancel => 'Cancel';

  @override
  String get frontSide => 'Front';

  @override
  String get backSide => 'Back';

  @override
  String get addCardTitle => 'Add New Card';

  @override
  String get saveCard => 'Save card';

  @override
  String get noteType => 'NOTE TYPE';

  @override
  String get deckLabel => 'DECK';

  @override
  String get extraNotes => 'NOTES';

  @override
  String get tagsLabel => 'TAGS';

  @override
  String get addTagPlaceholder => 'Add tag (e.g. toeic, grammar)...';

  @override
  String get cramModeTitle => 'Custom Cram Study';

  @override
  String get cramModeDesc =>
      'Create an ad-hoc session filtered by tags or flags. Does not affect original FSRS schedules.';

  @override
  String get filterMode => 'Card filter';

  @override
  String get byTag => 'By Tag';

  @override
  String get flaggedCards => 'Flagged';

  @override
  String get reviewAhead => 'Review Ahead';

  @override
  String get cardLimit => 'Card limit';

  @override
  String get startCram => 'Start cram session';

  @override
  String get cramDeckCreated => 'Cram Deck Created';

  @override
  String cramDeckCreatedDesc(int count, String tag) {
    return 'Filtered $count cards for cram study (#$tag).';
  }

  @override
  String streakDaysBadge(int count) {
    return '$count Day Streak';
  }

  @override
  String targetRetentionBadge(String rate) {
    return 'Target $rate retention';
  }

  @override
  String get cramTagInputLabel => 'Tag to study';

  @override
  String cardsCountUnit(int count) {
    return '$count cards';
  }

  @override
  String get linkedBadge => 'Linked';

  @override
  String get syncBadge => 'Sync';

  @override
  String get syncError => 'Sync Error';

  @override
  String get importApkgSuccess => 'Import .apkg Successful';

  @override
  String importApkgSuccessDesc(int decks, int cards, int media) {
    return 'Imported $decks decks, $cards cards ($media media files).';
  }

  @override
  String get importApkgError => 'Import .apkg Error';

  @override
  String get undoSuccessTitle => 'Undone';

  @override
  String get undoSuccessDesc => 'Restored previous card rating.';

  @override
  String get addCard => 'Add Card';

  @override
  String get missingContent => 'Missing Content';

  @override
  String get missingContentDesc => 'Please enter question/front content.';

  @override
  String get cardCreatedSuccess => 'Card Created';

  @override
  String get cardCreatedSuccessDesc => 'Added card to deck.';

  @override
  String get basicNoteType => 'Basic';

  @override
  String get basicNoteSubtitle => 'Question / Answer';

  @override
  String get clozeNoteType => 'Cloze';

  @override
  String get clozeNoteSubtitle => 'Fill in the blank';

  @override
  String get reversedNoteType => 'Reversed';

  @override
  String get reversedNoteSubtitle => 'Two-way card';

  @override
  String get clozeTextLabel => 'TEXT';

  @override
  String get frontPlaceholder => 'Enter question, vocabulary or concept...';

  @override
  String get clozePlaceholder => 'The capital of France is ｛｛c1::Paris｝｝.';

  @override
  String get backPlaceholder => 'Enter explanation, examples...';

  @override
  String get authScreenTitle => 'AnkiWeb Account';

  @override
  String get authHeaderTitle => 'AnkiWeb Sync';

  @override
  String get authHeaderDesc =>
      'Log in to your AnkiWeb account to synchronize decks, FSRS schedules, and study progress across devices.';

  @override
  String get authSubmitting => 'Authenticating...';

  @override
  String get authMissingInfoTitle => 'Missing Credentials';

  @override
  String get authMissingInfoDesc =>
      'Please provide both AnkiWeb email and password.';

  @override
  String get authSuccessToastTitle => 'Login Successful';

  @override
  String authSuccessToastDesc(String email) {
    return 'Linked account $email with Flanki.';
  }

  @override
  String get authSecurityNote =>
      'Security: Flanki stores only your session HostKey securely on device, never your raw password.';

  @override
  String intervalMinutes(int count) {
    return '${count}m';
  }

  @override
  String intervalHours(int count) {
    return '${count}h';
  }

  @override
  String intervalDays(int count) {
    return '${count}d';
  }

  @override
  String intervalMonths(String count) {
    return '${count}mo';
  }

  @override
  String intervalYears(String count) {
    return '${count}y';
  }

  @override
  String deckPrefix(String deck) {
    return 'Deck: $deck';
  }

  @override
  String intervalBadge(int days) {
    return '${days}d interval';
  }

  @override
  String get newBadge => 'New';

  @override
  String studyMinutesUnit(int count) {
    return '${count}m';
  }

  @override
  String get targetNotReached => 'In progress';

  @override
  String targetRetentionRate(String rate) {
    return 'Target $rate';
  }

  @override
  String get algorithmLabel => 'Algorithm';

  @override
  String get ankiRustCore => 'Anki Rust Core';

  @override
  String get createDeckTitle => 'Create Deck';

  @override
  String get createDeckDesc => 'Create a new deck to organize your flashcards.';

  @override
  String get deckNameLabel => 'Deck name';

  @override
  String get deckNamePlaceholder => 'e.g. English::Vocabulary';

  @override
  String get deckDescLabel => 'Description (optional)';

  @override
  String get deckDescPlaceholder => 'Short description of this deck...';

  @override
  String get deckCreatedSuccess => 'Deck Created';

  @override
  String deckCreatedSuccessDesc(String name) {
    return 'Deck \"$name\" has been created.';
  }

  @override
  String get deckNameRequired => 'Please enter a deck name.';

  @override
  String get deckAlreadyExists => 'A deck with this name already exists.';

  @override
  String get deleteCard => 'Delete Card';

  @override
  String get deleteCardTitle => 'Delete Card';

  @override
  String get deleteCardConfirm =>
      'Are you sure you want to delete this card? This action cannot be undone.';

  @override
  String get undo => 'Undo';

  @override
  String get delete => 'Delete';

  @override
  String get sm2Subtitle => 'Traditional SM-2 algorithm';

  @override
  String get selectApkgOrZipPrompt => 'Please select an .apkg or .zip file';

  @override
  String subdecksCount(int count) {
    return '$count subdecks';
  }

  @override
  String get importedFromApkg => 'Imported from Anki .apkg package';

  @override
  String badgeDue(int count) {
    return '$count due';
  }

  @override
  String badgeNew(int count) {
    return '$count new';
  }

  @override
  String badgeTotalCards(int count) {
    return '$count cards';
  }

  @override
  String get createDeckAction => 'Create Deck';

  @override
  String get importApkgAction => 'Import Anki (.apkg)';

  @override
  String get cramAction => 'Cram Study';

  @override
  String get deckHierarchyTip =>
      'Tip: Use :: to create hierarchy (e.g. English::Unit 01)';

  @override
  String get typeAnswerPlaceholder => 'Type your answer...';

  @override
  String get correctAnswerLabel => 'Correct!';

  @override
  String get yourAnswerLabel => 'You typed: ';

  @override
  String get expectedAnswerLabel => 'Correct answer: ';

  @override
  String get answerLabel => 'Answer: ';

  @override
  String get stabilityLabel => 'Stability';

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get repsLabel => 'Reps';

  @override
  String get lapsesLabel => 'Lapses';

  @override
  String get newCardsPerDay => 'New cards per day';

  @override
  String get maxReviewsPerDay => 'Maximum reviews per day';

  @override
  String get noCardSelected => 'No card selected';

  @override
  String get unsuspendCard => 'Unsuspend';

  @override
  String get fsrsScheduleTitle => 'FSRS ALGORITHM & SCHEDULE';

  @override
  String get intervalLabel => 'Interval';

  @override
  String get repsAndLapsesLabel => 'Reps / Lapses';

  @override
  String get dartCoreEngine => 'Dart (Drift SQLite)';

  @override
  String get submitAnswer => 'Submit';

  @override
  String get showAnswer => 'Show Answer';

  @override
  String get hideAnswer => 'Hide Answer';

  @override
  String get clozeDeletion => 'Cloze Deletion';

  @override
  String get connected => 'Connected';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get syncConflictTitle => 'AnkiWeb Sync Conflict';

  @override
  String get syncConflictDesc =>
      'Both this device and AnkiWeb have new study progress or card changes since the last sync. The system cannot automatically merge two independent sessions.';

  @override
  String get previousSyncLabel => 'Previous sync:';

  @override
  String get ankiWebUpdateLabel => 'AnkiWeb update:';

  @override
  String get selectVersionToKeep =>
      'Please select which version of data you want to keep:';

  @override
  String get mergeCollectionsTitle => 'Smart Merge (Recommended)';

  @override
  String get mergeCollectionsDesc =>
      'Keep all study logs from both devices and retain the most recent progress for each card.';

  @override
  String get recommendedBadge => 'Recommended';

  @override
  String get uploadToCloudTitle => 'Upload to AnkiWeb (Overwrite Cloud)';

  @override
  String get uploadToCloudDesc =>
      'Keep all progress and review history on this device and overwrite AnkiWeb Cloud.';

  @override
  String get downloadFromCloudTitle =>
      'Download from AnkiWeb (Overwrite Device)';

  @override
  String get downloadFromCloudDesc =>
      'Download all data from AnkiWeb Cloud and replace the local data on this device.';

  @override
  String get unknownTime => 'Unknown';

  @override
  String get preparingUpload => 'Preparing to upload to AnkiWeb...';

  @override
  String get connectingToAnkiWeb => 'Connecting to AnkiWeb...';

  @override
  String get updateAvailable => 'Update Available';

  @override
  String get updateChangelog => 'Release Notes:';

  @override
  String get downloadingUpdate => 'Downloading update installer...';

  @override
  String get later => 'Later';

  @override
  String get openDownloadPage => 'Open Download Page';

  @override
  String get restartAndInstall => 'Restart & Update';

  @override
  String get downloadAndInstall => 'Download & Update';

  @override
  String get downloadInBackground => 'Download in background';

  @override
  String get cancelDownload => 'Cancel download';

  @override
  String get updateReadyTitle => 'Update ready to install';

  @override
  String updateReadySubtitle(String version) {
    return 'Version $version is downloaded and ready to install';
  }

  @override
  String get updateReadyAction => 'Install now';

  @override
  String updateBannerTitle(String version) {
    return 'A new update is available (v$version)';
  }

  @override
  String get updateBannerSubtitle => 'Click to view details and update';

  @override
  String get updateAction => 'Update';

  @override
  String get checkingForUpdates => 'Checking...';

  @override
  String newVersionBadge(String version) {
    return 'New v$version';
  }

  @override
  String get latestVersionStatus => 'Up to date';

  @override
  String get checkForUpdates => 'Check';

  @override
  String get cramDeckDefaultDesc =>
      'Cram study deck without affecting primary FSRS schedule.';

  @override
  String get importedDeckDefaultDesc => 'Imported from Anki package .apkg';

  @override
  String get authEmailPasswordEmpty => 'Email and password cannot be empty.';

  @override
  String get authInvalidCredentials => 'Incorrect AnkiWeb email or password.';

  @override
  String get authTooManyAttempts =>
      'Too many login attempts. Please try again in a few minutes.';

  @override
  String get authServerResponseInvalid =>
      'Invalid response from AnkiWeb server.';

  @override
  String authNetworkError(String error) {
    return 'Cannot connect to AnkiWeb server. Please check your network: $error';
  }

  @override
  String authUnknownError(String error) {
    return 'AnkiWeb connection error: $error';
  }

  @override
  String get syncConnecting => 'Connecting to AnkiWeb...';

  @override
  String get syncDownloadingCollection =>
      'Downloading collection data from AnkiWeb...';

  @override
  String get syncProcessingData => 'Processing cards & saving database...';

  @override
  String get syncCheckingMedia => 'Checking media files (images & audio)...';

  @override
  String syncDownloadingMediaProgress(int downloaded, int total) {
    return 'Downloading media ($downloaded/$total)...';
  }

  @override
  String get syncCompressingUpload =>
      'Compressing and preparing upload to AnkiWeb...';

  @override
  String get syncUploadingCloud => 'Uploading data to AnkiWeb Cloud...';

  @override
  String get syncUploadComplete => 'Upload complete!';

  @override
  String get syncSessionExpired =>
      'AnkiWeb session expired. Please log in again.';

  @override
  String get syncNoInternet => 'No internet connection.';

  @override
  String get syncConflictDetected =>
      'Conflict detected: Both AnkiWeb and this device have new study data.';

  @override
  String get trayOpenFlanki => 'Open Flanki';

  @override
  String get trayStudyNow => 'Study Now';

  @override
  String get trayExit => 'Quit Flanki';

  @override
  String get notificationDailyChannelName => 'Study Reminder';

  @override
  String get notificationDailyChannelDesc => 'Daily flashcard study reminders';

  @override
  String get notificationDailyTitle => 'Time to study with Flanki! 🦉';

  @override
  String notificationDailyBodyDue(int count) {
    return 'You have $count cards waiting for review today. Review now to remember longer!';
  }

  @override
  String get notificationDailyBodyGeneric =>
      'Spend 5 minutes a day with Flanki to keep your memory sharp!';

  @override
  String get notificationStreakChannelName => 'Streak Saver';

  @override
  String get notificationStreakChannelDesc =>
      'Urgent reminder before midnight to protect your study streak';

  @override
  String notificationStreakTitleActive(int count) {
    return 'Save your $count-day streak! 🔥';
  }

  @override
  String get notificationStreakTitleInactive => 'You haven\'t studied today! ⏳';

  @override
  String get notificationStreakBodyActive =>
      'Only a few hours left before midnight! Study for 3 minutes to keep your streak.';

  @override
  String get notificationStreakBodyInactive =>
      'Spend a few minutes before the day ends to start a new streak!';

  @override
  String get notificationTestTitle => 'Flanki: Test Notification 🚀';

  @override
  String get notificationTestBody => 'Notification system is working properly!';

  @override
  String get settingsStudyReminders => 'STUDY REMINDERS';

  @override
  String get settingsDailyReminder => 'Daily Study Reminder';

  @override
  String get settingsDailyReminderSubtitle =>
      'Get notified on time to build and keep your flashcard study habit';

  @override
  String get settingsReminderTime => 'Reminder Time';

  @override
  String get settingsStreakSaver => 'Streak Saver 🔥';

  @override
  String get settingsStreakSaverSubtitle =>
      'Urgent reminder before midnight if not yet studied. Automatically dismissed if studied today.';

  @override
  String get settingsMinimizeToTray => 'Minimize to System Tray';

  @override
  String get settingsMinimizeToTraySubtitle =>
      'Closing the window (X) minimizes Flanki to tray to keep background reminder timers active.';

  @override
  String get settingsLaunchAtStartup => 'Launch at System Startup';

  @override
  String get settingsLaunchAtStartupSubtitle =>
      'Automatically start Flanki in background when logging into your computer.';

  @override
  String syncSuccessWithMedia(int deckCount, int cardCount, String media) {
    return 'Successfully downloaded $deckCount decks, $cardCount cards$media from AnkiWeb.';
  }

  @override
  String syncMediaCountPart(int count) {
    return ' and $count media files';
  }

  @override
  String syncMediaSyncedSuccess(int count) {
    return 'Successfully synced $count media files from AnkiWeb.';
  }

  @override
  String get syncCollectionAndMediaUpToDate =>
      'Deck collection and media are already in sync with AnkiWeb Cloud.';

  @override
  String get syncFirstTime => 'First-time initial sync.';

  @override
  String get syncLocalChangesToPush =>
      'This device has new study progress ready to push to AnkiWeb.';

  @override
  String get syncRemoteChangesToPull =>
      'AnkiWeb has newer study progress from another device ready to pull.';

  @override
  String get syncAlreadyFullySynced =>
      'Data between this device and AnkiWeb is already fully synchronized.';

  @override
  String get syncUploadSuccess =>
      'Successfully uploaded all collection data & review history to AnkiWeb Cloud.';

  @override
  String get syncNoMediaChanges => 'No new media changes.';

  @override
  String get syncAllMediaUpToDate => 'All media files are up to date.';

  @override
  String syncMediaDownloadedSuccess(int count) {
    return 'Successfully downloaded $count media files from AnkiWeb.';
  }

  @override
  String syncServerError(int statusCode, String message) {
    return 'AnkiWeb server error ($statusCode): $message';
  }

  @override
  String syncCheckStatusServerError(int statusCode) {
    return 'Server status check error ($statusCode).';
  }

  @override
  String syncCheckError(String error) {
    return 'Sync check error: $error';
  }

  @override
  String syncUploadError(String error) {
    return 'AnkiWeb upload error: $error';
  }

  @override
  String syncMediaError(String error) {
    return 'AnkiWeb media sync error: $error';
  }

  @override
  String syncMediaBatchError(String range, int statusCode, String message) {
    return 'Media batch download error ($range): $statusCode $message';
  }

  @override
  String syncCollectionError(String error) {
    return 'AnkiWeb sync error: $error';
  }

  @override
  String cramDeckTitlePrefix(String name) {
    return '⚡ Cram: $name';
  }

  @override
  String cramDeckTitleWithTag(String name, String tag) {
    return '⚡ Cram: $name (#$tag)';
  }

  @override
  String get grammarAcademicTitle => 'Academic Grammar';

  @override
  String grammarClearGhostsButton(int count) {
    return 'Clear $count Ghost Errors';
  }

  @override
  String get grammarMetricTotalUnits => 'Total Units';

  @override
  String get grammarMetricCompletedExercises => 'Completed Exercises';

  @override
  String get grammarMetricDueGhosts => 'Due / Ghost';

  @override
  String get grammarSearchPlaceholder => 'Search units, tenses, structures...';

  @override
  String grammarFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String get grammarTheoryButton => 'Theory';

  @override
  String get grammarPracticeButton => 'Practice';

  @override
  String grammarMasteryPercentage(String percentage) {
    return '$percentage% Mastery';
  }

  @override
  String grammarCompletedProgress(int completed, int total) {
    return 'Completed: $completed / $total';
  }

  @override
  String grammarErrorLoadCatalog(String error) {
    return 'Failed to load grammar catalog: $error';
  }

  @override
  String get grammarTheoryScreenTitle => 'Unit Theory';

  @override
  String grammarPracticeCountButton(int count) {
    return 'Practice ($count Qs)';
  }

  @override
  String get grammarCoreConceptTitle => 'Core Native Mindset';

  @override
  String get grammarFormulasTitle => 'Syntax & Formulas';

  @override
  String get grammarCommonTrapsTitle => 'Classic Exam Traps';

  @override
  String get grammarExtraGuidesTitle => 'Advanced Deep Dive Guides';

  @override
  String get grammarUnitNotFound => 'Grammar unit not found.';

  @override
  String grammarErrorLoadUnit(String error) {
    return 'Failed to load unit: $error';
  }

  @override
  String get grammarPracticeScreenTitle => 'Grammar Practice';

  @override
  String get grammarGhostReviewScreenTitle => 'Ghost Review Challenge';

  @override
  String grammarQuestionCounter(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get grammarExitDialogTitle => 'Exit Practice Session?';

  @override
  String get grammarExitDialogContent =>
      'Your progress for completed questions has been saved into FSRS. Are you sure you want to exit now?';

  @override
  String get grammarContinueStudying => 'Keep Practicing';

  @override
  String get grammarExitConfirm => 'Exit';

  @override
  String get grammarPracticeSummaryTitle => 'Practice Session Summary';

  @override
  String get grammarGhostChallengeCompleted => 'Ghost Challenge Completed!';

  @override
  String get grammarPerfectScoreTitle => 'Brilliant! 100% Perfect!';

  @override
  String get grammarUnitSessionCompleted => 'Lesson Completed!';

  @override
  String get grammarGhostChallengeCompletedSubtitle =>
      'You reviewed all previously failed questions.';

  @override
  String get grammarUnitSessionCompletedSubtitle =>
      'FSRS v4.5 memory intervals have been updated in your brain.';

  @override
  String get grammarStatCorrectCount => 'Correct Answers';

  @override
  String get grammarStatAccuracy => 'Accuracy';

  @override
  String get grammarStatGhostsToFix => 'Ghosts to Fix';

  @override
  String grammarFixGhostsNow(int count) {
    return 'Fix Weaknesses Now ($count ghosts)';
  }

  @override
  String get grammarBackToCatalog => 'Back to Catalog';

  @override
  String get grammarRestartSession => 'Practice Again';

  @override
  String get grammarAnswerCorrect => 'Correct! Great job!';

  @override
  String get grammarAnswerIncorrect => 'Incorrect — Remember this trap!';

  @override
  String get grammarSectionTranslation => 'Sentence Translation';

  @override
  String get grammarSectionKeySignal => 'Key Recognition Signal';

  @override
  String get grammarSectionRule => 'Native Grammar Rule';

  @override
  String get grammarSectionWhyCorrect => 'Detailed Explanation';

  @override
  String get grammarSectionDistractors => 'Exam Distractor Breakdown';

  @override
  String get grammarSectionTranscript => 'Audio Transcript';

  @override
  String get grammarNextQuestion => 'Next Question';

  @override
  String get grammarViewResults => 'View Summary';

  @override
  String get grammarErrorIdInstruction =>
      'Find 1 grammatical error among [A], [B], [C], [D]';

  @override
  String get grammarClozeInstruction =>
      'Fill in the correct form of the word in the blank';

  @override
  String get grammarClozePlaceholder => 'Enter correct word/phrase...';

  @override
  String get grammarClozeSubmittedCorrect => 'Correct!';

  @override
  String get grammarClozeSubmittedIncorrect => 'Incorrect!';

  @override
  String grammarClozeYourAnswer(String answer) {
    return 'Your answer: \"$answer\"';
  }

  @override
  String get grammarClozeStandardAnswer => 'Standard answer: ';

  @override
  String get grammarClozeBlank => '(Blank)';

  @override
  String get grammarTypeChoice => 'MULTIPLE CHOICE';

  @override
  String get grammarTypeErrorId => 'FIND THE ERROR';

  @override
  String get grammarTypeCloze => 'FILL IN THE BLANK';

  @override
  String get grammarTypeListening => 'LISTENING';

  @override
  String get grammarLevelFoundation => 'Foundation';

  @override
  String get grammarLevelIntermediate => 'Intermediate';

  @override
  String get grammarLevelAdvanced => 'Advanced';

  @override
  String get grammarTabConcept => 'Concept';

  @override
  String get grammarTabFormulas => 'Formulas';

  @override
  String get grammarTabTraps => 'Traps';

  @override
  String get grammarTabGuides => 'Guides';

  @override
  String get audioPlay => 'Play audio';

  @override
  String get audioStop => 'Stop audio';

  @override
  String get privacyPolicyTagline =>
      'Local-First • Zero Tracking • Open Source';

  @override
  String get privacySection1Title => '1. Local-First Storage';

  @override
  String get privacySection1Content =>
      'All your decks, flashcards, study schedules, and review history are stored locally on your device via SQLite. Flanki does not transmit your personal flashcard content to any developer servers.';

  @override
  String get privacySection2Title => '2. Zero Tracking & No Ads';

  @override
  String get privacySection2Content =>
      'We do not integrate any third-party tracking frameworks, behavioral analytics SDKs (e.g., Google Analytics, Firebase, Sentry), or advertising networks. We do not sell or monetize your personal data.';

  @override
  String get privacySection3Title => '3. Optional AnkiWeb Sync';

  @override
  String get privacySection3Content =>
      'If you choose to log in and synchronize with AnkiWeb, your credentials and collection data are transmitted directly between your device and official AnkiWeb servers over encrypted HTTPS. Authentication tokens are saved in platform-native secure vaults (Android Keystore, iOS Keychain, Windows DPAPI). We never store or access your password.';

  @override
  String get privacySection4Title => '4. App Update Checks';

  @override
  String get privacySection4Content =>
      'Flanki periodically checks the public GitHub Releases API to notify you when a new version is available. No user-identifying information or device fingerprints are sent during update checks.';

  @override
  String get privacySection5Title => '5. Local Notifications';

  @override
  String get privacySection5Content =>
      'Daily study reminders and streak notifications are scheduled strictly on your local device. No remote push notification servers are used.';

  @override
  String get privacySection6Title => '6. Data Control & Deletion';

  @override
  String get privacySection6Content =>
      'You retain 100% control of your data. You can delete decks, clear app data, or uninstall the app at any time to instantly remove all stored content.';

  @override
  String get privacySection7Title => '7. Full Policy & Source Code';

  @override
  String get privacySection7Content =>
      'Flanki is an open-source project. You can inspect our complete source code and read our full legal Privacy Policy at: https://github.com/zoroneo/flanki';

  @override
  String get grammarTableOfContents => 'Table of Contents';

  @override
  String get grammarShortcutsTitle => 'Shortcuts & Guide';

  @override
  String get grammarShortcutSelectCheck => 'Select & check option';

  @override
  String get grammarShortcutNextQuestion => 'Next question';

  @override
  String get grammarPracticeTipTitle => 'Practice Tip';

  @override
  String get grammarTipChoice =>
      'Carefully read the sentence and look for keywords or tense markers before picking an option.';

  @override
  String get grammarTipErrorId =>
      'Identify the grammatically incorrect segment among underlined parts A, B, C, D.';

  @override
  String get grammarTipCloze =>
      'Fill in the blank with the appropriate word to make the sentence grammatically complete.';

  @override
  String grammarGhostsCount(int count) {
    return '$count Ghost';
  }

  @override
  String grammarUnitsCount(int count) {
    return '$count Units';
  }

  @override
  String grammarBadgeDue(int count) {
    return '$count Due';
  }

  @override
  String grammarOptionBadge(String letter) {
    return 'Option $letter';
  }

  @override
  String get updateDownloadFailed => 'Failed to download installer';

  @override
  String get desktopSubtitle => 'Desktop • Zinc';

  @override
  String get rslibLinked => 'rslib (Linked)';

  @override
  String get unknown => 'Unknown';

  @override
  String get flankiCloud => 'Flanki Cloud';

  @override
  String get cloudSyncSubtitle =>
      'Automatic real-time sync across devices with zero data loss';

  @override
  String get signInCloud => 'Sign In to Cloud';

  @override
  String get signUpCloud => 'Create Cloud Account';

  @override
  String get cloudNotConnected => 'Cloud Account Not Connected';

  @override
  String pendingChanges(int count) {
    return '$count changes pending';
  }

  @override
  String get authInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters.';

  @override
  String get authSuccessSubtitle =>
      'Account created and signed in successfully.';

  @override
  String get examBank => 'Exam Bank';

  @override
  String get wrongNotebook => 'Mistake Notebook';

  @override
  String get searchExamsPlaceholder => 'Search exams by title or level...';

  @override
  String get allFilter => 'All';

  @override
  String allCountFilter(int count) {
    return 'All ($count)';
  }

  @override
  String examDurationAndQuestions(int duration, int count) {
    return '$duration mins • $count questions';
  }

  @override
  String get downloadExam => 'Download';

  @override
  String get downloadingExam => 'Downloading...';

  @override
  String get takeExam => 'Start Exam';

  @override
  String get noExamsFoundTitle => 'No matching exams found';

  @override
  String get noExamsFoundDesc =>
      'Try changing your search terms or category filters.';

  @override
  String get backButton => 'Back';

  @override
  String get examNoQuestions => 'No questions found in this exam paper';

  @override
  String get submitExam => 'Submit';

  @override
  String get submitExamNow => 'Submit Now';

  @override
  String get continueExam => 'Continue';

  @override
  String get previousQuestion => 'Previous';

  @override
  String get nextQuestion => 'Next';

  @override
  String get questionListTitle => 'Question Overview';

  @override
  String get readingPassage => 'Reading Passage:';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String questionNumberPrefix(int number) {
    return 'Question $number';
  }

  @override
  String get confirmSubmitExamTitle => 'Confirm Exam Submission?';

  @override
  String confirmSubmitUnfinished(int count) {
    return 'You have $count unanswered question(s). Are you sure you want to submit now?';
  }

  @override
  String get confirmSubmitFinished =>
      'You have answered all questions. Submit for grading?';

  @override
  String get confirmExitExamTitle => 'Exit Exam?';

  @override
  String get confirmExitExamDesc =>
      'If you leave now, your current answers will not be saved.';

  @override
  String get stayInExam => 'Stay in Exam';

  @override
  String get exitExam => 'Exit';

  @override
  String get examResultTitle => 'Exam Result';

  @override
  String get examResultNotFound => 'Exam submission result not found';

  @override
  String get backToCatalog => 'Back to Catalog';

  @override
  String get examPassed => 'PASSED';

  @override
  String get examFailed => 'FAILED';

  @override
  String examScorePoints(int score) {
    return '$score Pts';
  }

  @override
  String get correctCountStat => 'Correct Answers';

  @override
  String get durationStat => 'Time Taken';

  @override
  String get passingScoreStat => 'Passing Score';

  @override
  String get retakeExam => 'Retake Exam';

  @override
  String get questionDetails => 'Question & Answer Details';

  @override
  String get correctBadge => 'Correct';

  @override
  String get incorrectBadge => 'Incorrect';

  @override
  String explanationPrefix(String exp) {
    return 'Explanation: $exp';
  }

  @override
  String examPrefixLabel(String examId) {
    return 'Exam: $examId';
  }

  @override
  String selectedAnswerPrefix(String answer) {
    return 'Selected: $answer';
  }

  @override
  String get reviewMistakeButton => 'Review';

  @override
  String get masteredMistakeButton => 'Mastered';

  @override
  String get noWrongQuestionsTitle => 'No mistakes recorded!';

  @override
  String get noWrongQuestionsDesc =>
      'Great job! You have zero recorded mistakes or all have been mastered.';

  @override
  String get ankiWebLegacy => 'AnkiWeb (Legacy)';

  @override
  String get unansweredPlaceholder => '(Unanswered)';

  @override
  String get examCategoryJlpt => 'JLPT';

  @override
  String get examCategoryToeic => 'TOEIC';

  @override
  String get examCategoryIelts => 'IELTS';

  @override
  String get examCategoryThptqg => 'National High School Exam';

  @override
  String get examCategoryGrammarTest => 'Grammar Mastery Test';

  @override
  String get examCategoryCustom => 'Custom Exam';

  @override
  String get wrongStatusNew => 'New Mistake';

  @override
  String get wrongStatusReviewing => 'Reviewing';

  @override
  String get wrongStatusMastered => 'Mastered';

  @override
  String get grammarDifficultyRecognition => 'Recognition';

  @override
  String get grammarDifficultyAnalysis => 'Analysis & Traps';

  @override
  String get grammarDifficultyProduction => 'Production';

  @override
  String get grammarCatTenses => 'Tenses & Aspects';

  @override
  String get grammarCatVoice => 'Passive Voice';

  @override
  String get grammarCatModals => 'Modal Verbs';

  @override
  String get grammarCatConditionals => 'Conditionals';

  @override
  String get grammarCatSubjunctive => 'Subjunctive Mood';

  @override
  String get grammarCatClauses => 'Relative Clauses';

  @override
  String get grammarCatInversion => 'Inversion';

  @override
  String get grammarCatVerbForms => 'Gerund & Infinitive';

  @override
  String get grammarCatConjunctions => 'Conjunctions';

  @override
  String get grammarCatSubjectVerbAgreement => 'Subject-Verb Agreement';

  @override
  String get grammarCatComparisons => 'Comparisons';

  @override
  String get grammarCatArticles => 'Articles';

  @override
  String get grammarCatDeterminers => 'Determiners';

  @override
  String get grammarCatPronouns => 'Pronouns';

  @override
  String get grammarCatPrepositions => 'Prepositions';

  @override
  String get grammarCatAdjectivesAdverbs => 'Adjectives & Adverbs';

  @override
  String get grammarCatNounClauses => 'Noun Clauses';

  @override
  String get grammarCatSentenceStructure => 'Sentence Structure';

  @override
  String get grammarCatCausativeVerbs => 'Causative Verbs';

  @override
  String get grammarCatPhrasalVerbs => 'Phrasal Verbs';

  @override
  String get grammarCatQuestions => 'Questions & Tag Questions';

  @override
  String get grammarCatEmphasis => 'Emphasis & Cleft Sentences';

  @override
  String get grammarCatParallelStructure => 'Parallelism';

  @override
  String get grammarCatParticiples => 'Participles';

  @override
  String get grammarCatWordFormation => 'Word Formation';

  @override
  String get grammarCatCollocations => 'Collocations';

  @override
  String get grammarCatCapstone => 'Capstone Exam Mastery';

  @override
  String get examNotFound => 'Exam paper not found or deleted.';

  @override
  String examLoadFailed(String error) {
    return 'Failed to load exam paper: $error';
  }

  @override
  String examSubmitFailed(String error) {
    return 'Failed to submit exam: $error';
  }

  @override
  String examDownloadFailed(String error) {
    return 'Failed to download exam paper: $error';
  }

  @override
  String wrongStatusUpdateFailed(String error) {
    return 'Failed to update question status: $error';
  }

  @override
  String get learningTools => 'Learning Tools';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get bookmarkQuestion => 'Save';

  @override
  String get bookmarkedQuestion => 'Saved';

  @override
  String get networkUnavailable => 'Network connection is unavailable.';

  @override
  String get authEmailPlaceholder => 'user@example.com';

  @override
  String get authPasswordDots => '••••••••';

  @override
  String get authUserAlreadyExists => 'User already registered';

  @override
  String get authEmailNotConfirmed => 'Email not confirmed';

  @override
  String get updateCheckFailed => 'Failed to check for updates';

  @override
  String get updateInstallFailed => 'Failed to download installer';

  @override
  String get importApkgInvalidFormat => 'Invalid APKG file format';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get authAppleInDevelopment => 'Feature in Progress';

  @override
  String get authAppleInDevelopmentDesc =>
      'Sign in with Apple is currently under development and will be available in a future update.';

  @override
  String get authWaitingBrowser => 'Waiting for authentication in browser...';

  @override
  String syncCycleLog(int pushed, int pulled, int media) {
    return 'Pushed: $pushed | Pulled: $pulled | Media: $media';
  }

  @override
  String grammarReadDetailedTheory(int count) {
    return 'Read detailed theory ($count sections)';
  }

  @override
  String get grammarQuickContrastTitle => 'Quick Contrast Matrix';

  @override
  String get grammarNatureLabel => 'Core Nature:';

  @override
  String get grammarContrastExampleLabel => 'Contrast Example:';

  @override
  String grammarExamplePrefix(String example) {
    return 'Example: \"$example\"';
  }

  @override
  String grammarNuancePrefix(String nuance) {
    return '→ Nuance: $nuance';
  }

  @override
  String get grammarPastStation => 'PAST';

  @override
  String get grammarNowStation => 'NOW';

  @override
  String get grammarFutureStation => 'FUTURE';

  @override
  String get grammarPresentSimple => 'Present Simple';

  @override
  String get grammarPresentContinuous => 'Present Continuous';

  @override
  String get grammarPresentSimpleNature => 'Static • Fixed • Permanent';

  @override
  String get grammarPresentContinuousNature =>
      'Dynamic • Temporary • In-progress';

  @override
  String get grammarPresentSimpleMeaning => 'Permanent residence / hometown';

  @override
  String get grammarPresentContinuousMeaning =>
      'Temporary stay / liable to change';

  @override
  String get grammarQuickCheckTitle => 'Quick Reaction Challenge';

  @override
  String get grammarQuickCheckPrompt =>
      '🎯 Scenario: You are on a 3-week business trip in Da Nang. Which sentence would you say to a new colleague?';

  @override
  String get grammarQuickCheckIncorrectFeedback =>
      'Incorrect! \"I live in Da Nang\" implies permanent residence. Because you are only on a 3-week business trip (temporary), use Present Continuous: \"I am living in Da Nang\".';

  @override
  String get grammarQuickCheckCorrectFeedback =>
      'Correct! Because a 3-week business trip is a short-term temporary situation, native speakers always use Present Continuous (\"am living\") instead of Present Simple.';

  @override
  String get grammarTenseLabTitle => 'Tense Lab: Live Experiment';

  @override
  String get grammarDragToShiftTime => 'Drag slider to shift time';

  @override
  String get grammarSimplePermanent => 'Simple (Permanent)';

  @override
  String get grammarContinuousTemporary => 'Continuous (Temporary)';

  @override
  String get grammarDynamicAspect => '⚡ Dynamic';

  @override
  String get grammarStativeAspect => '🛡️ Stative';

  @override
  String get orContinueWithEmail => 'Or continue with email';

  @override
  String get selectiveSyncTitle => 'Selective Deck Sync';

  @override
  String get selectiveSyncSubtitle =>
      'Choose which decks sync to the cloud to save storage';

  @override
  String get deckExcludedFromSync => 'Local only';

  @override
  String get deckSyncActive => 'Sync enabled';

  @override
  String get cloudBackupTitle => 'Cloud Backup & Snapshot';

  @override
  String get cloudBackupSubtitle =>
      'Create or restore comprehensive .flanki snapshots';

  @override
  String get createBackupNow => 'Back Up Now';

  @override
  String get backupCreating => 'Creating backup...';

  @override
  String get backupUploading => 'Uploading backup to cloud...';

  @override
  String get backupRestoring => 'Restoring backup...';

  @override
  String get backupExporting => 'Exporting backup...';

  @override
  String get backupSuccess => 'Backup created successfully!';

  @override
  String backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get restoreBackup => 'Restore';

  @override
  String get restoreConfirmTitle => 'Restore Snapshot?';

  @override
  String get restoreConfirmMessage =>
      'This will merge or restore cards, decks, and media from this snapshot.';

  @override
  String get restoreSuccess => 'Restored successfully!';

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get exportLocalBackup => 'Export .flanki file';

  @override
  String get importLocalBackup => 'Import .flanki file';

  @override
  String get storageStatsTitle => 'Storage Breakdown';

  @override
  String get databaseStorage => 'Database Records';

  @override
  String get mediaStorage => 'Media Storage';

  @override
  String get backupStorage => 'Cloud Snapshots';

  @override
  String get localStorageUsed => 'Local Storage Used';

  @override
  String get manageDeckSync => 'Manage Deck Sync';

  @override
  String get syncDiagnosticsTitle => 'Sync Diagnostics & Telemetry';

  @override
  String get syncDiagnosticsSubtitle =>
      'Real-time health metrics, circuit breaker, and bandwidth savings';

  @override
  String get syncSuccessRate => 'Success Rate';

  @override
  String get syncAvgLatency => 'Avg Latency';

  @override
  String get syncBandwidthTransferred => 'Data Transferred';

  @override
  String get syncBandwidthSaved => 'Bandwidth Saved';

  @override
  String get circuitBreakerStatus => 'Circuit Breaker';

  @override
  String get circuitBreakerClosed => 'Healthy (Closed)';

  @override
  String get circuitBreakerOpen => 'Tripped (Open)';

  @override
  String get circuitBreakerHalfOpen => 'Testing (Half-Open)';

  @override
  String get circuitBreakerReset => 'Reset Breaker';

  @override
  String get circuitBreakerResetSuccess => 'Circuit breaker reset to Healthy.';

  @override
  String get clearTelemetryLogs => 'Clear Log';

  @override
  String get syncHistoryTitle => 'Recent Sync Cycles';

  @override
  String get noSyncHistory => 'No sync cycles recorded yet.';

  @override
  String get appTitle => 'Flanki';

  @override
  String get themeZinc => 'Zinc Theme';

  @override
  String get fsrsOptimizerTitle => 'FSRS Algorithm Optimizer';

  @override
  String get fsrsOptimizerSubtitle =>
      'Train personal weights from review history';

  @override
  String fsrsOptimizerMinReviewsRequired(int min, int count) {
    return 'Requires at least $min review logs (Current: $count)';
  }

  @override
  String fsrsOptimizerReady(int count) {
    return 'Ready to optimize ($count review logs available)';
  }

  @override
  String get fsrsOptimizerStart => 'Start Optimization';

  @override
  String get fsrsOptimizerOptimizing =>
      'Simulating review history & training weights...';

  @override
  String get fsrsOptimizerApply => 'Apply Optimized Weights';

  @override
  String get fsrsOptimizerReset => 'Reset to Defaults';

  @override
  String get fsrsOptimizerSuccessToast =>
      'Personalized FSRS weights applied successfully!';

  @override
  String get fsrsOptimizerResetToast =>
      'FSRS weights restored to factory defaults.';

  @override
  String get fsrsMetricsLogLoss => 'Log-Loss (Cross-Entropy)';

  @override
  String get fsrsMetricsRmse => 'RMSE (Prediction Error)';

  @override
  String get fsrsGroupInitialStability =>
      'Initial Stabilities (Again / Hard / Good / Easy)';

  @override
  String get fsrsGroupDifficulty => 'Difficulty Dynamics';

  @override
  String get fsrsGroupRecall => 'Recall Stability Factors';

  @override
  String get fsrsGroupForget => 'Forget Stability Factors';

  @override
  String get fsrsGroupDecay => 'Adjustments & Decay';

  @override
  String get fsrsWeightsCustomBadge => 'Custom Weights';

  @override
  String get fsrsWeightsDefaultBadge => 'Default Weights';

  @override
  String get closeButton => 'Close';

  @override
  String get defaultLabel => 'Default';

  @override
  String reviewedTodayProgress(int done, int total) {
    return 'Reviewed $done / $total cards today';
  }

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortDefault => 'Default order';

  @override
  String get sortDueDesc => 'Most due cards';

  @override
  String get sortTitleAsc => 'Name (A-Z)';

  @override
  String get sortTotalDesc => 'Most total cards';

  @override
  String get sortLastStudiedDesc => 'Recently studied';

  @override
  String get reviewDeckAction => 'Review';

  @override
  String studyProgressCounter(int current, int total) {
    return '$current / $total cards';
  }

  @override
  String get studyFrontLabel => 'Front';

  @override
  String get studyAnswerLabel => 'Answer';

  @override
  String studyHintPrefix(String hint) {
    return 'Hint: $hint';
  }

  @override
  String get studyStabilityShort => 'Stability';

  @override
  String get studyDifficultyShort => 'Difficulty';

  @override
  String get studyLastStudiedNever => 'Last studied: never';

  @override
  String get studyLastStudiedToday => 'Last studied: today';

  @override
  String studyLastStudiedDaysAgo(int days) {
    return 'Last studied: ${days}d';
  }

  @override
  String studyQueueSummary(int due) {
    return 'Queue: $due due';
  }

  @override
  String studyQueueNewSummary(int count) {
    return '$count new cards';
  }

  @override
  String get studySwipeToRateHint => 'Swipe card left or right to rate quickly';

  @override
  String get flagRedLabel => 'Red flag';

  @override
  String get flagOrangeLabel => 'Orange flag';

  @override
  String get flagGreenLabel => 'Green flag';

  @override
  String get flagBlueLabel => 'Blue flag';

  @override
  String get flagPinkLabel => 'Pink flag';

  @override
  String get flagTurquoiseLabel => 'Cyan flag';

  @override
  String get flagPurpleLabel => 'Purple flag';

  @override
  String get browserScreenTitle => 'Card browser';

  @override
  String browserCardCountPill(int count) {
    return '$count cards';
  }

  @override
  String get cardStateDue => 'Due';

  @override
  String get cardStateLearning => 'Learning';

  @override
  String get cardStateNew => 'New';

  @override
  String get cardStateMature => 'Mature';

  @override
  String get cardStateSuspended => 'Suspended';

  @override
  String get dueTodayLabel => 'Today';

  @override
  String dueInDaysLabel(int days) {
    return 'In ${days}d';
  }

  @override
  String get notStudiedYetLabel => 'Not studied';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortDueSoonest => 'Due soonest';

  @override
  String get sortStabilityDesc => 'Highest stability';

  @override
  String get sortDifficultyDesc => 'Highest difficulty';

  @override
  String get sortAlphabetical => 'Front (A-Z)';

  @override
  String get browserSortTooltip => 'Sort cards';

  @override
  String get browserBackTooltip => 'Back';

  @override
  String get browserAddCardTooltip => 'Add new card';

  @override
  String get editorTargetDeckLabel => 'Target deck';

  @override
  String get editorSelectDeckTitle => 'Select deck';

  @override
  String get editorFrontLabel => 'Front';

  @override
  String get editorBackNotesLabel => 'Back & notes';

  @override
  String get editorOptionalForCloze => 'Optional for Cloze';

  @override
  String get editorInsertClozeAction => '+ Cloze';

  @override
  String editorClozeHint(String action, String syntax) {
    return 'Highlight text and tap $action to insert $syntax.';
  }

  @override
  String get editorClozeShortcutHint =>
      'Select text and press Ctrl+Shift+C for Cloze';

  @override
  String editorClozeCount(int count) {
    return '$count Cloze';
  }

  @override
  String editorCharCount(int count) {
    return '$count chars';
  }

  @override
  String get editorTagsHeader => 'Tags';

  @override
  String get editorKeepDeckAndTags => 'Keep deck and tags for next card';

  @override
  String get editorSaveAndAddAnother => 'Save & add next';

  @override
  String get editorCloseTooltip => 'Close editor';

  @override
  String get editorAttachImageTooltip => 'Attach image';

  @override
  String get editorAttachAudioTooltip => 'Attach audio';

  @override
  String get editorRemoveMediaTooltip => 'Remove media';

  @override
  String grammarMasteredProgressLabel(int done, int total) {
    return 'Mastered $done / $total questions';
  }

  @override
  String grammarGhostsAndDueSummary(int ghosts, int dues) {
    return '$ghosts mistakes and $dues due';
  }

  @override
  String get grammarReviewMistakesAction => 'Review mistakes';

  @override
  String get grammarNoMistakesSummary => 'No mistakes pending review';

  @override
  String get grammarNoMistakesHint => 'Great progress across all grammar units';

  @override
  String grammarQuestionsCountPill(int count) {
    return '$count Qs';
  }

  @override
  String get grammarMasteredBadge => 'Mastered';

  @override
  String grammarMistakeCountPill(int count) {
    return '$count mistakes';
  }

  @override
  String grammarDueCountPill(int count) {
    return '$count due';
  }

  @override
  String grammarUnitsShortCount(int count) {
    return '$count units';
  }

  @override
  String get statsPeriodModalTitle => 'Time range';

  @override
  String get statsPeriod7Days => 'Last 7 days';

  @override
  String get statsPeriod30Days => 'Last 30 days';

  @override
  String get statsPeriod90Days => 'Last 90 days';

  @override
  String get statsPeriodAll => 'All time';

  @override
  String get statsRetentionFsrsLabel => 'Retention rate (FSRS)';

  @override
  String statsStudyMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String statsDeltaPositive(int delta) {
    return '+$delta vs yesterday';
  }

  @override
  String statsDeltaNegative(int delta) {
    return '$delta vs yesterday';
  }

  @override
  String statsAvgSecondsPerCard(int seconds) {
    return 'Avg ${seconds}s / card';
  }

  @override
  String get statsStreakTitle => 'Current streak';

  @override
  String statsTotalReviewsInPeriod(int count) {
    return '$count reviews in period';
  }

  @override
  String get statsCardMaturityTitle => 'Card maturity';

  @override
  String get statsMatureDetailLabel => 'Mature (21+ days)';

  @override
  String get statsNewCardsLabel => 'New cards';

  @override
  String statsCountWithPercent(int count, int percent) {
    return '$count · $percent%';
  }

  @override
  String get examFilterAll => 'All';

  @override
  String get examFilterWrong => 'Incorrect';

  @override
  String get examFilterCorrect => 'Correct';

  @override
  String get examFilterUnanswered => 'Unanswered';

  @override
  String get examAllSections => 'All sections';

  @override
  String get examAccuracyStat => 'Accuracy';

  @override
  String get examSectionBreakdown => 'Section breakdown';

  @override
  String examAnsweredProgress(int answered, int total) {
    return '$answered/$total answered';
  }

  @override
  String get examReplayAudio => 'Replay audio';

  @override
  String get examUserPickLabel => 'Your answer';

  @override
  String get examCorrectAnswerLabel => 'Correct answer';

  @override
  String get examFilterEmpty => 'No questions match this filter.';

  @override
  String get examPaletteLegendCurrent => 'Current';

  @override
  String get examPaletteLegendAnswered => 'Answered';

  @override
  String get examPaletteLegendFlagged => 'Saved';

  @override
  String get examShowPassage => 'Show passage';

  @override
  String get examHidePassage => 'Hide passage';

  @override
  String wrongDrillStartCta(int count) {
    return 'Review $count unmastered';
  }

  @override
  String wrongRepeatCount(int count) {
    return 'Wrong ${count}x';
  }

  @override
  String get wrongMoveToReviewingAction => 'Move to Reviewing';

  @override
  String get wrongAllFilterLabel => 'All';

  @override
  String get wrongSidebarCategoryTitle => 'Categories';

  @override
  String wrongSidebarPendingCount(int pending, int total) {
    return '$pending / $total to review';
  }

  @override
  String get wrongSidebarTopExamLabel => 'Most mistakes';

  @override
  String get wrongSidebarLastReviewLabel => 'Last reviewed';

  @override
  String get wrongSidebarAllQuestionsLabel => 'All questions';

  @override
  String wrongQuestionNumberSuffix(String examTitle, int number) {
    return '$examTitle · Q$number';
  }

  @override
  String get grammarCheatsheetButton => 'Cheatsheet';

  @override
  String get grammarCheatsheetTitle => 'TOEIC Grammar Cheatsheet';

  @override
  String get grammarCheatsheetTabTables => 'Reference Tables';

  @override
  String get grammarCheatsheetTabFormulas => 'Formulas & Traps';

  @override
  String get grammarCheatsheetSearchHint => 'Filter verbs, pairs, formulas...';

  @override
  String get grammarCheatsheetNoMatches => 'No matching entries found.';

  @override
  String examCountPill(int count) {
    return '$count exams';
  }

  @override
  String examWrongStripDesc(int count) {
    return '$count mistakes to review';
  }

  @override
  String get examReviewAction => 'Review';

  @override
  String get examDownloadedBadge => 'Downloaded';

  @override
  String get examNotDownloadedBadge => 'Not downloaded';

  @override
  String examLatestScoreLabel(int score, int total) {
    return 'Last: $score/$total';
  }

  @override
  String get vocabLibrary => 'Vocab Library';

  @override
  String get vocabLibrarySubtitle =>
      'ETS TOEIC 2023–2025 vocabulary by score band';

  @override
  String get vocabBandAll => 'All';

  @override
  String get vocabBand500 => 'Core 500+';

  @override
  String get vocabBand650 => 'Intermediate 650+';

  @override
  String get vocabBand800 => 'Advanced 800+';

  @override
  String get vocabBandDictation => 'Dictation';

  @override
  String get vocabAddDeck => 'Add';

  @override
  String get vocabDeckAdded => 'Added';

  @override
  String vocabImportSuccess(int added, String title) {
    return 'Added $added cards to $title';
  }

  @override
  String vocabImportAlreadyUpToDate(String title) {
    return '$title is already up to date';
  }

  @override
  String vocabImportError(String error) {
    return 'Failed to import deck: $error';
  }

  @override
  String vocabCardCount(int count) {
    return '$count cards';
  }

  @override
  String get vocabLibraryEmpty => 'No vocabulary decks available in this band.';

  @override
  String get vocabLibraryLoadError => 'Could not load vocabulary library.';

  @override
  String get vocabLibraryRetry => 'Retry';

  @override
  String get statsForecastTitle => '7-Day Forecast';

  @override
  String get statsForecastToday => 'Today';

  @override
  String get grammarNextRecommendedLabel => 'Next recommended';

  @override
  String get grammarContinueLearningCta => 'Continue';

  @override
  String get grammarMicroLessonsTitle => 'Step-by-step lessons';

  @override
  String grammarMicroLessonStepLabel(int current, int total) {
    return 'Step $current/$total';
  }

  @override
  String grammarMicroLessonQuickCheckCta(int count) {
    return 'Quick check ($count)';
  }

  @override
  String get grammarMicroLessonDoneBadge => 'Done';

  @override
  String get grammarMicroLessonSkipCta => 'Skip step';

  @override
  String get grammarMicroLessonNextCta => 'Next step';

  @override
  String get grammarMicroLessonRetryBanner =>
      'Retry missed questions to complete this step';

  @override
  String get grammarMicroLessonTipLabel => 'Quick tip';

  @override
  String get grammarMicroLessonBreakdownLabel => 'Breakdown';

  @override
  String get examModeModalTitle => 'Choose practice mode';

  @override
  String get examModeFullTest => 'Full Test (200 questions)';

  @override
  String get examModeFullTestDesc =>
      'Standard 120-minute timed exam with TOEIC 990 score';

  @override
  String get examModeByPart => 'Practice by Part';

  @override
  String get examModeByPartDesc =>
      'Pick one or more Parts (1–7) and custom time';

  @override
  String get examModeTimerLabel => 'Time limit';

  @override
  String get examModeUntimed => 'No limit';

  @override
  String get examModeStartCta => 'Start now';

  @override
  String get examModeResumeTitle => 'Unfinished attempt';

  @override
  String examModeResumeDesc(int current, int total, String time) {
    return 'Question $current/$total · $time left';
  }

  @override
  String get examModeResumeCta => 'Continue';

  @override
  String get examModeRestartCta => 'Start fresh';

  @override
  String get examPauseTooltip => 'Pause';

  @override
  String get examResumeTooltip => 'Resume';

  @override
  String get examPausedBanner => 'Exam paused — progress saved';

  @override
  String get examListeningScoreLabel => 'Listening (LC)';

  @override
  String get examReadingScoreLabel => 'Reading (RC)';

  @override
  String examToeicTotalScore(int score) {
    return '$score / 990';
  }

  @override
  String get examWeakGrammarTitle => 'Weak Grammar to Review';

  @override
  String examWeakGrammarWrongCount(int count) {
    return '$count missed';
  }

  @override
  String get examWeakGrammarPracticeCta => 'Review';

  @override
  String get studyHubTitle => 'TOEIC Study Hub';

  @override
  String studyHubTargetBandLabel(int score) {
    return 'Target $score+';
  }

  @override
  String studyHubOverallProgress(int percent) {
    return '$percent% ready';
  }

  @override
  String get studyHubNextActionCta => 'Continue now';

  @override
  String studyHubActionVocabDue(int count) {
    return 'Review $count due flashcards';
  }

  @override
  String studyHubActionClearGhosts(int count) {
    return 'Fix $count grammar mistakes';
  }

  @override
  String studyHubActionWrongNotebook(int count) {
    return 'Review $count exam mistakes';
  }

  @override
  String studyHubActionNextGrammar(String title) {
    return 'Study $title';
  }

  @override
  String get studyHubActionTakeExam => 'Take a TOEIC practice test';

  @override
  String get studyHubPillarVocab => 'Vocabulary';

  @override
  String get studyHubPillarGrammar => 'Grammar';

  @override
  String get studyHubPillarExam => 'Mock Exams';

  @override
  String studyHubVocabMetric(int mature, int due) {
    return '$mature mature · $due due';
  }

  @override
  String studyHubGrammarMetric(int done, int total) {
    return '$done/$total exercises';
  }

  @override
  String studyHubExamMetric(int score, int target, int wrongs) {
    return 'Best $score/$target · $wrongs mistakes';
  }

  @override
  String get studyHubBannerCta => 'Roadmap';

  @override
  String get grammarTabLessons => 'Step-by-step';

  @override
  String get grammarTabCompareTraps => 'Exam Traps';

  @override
  String get grammarTabReference => 'Formulas & Guide';

  @override
  String studyHubActionPracticeWeakPart(int part, int accuracy) {
    return 'Drill Part $part ($accuracy%)';
  }

  @override
  String get examAnalyticsTitle => 'TOEIC Exam Analytics';

  @override
  String get examAnalyticsTabTrend => '990 Trend';

  @override
  String get examAnalyticsTabParts => 'Part 1–7';

  @override
  String examAnalyticsPaceChip(int seconds) {
    return '${seconds}s / q';
  }

  @override
  String examAnalyticsPaceBenchmark(int seconds) {
    return 'ETS ${seconds}s';
  }

  @override
  String get examAnalyticsEmptyTrendTitle => 'No Full Test yet';

  @override
  String get examAnalyticsEmptyTrendBody =>
      'Complete a 200-question TOEIC Full Test to track your LC/RC score curve.';

  @override
  String get examAnalyticsTakeFullTestCta => 'Go to Exams';

  @override
  String get examAnalyticsLatestScore => 'Latest score';

  @override
  String get examAnalyticsListeningShort => 'LC';

  @override
  String get examAnalyticsReadingShort => 'RC';

  @override
  String get examAnalyticsTotalShort => 'Total';

  @override
  String examAnalyticsTargetLine(int score) {
    return 'Target $score+';
  }

  @override
  String examAnalyticsFullTestCount(int count) {
    return '$count Full Tests';
  }

  @override
  String get examAnalyticsPartNoData => 'No data';

  @override
  String examAnalyticsPartAttempted(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String examAnalyticsPartPace(int seconds) {
    return '${seconds}s/q';
  }

  @override
  String get examAnalyticsWeakestHint =>
      'Tap any Part to launch targeted practice';

  @override
  String get examAnalyticsTooltip => 'Exam Analytics';

  @override
  String get examSaveToFlashcard => 'Save card';

  @override
  String get examSaveFlashcardTitle => 'Save as Flashcard';

  @override
  String get examSaveFlashcardDeckLabel => 'Target deck';

  @override
  String get examSaveFlashcardDefaultDeck => 'TOEIC Exam Mistakes';

  @override
  String get examSaveFlashcardFrontLabel => 'Front';

  @override
  String get examSaveFlashcardBackLabel => 'Back';

  @override
  String examSaveFlashcardSavedToast(String deck) {
    return 'Saved card to $deck';
  }

  @override
  String get examDictationShortcutTooltip => 'Dictation';

  @override
  String get studyDictationHintBadge => 'Dictation';
}
