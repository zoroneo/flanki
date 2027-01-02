import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('vi'),
  ];

  /// No description provided for @navDecks.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get navDecks;

  /// No description provided for @navBrowser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get navBrowser;

  /// No description provided for @navGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get navGrammar;

  /// No description provided for @navExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get navExams;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @searchDecks.
  ///
  /// In en, this message translates to:
  /// **'Search decks...'**
  String get searchDecks;

  /// No description provided for @studyNow.
  ///
  /// In en, this message translates to:
  /// **'Study Now'**
  String get studyNow;

  /// No description provided for @customStudy.
  ///
  /// In en, this message translates to:
  /// **'Custom Study'**
  String get customStudy;

  /// No description provided for @addNewDeck.
  ///
  /// In en, this message translates to:
  /// **'Add New Deck'**
  String get addNewDeck;

  /// No description provided for @importApkg.
  ///
  /// In en, this message translates to:
  /// **'Import .apkg'**
  String get importApkg;

  /// No description provided for @syncAnkiWeb.
  ///
  /// In en, this message translates to:
  /// **'Sync AnkiWeb'**
  String get syncAnkiWeb;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @dueCards.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueCards;

  /// No description provided for @dueCardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Due'**
  String dueCardsCount(int count);

  /// No description provided for @newCards.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newCards;

  /// No description provided for @newCardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} New'**
  String newCardsCount(int count);

  /// No description provided for @navDecksWithCount.
  ///
  /// In en, this message translates to:
  /// **'Decks ({count})'**
  String navDecksWithCount(int count);

  /// No description provided for @browserCardsCount.
  ///
  /// In en, this message translates to:
  /// **'({count})'**
  String browserCardsCount(int count);

  /// No description provided for @settingsRetentionRecommendation.
  ///
  /// In en, this message translates to:
  /// **'85% - 90% recommended for optimal retention vs. review load'**
  String get settingsRetentionRecommendation;

  /// No description provided for @storageBreakdownCards.
  ///
  /// In en, this message translates to:
  /// **'{count} cards ({size})'**
  String storageBreakdownCards(int count, String size);

  /// No description provided for @storageBreakdownFiles.
  ///
  /// In en, this message translates to:
  /// **'{count} files ({size})'**
  String storageBreakdownFiles(int count, String size);

  /// No description provided for @totalCards.
  ///
  /// In en, this message translates to:
  /// **'Total Cards'**
  String get totalCards;

  /// No description provided for @noDecksFound.
  ///
  /// In en, this message translates to:
  /// **'No decks found. Create one or import from AnkiWeb!'**
  String get noDecksFound;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @syncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sync completed successfully'**
  String get syncCompleted;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Configuration'**
  String get settingsTitle;

  /// No description provided for @accountAndSync.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT & SYNC'**
  String get accountAndSync;

  /// No description provided for @loginToSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Log in to sync cards and progress with the cloud.'**
  String get loginToSyncHint;

  /// No description provided for @readyToSync.
  ///
  /// In en, this message translates to:
  /// **'Ready to sync'**
  String get readyToSync;

  /// Time of last sync
  ///
  /// In en, this message translates to:
  /// **'Synced at: {time}'**
  String syncedAt(String time);

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @connectAnkiWeb.
  ///
  /// In en, this message translates to:
  /// **'Connect AnkiWeb Account'**
  String get connectAnkiWeb;

  /// No description provided for @connectAnkiWebSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Two-way sync for flashcards and learning progress with Anki servers.'**
  String get connectAnkiWebSubtitle;

  /// No description provided for @appPreferences.
  ///
  /// In en, this message translates to:
  /// **'APP PREFERENCES'**
  String get appPreferences;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose app display language'**
  String get languageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme and visual customization'**
  String get appearanceSubtitle;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @spacedRepetitionAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'SPACED REPETITION ENGINE'**
  String get spacedRepetitionAlgorithm;

  /// No description provided for @enableFsrs.
  ///
  /// In en, this message translates to:
  /// **'Enable FSRS v5'**
  String get enableFsrs;

  /// No description provided for @fsrsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optimized retention algorithm based on Difficulty, Stability, and Retrievability.'**
  String get fsrsSubtitle;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'ABOUT FLANKI'**
  String get aboutSection;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @searchLicensesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search packages...'**
  String get searchLicensesPlaceholder;

  /// No description provided for @thirdPartyLicenses.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Packages ({count})'**
  String thirdPartyLicenses(int count);

  /// No description provided for @noLicensesFound.
  ///
  /// In en, this message translates to:
  /// **'No matching packages found'**
  String get noLicensesFound;

  /// No description provided for @licenseCopied.
  ///
  /// In en, this message translates to:
  /// **'License copied to clipboard'**
  String get licenseCopied;

  /// No description provided for @searchCardsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search questions, answers, or tags...'**
  String get searchCardsPlaceholder;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get filterDue;

  /// No description provided for @filterNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// No description provided for @filterFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get filterFlagged;

  /// No description provided for @filterSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get filterSuspended;

  /// No description provided for @noCardsFound.
  ///
  /// In en, this message translates to:
  /// **'No cards found'**
  String get noCardsFound;

  /// No description provided for @cardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}}'**
  String cardsCount(int count);

  /// No description provided for @loadMoreCards.
  ///
  /// In en, this message translates to:
  /// **'Load more cards'**
  String get loadMoreCards;

  /// No description provided for @ratingAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get ratingAgain;

  /// No description provided for @ratingHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get ratingHard;

  /// No description provided for @ratingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// No description provided for @ratingEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get ratingEasy;

  /// No description provided for @studyCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Great job! You finished'**
  String get studyCompleteTitle;

  /// No description provided for @studyCompleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} cards in this session with FSRS algorithm.'**
  String studyCompleteDesc(int count);

  /// No description provided for @backToDecks.
  ///
  /// In en, this message translates to:
  /// **'Back to decks'**
  String get backToDecks;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginButton;

  /// No description provided for @authSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully!'**
  String get authSuccess;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials.'**
  String get authFailed;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats & Progress'**
  String get statsTitle;

  /// No description provided for @retentionRate.
  ///
  /// In en, this message translates to:
  /// **'RETENTION RATE'**
  String get retentionRate;

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get targetReached;

  /// Target retention suffix for stats screen
  ///
  /// In en, this message translates to:
  /// **'/ {rate} target'**
  String targetSuffix(String rate);

  /// No description provided for @reviewedToday.
  ///
  /// In en, this message translates to:
  /// **'Reviewed today'**
  String get reviewedToday;

  /// No description provided for @reviewedDiff.
  ///
  /// In en, this message translates to:
  /// **'Cards reviewed'**
  String get reviewedDiff;

  /// No description provided for @studyTime.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get studyTime;

  /// No description provided for @studyTimePerCard.
  ///
  /// In en, this message translates to:
  /// **'~15s per card'**
  String get studyTimePerCard;

  /// No description provided for @studyHistory.
  ///
  /// In en, this message translates to:
  /// **'Study history'**
  String get studyHistory;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days} day streak'**
  String streakDays(int days);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @studyQuestion.
  ///
  /// In en, this message translates to:
  /// **'QUESTION'**
  String get studyQuestion;

  /// No description provided for @studyAnswer.
  ///
  /// In en, this message translates to:
  /// **'ANSWER'**
  String get studyAnswer;

  /// No description provided for @tapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get tapToFlip;

  /// No description provided for @cardsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Cards left: {count}'**
  String cardsRemaining(int count);

  /// No description provided for @studyAgain.
  ///
  /// In en, this message translates to:
  /// **'Study again'**
  String get studyAgain;

  /// No description provided for @cardActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Options'**
  String get cardActionTitle;

  /// No description provided for @flagSelector.
  ///
  /// In en, this message translates to:
  /// **'Flag card'**
  String get flagSelector;

  /// No description provided for @buryCard.
  ///
  /// In en, this message translates to:
  /// **'Bury card'**
  String get buryCard;

  /// No description provided for @suspendCard.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspendCard;

  /// No description provided for @editCardContent.
  ///
  /// In en, this message translates to:
  /// **'Edit card content'**
  String get editCardContent;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @frontSide.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get frontSide;

  /// No description provided for @backSide.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backSide;

  /// No description provided for @addCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Card'**
  String get addCardTitle;

  /// No description provided for @saveCard.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get saveCard;

  /// No description provided for @noteType.
  ///
  /// In en, this message translates to:
  /// **'NOTE TYPE'**
  String get noteType;

  /// No description provided for @deckLabel.
  ///
  /// In en, this message translates to:
  /// **'DECK'**
  String get deckLabel;

  /// No description provided for @extraNotes.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get extraNotes;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'TAGS'**
  String get tagsLabel;

  /// No description provided for @addTagPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add tag (e.g. toeic, grammar)...'**
  String get addTagPlaceholder;

  /// No description provided for @cramModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Cram Study'**
  String get cramModeTitle;

  /// No description provided for @cramModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Create an ad-hoc session filtered by tags or flags. Does not affect original FSRS schedules.'**
  String get cramModeDesc;

  /// No description provided for @filterMode.
  ///
  /// In en, this message translates to:
  /// **'Card filter'**
  String get filterMode;

  /// No description provided for @byTag.
  ///
  /// In en, this message translates to:
  /// **'By Tag'**
  String get byTag;

  /// No description provided for @flaggedCards.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get flaggedCards;

  /// No description provided for @reviewAhead.
  ///
  /// In en, this message translates to:
  /// **'Review Ahead'**
  String get reviewAhead;

  /// No description provided for @cardLimit.
  ///
  /// In en, this message translates to:
  /// **'Card limit'**
  String get cardLimit;

  /// No description provided for @startCram.
  ///
  /// In en, this message translates to:
  /// **'Start cram session'**
  String get startCram;

  /// No description provided for @cramDeckCreated.
  ///
  /// In en, this message translates to:
  /// **'Cram Deck Created'**
  String get cramDeckCreated;

  /// No description provided for @cramDeckCreatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Filtered {count} cards for cram study (#{tag}).'**
  String cramDeckCreatedDesc(int count, String tag);

  /// No description provided for @streakDaysBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} Day Streak'**
  String streakDaysBadge(int count);

  /// Badge showing target retention rate on decks screen
  ///
  /// In en, this message translates to:
  /// **'Target {rate} retention'**
  String targetRetentionBadge(String rate);

  /// No description provided for @cramTagInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag to study'**
  String get cramTagInputLabel;

  /// No description provided for @cardsCountUnit.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String cardsCountUnit(int count);

  /// No description provided for @linkedBadge.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get linkedBadge;

  /// No description provided for @syncBadge.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncBadge;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync Error'**
  String get syncError;

  /// No description provided for @importApkgSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import .apkg Successful'**
  String get importApkgSuccess;

  /// No description provided for @importApkgSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Imported {decks} decks, {cards} cards ({media} media files).'**
  String importApkgSuccessDesc(int decks, int cards, int media);

  /// No description provided for @importApkgError.
  ///
  /// In en, this message translates to:
  /// **'Import .apkg Error'**
  String get importApkgError;

  /// No description provided for @undoSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get undoSuccessTitle;

  /// No description provided for @undoSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Restored previous card rating.'**
  String get undoSuccessDesc;

  /// No description provided for @addCard.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get addCard;

  /// No description provided for @missingContent.
  ///
  /// In en, this message translates to:
  /// **'Missing Content'**
  String get missingContent;

  /// No description provided for @missingContentDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter question/front content.'**
  String get missingContentDesc;

  /// No description provided for @cardCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Card Created'**
  String get cardCreatedSuccess;

  /// No description provided for @cardCreatedSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Added card to deck.'**
  String get cardCreatedSuccessDesc;

  /// No description provided for @basicNoteType.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get basicNoteType;

  /// No description provided for @basicNoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Question / Answer'**
  String get basicNoteSubtitle;

  /// No description provided for @clozeNoteType.
  ///
  /// In en, this message translates to:
  /// **'Cloze'**
  String get clozeNoteType;

  /// No description provided for @clozeNoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get clozeNoteSubtitle;

  /// No description provided for @reversedNoteType.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get reversedNoteType;

  /// No description provided for @reversedNoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Two-way card'**
  String get reversedNoteSubtitle;

  /// No description provided for @clozeTextLabel.
  ///
  /// In en, this message translates to:
  /// **'TEXT'**
  String get clozeTextLabel;

  /// No description provided for @frontPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter question, vocabulary or concept...'**
  String get frontPlaceholder;

  /// No description provided for @clozePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The capital of France is ｛｛c1::Paris｝｝.'**
  String get clozePlaceholder;

  /// No description provided for @backPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter explanation, examples...'**
  String get backPlaceholder;

  /// No description provided for @authScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb Account'**
  String get authScreenTitle;

  /// No description provided for @authHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb Sync'**
  String get authHeaderTitle;

  /// No description provided for @authHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Log in to your AnkiWeb account to synchronize decks, FSRS schedules, and study progress across devices.'**
  String get authHeaderDesc;

  /// No description provided for @authSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Authenticating...'**
  String get authSubmitting;

  /// No description provided for @authMissingInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing Credentials'**
  String get authMissingInfoTitle;

  /// No description provided for @authMissingInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'Please provide both AnkiWeb email and password.'**
  String get authMissingInfoDesc;

  /// No description provided for @authSuccessToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Login Successful'**
  String get authSuccessToastTitle;

  /// No description provided for @authSuccessToastDesc.
  ///
  /// In en, this message translates to:
  /// **'Linked account {email} with Flanki.'**
  String authSuccessToastDesc(String email);

  /// No description provided for @authSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Security: Flanki stores only your session HostKey securely on device, never your raw password.'**
  String get authSecurityNote;

  /// No description provided for @intervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String intervalMinutes(int count);

  /// No description provided for @intervalHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String intervalHours(int count);

  /// No description provided for @intervalDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String intervalDays(int count);

  /// No description provided for @intervalMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}mo'**
  String intervalMonths(String count);

  /// No description provided for @intervalYears.
  ///
  /// In en, this message translates to:
  /// **'{count}y'**
  String intervalYears(String count);

  /// No description provided for @deckPrefix.
  ///
  /// In en, this message translates to:
  /// **'Deck: {deck}'**
  String deckPrefix(String deck);

  /// No description provided for @intervalBadge.
  ///
  /// In en, this message translates to:
  /// **'{days}d interval'**
  String intervalBadge(int days);

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// No description provided for @studyMinutesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String studyMinutesUnit(int count);

  /// No description provided for @targetNotReached.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get targetNotReached;

  /// No description provided for @targetRetentionRate.
  ///
  /// In en, this message translates to:
  /// **'Target {rate}'**
  String targetRetentionRate(String rate);

  /// No description provided for @algorithmLabel.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get algorithmLabel;

  /// No description provided for @ankiRustCore.
  ///
  /// In en, this message translates to:
  /// **'Anki Rust Core'**
  String get ankiRustCore;

  /// No description provided for @createDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Deck'**
  String get createDeckTitle;

  /// No description provided for @createDeckDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new deck to organize your flashcards.'**
  String get createDeckDesc;

  /// No description provided for @deckNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get deckNameLabel;

  /// No description provided for @deckNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. English::Vocabulary'**
  String get deckNamePlaceholder;

  /// No description provided for @deckDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get deckDescLabel;

  /// No description provided for @deckDescPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Short description of this deck...'**
  String get deckDescPlaceholder;

  /// No description provided for @deckCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deck Created'**
  String get deckCreatedSuccess;

  /// No description provided for @deckCreatedSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Deck \"{name}\" has been created.'**
  String deckCreatedSuccessDesc(String name);

  /// No description provided for @deckNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a deck name.'**
  String get deckNameRequired;

  /// No description provided for @deckAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A deck with this name already exists.'**
  String get deckAlreadyExists;

  /// No description provided for @deleteCard.
  ///
  /// In en, this message translates to:
  /// **'Delete Card'**
  String get deleteCard;

  /// No description provided for @deleteCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Card'**
  String get deleteCardTitle;

  /// No description provided for @deleteCardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this card? This action cannot be undone.'**
  String get deleteCardConfirm;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @sm2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Traditional SM-2 algorithm'**
  String get sm2Subtitle;

  /// No description provided for @selectApkgOrZipPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please select an .apkg or .zip file'**
  String get selectApkgOrZipPrompt;

  /// No description provided for @subdecksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subdecks'**
  String subdecksCount(int count);

  /// No description provided for @importedFromApkg.
  ///
  /// In en, this message translates to:
  /// **'Imported from Anki .apkg package'**
  String get importedFromApkg;

  /// No description provided for @badgeDue.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String badgeDue(int count);

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String badgeNew(int count);

  /// No description provided for @badgeTotalCards.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String badgeTotalCards(int count);

  /// No description provided for @createDeckAction.
  ///
  /// In en, this message translates to:
  /// **'Create Deck'**
  String get createDeckAction;

  /// No description provided for @importApkgAction.
  ///
  /// In en, this message translates to:
  /// **'Import Anki (.apkg)'**
  String get importApkgAction;

  /// No description provided for @cramAction.
  ///
  /// In en, this message translates to:
  /// **'Cram Study'**
  String get cramAction;

  /// No description provided for @deckHierarchyTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Use :: to create hierarchy (e.g. English::Unit 01)'**
  String get deckHierarchyTip;

  /// No description provided for @typeAnswerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type your answer...'**
  String get typeAnswerPlaceholder;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correctAnswerLabel;

  /// No description provided for @yourAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'You typed: '**
  String get yourAnswerLabel;

  /// No description provided for @expectedAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: '**
  String get expectedAnswerLabel;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer: '**
  String get answerLabel;

  /// No description provided for @stabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Stability'**
  String get stabilityLabel;

  /// No description provided for @difficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyLabel;

  /// No description provided for @repsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get repsLabel;

  /// No description provided for @lapsesLabel.
  ///
  /// In en, this message translates to:
  /// **'Lapses'**
  String get lapsesLabel;

  /// No description provided for @newCardsPerDay.
  ///
  /// In en, this message translates to:
  /// **'New cards per day'**
  String get newCardsPerDay;

  /// No description provided for @maxReviewsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Maximum reviews per day'**
  String get maxReviewsPerDay;

  /// No description provided for @noCardSelected.
  ///
  /// In en, this message translates to:
  /// **'No card selected'**
  String get noCardSelected;

  /// No description provided for @unsuspendCard.
  ///
  /// In en, this message translates to:
  /// **'Unsuspend'**
  String get unsuspendCard;

  /// No description provided for @fsrsScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'FSRS ALGORITHM & SCHEDULE'**
  String get fsrsScheduleTitle;

  /// No description provided for @intervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get intervalLabel;

  /// No description provided for @repsAndLapsesLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps / Lapses'**
  String get repsAndLapsesLabel;

  /// No description provided for @dartCoreEngine.
  ///
  /// In en, this message translates to:
  /// **'Dart (Drift SQLite)'**
  String get dartCoreEngine;

  /// No description provided for @submitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitAnswer;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get showAnswer;

  /// No description provided for @hideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide Answer'**
  String get hideAnswer;

  /// No description provided for @clozeDeletion.
  ///
  /// In en, this message translates to:
  /// **'Cloze Deletion'**
  String get clozeDeletion;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @syncConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb Sync Conflict'**
  String get syncConflictTitle;

  /// No description provided for @syncConflictDesc.
  ///
  /// In en, this message translates to:
  /// **'Both this device and AnkiWeb have new study progress or card changes since the last sync. The system cannot automatically merge two independent sessions.'**
  String get syncConflictDesc;

  /// No description provided for @previousSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous sync:'**
  String get previousSyncLabel;

  /// No description provided for @ankiWebUpdateLabel.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb update:'**
  String get ankiWebUpdateLabel;

  /// No description provided for @selectVersionToKeep.
  ///
  /// In en, this message translates to:
  /// **'Please select which version of data you want to keep:'**
  String get selectVersionToKeep;

  /// No description provided for @mergeCollectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Merge (Recommended)'**
  String get mergeCollectionsTitle;

  /// No description provided for @mergeCollectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep all study logs from both devices and retain the most recent progress for each card.'**
  String get mergeCollectionsDesc;

  /// No description provided for @recommendedBadge.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommendedBadge;

  /// No description provided for @uploadToCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload to AnkiWeb (Overwrite Cloud)'**
  String get uploadToCloudTitle;

  /// No description provided for @uploadToCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep all progress and review history on this device and overwrite AnkiWeb Cloud.'**
  String get uploadToCloudDesc;

  /// No description provided for @downloadFromCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Download from AnkiWeb (Overwrite Device)'**
  String get downloadFromCloudTitle;

  /// No description provided for @downloadFromCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Download all data from AnkiWeb Cloud and replace the local data on this device.'**
  String get downloadFromCloudDesc;

  /// No description provided for @unknownTime.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownTime;

  /// No description provided for @preparingUpload.
  ///
  /// In en, this message translates to:
  /// **'Preparing to upload to AnkiWeb...'**
  String get preparingUpload;

  /// No description provided for @connectingToAnkiWeb.
  ///
  /// In en, this message translates to:
  /// **'Connecting to AnkiWeb...'**
  String get connectingToAnkiWeb;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get updateAvailable;

  /// No description provided for @updateChangelog.
  ///
  /// In en, this message translates to:
  /// **'Release Notes:'**
  String get updateChangelog;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update installer...'**
  String get downloadingUpdate;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @openDownloadPage.
  ///
  /// In en, this message translates to:
  /// **'Open Download Page'**
  String get openDownloadPage;

  /// No description provided for @restartAndInstall.
  ///
  /// In en, this message translates to:
  /// **'Restart & Update'**
  String get restartAndInstall;

  /// No description provided for @downloadAndInstall.
  ///
  /// In en, this message translates to:
  /// **'Download & Update'**
  String get downloadAndInstall;

  /// No description provided for @downloadInBackground.
  ///
  /// In en, this message translates to:
  /// **'Download in background'**
  String get downloadInBackground;

  /// No description provided for @cancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get cancelDownload;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Update ready to install'**
  String get updateReadyTitle;

  /// Subtitle when update has finished downloading
  ///
  /// In en, this message translates to:
  /// **'Version {version} is downloaded and ready to install'**
  String updateReadySubtitle(String version);

  /// No description provided for @updateReadyAction.
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get updateReadyAction;

  /// Title of update banner toast
  ///
  /// In en, this message translates to:
  /// **'A new update is available (v{version})'**
  String updateBannerTitle(String version);

  /// No description provided for @updateBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Click to view details and update'**
  String get updateBannerSubtitle;

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checkingForUpdates;

  /// New version badge
  ///
  /// In en, this message translates to:
  /// **'New v{version}'**
  String newVersionBadge(String version);

  /// No description provided for @latestVersionStatus.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get latestVersionStatus;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkForUpdates;

  /// No description provided for @cramDeckDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Cram study deck without affecting primary FSRS schedule.'**
  String get cramDeckDefaultDesc;

  /// No description provided for @importedDeckDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Imported from Anki package .apkg'**
  String get importedDeckDefaultDesc;

  /// No description provided for @authEmailPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Email and password cannot be empty.'**
  String get authEmailPasswordEmpty;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect AnkiWeb email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many login attempts. Please try again in a few minutes.'**
  String get authTooManyAttempts;

  /// No description provided for @authServerResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid response from AnkiWeb server.'**
  String get authServerResponseInvalid;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to AnkiWeb server. Please check your network: {error}'**
  String authNetworkError(String error);

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb connection error: {error}'**
  String authUnknownError(String error);

  /// No description provided for @syncConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to AnkiWeb...'**
  String get syncConnecting;

  /// No description provided for @syncDownloadingCollection.
  ///
  /// In en, this message translates to:
  /// **'Downloading collection data from AnkiWeb...'**
  String get syncDownloadingCollection;

  /// No description provided for @syncProcessingData.
  ///
  /// In en, this message translates to:
  /// **'Processing cards & saving database...'**
  String get syncProcessingData;

  /// No description provided for @syncCheckingMedia.
  ///
  /// In en, this message translates to:
  /// **'Checking media files (images & audio)...'**
  String get syncCheckingMedia;

  /// No description provided for @syncDownloadingMediaProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading media ({downloaded}/{total})...'**
  String syncDownloadingMediaProgress(int downloaded, int total);

  /// No description provided for @syncCompressingUpload.
  ///
  /// In en, this message translates to:
  /// **'Compressing and preparing upload to AnkiWeb...'**
  String get syncCompressingUpload;

  /// No description provided for @syncUploadingCloud.
  ///
  /// In en, this message translates to:
  /// **'Uploading data to AnkiWeb Cloud...'**
  String get syncUploadingCloud;

  /// No description provided for @syncUploadComplete.
  ///
  /// In en, this message translates to:
  /// **'Upload complete!'**
  String get syncUploadComplete;

  /// No description provided for @syncSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb session expired. Please log in again.'**
  String get syncSessionExpired;

  /// No description provided for @syncNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get syncNoInternet;

  /// No description provided for @syncConflictDetected.
  ///
  /// In en, this message translates to:
  /// **'Conflict detected: Both AnkiWeb and this device have new study data.'**
  String get syncConflictDetected;

  /// No description provided for @trayOpenFlanki.
  ///
  /// In en, this message translates to:
  /// **'Open Flanki'**
  String get trayOpenFlanki;

  /// No description provided for @trayStudyNow.
  ///
  /// In en, this message translates to:
  /// **'Study Now'**
  String get trayStudyNow;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Quit Flanki'**
  String get trayExit;

  /// No description provided for @notificationDailyChannelName.
  ///
  /// In en, this message translates to:
  /// **'Study Reminder'**
  String get notificationDailyChannelName;

  /// No description provided for @notificationDailyChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily flashcard study reminders'**
  String get notificationDailyChannelDesc;

  /// No description provided for @notificationDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to study with Flanki! 🦉'**
  String get notificationDailyTitle;

  /// No description provided for @notificationDailyBodyDue.
  ///
  /// In en, this message translates to:
  /// **'You have {count} cards waiting for review today. Review now to remember longer!'**
  String notificationDailyBodyDue(int count);

  /// No description provided for @notificationDailyBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Spend 5 minutes a day with Flanki to keep your memory sharp!'**
  String get notificationDailyBodyGeneric;

  /// No description provided for @notificationStreakChannelName.
  ///
  /// In en, this message translates to:
  /// **'Streak Saver'**
  String get notificationStreakChannelName;

  /// No description provided for @notificationStreakChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Urgent reminder before midnight to protect your study streak'**
  String get notificationStreakChannelDesc;

  /// No description provided for @notificationStreakTitleActive.
  ///
  /// In en, this message translates to:
  /// **'Save your {count}-day streak! 🔥'**
  String notificationStreakTitleActive(int count);

  /// No description provided for @notificationStreakTitleInactive.
  ///
  /// In en, this message translates to:
  /// **'You haven\'\'t studied today! ⏳'**
  String get notificationStreakTitleInactive;

  /// No description provided for @notificationStreakBodyActive.
  ///
  /// In en, this message translates to:
  /// **'Only a few hours left before midnight! Study for 3 minutes to keep your streak.'**
  String get notificationStreakBodyActive;

  /// No description provided for @notificationStreakBodyInactive.
  ///
  /// In en, this message translates to:
  /// **'Spend a few minutes before the day ends to start a new streak!'**
  String get notificationStreakBodyInactive;

  /// No description provided for @notificationTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Flanki: Test Notification 🚀'**
  String get notificationTestTitle;

  /// No description provided for @notificationTestBody.
  ///
  /// In en, this message translates to:
  /// **'Notification system is working properly!'**
  String get notificationTestBody;

  /// No description provided for @settingsStudyReminders.
  ///
  /// In en, this message translates to:
  /// **'STUDY REMINDERS'**
  String get settingsStudyReminders;

  /// No description provided for @settingsDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Study Reminder'**
  String get settingsDailyReminder;

  /// No description provided for @settingsDailyReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified on time to build and keep your flashcard study habit'**
  String get settingsDailyReminderSubtitle;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get settingsReminderTime;

  /// No description provided for @settingsStreakSaver.
  ///
  /// In en, this message translates to:
  /// **'Streak Saver 🔥'**
  String get settingsStreakSaver;

  /// No description provided for @settingsStreakSaverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Urgent reminder before midnight if not yet studied. Automatically dismissed if studied today.'**
  String get settingsStreakSaverSubtitle;

  /// No description provided for @settingsMinimizeToTray.
  ///
  /// In en, this message translates to:
  /// **'Minimize to System Tray'**
  String get settingsMinimizeToTray;

  /// No description provided for @settingsMinimizeToTraySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Closing the window (X) minimizes Flanki to tray to keep background reminder timers active.'**
  String get settingsMinimizeToTraySubtitle;

  /// No description provided for @settingsLaunchAtStartup.
  ///
  /// In en, this message translates to:
  /// **'Launch at System Startup'**
  String get settingsLaunchAtStartup;

  /// No description provided for @settingsLaunchAtStartupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically start Flanki in background when logging into your computer.'**
  String get settingsLaunchAtStartupSubtitle;

  /// No description provided for @syncSuccessWithMedia.
  ///
  /// In en, this message translates to:
  /// **'Successfully downloaded {deckCount} decks, {cardCount} cards{media} from AnkiWeb.'**
  String syncSuccessWithMedia(int deckCount, int cardCount, String media);

  /// No description provided for @syncMediaCountPart.
  ///
  /// In en, this message translates to:
  /// **' and {count} media files'**
  String syncMediaCountPart(int count);

  /// No description provided for @syncMediaSyncedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully synced {count} media files from AnkiWeb.'**
  String syncMediaSyncedSuccess(int count);

  /// No description provided for @syncCollectionAndMediaUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Deck collection and media are already in sync with AnkiWeb Cloud.'**
  String get syncCollectionAndMediaUpToDate;

  /// No description provided for @syncFirstTime.
  ///
  /// In en, this message translates to:
  /// **'First-time initial sync.'**
  String get syncFirstTime;

  /// No description provided for @syncLocalChangesToPush.
  ///
  /// In en, this message translates to:
  /// **'This device has new study progress ready to push to AnkiWeb.'**
  String get syncLocalChangesToPush;

  /// No description provided for @syncRemoteChangesToPull.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb has newer study progress from another device ready to pull.'**
  String get syncRemoteChangesToPull;

  /// No description provided for @syncAlreadyFullySynced.
  ///
  /// In en, this message translates to:
  /// **'Data between this device and AnkiWeb is already fully synchronized.'**
  String get syncAlreadyFullySynced;

  /// No description provided for @syncUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully uploaded all collection data & review history to AnkiWeb Cloud.'**
  String get syncUploadSuccess;

  /// No description provided for @syncNoMediaChanges.
  ///
  /// In en, this message translates to:
  /// **'No new media changes.'**
  String get syncNoMediaChanges;

  /// No description provided for @syncAllMediaUpToDate.
  ///
  /// In en, this message translates to:
  /// **'All media files are up to date.'**
  String get syncAllMediaUpToDate;

  /// No description provided for @syncMediaDownloadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully downloaded {count} media files from AnkiWeb.'**
  String syncMediaDownloadedSuccess(int count);

  /// No description provided for @syncServerError.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb server error ({statusCode}): {message}'**
  String syncServerError(int statusCode, String message);

  /// No description provided for @syncCheckStatusServerError.
  ///
  /// In en, this message translates to:
  /// **'Server status check error ({statusCode}).'**
  String syncCheckStatusServerError(int statusCode);

  /// No description provided for @syncCheckError.
  ///
  /// In en, this message translates to:
  /// **'Sync check error: {error}'**
  String syncCheckError(String error);

  /// No description provided for @syncUploadError.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb upload error: {error}'**
  String syncUploadError(String error);

  /// No description provided for @syncMediaError.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb media sync error: {error}'**
  String syncMediaError(String error);

  /// No description provided for @syncMediaBatchError.
  ///
  /// In en, this message translates to:
  /// **'Media batch download error ({range}): {statusCode} {message}'**
  String syncMediaBatchError(String range, int statusCode, String message);

  /// No description provided for @syncCollectionError.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb sync error: {error}'**
  String syncCollectionError(String error);

  /// No description provided for @cramDeckTitlePrefix.
  ///
  /// In en, this message translates to:
  /// **'⚡ Cram: {name}'**
  String cramDeckTitlePrefix(String name);

  /// No description provided for @cramDeckTitleWithTag.
  ///
  /// In en, this message translates to:
  /// **'⚡ Cram: {name} (#{tag})'**
  String cramDeckTitleWithTag(String name, String tag);

  /// No description provided for @grammarAcademicTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic Grammar'**
  String get grammarAcademicTitle;

  /// No description provided for @grammarClearGhostsButton.
  ///
  /// In en, this message translates to:
  /// **'Clear {count} Ghost Errors'**
  String grammarClearGhostsButton(int count);

  /// No description provided for @grammarMetricTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total Units'**
  String get grammarMetricTotalUnits;

  /// No description provided for @grammarMetricCompletedExercises.
  ///
  /// In en, this message translates to:
  /// **'Completed Exercises'**
  String get grammarMetricCompletedExercises;

  /// No description provided for @grammarMetricDueGhosts.
  ///
  /// In en, this message translates to:
  /// **'Due / Ghost'**
  String get grammarMetricDueGhosts;

  /// No description provided for @grammarSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search units, tenses, structures...'**
  String get grammarSearchPlaceholder;

  /// No description provided for @grammarFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String grammarFilterAll(int count);

  /// No description provided for @grammarTheoryButton.
  ///
  /// In en, this message translates to:
  /// **'Theory'**
  String get grammarTheoryButton;

  /// No description provided for @grammarPracticeButton.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get grammarPracticeButton;

  /// No description provided for @grammarMasteryPercentage.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% Mastery'**
  String grammarMasteryPercentage(String percentage);

  /// No description provided for @grammarCompletedProgress.
  ///
  /// In en, this message translates to:
  /// **'Completed: {completed} / {total}'**
  String grammarCompletedProgress(int completed, int total);

  /// No description provided for @grammarErrorLoadCatalog.
  ///
  /// In en, this message translates to:
  /// **'Failed to load grammar catalog: {error}'**
  String grammarErrorLoadCatalog(String error);

  /// No description provided for @grammarTheoryScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit Theory'**
  String get grammarTheoryScreenTitle;

  /// No description provided for @grammarPracticeCountButton.
  ///
  /// In en, this message translates to:
  /// **'Practice ({count} Qs)'**
  String grammarPracticeCountButton(int count);

  /// No description provided for @grammarCoreConceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Core Native Mindset'**
  String get grammarCoreConceptTitle;

  /// No description provided for @grammarFormulasTitle.
  ///
  /// In en, this message translates to:
  /// **'Syntax & Formulas'**
  String get grammarFormulasTitle;

  /// No description provided for @grammarCommonTrapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Classic Exam Traps'**
  String get grammarCommonTrapsTitle;

  /// No description provided for @grammarExtraGuidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Deep Dive Guides'**
  String get grammarExtraGuidesTitle;

  /// No description provided for @grammarUnitNotFound.
  ///
  /// In en, this message translates to:
  /// **'Grammar unit not found.'**
  String get grammarUnitNotFound;

  /// No description provided for @grammarErrorLoadUnit.
  ///
  /// In en, this message translates to:
  /// **'Failed to load unit: {error}'**
  String grammarErrorLoadUnit(String error);

  /// No description provided for @grammarPracticeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Grammar Practice'**
  String get grammarPracticeScreenTitle;

  /// No description provided for @grammarGhostReviewScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Ghost Review Challenge'**
  String get grammarGhostReviewScreenTitle;

  /// No description provided for @grammarQuestionCounter.
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String grammarQuestionCounter(int current, int total);

  /// No description provided for @grammarExitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Practice Session?'**
  String get grammarExitDialogTitle;

  /// No description provided for @grammarExitDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Your progress for completed questions has been saved into FSRS. Are you sure you want to exit now?'**
  String get grammarExitDialogContent;

  /// No description provided for @grammarContinueStudying.
  ///
  /// In en, this message translates to:
  /// **'Keep Practicing'**
  String get grammarContinueStudying;

  /// No description provided for @grammarExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get grammarExitConfirm;

  /// No description provided for @grammarPracticeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Session Summary'**
  String get grammarPracticeSummaryTitle;

  /// No description provided for @grammarGhostChallengeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Ghost Challenge Completed!'**
  String get grammarGhostChallengeCompleted;

  /// No description provided for @grammarPerfectScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Brilliant! 100% Perfect!'**
  String get grammarPerfectScoreTitle;

  /// No description provided for @grammarUnitSessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lesson Completed!'**
  String get grammarUnitSessionCompleted;

  /// No description provided for @grammarGhostChallengeCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You reviewed all previously failed questions.'**
  String get grammarGhostChallengeCompletedSubtitle;

  /// No description provided for @grammarUnitSessionCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'FSRS v4.5 memory intervals have been updated in your brain.'**
  String get grammarUnitSessionCompletedSubtitle;

  /// No description provided for @grammarStatCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct Answers'**
  String get grammarStatCorrectCount;

  /// No description provided for @grammarStatAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get grammarStatAccuracy;

  /// No description provided for @grammarStatGhostsToFix.
  ///
  /// In en, this message translates to:
  /// **'Ghosts to Fix'**
  String get grammarStatGhostsToFix;

  /// No description provided for @grammarFixGhostsNow.
  ///
  /// In en, this message translates to:
  /// **'Fix Weaknesses Now ({count} ghosts)'**
  String grammarFixGhostsNow(int count);

  /// No description provided for @grammarBackToCatalog.
  ///
  /// In en, this message translates to:
  /// **'Back to Catalog'**
  String get grammarBackToCatalog;

  /// No description provided for @grammarRestartSession.
  ///
  /// In en, this message translates to:
  /// **'Practice Again'**
  String get grammarRestartSession;

  /// No description provided for @grammarAnswerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct! Great job!'**
  String get grammarAnswerCorrect;

  /// No description provided for @grammarAnswerIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect — Remember this trap!'**
  String get grammarAnswerIncorrect;

  /// No description provided for @grammarSectionTranslation.
  ///
  /// In en, this message translates to:
  /// **'Sentence Translation'**
  String get grammarSectionTranslation;

  /// No description provided for @grammarSectionKeySignal.
  ///
  /// In en, this message translates to:
  /// **'Key Recognition Signal'**
  String get grammarSectionKeySignal;

  /// No description provided for @grammarSectionRule.
  ///
  /// In en, this message translates to:
  /// **'Native Grammar Rule'**
  String get grammarSectionRule;

  /// No description provided for @grammarSectionWhyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Detailed Explanation'**
  String get grammarSectionWhyCorrect;

  /// No description provided for @grammarSectionDistractors.
  ///
  /// In en, this message translates to:
  /// **'Exam Distractor Breakdown'**
  String get grammarSectionDistractors;

  /// No description provided for @grammarSectionTranscript.
  ///
  /// In en, this message translates to:
  /// **'Audio Transcript'**
  String get grammarSectionTranscript;

  /// No description provided for @grammarNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next Question'**
  String get grammarNextQuestion;

  /// No description provided for @grammarViewResults.
  ///
  /// In en, this message translates to:
  /// **'View Summary'**
  String get grammarViewResults;

  /// No description provided for @grammarErrorIdInstruction.
  ///
  /// In en, this message translates to:
  /// **'Find 1 grammatical error among [A], [B], [C], [D]'**
  String get grammarErrorIdInstruction;

  /// No description provided for @grammarClozeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Fill in the correct form of the word in the blank'**
  String get grammarClozeInstruction;

  /// No description provided for @grammarClozePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter correct word/phrase...'**
  String get grammarClozePlaceholder;

  /// No description provided for @grammarClozeSubmittedCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get grammarClozeSubmittedCorrect;

  /// No description provided for @grammarClozeSubmittedIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect!'**
  String get grammarClozeSubmittedIncorrect;

  /// No description provided for @grammarClozeYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: \"{answer}\"'**
  String grammarClozeYourAnswer(String answer);

  /// No description provided for @grammarClozeStandardAnswer.
  ///
  /// In en, this message translates to:
  /// **'Standard answer: '**
  String get grammarClozeStandardAnswer;

  /// No description provided for @grammarClozeBlank.
  ///
  /// In en, this message translates to:
  /// **'(Blank)'**
  String get grammarClozeBlank;

  /// No description provided for @grammarTypeChoice.
  ///
  /// In en, this message translates to:
  /// **'MULTIPLE CHOICE'**
  String get grammarTypeChoice;

  /// No description provided for @grammarTypeErrorId.
  ///
  /// In en, this message translates to:
  /// **'FIND THE ERROR'**
  String get grammarTypeErrorId;

  /// No description provided for @grammarTypeCloze.
  ///
  /// In en, this message translates to:
  /// **'FILL IN THE BLANK'**
  String get grammarTypeCloze;

  /// No description provided for @grammarTypeListening.
  ///
  /// In en, this message translates to:
  /// **'LISTENING'**
  String get grammarTypeListening;

  /// No description provided for @grammarLevelFoundation.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get grammarLevelFoundation;

  /// No description provided for @grammarLevelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get grammarLevelIntermediate;

  /// No description provided for @grammarLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get grammarLevelAdvanced;

  /// No description provided for @grammarTabConcept.
  ///
  /// In en, this message translates to:
  /// **'Concept'**
  String get grammarTabConcept;

  /// No description provided for @grammarTabFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas'**
  String get grammarTabFormulas;

  /// No description provided for @grammarTabTraps.
  ///
  /// In en, this message translates to:
  /// **'Traps'**
  String get grammarTabTraps;

  /// No description provided for @grammarTabGuides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get grammarTabGuides;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get audioPlay;

  /// No description provided for @audioStop.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get audioStop;

  /// No description provided for @privacyPolicyTagline.
  ///
  /// In en, this message translates to:
  /// **'Local-First • Zero Tracking • Open Source'**
  String get privacyPolicyTagline;

  /// No description provided for @privacySection1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Local-First Storage'**
  String get privacySection1Title;

  /// No description provided for @privacySection1Content.
  ///
  /// In en, this message translates to:
  /// **'All your decks, flashcards, study schedules, and review history are stored locally on your device via SQLite. Flanki does not transmit your personal flashcard content to any developer servers.'**
  String get privacySection1Content;

  /// No description provided for @privacySection2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Zero Tracking & No Ads'**
  String get privacySection2Title;

  /// No description provided for @privacySection2Content.
  ///
  /// In en, this message translates to:
  /// **'We do not integrate any third-party tracking frameworks, behavioral analytics SDKs (e.g., Google Analytics, Firebase, Sentry), or advertising networks. We do not sell or monetize your personal data.'**
  String get privacySection2Content;

  /// No description provided for @privacySection3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Optional AnkiWeb Sync'**
  String get privacySection3Title;

  /// No description provided for @privacySection3Content.
  ///
  /// In en, this message translates to:
  /// **'If you choose to log in and synchronize with AnkiWeb, your credentials and collection data are transmitted directly between your device and official AnkiWeb servers over encrypted HTTPS. Authentication tokens are saved in platform-native secure vaults (Android Keystore, iOS Keychain, Windows DPAPI). We never store or access your password.'**
  String get privacySection3Content;

  /// No description provided for @privacySection4Title.
  ///
  /// In en, this message translates to:
  /// **'4. App Update Checks'**
  String get privacySection4Title;

  /// No description provided for @privacySection4Content.
  ///
  /// In en, this message translates to:
  /// **'Flanki periodically checks the public GitHub Releases API to notify you when a new version is available. No user-identifying information or device fingerprints are sent during update checks.'**
  String get privacySection4Content;

  /// No description provided for @privacySection5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Local Notifications'**
  String get privacySection5Title;

  /// No description provided for @privacySection5Content.
  ///
  /// In en, this message translates to:
  /// **'Daily study reminders and streak notifications are scheduled strictly on your local device. No remote push notification servers are used.'**
  String get privacySection5Content;

  /// No description provided for @privacySection6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Data Control & Deletion'**
  String get privacySection6Title;

  /// No description provided for @privacySection6Content.
  ///
  /// In en, this message translates to:
  /// **'You retain 100% control of your data. You can delete decks, clear app data, or uninstall the app at any time to instantly remove all stored content.'**
  String get privacySection6Content;

  /// No description provided for @privacySection7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Full Policy & Source Code'**
  String get privacySection7Title;

  /// No description provided for @privacySection7Content.
  ///
  /// In en, this message translates to:
  /// **'Flanki is an open-source project. You can inspect our complete source code and read our full legal Privacy Policy at: https://github.com/zoroneo/flanki'**
  String get privacySection7Content;

  /// No description provided for @grammarTableOfContents.
  ///
  /// In en, this message translates to:
  /// **'Table of Contents'**
  String get grammarTableOfContents;

  /// No description provided for @grammarShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts & Guide'**
  String get grammarShortcutsTitle;

  /// No description provided for @grammarShortcutSelectCheck.
  ///
  /// In en, this message translates to:
  /// **'Select & check option'**
  String get grammarShortcutSelectCheck;

  /// No description provided for @grammarShortcutNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get grammarShortcutNextQuestion;

  /// No description provided for @grammarPracticeTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Tip'**
  String get grammarPracticeTipTitle;

  /// No description provided for @grammarTipChoice.
  ///
  /// In en, this message translates to:
  /// **'Carefully read the sentence and look for keywords or tense markers before picking an option.'**
  String get grammarTipChoice;

  /// No description provided for @grammarTipErrorId.
  ///
  /// In en, this message translates to:
  /// **'Identify the grammatically incorrect segment among underlined parts A, B, C, D.'**
  String get grammarTipErrorId;

  /// No description provided for @grammarTipCloze.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank with the appropriate word to make the sentence grammatically complete.'**
  String get grammarTipCloze;

  /// No description provided for @grammarGhostsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Ghost'**
  String grammarGhostsCount(int count);

  /// No description provided for @grammarUnitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Units'**
  String grammarUnitsCount(int count);

  /// No description provided for @grammarBadgeDue.
  ///
  /// In en, this message translates to:
  /// **'{count} Due'**
  String grammarBadgeDue(int count);

  /// No description provided for @grammarOptionBadge.
  ///
  /// In en, this message translates to:
  /// **'Option {letter}'**
  String grammarOptionBadge(String letter);

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download installer'**
  String get updateDownloadFailed;

  /// No description provided for @desktopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop • Zinc'**
  String get desktopSubtitle;

  /// No description provided for @rslibLinked.
  ///
  /// In en, this message translates to:
  /// **'rslib (Linked)'**
  String get rslibLinked;

  /// Fallback text for unknown status or error
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @flankiCloud.
  ///
  /// In en, this message translates to:
  /// **'Flanki Cloud'**
  String get flankiCloud;

  /// No description provided for @cloudSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic real-time sync across devices with zero data loss'**
  String get cloudSyncSubtitle;

  /// No description provided for @signInCloud.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Cloud'**
  String get signInCloud;

  /// No description provided for @signUpCloud.
  ///
  /// In en, this message translates to:
  /// **'Create Cloud Account'**
  String get signUpCloud;

  /// No description provided for @cloudNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Cloud Account Not Connected'**
  String get cloudNotConnected;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count} changes pending'**
  String pendingChanges(int count);

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account created and signed in successfully.'**
  String get authSuccessSubtitle;

  /// No description provided for @examBank.
  ///
  /// In en, this message translates to:
  /// **'Exam Bank'**
  String get examBank;

  /// No description provided for @wrongNotebook.
  ///
  /// In en, this message translates to:
  /// **'Mistake Notebook'**
  String get wrongNotebook;

  /// No description provided for @searchExamsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search exams by title or level...'**
  String get searchExamsPlaceholder;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @allCountFilter.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allCountFilter(int count);

  /// No description provided for @examDurationAndQuestions.
  ///
  /// In en, this message translates to:
  /// **'{duration} mins • {count} questions'**
  String examDurationAndQuestions(int duration, int count);

  /// No description provided for @downloadExam.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadExam;

  /// No description provided for @downloadingExam.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloadingExam;

  /// No description provided for @takeExam.
  ///
  /// In en, this message translates to:
  /// **'Start Exam'**
  String get takeExam;

  /// No description provided for @noExamsFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching exams found'**
  String get noExamsFoundTitle;

  /// No description provided for @noExamsFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search terms or category filters.'**
  String get noExamsFoundDesc;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @examNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions found in this exam paper'**
  String get examNoQuestions;

  /// No description provided for @submitExam.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitExam;

  /// No description provided for @submitExamNow.
  ///
  /// In en, this message translates to:
  /// **'Submit Now'**
  String get submitExamNow;

  /// No description provided for @continueExam.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueExam;

  /// No description provided for @previousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousQuestion;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextQuestion;

  /// No description provided for @questionListTitle.
  ///
  /// In en, this message translates to:
  /// **'Question Overview'**
  String get questionListTitle;

  /// No description provided for @readingPassage.
  ///
  /// In en, this message translates to:
  /// **'Reading Passage:'**
  String get readingPassage;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @questionNumberPrefix.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String questionNumberPrefix(int number);

  /// No description provided for @confirmSubmitExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Exam Submission?'**
  String get confirmSubmitExamTitle;

  /// No description provided for @confirmSubmitUnfinished.
  ///
  /// In en, this message translates to:
  /// **'You have {count} unanswered question(s). Are you sure you want to submit now?'**
  String confirmSubmitUnfinished(int count);

  /// No description provided for @confirmSubmitFinished.
  ///
  /// In en, this message translates to:
  /// **'You have answered all questions. Submit for grading?'**
  String get confirmSubmitFinished;

  /// No description provided for @confirmExitExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Exam?'**
  String get confirmExitExamTitle;

  /// No description provided for @confirmExitExamDesc.
  ///
  /// In en, this message translates to:
  /// **'If you leave now, your current answers will not be saved.'**
  String get confirmExitExamDesc;

  /// No description provided for @stayInExam.
  ///
  /// In en, this message translates to:
  /// **'Stay in Exam'**
  String get stayInExam;

  /// No description provided for @exitExam.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitExam;

  /// No description provided for @examResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Result'**
  String get examResultTitle;

  /// No description provided for @examResultNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exam submission result not found'**
  String get examResultNotFound;

  /// No description provided for @backToCatalog.
  ///
  /// In en, this message translates to:
  /// **'Back to Catalog'**
  String get backToCatalog;

  /// No description provided for @examPassed.
  ///
  /// In en, this message translates to:
  /// **'PASSED'**
  String get examPassed;

  /// No description provided for @examFailed.
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get examFailed;

  /// No description provided for @examScorePoints.
  ///
  /// In en, this message translates to:
  /// **'{score} Pts'**
  String examScorePoints(int score);

  /// No description provided for @correctCountStat.
  ///
  /// In en, this message translates to:
  /// **'Correct Answers'**
  String get correctCountStat;

  /// No description provided for @durationStat.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get durationStat;

  /// No description provided for @passingScoreStat.
  ///
  /// In en, this message translates to:
  /// **'Passing Score'**
  String get passingScoreStat;

  /// No description provided for @retakeExam.
  ///
  /// In en, this message translates to:
  /// **'Retake Exam'**
  String get retakeExam;

  /// No description provided for @questionDetails.
  ///
  /// In en, this message translates to:
  /// **'Question & Answer Details'**
  String get questionDetails;

  /// No description provided for @correctBadge.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctBadge;

  /// No description provided for @incorrectBadge.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrectBadge;

  /// No description provided for @explanationPrefix.
  ///
  /// In en, this message translates to:
  /// **'Explanation: {exp}'**
  String explanationPrefix(String exp);

  /// No description provided for @examPrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam: {examId}'**
  String examPrefixLabel(String examId);

  /// No description provided for @selectedAnswerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Selected: {answer}'**
  String selectedAnswerPrefix(String answer);

  /// No description provided for @reviewMistakeButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewMistakeButton;

  /// No description provided for @masteredMistakeButton.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get masteredMistakeButton;

  /// No description provided for @noWrongQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No mistakes recorded!'**
  String get noWrongQuestionsTitle;

  /// No description provided for @noWrongQuestionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Great job! You have zero recorded mistakes or all have been mastered.'**
  String get noWrongQuestionsDesc;

  /// No description provided for @ankiWebLegacy.
  ///
  /// In en, this message translates to:
  /// **'AnkiWeb (Legacy)'**
  String get ankiWebLegacy;

  /// No description provided for @unansweredPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'(Unanswered)'**
  String get unansweredPlaceholder;

  /// No description provided for @examCategoryJlpt.
  ///
  /// In en, this message translates to:
  /// **'JLPT'**
  String get examCategoryJlpt;

  /// No description provided for @examCategoryToeic.
  ///
  /// In en, this message translates to:
  /// **'TOEIC'**
  String get examCategoryToeic;

  /// No description provided for @examCategoryIelts.
  ///
  /// In en, this message translates to:
  /// **'IELTS'**
  String get examCategoryIelts;

  /// No description provided for @examCategoryThptqg.
  ///
  /// In en, this message translates to:
  /// **'National High School Exam'**
  String get examCategoryThptqg;

  /// No description provided for @examCategoryGrammarTest.
  ///
  /// In en, this message translates to:
  /// **'Grammar Mastery Test'**
  String get examCategoryGrammarTest;

  /// No description provided for @examCategoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Exam'**
  String get examCategoryCustom;

  /// No description provided for @wrongStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New Mistake'**
  String get wrongStatusNew;

  /// No description provided for @wrongStatusReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get wrongStatusReviewing;

  /// No description provided for @wrongStatusMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get wrongStatusMastered;

  /// No description provided for @grammarDifficultyRecognition.
  ///
  /// In en, this message translates to:
  /// **'Recognition'**
  String get grammarDifficultyRecognition;

  /// No description provided for @grammarDifficultyAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis & Traps'**
  String get grammarDifficultyAnalysis;

  /// No description provided for @grammarDifficultyProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get grammarDifficultyProduction;

  /// No description provided for @grammarCatTenses.
  ///
  /// In en, this message translates to:
  /// **'Tenses & Aspects'**
  String get grammarCatTenses;

  /// No description provided for @grammarCatVoice.
  ///
  /// In en, this message translates to:
  /// **'Passive Voice'**
  String get grammarCatVoice;

  /// No description provided for @grammarCatModals.
  ///
  /// In en, this message translates to:
  /// **'Modal Verbs'**
  String get grammarCatModals;

  /// No description provided for @grammarCatConditionals.
  ///
  /// In en, this message translates to:
  /// **'Conditionals'**
  String get grammarCatConditionals;

  /// No description provided for @grammarCatSubjunctive.
  ///
  /// In en, this message translates to:
  /// **'Subjunctive Mood'**
  String get grammarCatSubjunctive;

  /// No description provided for @grammarCatClauses.
  ///
  /// In en, this message translates to:
  /// **'Relative Clauses'**
  String get grammarCatClauses;

  /// No description provided for @grammarCatInversion.
  ///
  /// In en, this message translates to:
  /// **'Inversion'**
  String get grammarCatInversion;

  /// No description provided for @grammarCatVerbForms.
  ///
  /// In en, this message translates to:
  /// **'Gerund & Infinitive'**
  String get grammarCatVerbForms;

  /// No description provided for @grammarCatConjunctions.
  ///
  /// In en, this message translates to:
  /// **'Conjunctions'**
  String get grammarCatConjunctions;

  /// No description provided for @grammarCatSubjectVerbAgreement.
  ///
  /// In en, this message translates to:
  /// **'Subject-Verb Agreement'**
  String get grammarCatSubjectVerbAgreement;

  /// No description provided for @grammarCatComparisons.
  ///
  /// In en, this message translates to:
  /// **'Comparisons'**
  String get grammarCatComparisons;

  /// No description provided for @grammarCatArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get grammarCatArticles;

  /// No description provided for @grammarCatDeterminers.
  ///
  /// In en, this message translates to:
  /// **'Determiners'**
  String get grammarCatDeterminers;

  /// No description provided for @grammarCatPronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get grammarCatPronouns;

  /// No description provided for @grammarCatPrepositions.
  ///
  /// In en, this message translates to:
  /// **'Prepositions'**
  String get grammarCatPrepositions;

  /// No description provided for @grammarCatAdjectivesAdverbs.
  ///
  /// In en, this message translates to:
  /// **'Adjectives & Adverbs'**
  String get grammarCatAdjectivesAdverbs;

  /// No description provided for @grammarCatNounClauses.
  ///
  /// In en, this message translates to:
  /// **'Noun Clauses'**
  String get grammarCatNounClauses;

  /// No description provided for @grammarCatSentenceStructure.
  ///
  /// In en, this message translates to:
  /// **'Sentence Structure'**
  String get grammarCatSentenceStructure;

  /// No description provided for @grammarCatCausativeVerbs.
  ///
  /// In en, this message translates to:
  /// **'Causative Verbs'**
  String get grammarCatCausativeVerbs;

  /// No description provided for @grammarCatPhrasalVerbs.
  ///
  /// In en, this message translates to:
  /// **'Phrasal Verbs'**
  String get grammarCatPhrasalVerbs;

  /// No description provided for @grammarCatQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions & Tag Questions'**
  String get grammarCatQuestions;

  /// No description provided for @grammarCatEmphasis.
  ///
  /// In en, this message translates to:
  /// **'Emphasis & Cleft Sentences'**
  String get grammarCatEmphasis;

  /// No description provided for @grammarCatParallelStructure.
  ///
  /// In en, this message translates to:
  /// **'Parallelism'**
  String get grammarCatParallelStructure;

  /// No description provided for @grammarCatParticiples.
  ///
  /// In en, this message translates to:
  /// **'Participles'**
  String get grammarCatParticiples;

  /// No description provided for @grammarCatWordFormation.
  ///
  /// In en, this message translates to:
  /// **'Word Formation'**
  String get grammarCatWordFormation;

  /// No description provided for @grammarCatCollocations.
  ///
  /// In en, this message translates to:
  /// **'Collocations'**
  String get grammarCatCollocations;

  /// No description provided for @grammarCatCapstone.
  ///
  /// In en, this message translates to:
  /// **'Capstone Exam Mastery'**
  String get grammarCatCapstone;

  /// No description provided for @examNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exam paper not found or deleted.'**
  String get examNotFound;

  /// No description provided for @examLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load exam paper: {error}'**
  String examLoadFailed(String error);

  /// No description provided for @examSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit exam: {error}'**
  String examSubmitFailed(String error);

  /// No description provided for @examDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download exam paper: {error}'**
  String examDownloadFailed(String error);

  /// No description provided for @wrongStatusUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update question status: {error}'**
  String wrongStatusUpdateFailed(String error);

  /// Section title for learning tools in settings screen
  ///
  /// In en, this message translates to:
  /// **'Learning Tools'**
  String get learningTools;

  /// Tooltip for refresh action
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// Label for bookmarking a question
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bookmarkQuestion;

  /// Label when a question is bookmarked
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get bookmarkedQuestion;

  /// Error message when device has no network connection
  ///
  /// In en, this message translates to:
  /// **'Network connection is unavailable.'**
  String get networkUnavailable;

  /// Placeholder for email input
  ///
  /// In en, this message translates to:
  /// **'user@example.com'**
  String get authEmailPlaceholder;

  /// Placeholder for password input
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get authPasswordDots;

  /// Error message when user email is already in use
  ///
  /// In en, this message translates to:
  /// **'User already registered'**
  String get authUserAlreadyExists;

  /// Error message when user email is not yet confirmed
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed'**
  String get authEmailNotConfirmed;

  /// Error message when checking for app updates fails
  ///
  /// In en, this message translates to:
  /// **'Failed to check for updates'**
  String get updateCheckFailed;

  /// Error message when downloading update installer fails
  ///
  /// In en, this message translates to:
  /// **'Failed to download installer'**
  String get updateInstallFailed;

  /// Error message when APKG file format is corrupted or invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid APKG file format'**
  String get importApkgInvalidFormat;

  /// Button label for Google OAuth sign in
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Button label for Apple Sign In
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// Toast title for Apple Sign In under development
  ///
  /// In en, this message translates to:
  /// **'Feature in Progress'**
  String get authAppleInDevelopment;

  /// Toast subtitle for Apple Sign In under development
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple is currently under development and will be available in a future update.'**
  String get authAppleInDevelopmentDesc;

  /// Status text while waiting for OAuth completion in external browser
  ///
  /// In en, this message translates to:
  /// **'Waiting for authentication in browser...'**
  String get authWaitingBrowser;

  /// Telemetry log summary for successful sync
  ///
  /// In en, this message translates to:
  /// **'Pushed: {pushed} | Pulled: {pulled} | Media: {media}'**
  String syncCycleLog(int pushed, int pulled, int media);

  /// Button to expand full grammar theory details
  ///
  /// In en, this message translates to:
  /// **'Read detailed theory ({count} sections)'**
  String grammarReadDetailedTheory(int count);

  /// Header title for quick contrast matrix between tenses
  ///
  /// In en, this message translates to:
  /// **'Quick Contrast Matrix'**
  String get grammarQuickContrastTitle;

  /// Label for core nature in contrast matrix
  ///
  /// In en, this message translates to:
  /// **'Core Nature:'**
  String get grammarNatureLabel;

  /// Label for contrast example in contrast matrix
  ///
  /// In en, this message translates to:
  /// **'Contrast Example:'**
  String get grammarContrastExampleLabel;

  /// Example sentence display with quotes
  ///
  /// In en, this message translates to:
  /// **'Example: \"{example}\"'**
  String grammarExamplePrefix(String example);

  /// Nuance explainer prefix
  ///
  /// In en, this message translates to:
  /// **'→ Nuance: {nuance}'**
  String grammarNuancePrefix(String nuance);

  /// Label for past point on timeline
  ///
  /// In en, this message translates to:
  /// **'PAST'**
  String get grammarPastStation;

  /// Label for now point on timeline
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get grammarNowStation;

  /// Label for future point on timeline
  ///
  /// In en, this message translates to:
  /// **'FUTURE'**
  String get grammarFutureStation;

  /// Present Simple tense label
  ///
  /// In en, this message translates to:
  /// **'Present Simple'**
  String get grammarPresentSimple;

  /// Present Continuous tense label
  ///
  /// In en, this message translates to:
  /// **'Present Continuous'**
  String get grammarPresentContinuous;

  /// Nature of Present Simple
  ///
  /// In en, this message translates to:
  /// **'Static • Fixed • Permanent'**
  String get grammarPresentSimpleNature;

  /// Nature of Present Continuous
  ///
  /// In en, this message translates to:
  /// **'Dynamic • Temporary • In-progress'**
  String get grammarPresentContinuousNature;

  /// Meaning explanation for live in simple tense
  ///
  /// In en, this message translates to:
  /// **'Permanent residence / hometown'**
  String get grammarPresentSimpleMeaning;

  /// Meaning explanation for live in continuous tense
  ///
  /// In en, this message translates to:
  /// **'Temporary stay / liable to change'**
  String get grammarPresentContinuousMeaning;

  /// Title for quick reaction check CCQ
  ///
  /// In en, this message translates to:
  /// **'Quick Reaction Challenge'**
  String get grammarQuickCheckTitle;

  /// Scenario prompt for tense quick check
  ///
  /// In en, this message translates to:
  /// **'🎯 Scenario: You are on a 3-week business trip in Da Nang. Which sentence would you say to a new colleague?'**
  String get grammarQuickCheckPrompt;

  /// Feedback for incorrect choice in quick check
  ///
  /// In en, this message translates to:
  /// **'Incorrect! \"I live in Da Nang\" implies permanent residence. Because you are only on a 3-week business trip (temporary), use Present Continuous: \"I am living in Da Nang\".'**
  String get grammarQuickCheckIncorrectFeedback;

  /// Feedback for correct choice in quick check
  ///
  /// In en, this message translates to:
  /// **'Correct! Because a 3-week business trip is a short-term temporary situation, native speakers always use Present Continuous (\"am living\") instead of Present Simple.'**
  String get grammarQuickCheckCorrectFeedback;

  /// Title for interactive tense lab
  ///
  /// In en, this message translates to:
  /// **'Tense Lab: Live Experiment'**
  String get grammarTenseLabTitle;

  /// Instruction hint for timeline slider
  ///
  /// In en, this message translates to:
  /// **'Drag slider to shift time'**
  String get grammarDragToShiftTime;

  /// Button label for simple tense in lab
  ///
  /// In en, this message translates to:
  /// **'Simple (Permanent)'**
  String get grammarSimplePermanent;

  /// Button label for continuous tense in lab
  ///
  /// In en, this message translates to:
  /// **'Continuous (Temporary)'**
  String get grammarContinuousTemporary;

  /// Badge for dynamic aspect
  ///
  /// In en, this message translates to:
  /// **'⚡ Dynamic'**
  String get grammarDynamicAspect;

  /// Badge for stative aspect
  ///
  /// In en, this message translates to:
  /// **'🛡️ Stative'**
  String get grammarStativeAspect;

  /// Divider text separating social auth and email form
  ///
  /// In en, this message translates to:
  /// **'Or continue with email'**
  String get orContinueWithEmail;

  /// Title for selective deck sync management
  ///
  /// In en, this message translates to:
  /// **'Selective Deck Sync'**
  String get selectiveSyncTitle;

  /// Subtitle describing selective deck sync
  ///
  /// In en, this message translates to:
  /// **'Choose which decks sync to the cloud to save storage'**
  String get selectiveSyncSubtitle;

  /// Badge indicating deck is only stored locally
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get deckExcludedFromSync;

  /// Badge indicating deck sync is enabled
  ///
  /// In en, this message translates to:
  /// **'Sync enabled'**
  String get deckSyncActive;

  /// Title for cloud backup section
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup & Snapshot'**
  String get cloudBackupTitle;

  /// Subtitle for cloud backup section
  ///
  /// In en, this message translates to:
  /// **'Create or restore comprehensive .flanki snapshots'**
  String get cloudBackupSubtitle;

  /// Button to trigger immediate cloud backup
  ///
  /// In en, this message translates to:
  /// **'Back Up Now'**
  String get createBackupNow;

  /// Progress label during backup creation
  ///
  /// In en, this message translates to:
  /// **'Creating backup...'**
  String get backupCreating;

  /// Progress label during cloud upload
  ///
  /// In en, this message translates to:
  /// **'Uploading backup to cloud...'**
  String get backupUploading;

  /// Progress label during backup restoration
  ///
  /// In en, this message translates to:
  /// **'Restoring backup...'**
  String get backupRestoring;

  /// Progress label during local backup export
  ///
  /// In en, this message translates to:
  /// **'Exporting backup...'**
  String get backupExporting;

  /// Success message when backup succeeds
  ///
  /// In en, this message translates to:
  /// **'Backup created successfully!'**
  String get backupSuccess;

  /// Error message when backup fails
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(String error);

  /// Button to restore a backup
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreBackup;

  /// Dialog title confirming backup restore
  ///
  /// In en, this message translates to:
  /// **'Restore Snapshot?'**
  String get restoreConfirmTitle;

  /// Dialog body message confirming backup restore
  ///
  /// In en, this message translates to:
  /// **'This will merge or restore cards, decks, and media from this snapshot.'**
  String get restoreConfirmMessage;

  /// Success toast when restore finishes
  ///
  /// In en, this message translates to:
  /// **'Restored successfully!'**
  String get restoreSuccess;

  /// Error message when restore fails
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(String error);

  /// Button to export local backup file
  ///
  /// In en, this message translates to:
  /// **'Export .flanki file'**
  String get exportLocalBackup;

  /// Button to import local backup file
  ///
  /// In en, this message translates to:
  /// **'Import .flanki file'**
  String get importLocalBackup;

  /// Title for storage breakdown section
  ///
  /// In en, this message translates to:
  /// **'Storage Breakdown'**
  String get storageStatsTitle;

  /// Label for database records count and size
  ///
  /// In en, this message translates to:
  /// **'Database Records'**
  String get databaseStorage;

  /// Label for media storage
  ///
  /// In en, this message translates to:
  /// **'Media Storage'**
  String get mediaStorage;

  /// Label for cloud snapshots storage
  ///
  /// In en, this message translates to:
  /// **'Cloud Snapshots'**
  String get backupStorage;

  /// Label for total local storage used
  ///
  /// In en, this message translates to:
  /// **'Local Storage Used'**
  String get localStorageUsed;

  /// Button to open selective deck sync sheet
  ///
  /// In en, this message translates to:
  /// **'Manage Deck Sync'**
  String get manageDeckSync;

  /// Title for sync diagnostics bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Sync Diagnostics & Telemetry'**
  String get syncDiagnosticsTitle;

  /// Subtitle for sync diagnostics sheet
  ///
  /// In en, this message translates to:
  /// **'Real-time health metrics, circuit breaker, and bandwidth savings'**
  String get syncDiagnosticsSubtitle;

  /// KPI label for sync success rate
  ///
  /// In en, this message translates to:
  /// **'Success Rate'**
  String get syncSuccessRate;

  /// KPI label for average sync latency
  ///
  /// In en, this message translates to:
  /// **'Avg Latency'**
  String get syncAvgLatency;

  /// KPI label for total bandwidth transferred
  ///
  /// In en, this message translates to:
  /// **'Data Transferred'**
  String get syncBandwidthTransferred;

  /// KPI label for bandwidth saved by sparse optimization
  ///
  /// In en, this message translates to:
  /// **'Bandwidth Saved'**
  String get syncBandwidthSaved;

  /// Label for circuit breaker status
  ///
  /// In en, this message translates to:
  /// **'Circuit Breaker'**
  String get circuitBreakerStatus;

  /// Circuit breaker normal status
  ///
  /// In en, this message translates to:
  /// **'Healthy (Closed)'**
  String get circuitBreakerClosed;

  /// Circuit breaker tripped status
  ///
  /// In en, this message translates to:
  /// **'Tripped (Open)'**
  String get circuitBreakerOpen;

  /// Circuit breaker half-open status
  ///
  /// In en, this message translates to:
  /// **'Testing (Half-Open)'**
  String get circuitBreakerHalfOpen;

  /// Button to manually reset circuit breaker
  ///
  /// In en, this message translates to:
  /// **'Reset Breaker'**
  String get circuitBreakerReset;

  /// Toast message when breaker is reset
  ///
  /// In en, this message translates to:
  /// **'Circuit breaker reset to Healthy.'**
  String get circuitBreakerResetSuccess;

  /// Button to clear telemetry log
  ///
  /// In en, this message translates to:
  /// **'Clear Log'**
  String get clearTelemetryLogs;

  /// Title for recent sync log section
  ///
  /// In en, this message translates to:
  /// **'Recent Sync Cycles'**
  String get syncHistoryTitle;

  /// Empty state when no sync records exist
  ///
  /// In en, this message translates to:
  /// **'No sync cycles recorded yet.'**
  String get noSyncHistory;

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Flanki'**
  String get appTitle;

  /// No description provided for @themeZinc.
  ///
  /// In en, this message translates to:
  /// **'Zinc Theme'**
  String get themeZinc;

  /// No description provided for @fsrsOptimizerTitle.
  ///
  /// In en, this message translates to:
  /// **'FSRS Algorithm Optimizer'**
  String get fsrsOptimizerTitle;

  /// No description provided for @fsrsOptimizerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Train personal weights from review history'**
  String get fsrsOptimizerSubtitle;

  /// No description provided for @fsrsOptimizerMinReviewsRequired.
  ///
  /// In en, this message translates to:
  /// **'Requires at least {min} review logs (Current: {count})'**
  String fsrsOptimizerMinReviewsRequired(int min, int count);

  /// No description provided for @fsrsOptimizerReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to optimize ({count} review logs available)'**
  String fsrsOptimizerReady(int count);

  /// No description provided for @fsrsOptimizerStart.
  ///
  /// In en, this message translates to:
  /// **'Start Optimization'**
  String get fsrsOptimizerStart;

  /// No description provided for @fsrsOptimizerOptimizing.
  ///
  /// In en, this message translates to:
  /// **'Simulating review history & training weights...'**
  String get fsrsOptimizerOptimizing;

  /// No description provided for @fsrsOptimizerApply.
  ///
  /// In en, this message translates to:
  /// **'Apply Optimized Weights'**
  String get fsrsOptimizerApply;

  /// No description provided for @fsrsOptimizerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get fsrsOptimizerReset;

  /// No description provided for @fsrsOptimizerSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Personalized FSRS weights applied successfully!'**
  String get fsrsOptimizerSuccessToast;

  /// No description provided for @fsrsOptimizerResetToast.
  ///
  /// In en, this message translates to:
  /// **'FSRS weights restored to factory defaults.'**
  String get fsrsOptimizerResetToast;

  /// No description provided for @fsrsMetricsLogLoss.
  ///
  /// In en, this message translates to:
  /// **'Log-Loss (Cross-Entropy)'**
  String get fsrsMetricsLogLoss;

  /// No description provided for @fsrsMetricsRmse.
  ///
  /// In en, this message translates to:
  /// **'RMSE (Prediction Error)'**
  String get fsrsMetricsRmse;

  /// No description provided for @fsrsGroupInitialStability.
  ///
  /// In en, this message translates to:
  /// **'Initial Stabilities (Again / Hard / Good / Easy)'**
  String get fsrsGroupInitialStability;

  /// No description provided for @fsrsGroupDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Dynamics'**
  String get fsrsGroupDifficulty;

  /// No description provided for @fsrsGroupRecall.
  ///
  /// In en, this message translates to:
  /// **'Recall Stability Factors'**
  String get fsrsGroupRecall;

  /// No description provided for @fsrsGroupForget.
  ///
  /// In en, this message translates to:
  /// **'Forget Stability Factors'**
  String get fsrsGroupForget;

  /// No description provided for @fsrsGroupDecay.
  ///
  /// In en, this message translates to:
  /// **'Adjustments & Decay'**
  String get fsrsGroupDecay;

  /// No description provided for @fsrsWeightsCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom Weights'**
  String get fsrsWeightsCustomBadge;

  /// No description provided for @fsrsWeightsDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default Weights'**
  String get fsrsWeightsDefaultBadge;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @reviewedTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {done} / {total} cards today'**
  String reviewedTodayProgress(int done, int total);

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @sortDefault.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get sortDefault;

  /// No description provided for @sortDueDesc.
  ///
  /// In en, this message translates to:
  /// **'Most due cards'**
  String get sortDueDesc;

  /// No description provided for @sortTitleAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A-Z)'**
  String get sortTitleAsc;

  /// No description provided for @sortTotalDesc.
  ///
  /// In en, this message translates to:
  /// **'Most total cards'**
  String get sortTotalDesc;

  /// No description provided for @sortLastStudiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Recently studied'**
  String get sortLastStudiedDesc;

  /// No description provided for @reviewDeckAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewDeckAction;

  /// No description provided for @studyProgressCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} cards'**
  String studyProgressCounter(int current, int total);

  /// No description provided for @studyFrontLabel.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get studyFrontLabel;

  /// No description provided for @studyAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get studyAnswerLabel;

  /// No description provided for @studyHintPrefix.
  ///
  /// In en, this message translates to:
  /// **'Hint: {hint}'**
  String studyHintPrefix(String hint);

  /// No description provided for @studyStabilityShort.
  ///
  /// In en, this message translates to:
  /// **'Stability'**
  String get studyStabilityShort;

  /// No description provided for @studyDifficultyShort.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get studyDifficultyShort;

  /// No description provided for @studyLastStudiedNever.
  ///
  /// In en, this message translates to:
  /// **'Last studied: never'**
  String get studyLastStudiedNever;

  /// No description provided for @studyLastStudiedToday.
  ///
  /// In en, this message translates to:
  /// **'Last studied: today'**
  String get studyLastStudiedToday;

  /// No description provided for @studyLastStudiedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Last studied: {days}d'**
  String studyLastStudiedDaysAgo(int days);

  /// No description provided for @studyQueueSummary.
  ///
  /// In en, this message translates to:
  /// **'Queue: {due} due'**
  String studyQueueSummary(int due);

  /// No description provided for @studyQueueNewSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} new cards'**
  String studyQueueNewSummary(int count);

  /// No description provided for @studySwipeToRateHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe card left or right to rate quickly'**
  String get studySwipeToRateHint;

  /// No description provided for @flagRedLabel.
  ///
  /// In en, this message translates to:
  /// **'Red flag'**
  String get flagRedLabel;

  /// No description provided for @flagOrangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Orange flag'**
  String get flagOrangeLabel;

  /// No description provided for @flagGreenLabel.
  ///
  /// In en, this message translates to:
  /// **'Green flag'**
  String get flagGreenLabel;

  /// No description provided for @flagBlueLabel.
  ///
  /// In en, this message translates to:
  /// **'Blue flag'**
  String get flagBlueLabel;

  /// No description provided for @flagPinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Pink flag'**
  String get flagPinkLabel;

  /// No description provided for @flagTurquoiseLabel.
  ///
  /// In en, this message translates to:
  /// **'Cyan flag'**
  String get flagTurquoiseLabel;

  /// No description provided for @flagPurpleLabel.
  ///
  /// In en, this message translates to:
  /// **'Purple flag'**
  String get flagPurpleLabel;

  /// No description provided for @browserScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Card browser'**
  String get browserScreenTitle;

  /// No description provided for @browserCardCountPill.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String browserCardCountPill(int count);

  /// No description provided for @cardStateDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get cardStateDue;

  /// No description provided for @cardStateLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get cardStateLearning;

  /// No description provided for @cardStateNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get cardStateNew;

  /// No description provided for @cardStateMature.
  ///
  /// In en, this message translates to:
  /// **'Mature'**
  String get cardStateMature;

  /// No description provided for @cardStateSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get cardStateSuspended;

  /// No description provided for @dueTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dueTodayLabel;

  /// No description provided for @dueInDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'In {days}d'**
  String dueInDaysLabel(int days);

  /// No description provided for @notStudiedYetLabel.
  ///
  /// In en, this message translates to:
  /// **'Not studied'**
  String get notStudiedYetLabel;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortDueSoonest.
  ///
  /// In en, this message translates to:
  /// **'Due soonest'**
  String get sortDueSoonest;

  /// No description provided for @sortStabilityDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest stability'**
  String get sortStabilityDesc;

  /// No description provided for @sortDifficultyDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest difficulty'**
  String get sortDifficultyDesc;

  /// No description provided for @sortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Front (A-Z)'**
  String get sortAlphabetical;

  /// No description provided for @browserSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort cards'**
  String get browserSortTooltip;

  /// No description provided for @browserBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get browserBackTooltip;

  /// No description provided for @browserAddCardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add new card'**
  String get browserAddCardTooltip;

  /// No description provided for @editorTargetDeckLabel.
  ///
  /// In en, this message translates to:
  /// **'Target deck'**
  String get editorTargetDeckLabel;

  /// No description provided for @editorSelectDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Select deck'**
  String get editorSelectDeckTitle;

  /// No description provided for @editorFrontLabel.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get editorFrontLabel;

  /// No description provided for @editorBackNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Back & notes'**
  String get editorBackNotesLabel;

  /// No description provided for @editorOptionalForCloze.
  ///
  /// In en, this message translates to:
  /// **'Optional for Cloze'**
  String get editorOptionalForCloze;

  /// No description provided for @editorInsertClozeAction.
  ///
  /// In en, this message translates to:
  /// **'+ Cloze'**
  String get editorInsertClozeAction;

  /// No description provided for @editorClozeHint.
  ///
  /// In en, this message translates to:
  /// **'Highlight text and tap {action} to insert {syntax}.'**
  String editorClozeHint(String action, String syntax);

  /// No description provided for @editorClozeShortcutHint.
  ///
  /// In en, this message translates to:
  /// **'Select text and press Ctrl+Shift+C for Cloze'**
  String get editorClozeShortcutHint;

  /// No description provided for @editorClozeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Cloze'**
  String editorClozeCount(int count);

  /// No description provided for @editorCharCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chars'**
  String editorCharCount(int count);

  /// No description provided for @editorTagsHeader.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get editorTagsHeader;

  /// No description provided for @editorKeepDeckAndTags.
  ///
  /// In en, this message translates to:
  /// **'Keep deck and tags for next card'**
  String get editorKeepDeckAndTags;

  /// No description provided for @editorSaveAndAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Save & add next'**
  String get editorSaveAndAddAnother;

  /// No description provided for @editorCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close editor'**
  String get editorCloseTooltip;

  /// No description provided for @editorAttachImageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get editorAttachImageTooltip;

  /// No description provided for @editorAttachAudioTooltip.
  ///
  /// In en, this message translates to:
  /// **'Attach audio'**
  String get editorAttachAudioTooltip;

  /// No description provided for @editorRemoveMediaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove media'**
  String get editorRemoveMediaTooltip;

  /// No description provided for @grammarMasteredProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Mastered {done} / {total} questions'**
  String grammarMasteredProgressLabel(int done, int total);

  /// No description provided for @grammarGhostsAndDueSummary.
  ///
  /// In en, this message translates to:
  /// **'{ghosts} mistakes and {dues} due'**
  String grammarGhostsAndDueSummary(int ghosts, int dues);

  /// No description provided for @grammarReviewMistakesAction.
  ///
  /// In en, this message translates to:
  /// **'Review mistakes'**
  String get grammarReviewMistakesAction;

  /// No description provided for @grammarNoMistakesSummary.
  ///
  /// In en, this message translates to:
  /// **'No mistakes pending review'**
  String get grammarNoMistakesSummary;

  /// No description provided for @grammarNoMistakesHint.
  ///
  /// In en, this message translates to:
  /// **'Great progress across all grammar units'**
  String get grammarNoMistakesHint;

  /// No description provided for @grammarQuestionsCountPill.
  ///
  /// In en, this message translates to:
  /// **'{count} Qs'**
  String grammarQuestionsCountPill(int count);

  /// No description provided for @grammarMasteredBadge.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get grammarMasteredBadge;

  /// No description provided for @grammarMistakeCountPill.
  ///
  /// In en, this message translates to:
  /// **'{count} mistakes'**
  String grammarMistakeCountPill(int count);

  /// No description provided for @grammarDueCountPill.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String grammarDueCountPill(int count);

  /// No description provided for @grammarUnitsShortCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String grammarUnitsShortCount(int count);

  /// No description provided for @statsPeriodModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get statsPeriodModalTitle;

  /// No description provided for @statsPeriod7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get statsPeriod7Days;

  /// No description provided for @statsPeriod30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statsPeriod30Days;

  /// No description provided for @statsPeriod90Days.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get statsPeriod90Days;

  /// No description provided for @statsPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statsPeriodAll;

  /// No description provided for @statsRetentionFsrsLabel.
  ///
  /// In en, this message translates to:
  /// **'Retention rate (FSRS)'**
  String get statsRetentionFsrsLabel;

  /// No description provided for @statsStudyMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String statsStudyMinutes(int minutes);

  /// No description provided for @statsDeltaPositive.
  ///
  /// In en, this message translates to:
  /// **'+{delta} vs yesterday'**
  String statsDeltaPositive(int delta);

  /// No description provided for @statsDeltaNegative.
  ///
  /// In en, this message translates to:
  /// **'{delta} vs yesterday'**
  String statsDeltaNegative(int delta);

  /// No description provided for @statsAvgSecondsPerCard.
  ///
  /// In en, this message translates to:
  /// **'Avg {seconds}s / card'**
  String statsAvgSecondsPerCard(int seconds);

  /// No description provided for @statsStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statsStreakTitle;

  /// No description provided for @statsTotalReviewsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews in period'**
  String statsTotalReviewsInPeriod(int count);

  /// No description provided for @statsCardMaturityTitle.
  ///
  /// In en, this message translates to:
  /// **'Card maturity'**
  String get statsCardMaturityTitle;

  /// No description provided for @statsMatureDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Mature (21+ days)'**
  String get statsMatureDetailLabel;

  /// No description provided for @statsNewCardsLabel.
  ///
  /// In en, this message translates to:
  /// **'New cards'**
  String get statsNewCardsLabel;

  /// No description provided for @statsCountWithPercent.
  ///
  /// In en, this message translates to:
  /// **'{count} · {percent}%'**
  String statsCountWithPercent(int count, int percent);

  /// No description provided for @examFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get examFilterAll;

  /// No description provided for @examFilterWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get examFilterWrong;

  /// No description provided for @examFilterCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get examFilterCorrect;

  /// No description provided for @examFilterUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get examFilterUnanswered;

  /// No description provided for @examAllSections.
  ///
  /// In en, this message translates to:
  /// **'All sections'**
  String get examAllSections;

  /// No description provided for @examAccuracyStat.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get examAccuracyStat;

  /// No description provided for @examSectionBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Section breakdown'**
  String get examSectionBreakdown;

  /// No description provided for @examAnsweredProgress.
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered'**
  String examAnsweredProgress(int answered, int total);

  /// No description provided for @examReplayAudio.
  ///
  /// In en, this message translates to:
  /// **'Replay audio'**
  String get examReplayAudio;

  /// No description provided for @examUserPickLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get examUserPickLabel;

  /// No description provided for @examCorrectAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get examCorrectAnswerLabel;

  /// No description provided for @examFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No questions match this filter.'**
  String get examFilterEmpty;

  /// No description provided for @examPaletteLegendCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get examPaletteLegendCurrent;

  /// No description provided for @examPaletteLegendAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get examPaletteLegendAnswered;

  /// No description provided for @examPaletteLegendFlagged.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get examPaletteLegendFlagged;

  /// No description provided for @examShowPassage.
  ///
  /// In en, this message translates to:
  /// **'Show passage'**
  String get examShowPassage;

  /// No description provided for @examHidePassage.
  ///
  /// In en, this message translates to:
  /// **'Hide passage'**
  String get examHidePassage;

  /// No description provided for @wrongDrillStartCta.
  ///
  /// In en, this message translates to:
  /// **'Review {count} unmastered'**
  String wrongDrillStartCta(int count);

  /// No description provided for @wrongRepeatCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong {count}x'**
  String wrongRepeatCount(int count);

  /// No description provided for @wrongMoveToReviewingAction.
  ///
  /// In en, this message translates to:
  /// **'Move to Reviewing'**
  String get wrongMoveToReviewingAction;

  /// No description provided for @wrongAllFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wrongAllFilterLabel;

  /// No description provided for @wrongSidebarCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get wrongSidebarCategoryTitle;

  /// No description provided for @wrongSidebarPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{pending} / {total} to review'**
  String wrongSidebarPendingCount(int pending, int total);

  /// No description provided for @wrongSidebarTopExamLabel.
  ///
  /// In en, this message translates to:
  /// **'Most mistakes'**
  String get wrongSidebarTopExamLabel;

  /// No description provided for @wrongSidebarLastReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Last reviewed'**
  String get wrongSidebarLastReviewLabel;

  /// No description provided for @wrongSidebarAllQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'All questions'**
  String get wrongSidebarAllQuestionsLabel;

  /// No description provided for @wrongQuestionNumberSuffix.
  ///
  /// In en, this message translates to:
  /// **'{examTitle} · Q{number}'**
  String wrongQuestionNumberSuffix(String examTitle, int number);

  /// No description provided for @grammarCheatsheetButton.
  ///
  /// In en, this message translates to:
  /// **'Cheatsheet'**
  String get grammarCheatsheetButton;

  /// No description provided for @grammarCheatsheetTitle.
  ///
  /// In en, this message translates to:
  /// **'TOEIC Grammar Cheatsheet'**
  String get grammarCheatsheetTitle;

  /// No description provided for @grammarCheatsheetTabTables.
  ///
  /// In en, this message translates to:
  /// **'Reference Tables'**
  String get grammarCheatsheetTabTables;

  /// No description provided for @grammarCheatsheetTabFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas & Traps'**
  String get grammarCheatsheetTabFormulas;

  /// No description provided for @grammarCheatsheetSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Filter verbs, pairs, formulas...'**
  String get grammarCheatsheetSearchHint;

  /// No description provided for @grammarCheatsheetNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching entries found.'**
  String get grammarCheatsheetNoMatches;

  /// No description provided for @examCountPill.
  ///
  /// In en, this message translates to:
  /// **'{count} exams'**
  String examCountPill(int count);

  /// No description provided for @examWrongStripDesc.
  ///
  /// In en, this message translates to:
  /// **'{count} mistakes to review'**
  String examWrongStripDesc(int count);

  /// No description provided for @examReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get examReviewAction;

  /// No description provided for @examDownloadedBadge.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get examDownloadedBadge;

  /// No description provided for @examNotDownloadedBadge.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get examNotDownloadedBadge;

  /// No description provided for @examLatestScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Last: {score}/{total}'**
  String examLatestScoreLabel(int score, int total);

  /// No description provided for @vocabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Vocab Library'**
  String get vocabLibrary;

  /// No description provided for @vocabLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'ETS TOEIC 2023–2025 vocabulary by score band'**
  String get vocabLibrarySubtitle;

  /// No description provided for @vocabBandAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vocabBandAll;

  /// No description provided for @vocabBand500.
  ///
  /// In en, this message translates to:
  /// **'Core 500+'**
  String get vocabBand500;

  /// No description provided for @vocabBand650.
  ///
  /// In en, this message translates to:
  /// **'Intermediate 650+'**
  String get vocabBand650;

  /// No description provided for @vocabBand800.
  ///
  /// In en, this message translates to:
  /// **'Advanced 800+'**
  String get vocabBand800;

  /// No description provided for @vocabBandDictation.
  ///
  /// In en, this message translates to:
  /// **'Dictation'**
  String get vocabBandDictation;

  /// No description provided for @vocabAddDeck.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get vocabAddDeck;

  /// No description provided for @vocabDeckAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get vocabDeckAdded;

  /// No description provided for @vocabImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Added {added} cards to {title}'**
  String vocabImportSuccess(int added, String title);

  /// No description provided for @vocabImportAlreadyUpToDate.
  ///
  /// In en, this message translates to:
  /// **'{title} is already up to date'**
  String vocabImportAlreadyUpToDate(String title);

  /// No description provided for @vocabImportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import deck: {error}'**
  String vocabImportError(String error);

  /// No description provided for @vocabCardCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String vocabCardCount(int count);

  /// No description provided for @vocabLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vocabulary decks available in this band.'**
  String get vocabLibraryEmpty;

  /// No description provided for @vocabLibraryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load vocabulary library.'**
  String get vocabLibraryLoadError;

  /// No description provided for @vocabLibraryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get vocabLibraryRetry;

  /// No description provided for @statsForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Day Forecast'**
  String get statsForecastTitle;

  /// No description provided for @statsForecastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsForecastToday;

  /// No description provided for @grammarNextRecommendedLabel.
  ///
  /// In en, this message translates to:
  /// **'Next recommended'**
  String get grammarNextRecommendedLabel;

  /// No description provided for @grammarContinueLearningCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get grammarContinueLearningCta;

  /// No description provided for @grammarMicroLessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step lessons'**
  String get grammarMicroLessonsTitle;

  /// No description provided for @grammarMicroLessonStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current}/{total}'**
  String grammarMicroLessonStepLabel(int current, int total);

  /// No description provided for @grammarMicroLessonQuickCheckCta.
  ///
  /// In en, this message translates to:
  /// **'Quick check ({count})'**
  String grammarMicroLessonQuickCheckCta(int count);

  /// No description provided for @grammarMicroLessonDoneBadge.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get grammarMicroLessonDoneBadge;

  /// No description provided for @grammarMicroLessonSkipCta.
  ///
  /// In en, this message translates to:
  /// **'Skip step'**
  String get grammarMicroLessonSkipCta;

  /// No description provided for @grammarMicroLessonNextCta.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get grammarMicroLessonNextCta;

  /// No description provided for @grammarMicroLessonRetryBanner.
  ///
  /// In en, this message translates to:
  /// **'Retry missed questions to complete this step'**
  String get grammarMicroLessonRetryBanner;

  /// No description provided for @grammarMicroLessonTipLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick tip'**
  String get grammarMicroLessonTipLabel;

  /// No description provided for @grammarMicroLessonBreakdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get grammarMicroLessonBreakdownLabel;

  /// No description provided for @examModeModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose practice mode'**
  String get examModeModalTitle;

  /// No description provided for @examModeFullTest.
  ///
  /// In en, this message translates to:
  /// **'Full Test (200 questions)'**
  String get examModeFullTest;

  /// No description provided for @examModeFullTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard 120-minute timed exam with TOEIC 990 score'**
  String get examModeFullTestDesc;

  /// No description provided for @examModeByPart.
  ///
  /// In en, this message translates to:
  /// **'Practice by Part'**
  String get examModeByPart;

  /// No description provided for @examModeByPartDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more Parts (1–7) and custom time'**
  String get examModeByPartDesc;

  /// No description provided for @examModeTimerLabel.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get examModeTimerLabel;

  /// No description provided for @examModeUntimed.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get examModeUntimed;

  /// No description provided for @examModeStartCta.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get examModeStartCta;

  /// No description provided for @examModeResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished attempt'**
  String get examModeResumeTitle;

  /// No description provided for @examModeResumeDesc.
  ///
  /// In en, this message translates to:
  /// **'Question {current}/{total} · {time} left'**
  String examModeResumeDesc(int current, int total, String time);

  /// No description provided for @examModeResumeCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get examModeResumeCta;

  /// No description provided for @examModeRestartCta.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get examModeRestartCta;

  /// No description provided for @examPauseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get examPauseTooltip;

  /// No description provided for @examResumeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get examResumeTooltip;

  /// No description provided for @examPausedBanner.
  ///
  /// In en, this message translates to:
  /// **'Exam paused — progress saved'**
  String get examPausedBanner;

  /// No description provided for @examListeningScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Listening (LC)'**
  String get examListeningScoreLabel;

  /// No description provided for @examReadingScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading (RC)'**
  String get examReadingScoreLabel;

  /// No description provided for @examToeicTotalScore.
  ///
  /// In en, this message translates to:
  /// **'{score} / 990'**
  String examToeicTotalScore(int score);

  /// No description provided for @examWeakGrammarTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak Grammar to Review'**
  String get examWeakGrammarTitle;

  /// No description provided for @examWeakGrammarWrongCount.
  ///
  /// In en, this message translates to:
  /// **'{count} missed'**
  String examWeakGrammarWrongCount(int count);

  /// No description provided for @examWeakGrammarPracticeCta.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get examWeakGrammarPracticeCta;

  /// No description provided for @studyHubTitle.
  ///
  /// In en, this message translates to:
  /// **'TOEIC Study Hub'**
  String get studyHubTitle;

  /// No description provided for @studyHubTargetBandLabel.
  ///
  /// In en, this message translates to:
  /// **'Target {score}+'**
  String studyHubTargetBandLabel(int score);

  /// No description provided for @studyHubOverallProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% ready'**
  String studyHubOverallProgress(int percent);

  /// No description provided for @studyHubNextActionCta.
  ///
  /// In en, this message translates to:
  /// **'Continue now'**
  String get studyHubNextActionCta;

  /// No description provided for @studyHubActionVocabDue.
  ///
  /// In en, this message translates to:
  /// **'Review {count} due flashcards'**
  String studyHubActionVocabDue(int count);

  /// No description provided for @studyHubActionClearGhosts.
  ///
  /// In en, this message translates to:
  /// **'Fix {count} grammar mistakes'**
  String studyHubActionClearGhosts(int count);

  /// No description provided for @studyHubActionWrongNotebook.
  ///
  /// In en, this message translates to:
  /// **'Review {count} exam mistakes'**
  String studyHubActionWrongNotebook(int count);

  /// No description provided for @studyHubActionNextGrammar.
  ///
  /// In en, this message translates to:
  /// **'Study {title}'**
  String studyHubActionNextGrammar(String title);

  /// No description provided for @studyHubActionTakeExam.
  ///
  /// In en, this message translates to:
  /// **'Take a TOEIC practice test'**
  String get studyHubActionTakeExam;

  /// No description provided for @studyHubPillarVocab.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get studyHubPillarVocab;

  /// No description provided for @studyHubPillarGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get studyHubPillarGrammar;

  /// No description provided for @studyHubPillarExam.
  ///
  /// In en, this message translates to:
  /// **'Mock Exams'**
  String get studyHubPillarExam;

  /// No description provided for @studyHubVocabMetric.
  ///
  /// In en, this message translates to:
  /// **'{mature} mature · {due} due'**
  String studyHubVocabMetric(int mature, int due);

  /// No description provided for @studyHubGrammarMetric.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} exercises'**
  String studyHubGrammarMetric(int done, int total);

  /// No description provided for @studyHubExamMetric.
  ///
  /// In en, this message translates to:
  /// **'Best {score}/{target} · {wrongs} mistakes'**
  String studyHubExamMetric(int score, int target, int wrongs);

  /// No description provided for @studyHubBannerCta.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get studyHubBannerCta;

  /// No description provided for @grammarTabLessons.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step'**
  String get grammarTabLessons;

  /// No description provided for @grammarTabCompareTraps.
  ///
  /// In en, this message translates to:
  /// **'Exam Traps'**
  String get grammarTabCompareTraps;

  /// No description provided for @grammarTabReference.
  ///
  /// In en, this message translates to:
  /// **'Formulas & Guide'**
  String get grammarTabReference;

  /// No description provided for @studyHubActionPracticeWeakPart.
  ///
  /// In en, this message translates to:
  /// **'Drill Part {part} ({accuracy}%)'**
  String studyHubActionPracticeWeakPart(int part, int accuracy);

  /// No description provided for @examAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'TOEIC Exam Analytics'**
  String get examAnalyticsTitle;

  /// No description provided for @examAnalyticsTabTrend.
  ///
  /// In en, this message translates to:
  /// **'990 Trend'**
  String get examAnalyticsTabTrend;

  /// No description provided for @examAnalyticsTabParts.
  ///
  /// In en, this message translates to:
  /// **'Part 1–7'**
  String get examAnalyticsTabParts;

  /// No description provided for @examAnalyticsPaceChip.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s / q'**
  String examAnalyticsPaceChip(int seconds);

  /// No description provided for @examAnalyticsPaceBenchmark.
  ///
  /// In en, this message translates to:
  /// **'ETS {seconds}s'**
  String examAnalyticsPaceBenchmark(int seconds);

  /// No description provided for @examAnalyticsEmptyTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'No Full Test yet'**
  String get examAnalyticsEmptyTrendTitle;

  /// No description provided for @examAnalyticsEmptyTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Complete a 200-question TOEIC Full Test to track your LC/RC score curve.'**
  String get examAnalyticsEmptyTrendBody;

  /// No description provided for @examAnalyticsTakeFullTestCta.
  ///
  /// In en, this message translates to:
  /// **'Go to Exams'**
  String get examAnalyticsTakeFullTestCta;

  /// No description provided for @examAnalyticsLatestScore.
  ///
  /// In en, this message translates to:
  /// **'Latest score'**
  String get examAnalyticsLatestScore;

  /// No description provided for @examAnalyticsListeningShort.
  ///
  /// In en, this message translates to:
  /// **'LC'**
  String get examAnalyticsListeningShort;

  /// No description provided for @examAnalyticsReadingShort.
  ///
  /// In en, this message translates to:
  /// **'RC'**
  String get examAnalyticsReadingShort;

  /// No description provided for @examAnalyticsTotalShort.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get examAnalyticsTotalShort;

  /// No description provided for @examAnalyticsTargetLine.
  ///
  /// In en, this message translates to:
  /// **'Target {score}+'**
  String examAnalyticsTargetLine(int score);

  /// No description provided for @examAnalyticsFullTestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Full Tests'**
  String examAnalyticsFullTestCount(int count);

  /// No description provided for @examAnalyticsPartNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get examAnalyticsPartNoData;

  /// No description provided for @examAnalyticsPartAttempted.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total} correct'**
  String examAnalyticsPartAttempted(int correct, int total);

  /// No description provided for @examAnalyticsPartPace.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s/q'**
  String examAnalyticsPartPace(int seconds);

  /// No description provided for @examAnalyticsWeakestHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any Part to launch targeted practice'**
  String get examAnalyticsWeakestHint;

  /// No description provided for @examAnalyticsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exam Analytics'**
  String get examAnalyticsTooltip;

  /// No description provided for @examSaveToFlashcard.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get examSaveToFlashcard;

  /// No description provided for @examSaveFlashcardTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as Flashcard'**
  String get examSaveFlashcardTitle;

  /// No description provided for @examSaveFlashcardDeckLabel.
  ///
  /// In en, this message translates to:
  /// **'Target deck'**
  String get examSaveFlashcardDeckLabel;

  /// No description provided for @examSaveFlashcardDefaultDeck.
  ///
  /// In en, this message translates to:
  /// **'TOEIC Exam Mistakes'**
  String get examSaveFlashcardDefaultDeck;

  /// No description provided for @examSaveFlashcardFrontLabel.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get examSaveFlashcardFrontLabel;

  /// No description provided for @examSaveFlashcardBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get examSaveFlashcardBackLabel;

  /// No description provided for @examSaveFlashcardSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved card to {deck}'**
  String examSaveFlashcardSavedToast(String deck);

  /// No description provided for @examDictationShortcutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dictation'**
  String get examDictationShortcutTooltip;

  /// No description provided for @studyDictationHintBadge.
  ///
  /// In en, this message translates to:
  /// **'Dictation'**
  String get studyDictationHintBadge;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
