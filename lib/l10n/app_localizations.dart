import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ru'),
    Locale('th'),
  ];

  /// No description provided for @appCardFieldsFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get appCardFieldsFill;

  /// No description provided for @appCardFieldsMissing.
  ///
  /// In en, this message translates to:
  /// **'{fields}: not set'**
  String appCardFieldsMissing(String fields);

  /// No description provided for @appDateFieldChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get appDateFieldChoose;

  /// No description provided for @appDateFieldClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the date'**
  String get appDateFieldClear;

  /// No description provided for @appDateFieldNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get appDateFieldNextDay;

  /// No description provided for @appDateFieldPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get appDateFieldPreviousDay;

  /// No description provided for @appDateFieldToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get appDateFieldToday;

  /// No description provided for @appDateFieldYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get appDateFieldYesterday;

  /// No description provided for @appFilesCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get appFilesCamera;

  /// No description provided for @appFilesPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get appFilesPdf;

  /// No description provided for @appFilesPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get appFilesPhotos;

  /// No description provided for @appLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the data. Check the connection and try again.'**
  String get appLoadFailed;

  /// No description provided for @appPickerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get appPickerClose;

  /// No description provided for @appPickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String appPickerCreate(String name);

  /// No description provided for @appPickerNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get appPickerNothingFound;

  /// No description provided for @appPickerRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get appPickerRecent;

  /// No description provided for @appPickerSearchOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Find or type a new name'**
  String get appPickerSearchOrCreate;

  /// No description provided for @appRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get appRetry;

  /// No description provided for @appUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateButton;

  /// No description provided for @appUpdateText.
  ///
  /// In en, this message translates to:
  /// **'This version of Tonlog is no longer supported. Install the latest version to continue.'**
  String get appUpdateText;

  /// No description provided for @appUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get appUpdateTitle;

  /// No description provided for @appleButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get appleButtonLabel;

  /// No description provided for @attachmentsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo or file'**
  String get attachmentsAdd;

  /// No description provided for @attachmentsBadType.
  ///
  /// In en, this message translates to:
  /// **'Only photos and PDF files can be attached.'**
  String get attachmentsBadType;

  /// No description provided for @attachmentsCannotRead.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be read. Save it as JPEG and try again.'**
  String get attachmentsCannotRead;

  /// No description provided for @attachmentsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String attachmentsDownload(String name);

  /// No description provided for @attachmentsHelp.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 files: photos or PDF, 10 MB each.'**
  String get attachmentsHelp;

  /// No description provided for @attachmentsNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Saved, but some files were not uploaded. Add them again here.'**
  String get attachmentsNotUploaded;

  /// No description provided for @attachmentsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get attachmentsRemove;

  /// No description provided for @attachmentsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this file?'**
  String get attachmentsRemoveTitle;

  /// No description provided for @attachmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and files'**
  String get attachmentsTitle;

  /// No description provided for @attachmentsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 10 MB.'**
  String get attachmentsTooLarge;

  /// No description provided for @authConfirmBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authConfirmBackToLogin;

  /// No description provided for @authConfirmConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming...'**
  String get authConfirmConfirming;

  /// No description provided for @authConfirmFailedText.
  ///
  /// In en, this message translates to:
  /// **'It may have expired or been used already. Request a new one.'**
  String get authConfirmFailedText;

  /// No description provided for @authConfirmFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'This link did not work'**
  String get authConfirmFailedTitle;

  /// No description provided for @authLoginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authLoginForgotPassword;

  /// No description provided for @authLoginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get authLoginNoAccount;

  /// No description provided for @authLoginNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This email is not confirmed yet. Open the link we sent you, or request a new one.'**
  String get authLoginNotConfirmed;

  /// No description provided for @authLoginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginSignIn;

  /// No description provided for @authLoginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authLoginSignUp;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginTitle;

  /// No description provided for @authResetPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authResetPasswordBackToLogin;

  /// No description provided for @authResetPasswordNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authResetPasswordNewPassword;

  /// No description provided for @authResetPasswordNewPasswordText.
  ///
  /// In en, this message translates to:
  /// **'You will use it to sign in next time.'**
  String get authResetPasswordNewPasswordText;

  /// No description provided for @authResetPasswordNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get authResetPasswordNewPasswordTitle;

  /// No description provided for @authResetPasswordPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authResetPasswordPasswordHint;

  /// No description provided for @authResetPasswordResetText.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to choose a new password.'**
  String get authResetPasswordResetText;

  /// No description provided for @authResetPasswordResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPasswordResetTitle;

  /// No description provided for @authResetPasswordSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get authResetPasswordSavePassword;

  /// No description provided for @authResetPasswordSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get authResetPasswordSendLink;

  /// No description provided for @authResetPasswordSentText.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way.'**
  String authResetPasswordSentText(String email);

  /// No description provided for @authResetPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authResetPasswordSentTitle;

  /// No description provided for @authSignupAgreement.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to the {terms} and the {privacy}.'**
  String authSignupAgreement(String privacy, String terms);

  /// No description provided for @authSignupBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authSignupBackToLogin;

  /// No description provided for @authSignupCheckEmailText.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Open it to finish creating your account.'**
  String authSignupCheckEmailText(String email);

  /// No description provided for @authSignupCheckEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authSignupCheckEmailTitle;

  /// No description provided for @authSignupHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authSignupHaveAccount;

  /// No description provided for @authSignupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authSignupPasswordHint;

  /// No description provided for @authSignupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authSignupPrivacy;

  /// No description provided for @authSignupSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignupSignIn;

  /// No description provided for @authSignupSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignupSignUp;

  /// No description provided for @authSignupTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get authSignupTerms;

  /// No description provided for @authSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignupTitle;

  /// No description provided for @chargeFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to pay, {currency}'**
  String chargeFormAmount(String currency);

  /// No description provided for @chargeFormBackToCalculation.
  ///
  /// In en, this message translates to:
  /// **'Back to the calculation'**
  String get chargeFormBackToCalculation;

  /// No description provided for @chargeFormBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Earlier than the start of tracking ({date}): this charge will not be counted in debts.'**
  String chargeFormBeforeStart(String date);

  /// No description provided for @chargeFormCalculated.
  ///
  /// In en, this message translates to:
  /// **'By the work entries: {quantity}, {amount}'**
  String chargeFormCalculated(String amount, String quantity);

  /// No description provided for @chargeFormChargeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get chargeFormChargeDate;

  /// No description provided for @chargeFormChargeDateHelp.
  ///
  /// In en, this message translates to:
  /// **'From this date the client owes the amount.'**
  String get chargeFormChargeDateHelp;

  /// No description provided for @chargeFormChooseMachine.
  ///
  /// In en, this message translates to:
  /// **'Choose a machine'**
  String get chargeFormChooseMachine;

  /// No description provided for @chargeFormDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its work entries become not charged again and the client\'s debt is recalculated.'**
  String get chargeFormDeleteText;

  /// No description provided for @chargeFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this charge?'**
  String get chargeFormDeleteTitle;

  /// No description provided for @chargeFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get chargeFormDescription;

  /// No description provided for @chargeFormMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get chargeFormMachine;

  /// No description provided for @chargeFormMachineOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional for a fixed price.'**
  String get chargeFormMachineOptional;

  /// No description provided for @chargeFormMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get chargeFormMethod;

  /// No description provided for @chargeFormMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'How it is charged'**
  String get chargeFormMethodTitle;

  /// No description provided for @chargeFormNeedsReviewOff.
  ///
  /// In en, this message translates to:
  /// **'Use it when the amount or the terms are still being agreed.'**
  String get chargeFormNeedsReviewOff;

  /// No description provided for @chargeFormNeedsReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Saved, but not counted in debts until you clarify it.'**
  String get chargeFormNeedsReviewOn;

  /// No description provided for @chargeFormNoWork.
  ///
  /// In en, this message translates to:
  /// **'This machine has no uncharged work in the period.'**
  String get chargeFormNoWork;

  /// No description provided for @chargeFormPeriodFrom.
  ///
  /// In en, this message translates to:
  /// **'Work from'**
  String get chargeFormPeriodFrom;

  /// No description provided for @chargeFormPeriodTo.
  ///
  /// In en, this message translates to:
  /// **'Work to'**
  String get chargeFormPeriodTo;

  /// No description provided for @chargeFormQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get chargeFormQuantity;

  /// No description provided for @chargeFormRateLabelsDaily.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get chargeFormRateLabelsDaily;

  /// No description provided for @chargeFormRateLabelsFixed.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get chargeFormRateLabelsFixed;

  /// No description provided for @chargeFormRateLabelsHourly.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get chargeFormRateLabelsHourly;

  /// No description provided for @chargeFormRateLabelsPerTrip.
  ///
  /// In en, this message translates to:
  /// **'Per trip'**
  String get chargeFormRateLabelsPerTrip;

  /// No description provided for @chargeFormRateLabelsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get chargeFormRateLabelsWeekly;

  /// No description provided for @chargeFormReason.
  ///
  /// In en, this message translates to:
  /// **'Why it differs from the calculation'**
  String get chargeFormReason;

  /// No description provided for @chargeFormReasonHelp.
  ///
  /// In en, this message translates to:
  /// **'For example: agreed a discount, minimum call-out, downtime at the client\'s fault.'**
  String get chargeFormReasonHelp;

  /// No description provided for @chargeFormReviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Entries marked \"To clarify\" are not offered: {count}. Clarify them first.'**
  String chargeFormReviewSkipped(String count);

  /// No description provided for @chargeFormWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Work in this charge'**
  String get chargeFormWorkTitle;

  /// No description provided for @chargeListByHand.
  ///
  /// In en, this message translates to:
  /// **'Changed by hand: {reason}'**
  String chargeListByHand(String reason);

  /// No description provided for @chargesIdOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get chargesIdOrder;

  /// No description provided for @chargesIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get chargesIdTitle;

  /// No description provided for @chargesIndexAnyClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get chargesIndexAnyClient;

  /// No description provided for @chargesIndexAnyMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get chargesIndexAnyMachine;

  /// No description provided for @chargesIndexChargeWeek.
  ///
  /// In en, this message translates to:
  /// **'Charge the week'**
  String get chargesIndexChargeWeek;

  /// No description provided for @chargesIndexClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get chargesIndexClearFilters;

  /// No description provided for @chargesIndexEmpty.
  ///
  /// In en, this message translates to:
  /// **'No charges in this period.'**
  String get chargesIndexEmpty;

  /// No description provided for @chargesIndexNoMachine.
  ///
  /// In en, this message translates to:
  /// **'No machine'**
  String get chargesIndexNoMachine;

  /// No description provided for @chargesIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No charges match the filters.'**
  String get chargesIndexNothingFound;

  /// No description provided for @chargesIndexOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get chargesIndexOrders;

  /// No description provided for @chargesIndexReviewAllDates.
  ///
  /// In en, this message translates to:
  /// **'Charges to clarify for all dates.'**
  String get chargesIndexReviewAllDates;

  /// No description provided for @chargesIndexReviewNote.
  ///
  /// In en, this message translates to:
  /// **'To clarify and not counted: {count}'**
  String chargesIndexReviewNote(String count);

  /// No description provided for @chargesIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get chargesIndexTitle;

  /// No description provided for @chargesIndexTotal.
  ///
  /// In en, this message translates to:
  /// **'Charged for the period'**
  String get chargesIndexTotal;

  /// No description provided for @chargesNewAddOrder.
  ///
  /// In en, this message translates to:
  /// **'Add an order'**
  String get chargesNewAddOrder;

  /// No description provided for @chargesNewChooseOrder.
  ///
  /// In en, this message translates to:
  /// **'Choose the order to charge.'**
  String get chargesNewChooseOrder;

  /// No description provided for @chargesNewOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get chargesNewOrder;

  /// No description provided for @chargesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New charge'**
  String get chargesNewTitle;

  /// No description provided for @chargesWeekAddOrder.
  ///
  /// In en, this message translates to:
  /// **'Add an order'**
  String get chargesWeekAddOrder;

  /// No description provided for @chargesWeekAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String chargesWeekAmount(String currency);

  /// No description provided for @chargesWeekBackToCalculation.
  ///
  /// In en, this message translates to:
  /// **'Back to the calculation'**
  String get chargesWeekBackToCalculation;

  /// No description provided for @chargesWeekBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'This week is earlier than the start of tracking ({date}): its charges will not be counted in debts.'**
  String chargesWeekBeforeStart(String date);

  /// No description provided for @chargesWeekCalculated.
  ///
  /// In en, this message translates to:
  /// **'By the work entries: {quantity}, {amount}'**
  String chargesWeekCalculated(String amount, String quantity);

  /// No description provided for @chargesWeekCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get chargesWeekCharge;

  /// No description provided for @chargesWeekChargeDateText.
  ///
  /// In en, this message translates to:
  /// **'charge date {date}'**
  String chargesWeekChargeDateText(String date);

  /// No description provided for @chargesWeekChargeSelected.
  ///
  /// In en, this message translates to:
  /// **'Charge the chosen'**
  String get chargesWeekChargeSelected;

  /// No description provided for @chargesWeekChargedToast.
  ///
  /// In en, this message translates to:
  /// **'Charged: {count}, {amount}'**
  String chargesWeekChargedToast(String amount, String count);

  /// No description provided for @chargesWeekChooseOrder.
  ///
  /// In en, this message translates to:
  /// **'Choose an order'**
  String get chargesWeekChooseOrder;

  /// No description provided for @chargesWeekContractLeft.
  ///
  /// In en, this message translates to:
  /// **'still to charge {left}'**
  String chargesWeekContractLeft(String left);

  /// No description provided for @chargesWeekEmptyText.
  ///
  /// In en, this message translates to:
  /// **'All work of this week is charged, or there was no work.'**
  String get chargesWeekEmptyText;

  /// No description provided for @chargesWeekEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to charge'**
  String get chargesWeekEmptyTitle;

  /// No description provided for @chargesWeekLooseNoOrders.
  ///
  /// In en, this message translates to:
  /// **'There are no active orders yet. Add an order to charge this work.'**
  String get chargesWeekLooseNoOrders;

  /// No description provided for @chargesWeekLooseText.
  ///
  /// In en, this message translates to:
  /// **'Choose an order and the work joins the charges above.'**
  String get chargesWeekLooseText;

  /// No description provided for @chargesWeekLooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Work without an order'**
  String get chargesWeekLooseTitle;

  /// No description provided for @chargesWeekManualText.
  ///
  /// In en, this message translates to:
  /// **'Fixed prices with something left to charge, and work that does not fit the pricing of its machine in the order. Open the charge and set the amount yourself.'**
  String get chargesWeekManualText;

  /// No description provided for @chargesWeekManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Charged by hand'**
  String get chargesWeekManualTitle;

  /// No description provided for @chargesWeekNoRate.
  ///
  /// In en, this message translates to:
  /// **'No rate is set yet: type the rate here.'**
  String get chargesWeekNoRate;

  /// No description provided for @chargesWeekOpenReview.
  ///
  /// In en, this message translates to:
  /// **'Open the work week'**
  String get chargesWeekOpenReview;

  /// No description provided for @chargesWeekProposalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to charge'**
  String get chargesWeekProposalsTitle;

  /// No description provided for @chargesWeekQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get chargesWeekQuantity;

  /// No description provided for @chargesWeekRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get chargesWeekRate;

  /// No description provided for @chargesWeekReason.
  ///
  /// In en, this message translates to:
  /// **'Why it differs from the calculation'**
  String get chargesWeekReason;

  /// No description provided for @chargesWeekReviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Entries marked \"To clarify\" are not offered: {count}'**
  String chargesWeekReviewSkipped(String count);

  /// No description provided for @chargesWeekSelectedTotal.
  ///
  /// In en, this message translates to:
  /// **'Chosen: {count}'**
  String chargesWeekSelectedTotal(String count);

  /// No description provided for @chargesWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Charge the week'**
  String get chargesWeekTitle;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get commonArchive;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get commonName;

  /// No description provided for @commonNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'To clarify'**
  String get commonNeedsReview;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get commonOr;

  /// No description provided for @commonPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get commonPassword;

  /// No description provided for @commonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get commonSignOut;

  /// No description provided for @companyFieldsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get companyFieldsCurrency;

  /// No description provided for @companyFieldsName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyFieldsName;

  /// No description provided for @companyFieldsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get companyFieldsTimeZone;

  /// No description provided for @contactFormContactName.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactFormContactName;

  /// No description provided for @contactFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactFormName;

  /// No description provided for @contactFormNameHelp.
  ///
  /// In en, this message translates to:
  /// **'client, shop, workshop'**
  String get contactFormNameHelp;

  /// No description provided for @contactFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get contactFormNotes;

  /// No description provided for @contactFormOpeningHelp.
  ///
  /// In en, this message translates to:
  /// **'What was owed on the day you started keeping the books here. Leave empty if nothing. A negative number is an advance.'**
  String get contactFormOpeningHelp;

  /// No description provided for @contactFormOpeningNote.
  ///
  /// In en, this message translates to:
  /// **'For what'**
  String get contactFormOpeningNote;

  /// No description provided for @contactFormOpeningPayable.
  ///
  /// In en, this message translates to:
  /// **'We owed'**
  String get contactFormOpeningPayable;

  /// No description provided for @contactFormOpeningReceivable.
  ///
  /// In en, this message translates to:
  /// **'Owed us'**
  String get contactFormOpeningReceivable;

  /// No description provided for @contactFormOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Old debts at the start of tracking'**
  String get contactFormOpeningTitle;

  /// No description provided for @contactFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactFormPhone;

  /// No description provided for @contactsIdAdvanceFromContact.
  ///
  /// In en, this message translates to:
  /// **'Advance from the contact'**
  String get contactsIdAdvanceFromContact;

  /// No description provided for @contactsIdArchiveHelp.
  ///
  /// In en, this message translates to:
  /// **'An archived contact is not offered in new entries. Its history stays.'**
  String get contactsIdArchiveHelp;

  /// No description provided for @contactsIdArchivedText.
  ///
  /// In en, this message translates to:
  /// **'Not offered in new entries. The history still shows it.'**
  String get contactsIdArchivedText;

  /// No description provided for @contactsIdArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived on {date}'**
  String contactsIdArchivedTitle(String date);

  /// No description provided for @contactsIdChargesTitle.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get contactsIdChargesTitle;

  /// No description provided for @contactsIdContactName.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactsIdContactName;

  /// No description provided for @contactsIdEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get contactsIdEditTitle;

  /// No description provided for @contactsIdNetOurs.
  ///
  /// In en, this message translates to:
  /// **'Net, in our favour'**
  String get contactsIdNetOurs;

  /// No description provided for @contactsIdNetTheirs.
  ///
  /// In en, this message translates to:
  /// **'Net, in their favour'**
  String get contactsIdNetTheirs;

  /// No description provided for @contactsIdNetZero.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get contactsIdNetZero;

  /// No description provided for @contactsIdNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders for this contact yet.'**
  String get contactsIdNoOrders;

  /// No description provided for @contactsIdNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments with this contact yet.'**
  String get contactsIdNoPayments;

  /// No description provided for @contactsIdNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases from this contact yet.'**
  String get contactsIdNoPurchases;

  /// No description provided for @contactsIdNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get contactsIdNotes;

  /// No description provided for @contactsIdOldDebts.
  ///
  /// In en, this message translates to:
  /// **'Old debts'**
  String get contactsIdOldDebts;

  /// No description provided for @contactsIdOldOwesUs.
  ///
  /// In en, this message translates to:
  /// **'owed us {amount}'**
  String contactsIdOldOwesUs(String amount);

  /// No description provided for @contactsIdOldWeOwe.
  ///
  /// In en, this message translates to:
  /// **'we owed {amount}'**
  String contactsIdOldWeOwe(String amount);

  /// No description provided for @contactsIdOrderAdvance.
  ///
  /// In en, this message translates to:
  /// **'advance'**
  String get contactsIdOrderAdvance;

  /// No description provided for @contactsIdOrderOwes.
  ///
  /// In en, this message translates to:
  /// **'owes'**
  String get contactsIdOrderOwes;

  /// No description provided for @contactsIdOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get contactsIdOrdersTitle;

  /// No description provided for @contactsIdOurAdvance.
  ///
  /// In en, this message translates to:
  /// **'Our advance'**
  String get contactsIdOurAdvance;

  /// No description provided for @contactsIdOwesUs.
  ///
  /// In en, this message translates to:
  /// **'Owes us'**
  String get contactsIdOwesUs;

  /// No description provided for @contactsIdPayableParts.
  ///
  /// In en, this message translates to:
  /// **'At the start {opening}, bought {purchased}, paid {paid}'**
  String contactsIdPayableParts(String opening, String paid, String purchased);

  /// No description provided for @contactsIdPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get contactsIdPaymentsTitle;

  /// No description provided for @contactsIdPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactsIdPhone;

  /// No description provided for @contactsIdPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get contactsIdPurchases;

  /// No description provided for @contactsIdPurchasesTotal.
  ///
  /// In en, this message translates to:
  /// **'Bought in total: {amount}'**
  String contactsIdPurchasesTotal(String amount);

  /// No description provided for @contactsIdReceivableParts.
  ///
  /// In en, this message translates to:
  /// **'At the start {opening}, charged {charged}, received {received}'**
  String contactsIdReceivableParts(
    String charged,
    String opening,
    String received,
  );

  /// No description provided for @contactsIdRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'The latest {count} are shown.'**
  String contactsIdRecentOnly(String count);

  /// No description provided for @contactsIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactsIdTitle;

  /// No description provided for @contactsIdWeOwe.
  ///
  /// In en, this message translates to:
  /// **'We owe'**
  String get contactsIdWeOwe;

  /// No description provided for @contactsIndexClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get contactsIndexClients;

  /// No description provided for @contactsIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Clients, shops, workshops and machine owners live in one list. You can also add a contact right in the expense form.'**
  String get contactsIndexEmptyText;

  /// No description provided for @contactsIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get contactsIndexEmptyTitle;

  /// No description provided for @contactsIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get contactsIndexNothingFound;

  /// No description provided for @contactsIndexSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Name or phone'**
  String get contactsIndexSearchPlaceholder;

  /// No description provided for @contactsIndexShowActive.
  ///
  /// In en, this message translates to:
  /// **'Show active'**
  String get contactsIndexShowActive;

  /// No description provided for @contactsIndexShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived ({count})'**
  String contactsIndexShowArchived(String count);

  /// No description provided for @contactsIndexSuppliers.
  ///
  /// In en, this message translates to:
  /// **'We buy from'**
  String get contactsIndexSuppliers;

  /// No description provided for @contactsIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contactsIndexTitle;

  /// No description provided for @contactsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get contactsNewTitle;

  /// No description provided for @dashboardAddMenuClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dashboardAddMenuClose;

  /// No description provided for @dashboardAddMenuExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get dashboardAddMenuExpense;

  /// No description provided for @dashboardAddMenuPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get dashboardAddMenuPayment;

  /// No description provided for @dashboardAddMenuReceipt.
  ///
  /// In en, this message translates to:
  /// **'Photograph receipt'**
  String get dashboardAddMenuReceipt;

  /// No description provided for @dashboardAddMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'What to add'**
  String get dashboardAddMenuTitle;

  /// No description provided for @dashboardAddMenuWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get dashboardAddMenuWork;

  /// No description provided for @dashboardMachinesArchived.
  ///
  /// In en, this message translates to:
  /// **'In archive'**
  String get dashboardMachinesArchived;

  /// No description provided for @dashboardMachinesChargedShared.
  ///
  /// In en, this message translates to:
  /// **'Charged without a machine'**
  String get dashboardMachinesChargedShared;

  /// No description provided for @dashboardMachinesChargedSharedHelp.
  ///
  /// In en, this message translates to:
  /// **'Fixed prices, delivery and extras with no machine named.'**
  String get dashboardMachinesChargedSharedHelp;

  /// No description provided for @dashboardMachinesColumnsCharged.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get dashboardMachinesColumnsCharged;

  /// No description provided for @dashboardMachinesColumnsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get dashboardMachinesColumnsExpenses;

  /// No description provided for @dashboardMachinesColumnsMinutes.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get dashboardMachinesColumnsMinutes;

  /// No description provided for @dashboardMachinesColumnsName.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get dashboardMachinesColumnsName;

  /// No description provided for @dashboardMachinesColumnsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Expenses per day of work'**
  String get dashboardMachinesColumnsPerDay;

  /// No description provided for @dashboardMachinesColumnsResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get dashboardMachinesColumnsResult;

  /// No description provided for @dashboardMachinesColumnsTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get dashboardMachinesColumnsTrips;

  /// No description provided for @dashboardMachinesColumnsWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Days with work'**
  String get dashboardMachinesColumnsWorkDays;

  /// No description provided for @dashboardMachinesCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get dashboardMachinesCompany;

  /// No description provided for @dashboardMachinesCompanyFormula.
  ///
  /// In en, this message translates to:
  /// **'Machines {machines} + without a machine {charged} - shared {shared}'**
  String dashboardMachinesCompanyFormula(
    String charged,
    String machines,
    String shared,
  );

  /// No description provided for @dashboardMachinesCompanyResult.
  ///
  /// In en, this message translates to:
  /// **'Company result'**
  String get dashboardMachinesCompanyResult;

  /// No description provided for @dashboardMachinesExternal.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get dashboardMachinesExternal;

  /// No description provided for @dashboardMachinesFuelPart.
  ///
  /// In en, this message translates to:
  /// **'fuel {amount}'**
  String dashboardMachinesFuelPart(String amount);

  /// No description provided for @dashboardMachinesHours.
  ///
  /// In en, this message translates to:
  /// **'hours: {amount}'**
  String dashboardMachinesHours(String amount);

  /// No description provided for @dashboardMachinesMoneyLine.
  ///
  /// In en, this message translates to:
  /// **'charged {charged} · expenses {expenses}'**
  String dashboardMachinesMoneyLine(String charged, String expenses);

  /// No description provided for @dashboardMachinesRepairsPart.
  ///
  /// In en, this message translates to:
  /// **'repairs {amount}'**
  String dashboardMachinesRepairsPart(String amount);

  /// No description provided for @dashboardMachinesSharedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Shared expenses'**
  String get dashboardMachinesSharedExpenses;

  /// No description provided for @dashboardMachinesSharedPurchases.
  ///
  /// In en, this message translates to:
  /// **'no machine {amount}'**
  String dashboardMachinesSharedPurchases(String amount);

  /// No description provided for @dashboardMachinesSharedSalary.
  ///
  /// In en, this message translates to:
  /// **'salary {amount}'**
  String dashboardMachinesSharedSalary(String amount);

  /// No description provided for @dashboardMachinesSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get dashboardMachinesSortBy;

  /// No description provided for @dashboardMachinesTrips.
  ///
  /// In en, this message translates to:
  /// **'trips: {count}'**
  String dashboardMachinesTrips(String count);

  /// No description provided for @dashboardMachinesWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Days with work: {count}'**
  String dashboardMachinesWorkDays(String count);

  /// No description provided for @dashboardTasksCashMissing.
  ///
  /// In en, this message translates to:
  /// **'Set the money at the start'**
  String get dashboardTasksCashMissing;

  /// No description provided for @dashboardTasksReviewCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges to clarify'**
  String get dashboardTasksReviewCharges;

  /// No description provided for @dashboardTasksReviewExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses to clarify'**
  String get dashboardTasksReviewExpenses;

  /// No description provided for @dashboardTasksReviewPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments to clarify'**
  String get dashboardTasksReviewPayments;

  /// No description provided for @dashboardTasksReviewWork.
  ///
  /// In en, this message translates to:
  /// **'Work to clarify'**
  String get dashboardTasksReviewWork;

  /// No description provided for @dashboardTasksStartMissing.
  ///
  /// In en, this message translates to:
  /// **'Set the start date and the money at the start'**
  String get dashboardTasksStartMissing;

  /// No description provided for @dashboardTasksTimesheet.
  ///
  /// In en, this message translates to:
  /// **'Timesheet days not confirmed'**
  String get dashboardTasksTimesheet;

  /// No description provided for @dashboardTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'To check'**
  String get dashboardTasksTitle;

  /// No description provided for @dashboardTasksWorkNotCharged.
  ///
  /// In en, this message translates to:
  /// **'Work not charged to a client'**
  String get dashboardTasksWorkNotCharged;

  /// No description provided for @debtsHelp.
  ///
  /// In en, this message translates to:
  /// **'A debt is what was bought, charged or earned minus what was paid. The lists are never set off against each other.'**
  String get debtsHelp;

  /// No description provided for @debtsOnDate.
  ///
  /// In en, this message translates to:
  /// **'At the end of {date}'**
  String debtsOnDate(String date);

  /// No description provided for @debtsPayableAdvance.
  ///
  /// In en, this message translates to:
  /// **'Our advance'**
  String get debtsPayableAdvance;

  /// No description provided for @debtsPayableAdvances.
  ///
  /// In en, this message translates to:
  /// **'Our advances not used yet: {amount}'**
  String debtsPayableAdvances(String amount);

  /// No description provided for @debtsPayableEmpty.
  ///
  /// In en, this message translates to:
  /// **'The company owes nobody.'**
  String get debtsPayableEmpty;

  /// No description provided for @debtsPayableTitle.
  ///
  /// In en, this message translates to:
  /// **'We owe'**
  String get debtsPayableTitle;

  /// No description provided for @debtsReceivableAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance from the contact'**
  String get debtsReceivableAdvance;

  /// No description provided for @debtsReceivableAdvances.
  ///
  /// In en, this message translates to:
  /// **'Advances received and not worked off yet: {amount}'**
  String debtsReceivableAdvances(String amount);

  /// No description provided for @debtsReceivableEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes the company.'**
  String get debtsReceivableEmpty;

  /// No description provided for @debtsReceivableTitle.
  ///
  /// In en, this message translates to:
  /// **'They owe us'**
  String get debtsReceivableTitle;

  /// No description provided for @debtsShowToday.
  ///
  /// In en, this message translates to:
  /// **'Show today'**
  String get debtsShowToday;

  /// No description provided for @debtsStaffAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance to the employee'**
  String get debtsStaffAdvance;

  /// No description provided for @debtsStaffAdvances.
  ///
  /// In en, this message translates to:
  /// **'Advances to employees not worked off yet: {amount}'**
  String debtsStaffAdvances(String amount);

  /// No description provided for @debtsStaffEmpty.
  ///
  /// In en, this message translates to:
  /// **'No salary debt to employees.'**
  String get debtsStaffEmpty;

  /// No description provided for @debtsStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'We owe employees'**
  String get debtsStaffTitle;

  /// No description provided for @debtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debtsTitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountDoneToast.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get deleteAccountDoneToast;

  /// No description provided for @deleteAccountManagerText.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted. The company and everything recorded in it stay. This cannot be undone.'**
  String get deleteAccountManagerText;

  /// No description provided for @deleteAccountMembersText.
  ///
  /// In en, this message translates to:
  /// **'Other people still have access to the company. Revoke their access first, then delete the account.'**
  String get deleteAccountMembersText;

  /// No description provided for @deleteAccountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the company name to confirm'**
  String get deleteAccountNameLabel;

  /// No description provided for @deleteAccountNameMismatch.
  ///
  /// In en, this message translates to:
  /// **'The name does not match the company name.'**
  String get deleteAccountNameMismatch;

  /// No description provided for @deleteAccountOwnerText.
  ///
  /// In en, this message translates to:
  /// **'The company {company} will be deleted with all its records, photos and files, together with your account. This cannot be undone.'**
  String deleteAccountOwnerText(String company);

  /// No description provided for @deleteAccountPlainText.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted. This cannot be undone.'**
  String get deleteAccountPlainText;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @employeeFormDailyRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get employeeFormDailyRate;

  /// No description provided for @employeeFormDailyRateHelp.
  ///
  /// In en, this message translates to:
  /// **'A new rate applies to days that are not confirmed yet. Confirmed days keep the amount they were confirmed with.'**
  String get employeeFormDailyRateHelp;

  /// No description provided for @employeeFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get employeeFormName;

  /// No description provided for @employeeFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get employeeFormNotes;

  /// No description provided for @employeeFormOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'We owed'**
  String get employeeFormOpeningBalance;

  /// No description provided for @employeeFormOpeningHelp.
  ///
  /// In en, this message translates to:
  /// **'What the company owed this employee on the day you started keeping the books here. Leave empty if nothing. A negative number is an advance.'**
  String get employeeFormOpeningHelp;

  /// No description provided for @employeeFormOpeningNote.
  ///
  /// In en, this message translates to:
  /// **'For what'**
  String get employeeFormOpeningNote;

  /// No description provided for @employeeFormOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Old debt at the start of tracking'**
  String get employeeFormOpeningTitle;

  /// No description provided for @employeeFormPerDay.
  ///
  /// In en, this message translates to:
  /// **'{currency} per day'**
  String employeeFormPerDay(String currency);

  /// No description provided for @employeeFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get employeeFormPhone;

  /// No description provided for @employeesIdAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance to the employee'**
  String get employeesIdAdvance;

  /// No description provided for @employeesIdArchiveHelp.
  ///
  /// In en, this message translates to:
  /// **'An archived employee is not offered in the timesheet. The history and the debt stay.'**
  String get employeesIdArchiveHelp;

  /// No description provided for @employeesIdArchivedText.
  ///
  /// In en, this message translates to:
  /// **'Not offered in the timesheet. The history and the debt stay.'**
  String get employeesIdArchivedText;

  /// No description provided for @employeesIdArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived on {date}'**
  String employeesIdArchivedTitle(String date);

  /// No description provided for @employeesIdBalanceParts.
  ///
  /// In en, this message translates to:
  /// **'At the start {opening}, earned {accrued}, paid {paid}'**
  String employeesIdBalanceParts(String accrued, String opening, String paid);

  /// No description provided for @employeesIdBonus.
  ///
  /// In en, this message translates to:
  /// **'bonus {amount}'**
  String employeesIdBonus(String amount);

  /// No description provided for @employeesIdDailyRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get employeesIdDailyRate;

  /// No description provided for @employeesIdDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Days in {month}'**
  String employeesIdDaysTitle(String month);

  /// No description provided for @employeesIdEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get employeesIdEditTitle;

  /// No description provided for @employeesIdMonthPay.
  ///
  /// In en, this message translates to:
  /// **'Confirmed salary for the month: {amount}'**
  String employeesIdMonthPay(String amount);

  /// No description provided for @employeesIdNoDays.
  ///
  /// In en, this message translates to:
  /// **'No days marked this month yet.'**
  String get employeesIdNoDays;

  /// No description provided for @employeesIdNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments to this employee yet.'**
  String get employeesIdNoPayments;

  /// No description provided for @employeesIdNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get employeesIdNotConfirmed;

  /// No description provided for @employeesIdNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get employeesIdNotes;

  /// No description provided for @employeesIdOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Old debt'**
  String get employeesIdOpeningBalance;

  /// No description provided for @employeesIdPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get employeesIdPay;

  /// No description provided for @employeesIdPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get employeesIdPaymentsTitle;

  /// No description provided for @employeesIdPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} per day'**
  String employeesIdPerDay(String amount);

  /// No description provided for @employeesIdPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get employeesIdPhone;

  /// No description provided for @employeesIdRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'The latest {count} are shown.'**
  String employeesIdRecentOnly(String count);

  /// No description provided for @employeesIdTimesheet.
  ///
  /// In en, this message translates to:
  /// **'Timesheet'**
  String get employeesIdTimesheet;

  /// No description provided for @employeesIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employeesIdTitle;

  /// No description provided for @employeesIdWeOwe.
  ///
  /// In en, this message translates to:
  /// **'We owe'**
  String get employeesIdWeOwe;

  /// No description provided for @employeesIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add each worker with a daily rate. Employees do not sign in to Tonlog: you keep their timesheet.'**
  String get employeesIndexEmptyText;

  /// No description provided for @employeesIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get employeesIndexEmptyTitle;

  /// No description provided for @employeesIndexNoRate.
  ///
  /// In en, this message translates to:
  /// **'Rate not set'**
  String get employeesIndexNoRate;

  /// No description provided for @employeesIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get employeesIndexNothingFound;

  /// No description provided for @employeesIndexPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} per day'**
  String employeesIndexPerDay(String amount);

  /// No description provided for @employeesIndexShowActive.
  ///
  /// In en, this message translates to:
  /// **'Show active'**
  String get employeesIndexShowActive;

  /// No description provided for @employeesIndexShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived ({count})'**
  String employeesIndexShowArchived(String count);

  /// No description provided for @employeesIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesIndexTitle;

  /// No description provided for @employeesIndexToTimesheet.
  ///
  /// In en, this message translates to:
  /// **'Timesheet'**
  String get employeesIndexToTimesheet;

  /// No description provided for @employeesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New employee'**
  String get employeesNewTitle;

  /// No description provided for @equipmentCostsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get equipmentCostsExpenses;

  /// No description provided for @equipmentCostsFuelPart.
  ///
  /// In en, this message translates to:
  /// **'Of that, fuel'**
  String get equipmentCostsFuelPart;

  /// No description provided for @equipmentCostsNoRepairs.
  ///
  /// In en, this message translates to:
  /// **'No repairs recorded.'**
  String get equipmentCostsNoRepairs;

  /// No description provided for @equipmentCostsPerWorkDay.
  ///
  /// In en, this message translates to:
  /// **'Per day of work'**
  String get equipmentCostsPerWorkDay;

  /// No description provided for @equipmentCostsRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get equipmentCostsRepairs;

  /// No description provided for @equipmentCostsRepairsPart.
  ///
  /// In en, this message translates to:
  /// **'Of that, repairs'**
  String get equipmentCostsRepairsPart;

  /// No description provided for @equipmentCostsShowExpenses.
  ///
  /// In en, this message translates to:
  /// **'Show these expenses'**
  String get equipmentCostsShowExpenses;

  /// No description provided for @equipmentCostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get equipmentCostsTitle;

  /// No description provided for @equipmentCostsWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Days with work: {count}'**
  String equipmentCostsWorkDays(String count);

  /// No description provided for @equipmentFormAliasesAdd.
  ///
  /// In en, this message translates to:
  /// **'add'**
  String get equipmentFormAliasesAdd;

  /// No description provided for @equipmentFormAliasesHelp.
  ///
  /// In en, this message translates to:
  /// **'Other names, for search'**
  String get equipmentFormAliasesHelp;

  /// No description provided for @equipmentFormBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get equipmentFormBrand;

  /// No description provided for @equipmentFormIsExternal.
  ///
  /// In en, this message translates to:
  /// **'Hired from someone else'**
  String get equipmentFormIsExternal;

  /// No description provided for @equipmentFormIsExternalHelp.
  ///
  /// In en, this message translates to:
  /// **'Not your own machine.'**
  String get equipmentFormIsExternalHelp;

  /// No description provided for @equipmentFormModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get equipmentFormModel;

  /// No description provided for @equipmentFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get equipmentFormName;

  /// No description provided for @equipmentFormNameHelp.
  ///
  /// In en, this message translates to:
  /// **'what the team calls it'**
  String get equipmentFormNameHelp;

  /// No description provided for @equipmentFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get equipmentFormNotes;

  /// No description provided for @equipmentFormPassport.
  ///
  /// In en, this message translates to:
  /// **'Machine papers, optional'**
  String get equipmentFormPassport;

  /// No description provided for @equipmentFormPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get equipmentFormPlateNumber;

  /// No description provided for @equipmentFormType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get equipmentFormType;

  /// No description provided for @equipmentIdAliases.
  ///
  /// In en, this message translates to:
  /// **'Other names'**
  String get equipmentIdAliases;

  /// No description provided for @equipmentIdArchiveHelp.
  ///
  /// In en, this message translates to:
  /// **'An archived machine is not offered for new entries. Its history stays.'**
  String get equipmentIdArchiveHelp;

  /// No description provided for @equipmentIdArchivedText.
  ///
  /// In en, this message translates to:
  /// **'Not offered for new entries. The history and reports still show it.'**
  String get equipmentIdArchivedText;

  /// No description provided for @equipmentIdArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived on {date}'**
  String equipmentIdArchivedTitle(String date);

  /// No description provided for @equipmentIdArchivedToast.
  ///
  /// In en, this message translates to:
  /// **'Machine archived'**
  String get equipmentIdArchivedToast;

  /// No description provided for @equipmentIdBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get equipmentIdBrand;

  /// No description provided for @equipmentIdEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit machine'**
  String get equipmentIdEditTitle;

  /// No description provided for @equipmentIdExternal.
  ///
  /// In en, this message translates to:
  /// **'hired'**
  String get equipmentIdExternal;

  /// No description provided for @equipmentIdModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get equipmentIdModel;

  /// No description provided for @equipmentIdNoWork.
  ///
  /// In en, this message translates to:
  /// **'No work entered yet.'**
  String get equipmentIdNoWork;

  /// No description provided for @equipmentIdNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get equipmentIdNotes;

  /// No description provided for @equipmentIdPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get equipmentIdPlateNumber;

  /// No description provided for @equipmentIdRecentWork.
  ///
  /// In en, this message translates to:
  /// **'Recent work'**
  String get equipmentIdRecentWork;

  /// No description provided for @equipmentIdRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Machine restored'**
  String get equipmentIdRestoredToast;

  /// No description provided for @equipmentIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get equipmentIdTitle;

  /// No description provided for @equipmentIdType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get equipmentIdType;

  /// No description provided for @equipmentIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add each machine with the nickname your team uses. Then you can enter its work.'**
  String get equipmentIndexEmptyText;

  /// No description provided for @equipmentIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No machines yet'**
  String get equipmentIndexEmptyTitle;

  /// No description provided for @equipmentIndexExternal.
  ///
  /// In en, this message translates to:
  /// **'hired'**
  String get equipmentIndexExternal;

  /// No description provided for @equipmentIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get equipmentIndexNothingFound;

  /// No description provided for @equipmentIndexSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Name or other name'**
  String get equipmentIndexSearchPlaceholder;

  /// No description provided for @equipmentIndexShowActive.
  ///
  /// In en, this message translates to:
  /// **'Show active'**
  String get equipmentIndexShowActive;

  /// No description provided for @equipmentIndexShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived ({count})'**
  String equipmentIndexShowArchived(String count);

  /// No description provided for @equipmentIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get equipmentIndexTitle;

  /// No description provided for @equipmentNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New machine'**
  String get equipmentNewTitle;

  /// No description provided for @equipmentTypesCrane.
  ///
  /// In en, this message translates to:
  /// **'Crane'**
  String get equipmentTypesCrane;

  /// No description provided for @equipmentTypesExcavator.
  ///
  /// In en, this message translates to:
  /// **'Excavator'**
  String get equipmentTypesExcavator;

  /// No description provided for @equipmentTypesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get equipmentTypesOther;

  /// No description provided for @equipmentTypesTractor.
  ///
  /// In en, this message translates to:
  /// **'Tractor'**
  String get equipmentTypesTractor;

  /// No description provided for @equipmentTypesTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get equipmentTypesTruck;

  /// No description provided for @errorsAlreadyHasCompany.
  ///
  /// In en, this message translates to:
  /// **'You already have a company.'**
  String get errorsAlreadyHasCompany;

  /// No description provided for @errorsAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'This user is already a member.'**
  String get errorsAlreadyMember;

  /// No description provided for @errorsCannotInviteSelf.
  ///
  /// In en, this message translates to:
  /// **'This is your own email.'**
  String get errorsCannotInviteSelf;

  /// No description provided for @errorsChargeAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get errorsChargeAmountRequired;

  /// No description provided for @errorsChargeEquipmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a machine for this charge.'**
  String get errorsChargeEquipmentRequired;

  /// No description provided for @errorsChargeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Charge not found.'**
  String get errorsChargeNotFound;

  /// No description provided for @errorsChargeQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than zero.'**
  String get errorsChargeQuantityRequired;

  /// No description provided for @errorsChargeRateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the rate.'**
  String get errorsChargeRateRequired;

  /// No description provided for @errorsChargeReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'The quantity or the amount differs from the calculation. Add the reason.'**
  String get errorsChargeReasonRequired;

  /// No description provided for @errorsContactExists.
  ///
  /// In en, this message translates to:
  /// **'A contact with this name already exists.'**
  String get errorsContactExists;

  /// No description provided for @errorsContactNotFound.
  ///
  /// In en, this message translates to:
  /// **'Contact not found.'**
  String get errorsContactNotFound;

  /// No description provided for @errorsContactRequiredForUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Choose who you owe: an unpaid expense needs a contact.'**
  String get errorsContactRequiredForUnpaid;

  /// No description provided for @errorsCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'The currency cannot be changed once amounts are recorded.'**
  String get errorsCurrencyLocked;

  /// No description provided for @errorsDailyRateRequired.
  ///
  /// In en, this message translates to:
  /// **'Set the daily rate of the employee first.'**
  String get errorsDailyRateRequired;

  /// No description provided for @errorsDateInFuture.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be later than today.'**
  String get errorsDateInFuture;

  /// No description provided for @errorsDayMinutesExceeded.
  ///
  /// In en, this message translates to:
  /// **'This machine would have more than 24 hours on this day.'**
  String get errorsDayMinutesExceeded;

  /// No description provided for @errorsEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first.'**
  String get errorsEmailNotConfirmed;

  /// No description provided for @errorsEmployeeExists.
  ///
  /// In en, this message translates to:
  /// **'An employee with this name already exists.'**
  String get errorsEmployeeExists;

  /// No description provided for @errorsEmployeeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Employee not found.'**
  String get errorsEmployeeNotFound;

  /// No description provided for @errorsEquipmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Machine not found.'**
  String get errorsEquipmentNotFound;

  /// No description provided for @errorsExpenseAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'This expense is already marked as paid at once.'**
  String get errorsExpenseAlreadyPaid;

  /// No description provided for @errorsExpenseAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount, or mark the expense to clarify.'**
  String get errorsExpenseAmountRequired;

  /// No description provided for @errorsExpenseHasPayments.
  ///
  /// In en, this message translates to:
  /// **'This expense has payments. Remove or unlink them first.'**
  String get errorsExpenseHasPayments;

  /// No description provided for @errorsExpenseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found.'**
  String get errorsExpenseNotFound;

  /// No description provided for @errorsFuelLitersRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the liters, or mark the expense to clarify.'**
  String get errorsFuelLitersRequired;

  /// No description provided for @errorsIncompleteWorkEntry.
  ///
  /// In en, this message translates to:
  /// **'Fill in the time or trips, or mark the entry to clarify.'**
  String get errorsIncompleteWorkEntry;

  /// No description provided for @errorsIntervalsOverlap.
  ///
  /// In en, this message translates to:
  /// **'The time intervals overlap.'**
  String get errorsIntervalsOverlap;

  /// No description provided for @errorsInvalidAliases.
  ///
  /// In en, this message translates to:
  /// **'Too many other names, or one of them is too long.'**
  String get errorsInvalidAliases;

  /// No description provided for @errorsInvalidAttachment.
  ///
  /// In en, this message translates to:
  /// **'The file could not be attached.'**
  String get errorsInvalidAttachment;

  /// No description provided for @errorsInvalidCharge.
  ///
  /// In en, this message translates to:
  /// **'The charge could not be saved. Check the fields.'**
  String get errorsInvalidCharge;

  /// No description provided for @errorsInvalidChargePeriod.
  ///
  /// In en, this message translates to:
  /// **'The period must end on or after the day it starts.'**
  String get errorsInvalidChargePeriod;

  /// No description provided for @errorsInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorsInvalidCredentials;

  /// No description provided for @errorsInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get errorsInvalidEmail;

  /// No description provided for @errorsInvalidIntervals.
  ///
  /// In en, this message translates to:
  /// **'Check the times: each start must be earlier than its end.'**
  String get errorsInvalidIntervals;

  /// No description provided for @errorsInvalidOrderDates.
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be earlier than the start date.'**
  String get errorsInvalidOrderDates;

  /// No description provided for @errorsInvalidOrderRates.
  ///
  /// In en, this message translates to:
  /// **'Check the rates by machine: each machine can be listed once.'**
  String get errorsInvalidOrderRates;

  /// No description provided for @errorsInvalidRepairDates.
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be earlier than the start date.'**
  String get errorsInvalidRepairDates;

  /// No description provided for @errorsInvalidTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Choose a time zone from the list.'**
  String get errorsInvalidTimeZone;

  /// No description provided for @errorsInvalidWeek.
  ///
  /// In en, this message translates to:
  /// **'The week must start on Monday.'**
  String get errorsInvalidWeek;

  /// No description provided for @errorsInvalidWorkEntry.
  ///
  /// In en, this message translates to:
  /// **'This entry cannot be saved. Check the fields.'**
  String get errorsInvalidWorkEntry;

  /// No description provided for @errorsInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be sent. Please try again.'**
  String get errorsInviteFailed;

  /// No description provided for @errorsMemberNotFound.
  ///
  /// In en, this message translates to:
  /// **'Member not found.'**
  String get errorsMemberNotFound;

  /// No description provided for @errorsNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorsNotAuthenticated;

  /// No description provided for @errorsNotOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can do this.'**
  String get errorsNotOwner;

  /// No description provided for @errorsOrderInUse.
  ///
  /// In en, this message translates to:
  /// **'This order has charges or payments. Mark it completed instead.'**
  String get errorsOrderInUse;

  /// No description provided for @errorsOrderNotFound.
  ///
  /// In en, this message translates to:
  /// **'Order not found.'**
  String get errorsOrderNotFound;

  /// No description provided for @errorsOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This link has expired.'**
  String get errorsOtpExpired;

  /// No description provided for @errorsOverEmailSendRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many emails. Please try again later.'**
  String get errorsOverEmailSendRateLimit;

  /// No description provided for @errorsOverRequestRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get errorsOverRequestRateLimit;

  /// No description provided for @errorsPaymentBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The payment is earlier than the start of tracking.'**
  String get errorsPaymentBeforeStart;

  /// No description provided for @errorsPaymentExpenseMismatch.
  ///
  /// In en, this message translates to:
  /// **'A payment for a purchase must go to the contact of that purchase.'**
  String get errorsPaymentExpenseMismatch;

  /// No description provided for @errorsPaymentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Payment not found.'**
  String get errorsPaymentNotFound;

  /// No description provided for @errorsPaymentOrderMismatch.
  ///
  /// In en, this message translates to:
  /// **'An order can only be named in money received from its own client.'**
  String get errorsPaymentOrderMismatch;

  /// No description provided for @errorsPaymentPartyRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose who the payment is from or to.'**
  String get errorsPaymentPartyRequired;

  /// No description provided for @errorsProviderDisabled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not available yet.'**
  String get errorsProviderDisabled;

  /// No description provided for @errorsRepairNotFound.
  ///
  /// In en, this message translates to:
  /// **'Repair not found.'**
  String get errorsRepairNotFound;

  /// No description provided for @errorsSamePassword.
  ///
  /// In en, this message translates to:
  /// **'The new password must differ from the old one.'**
  String get errorsSamePassword;

  /// No description provided for @errorsStartAfterPayments.
  ///
  /// In en, this message translates to:
  /// **'There are payments earlier than this date. Delete them or choose an earlier date.'**
  String get errorsStartAfterPayments;

  /// No description provided for @errorsStartDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the start date first.'**
  String get errorsStartDateRequired;

  /// No description provided for @errorsTimesheetAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount for this day.'**
  String get errorsTimesheetAmountRequired;

  /// No description provided for @errorsTimesheetNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a note that explains the amount.'**
  String get errorsTimesheetNoteRequired;

  /// No description provided for @errorsTooManyAttachments.
  ///
  /// In en, this message translates to:
  /// **'No more than 10 files.'**
  String get errorsTooManyAttachments;

  /// No description provided for @errorsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorsUnknown;

  /// No description provided for @errorsUserHasCompany.
  ///
  /// In en, this message translates to:
  /// **'This user already has a company.'**
  String get errorsUserHasCompany;

  /// No description provided for @errorsWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak.'**
  String get errorsWeakPassword;

  /// No description provided for @errorsWorkDateInFuture.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be later than today.'**
  String get errorsWorkDateInFuture;

  /// No description provided for @errorsWorkEntryCharged.
  ///
  /// In en, this message translates to:
  /// **'This work is already in a charge. Take it out of the charge first.'**
  String get errorsWorkEntryCharged;

  /// No description provided for @errorsWorkEntryNotChargeable.
  ///
  /// In en, this message translates to:
  /// **'Some work entries can no longer be charged here. Reload the page and check the list.'**
  String get errorsWorkEntryNotChargeable;

  /// No description provided for @expenseCategoriesDisposal.
  ///
  /// In en, this message translates to:
  /// **'Dump and disposal'**
  String get expenseCategoriesDisposal;

  /// No description provided for @expenseCategoriesFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get expenseCategoriesFuel;

  /// No description provided for @expenseCategoriesHiredEquipment.
  ///
  /// In en, this message translates to:
  /// **'Hired machines'**
  String get expenseCategoriesHiredEquipment;

  /// No description provided for @expenseCategoriesMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseCategoriesMaintenance;

  /// No description provided for @expenseCategoriesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCategoriesOther;

  /// No description provided for @expenseCategoriesParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get expenseCategoriesParts;

  /// No description provided for @expenseCategoriesRepairService.
  ///
  /// In en, this message translates to:
  /// **'Repair services'**
  String get expenseCategoriesRepairService;

  /// No description provided for @expenseCategoriesTransport.
  ///
  /// In en, this message translates to:
  /// **'Delivery and transport'**
  String get expenseCategoriesTransport;

  /// No description provided for @expenseFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String expenseFormAmount(String currency);

  /// No description provided for @expenseFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseFormCategory;

  /// No description provided for @expenseFormChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get expenseFormChooseCategory;

  /// No description provided for @expenseFormContact.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get expenseFormContact;

  /// No description provided for @expenseFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseFormDate;

  /// No description provided for @expenseFormDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The expense, its photos and its payment will be removed. This cannot be undone.'**
  String get expenseFormDeleteText;

  /// No description provided for @expenseFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseFormDeleteTitle;

  /// No description provided for @expenseFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get expenseFormDescription;

  /// No description provided for @expenseFormDescriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'For example: hydraulic hose PC 70.'**
  String get expenseFormDescriptionHelp;

  /// No description provided for @expenseFormLiters.
  ///
  /// In en, this message translates to:
  /// **'Liters'**
  String get expenseFormLiters;

  /// No description provided for @expenseFormMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get expenseFormMachine;

  /// No description provided for @expenseFormNeedsReviewOff.
  ///
  /// In en, this message translates to:
  /// **'Use it when the amount, the date or the machine is unclear.'**
  String get expenseFormNeedsReviewOff;

  /// No description provided for @expenseFormNeedsReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Saved, but not counted in totals until you clarify it.'**
  String get expenseFormNeedsReviewOn;

  /// No description provided for @expenseFormNoContact.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get expenseFormNoContact;

  /// No description provided for @expenseFormNoMachine.
  ///
  /// In en, this message translates to:
  /// **'Shared expense'**
  String get expenseFormNoMachine;

  /// No description provided for @expenseFormNoRepair.
  ///
  /// In en, this message translates to:
  /// **'No repair'**
  String get expenseFormNoRepair;

  /// No description provided for @expenseFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseFormNotes;

  /// No description provided for @expenseFormOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get expenseFormOrder;

  /// No description provided for @expenseFormPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid at once'**
  String get expenseFormPaidNow;

  /// No description provided for @expenseFormPaidNowOff.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet: the company owes this amount to the contact.'**
  String get expenseFormPaidNowOff;

  /// No description provided for @expenseFormPaidNowOn.
  ///
  /// In en, this message translates to:
  /// **'The money has already left the company.'**
  String get expenseFormPaidNowOn;

  /// No description provided for @expenseFormPricePerLiter.
  ///
  /// In en, this message translates to:
  /// **'{price} per liter'**
  String expenseFormPricePerLiter(String price);

  /// No description provided for @expenseFormRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get expenseFormRepair;

  /// No description provided for @expenseFormSaveAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Save and add'**
  String get expenseFormSaveAndAdd;

  /// No description provided for @expenseFormSourceText.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get expenseFormSourceText;

  /// No description provided for @expenseFormSourceTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste the message as it is.'**
  String get expenseFormSourceTextHelp;

  /// No description provided for @expenseListHasFiles.
  ///
  /// In en, this message translates to:
  /// **'Has photos or files'**
  String get expenseListHasFiles;

  /// No description provided for @expenseListLeft.
  ///
  /// In en, this message translates to:
  /// **'left {amount}'**
  String expenseListLeft(String amount);

  /// No description provided for @expenseListPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid later'**
  String get expenseListPaid;

  /// No description provided for @expenseListUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get expenseListUnpaid;

  /// No description provided for @expensesIdDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expensesIdDeletedToast;

  /// No description provided for @expensesIdLeftToPay.
  ///
  /// In en, this message translates to:
  /// **'Left to pay {amount}'**
  String expensesIdLeftToPay(String amount);

  /// No description provided for @expensesIdPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} of {total}'**
  String expensesIdPaid(String paid, String total);

  /// No description provided for @expensesIdPaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get expensesIdPaidInFull;

  /// No description provided for @expensesIdPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get expensesIdPay;

  /// No description provided for @expensesIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expensesIdTitle;

  /// No description provided for @expensesIndexAnyCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expensesIndexAnyCategory;

  /// No description provided for @expensesIndexAnyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get expensesIndexAnyContact;

  /// No description provided for @expensesIndexAnyMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get expensesIndexAnyMachine;

  /// No description provided for @expensesIndexAnyRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get expensesIndexAnyRepair;

  /// No description provided for @expensesIndexClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get expensesIndexClearFilters;

  /// No description provided for @expensesIndexEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get expensesIndexEmpty;

  /// No description provided for @expensesIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found with these filters.'**
  String get expensesIndexNothingFound;

  /// No description provided for @expensesIndexPhotographReceipt.
  ///
  /// In en, this message translates to:
  /// **'Photograph receipt'**
  String get expensesIndexPhotographReceipt;

  /// No description provided for @expensesIndexRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get expensesIndexRepairs;

  /// No description provided for @expensesIndexReviewAllDates.
  ///
  /// In en, this message translates to:
  /// **'Expenses to clarify for all dates. They are not counted in totals.'**
  String get expensesIndexReviewAllDates;

  /// No description provided for @expensesIndexReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Not counted, to clarify: {count}'**
  String expensesIndexReviewNote(String count);

  /// No description provided for @expensesIndexSharedOnly.
  ///
  /// In en, this message translates to:
  /// **'No machine (shared)'**
  String get expensesIndexSharedOnly;

  /// No description provided for @expensesIndexSummary.
  ///
  /// In en, this message translates to:
  /// **'Total for the period'**
  String get expensesIndexSummary;

  /// No description provided for @expensesIndexSummaryFuel.
  ///
  /// In en, this message translates to:
  /// **'Total for the period · fuel {liters}'**
  String expensesIndexSummaryFuel(String liters);

  /// No description provided for @expensesIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesIndexTitle;

  /// No description provided for @expensesIndexUnpaidOnly.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get expensesIndexUnpaidOnly;

  /// No description provided for @expensesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get expensesNewTitle;

  /// No description provided for @googleButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleButtonLabel;

  /// No description provided for @homeAddMachine.
  ///
  /// In en, this message translates to:
  /// **'Add machine'**
  String get homeAddMachine;

  /// No description provided for @homeAdvancesPayable.
  ///
  /// In en, this message translates to:
  /// **'Our advances not used yet: {amount}'**
  String homeAdvancesPayable(String amount);

  /// No description provided for @homeAdvancesReceivable.
  ///
  /// In en, this message translates to:
  /// **'Advances received and not worked off yet: {amount}'**
  String homeAdvancesReceivable(String amount);

  /// No description provided for @homeAdvancesStaff.
  ///
  /// In en, this message translates to:
  /// **'Advances to employees not worked off yet: {amount}'**
  String homeAdvancesStaff(String amount);

  /// No description provided for @homeBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Money and debts are counted from {date}.'**
  String homeBeforeStart(String date);

  /// No description provided for @homeCharged.
  ///
  /// In en, this message translates to:
  /// **'Charged to clients'**
  String get homeCharged;

  /// No description provided for @homeDebtsPayable.
  ///
  /// In en, this message translates to:
  /// **'We owe'**
  String get homeDebtsPayable;

  /// No description provided for @homeDebtsReceivable.
  ///
  /// In en, this message translates to:
  /// **'They owe us'**
  String get homeDebtsReceivable;

  /// No description provided for @homeDebtsStaff.
  ///
  /// In en, this message translates to:
  /// **'We owe employees'**
  String get homeDebtsStaff;

  /// No description provided for @homeFuelBought.
  ///
  /// In en, this message translates to:
  /// **'Fuel bought: {liters}'**
  String homeFuelBought(String liters);

  /// No description provided for @homeMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines in the period'**
  String get homeMachines;

  /// No description provided for @homeMachinesHelp.
  ///
  /// In en, this message translates to:
  /// **'A day without work is a day of downtime. Tap a machine to see its records.'**
  String get homeMachinesHelp;

  /// No description provided for @homeMoneyFlow.
  ///
  /// In en, this message translates to:
  /// **'In the period: received {received}, paid {paid}'**
  String homeMoneyFlow(String paid, String received);

  /// No description provided for @homeMoneyNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get homeMoneyNotSet;

  /// No description provided for @homeMoneyOn.
  ///
  /// In en, this message translates to:
  /// **'Company money on {date}'**
  String homeMoneyOn(String date);

  /// No description provided for @homeMoneyToday.
  ///
  /// In en, this message translates to:
  /// **'Company money today'**
  String get homeMoneyToday;

  /// No description provided for @homePurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases and bills'**
  String get homePurchases;

  /// No description provided for @homeResultHelp.
  ///
  /// In en, this message translates to:
  /// **'Taxes, wear of the machines and buying machines are not in the result.'**
  String get homeResultHelp;

  /// No description provided for @homeResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result for the period'**
  String get homeResultTitle;

  /// No description provided for @homeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get homeSalary;

  /// No description provided for @homeSalaryHelp.
  ///
  /// In en, this message translates to:
  /// **'Confirmed days of the timesheet.'**
  String get homeSalaryHelp;

  /// No description provided for @homeStartText.
  ///
  /// In en, this message translates to:
  /// **'Add each machine with the nickname your team uses. Then enter its work and expenses, and this page will show the totals.'**
  String get homeStartText;

  /// No description provided for @homeStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your machines'**
  String get homeStartTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @layoutAppExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get layoutAppExpenses;

  /// No description provided for @layoutAppHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get layoutAppHome;

  /// No description provided for @layoutAppMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get layoutAppMoney;

  /// No description provided for @layoutAppMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get layoutAppMore;

  /// No description provided for @layoutAppWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get layoutAppWork;

  /// No description provided for @membersAddedToast.
  ///
  /// In en, this message translates to:
  /// **'{email} now has access'**
  String membersAddedToast(String email);

  /// No description provided for @membersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get membersInvite;

  /// No description provided for @membersInviteText.
  ///
  /// In en, this message translates to:
  /// **'They will see and edit everything in the company except settings and members.'**
  String get membersInviteText;

  /// No description provided for @membersInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a partner'**
  String get membersInviteTitle;

  /// No description provided for @membersInvitedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}'**
  String membersInvitedToast(String email);

  /// No description provided for @membersResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get membersResend;

  /// No description provided for @membersRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke access'**
  String get membersRevoke;

  /// No description provided for @membersRevokeText.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer see or change anything in this company.'**
  String membersRevokeText(String name);

  /// No description provided for @membersRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke access?'**
  String get membersRevokeTitle;

  /// No description provided for @membersRevokedToast.
  ///
  /// In en, this message translates to:
  /// **'Access revoked'**
  String get membersRevokedToast;

  /// No description provided for @membersRoleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get membersRoleManager;

  /// No description provided for @membersRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get membersRoleOwner;

  /// No description provided for @membersSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String membersSince(String date);

  /// No description provided for @membersStatusInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get membersStatusInvited;

  /// No description provided for @membersStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Access revoked'**
  String get membersStatusRevoked;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @membersYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get membersYou;

  /// No description provided for @menuChargeWeek.
  ///
  /// In en, this message translates to:
  /// **'Charge the week'**
  String get menuChargeWeek;

  /// No description provided for @menuCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get menuCharges;

  /// No description provided for @menuContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get menuContacts;

  /// No description provided for @menuDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get menuDebts;

  /// No description provided for @menuEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get menuEmployees;

  /// No description provided for @menuEquipment.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get menuEquipment;

  /// No description provided for @menuGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get menuGuide;

  /// No description provided for @menuMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get menuMembers;

  /// No description provided for @menuOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get menuOrders;

  /// No description provided for @menuPayroll.
  ///
  /// In en, this message translates to:
  /// **'Timesheet and salary'**
  String get menuPayroll;

  /// No description provided for @menuPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get menuPrivacy;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get menuTerms;

  /// No description provided for @moneyIdAutoText.
  ///
  /// In en, this message translates to:
  /// **'This payment was created by an expense marked \"paid at once\". Change the amount, the date or the contact in the expense.'**
  String get moneyIdAutoText;

  /// No description provided for @moneyIdDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get moneyIdDeletedToast;

  /// No description provided for @moneyIdOpenExpense.
  ///
  /// In en, this message translates to:
  /// **'Open the expense'**
  String get moneyIdOpenExpense;

  /// No description provided for @moneyIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get moneyIdTitle;

  /// No description provided for @moneyIndexAnyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get moneyIndexAnyContact;

  /// No description provided for @moneyIndexAnyDirection.
  ///
  /// In en, this message translates to:
  /// **'All payments'**
  String get moneyIndexAnyDirection;

  /// No description provided for @moneyIndexAtStart.
  ///
  /// In en, this message translates to:
  /// **'At the start'**
  String get moneyIndexAtStart;

  /// No description provided for @moneyIndexChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get moneyIndexChange;

  /// No description provided for @moneyIndexClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get moneyIndexClearFilters;

  /// No description provided for @moneyIndexDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get moneyIndexDebts;

  /// No description provided for @moneyIndexEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments in this period.'**
  String get moneyIndexEmpty;

  /// No description provided for @moneyIndexListed.
  ///
  /// In en, this message translates to:
  /// **'In the list: received {received}, paid {paid}'**
  String moneyIndexListed(String paid, String received);

  /// No description provided for @moneyIndexNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get moneyIndexNotSet;

  /// No description provided for @moneyIndexNotSetManager.
  ///
  /// In en, this message translates to:
  /// **'The owner has not entered the opening amount yet. Until then only the movement is shown.'**
  String get moneyIndexNotSetManager;

  /// No description provided for @moneyIndexNotSetOwner.
  ///
  /// In en, this message translates to:
  /// **'Enter the start date and the money the company had that morning. Until then only the movement is shown.'**
  String get moneyIndexNotSetOwner;

  /// No description provided for @moneyIndexNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found with these filters.'**
  String get moneyIndexNothingFound;

  /// No description provided for @moneyIndexOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get moneyIndexOpenSettings;

  /// No description provided for @moneyIndexPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get moneyIndexPaid;

  /// No description provided for @moneyIndexReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get moneyIndexReceived;

  /// No description provided for @moneyIndexReviewAllDates.
  ///
  /// In en, this message translates to:
  /// **'Payments to clarify for all dates. They are not counted in money and debts.'**
  String get moneyIndexReviewAllDates;

  /// No description provided for @moneyIndexSince.
  ///
  /// In en, this message translates to:
  /// **'Counted from {date}'**
  String moneyIndexSince(String date);

  /// No description provided for @moneyIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get moneyIndexTitle;

  /// No description provided for @moneyIndexToday.
  ///
  /// In en, this message translates to:
  /// **'Company money today'**
  String get moneyIndexToday;

  /// No description provided for @moneyNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New payment'**
  String get moneyNewTitle;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @orderFormAddRate.
  ///
  /// In en, this message translates to:
  /// **'Add a machine'**
  String get orderFormAddRate;

  /// No description provided for @orderFormChooseClient.
  ///
  /// In en, this message translates to:
  /// **'Choose a client'**
  String get orderFormChooseClient;

  /// No description provided for @orderFormChooseMachine.
  ///
  /// In en, this message translates to:
  /// **'Choose a machine'**
  String get orderFormChooseMachine;

  /// No description provided for @orderFormClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get orderFormClient;

  /// No description provided for @orderFormContractAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get orderFormContractAmount;

  /// No description provided for @orderFormDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its work entries stay and lose the order, its files are deleted. An order with charges or payments cannot be deleted: mark it completed.'**
  String get orderFormDeleteText;

  /// No description provided for @orderFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this order?'**
  String get orderFormDeleteTitle;

  /// No description provided for @orderFormEndsOn.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get orderFormEndsOn;

  /// No description provided for @orderFormMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get orderFormMachine;

  /// No description provided for @orderFormMethod.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get orderFormMethod;

  /// No description provided for @orderFormMethodHelpDaily.
  ///
  /// In en, this message translates to:
  /// **'Every date with work counts as one day.'**
  String get orderFormMethodHelpDaily;

  /// No description provided for @orderFormMethodHelpFixed.
  ///
  /// In en, this message translates to:
  /// **'The total is agreed in advance. You charge it by hand, in one piece or in parts.'**
  String get orderFormMethodHelpFixed;

  /// No description provided for @orderFormMethodHelpHourly.
  ///
  /// In en, this message translates to:
  /// **'The working minutes of a day are added up and rounded up once, then multiplied by the rate.'**
  String get orderFormMethodHelpHourly;

  /// No description provided for @orderFormMethodHelpPerTrip.
  ///
  /// In en, this message translates to:
  /// **'The trips entered for the machine are multiplied by the rate.'**
  String get orderFormMethodHelpPerTrip;

  /// No description provided for @orderFormMethodHelpWeekly.
  ///
  /// In en, this message translates to:
  /// **'A week is six working days: each date with work is one sixth of the weekly rate.'**
  String get orderFormMethodHelpWeekly;

  /// No description provided for @orderFormNoRounding.
  ///
  /// In en, this message translates to:
  /// **'No rounding'**
  String get orderFormNoRounding;

  /// No description provided for @orderFormNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get orderFormNotSet;

  /// No description provided for @orderFormPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get orderFormPlace;

  /// No description provided for @orderFormRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get orderFormRate;

  /// No description provided for @orderFormRatesHelp.
  ///
  /// In en, this message translates to:
  /// **'For when machines of one order are paid differently: an excavator by the hour, a truck by the trip. A machine that is not listed is charged by the pricing of the order.'**
  String get orderFormRatesHelp;

  /// No description provided for @orderFormRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rates by machine'**
  String get orderFormRatesTitle;

  /// No description provided for @orderFormRemoveRate.
  ///
  /// In en, this message translates to:
  /// **'Remove the rate'**
  String get orderFormRemoveRate;

  /// No description provided for @orderFormRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get orderFormRounding;

  /// No description provided for @orderFormRoundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Round a day up to'**
  String get orderFormRoundingTitle;

  /// No description provided for @orderFormStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get orderFormStartsOn;

  /// No description provided for @orderFormTerms.
  ///
  /// In en, this message translates to:
  /// **'What was agreed'**
  String get orderFormTerms;

  /// No description provided for @orderFormTermsHelp.
  ///
  /// In en, this message translates to:
  /// **'Delivery, dumping, the minimum call-out, what happens if a machine breaks down.'**
  String get orderFormTermsHelp;

  /// No description provided for @orderFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get orderFormTitle;

  /// No description provided for @orderFormTitleHelp.
  ///
  /// In en, this message translates to:
  /// **'by client and place'**
  String get orderFormTitleHelp;

  /// No description provided for @ordersCharged.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get ordersCharged;

  /// No description provided for @ordersCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ordersCompleted;

  /// No description provided for @ordersIdAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance from the client'**
  String get ordersIdAdvance;

  /// No description provided for @ordersIdBalanceParts.
  ///
  /// In en, this message translates to:
  /// **'Charged {charged}, received {received}'**
  String ordersIdBalanceParts(String charged, String received);

  /// No description provided for @ordersIdCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get ordersIdCharge;

  /// No description provided for @ordersIdChargesTitle.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get ordersIdChargesTitle;

  /// No description provided for @ordersIdClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get ordersIdClient;

  /// No description provided for @ordersIdComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get ordersIdComplete;

  /// No description provided for @ordersIdCompleteHelp.
  ///
  /// In en, this message translates to:
  /// **'A completed order is not offered in new work entries. Its history and the debt stay.'**
  String get ordersIdCompleteHelp;

  /// No description provided for @ordersIdCompletedText.
  ///
  /// In en, this message translates to:
  /// **'Not offered in new work entries. The history and the debt stay.'**
  String get ordersIdCompletedText;

  /// No description provided for @ordersIdContractLeft.
  ///
  /// In en, this message translates to:
  /// **'Agreed {total}, still to charge {left}'**
  String ordersIdContractLeft(String left, String total);

  /// No description provided for @ordersIdContractOver.
  ///
  /// In en, this message translates to:
  /// **'Agreed {total}, charged {over} more'**
  String ordersIdContractOver(String over, String total);

  /// No description provided for @ordersIdDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get ordersIdDates;

  /// No description provided for @ordersIdEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get ordersIdEditTitle;

  /// No description provided for @ordersIdFilesText.
  ///
  /// In en, this message translates to:
  /// **'The offer given to the client, the final receipt, photos of the site.'**
  String get ordersIdFilesText;

  /// No description provided for @ordersIdFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer and files'**
  String get ordersIdFilesTitle;

  /// No description provided for @ordersIdMethod.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get ordersIdMethod;

  /// No description provided for @ordersIdNoCharges.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged yet. A charge is what the client has to pay for the work.'**
  String get ordersIdNoCharges;

  /// No description provided for @ordersIdNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No money received for this order yet.'**
  String get ordersIdNoPayments;

  /// No description provided for @ordersIdNoWork.
  ///
  /// In en, this message translates to:
  /// **'No work entries for this order yet.'**
  String get ordersIdNoWork;

  /// No description provided for @ordersIdOwes.
  ///
  /// In en, this message translates to:
  /// **'The client owes'**
  String get ordersIdOwes;

  /// No description provided for @ordersIdPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get ordersIdPaymentsTitle;

  /// No description provided for @ordersIdPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get ordersIdPlace;

  /// No description provided for @ordersIdRates.
  ///
  /// In en, this message translates to:
  /// **'By machine'**
  String get ordersIdRates;

  /// No description provided for @ordersIdRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'The latest {count} are shown.'**
  String ordersIdRecentOnly(String count);

  /// No description provided for @ordersIdReopen.
  ///
  /// In en, this message translates to:
  /// **'Return to active'**
  String get ordersIdReopen;

  /// No description provided for @ordersIdRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get ordersIdRounding;

  /// No description provided for @ordersIdTerms.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get ordersIdTerms;

  /// No description provided for @ordersIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get ordersIdTitle;

  /// No description provided for @ordersIdWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get ordersIdWorkTitle;

  /// No description provided for @ordersIndexAdvance.
  ///
  /// In en, this message translates to:
  /// **'advance'**
  String get ordersIndexAdvance;

  /// No description provided for @ordersIndexAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'The amount on the right is what the client still owes for the order.'**
  String get ordersIndexAmountHelp;

  /// No description provided for @ordersIndexChargeWeek.
  ///
  /// In en, this message translates to:
  /// **'Charge the week'**
  String get ordersIndexChargeWeek;

  /// No description provided for @ordersIndexCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get ordersIndexCharges;

  /// No description provided for @ordersIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'An order is one job for a client: who pays, where the machines work and at what price. Work entries are then charged to the client from the order.'**
  String get ordersIndexEmptyText;

  /// No description provided for @ordersIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersIndexEmptyTitle;

  /// No description provided for @ordersIndexNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active orders.'**
  String get ordersIndexNoActive;

  /// No description provided for @ordersIndexNoCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed orders.'**
  String get ordersIndexNoCompleted;

  /// No description provided for @ordersIndexOwes.
  ///
  /// In en, this message translates to:
  /// **'owes'**
  String get ordersIndexOwes;

  /// No description provided for @ordersIndexShowActive.
  ///
  /// In en, this message translates to:
  /// **'Show active'**
  String get ordersIndexShowActive;

  /// No description provided for @ordersIndexShowCompleted.
  ///
  /// In en, this message translates to:
  /// **'Show completed ({count})'**
  String ordersIndexShowCompleted(String count);

  /// No description provided for @ordersIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersIndexTitle;

  /// No description provided for @ordersNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get ordersNewTitle;

  /// No description provided for @ordersNoOrder.
  ///
  /// In en, this message translates to:
  /// **'No order'**
  String get ordersNoOrder;

  /// No description provided for @ordersUncharged.
  ///
  /// In en, this message translates to:
  /// **'Work not charged: {count}'**
  String ordersUncharged(String count);

  /// No description provided for @paymentFormAdvance.
  ///
  /// In en, this message translates to:
  /// **'advance {amount}'**
  String paymentFormAdvance(String amount);

  /// No description provided for @paymentFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String paymentFormAmount(String currency);

  /// No description provided for @paymentFormChooseContact.
  ///
  /// In en, this message translates to:
  /// **'Choose a contact'**
  String get paymentFormChooseContact;

  /// No description provided for @paymentFormChooseEmployee.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee'**
  String get paymentFormChooseEmployee;

  /// No description provided for @paymentFormContactFrom.
  ///
  /// In en, this message translates to:
  /// **'From whom'**
  String get paymentFormContactFrom;

  /// No description provided for @paymentFormContactTo.
  ///
  /// In en, this message translates to:
  /// **'To whom'**
  String get paymentFormContactTo;

  /// No description provided for @paymentFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentFormDate;

  /// No description provided for @paymentFormDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Money and debts will be recalculated. This cannot be undone.'**
  String get paymentFormDeleteText;

  /// No description provided for @paymentFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentFormDeleteTitle;

  /// No description provided for @paymentFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get paymentFormDescription;

  /// No description provided for @paymentFormDirection.
  ///
  /// In en, this message translates to:
  /// **'Received or paid'**
  String get paymentFormDirection;

  /// No description provided for @paymentFormEmployeeInHelp.
  ///
  /// In en, this message translates to:
  /// **'Money the employee gave back. It increases what we owe them.'**
  String get paymentFormEmployeeInHelp;

  /// No description provided for @paymentFormEmployeeOutHelp.
  ///
  /// In en, this message translates to:
  /// **'Salary or an advance. It reduces what we owe this employee.'**
  String get paymentFormEmployeeOutHelp;

  /// No description provided for @paymentFormExpense.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get paymentFormExpense;

  /// No description provided for @paymentFormLeftToPay.
  ///
  /// In en, this message translates to:
  /// **'left to pay {amount}'**
  String paymentFormLeftToPay(String amount);

  /// No description provided for @paymentFormNeedsReviewOff.
  ///
  /// In en, this message translates to:
  /// **'Use it when the amount, the date or the recipient is unclear.'**
  String get paymentFormNeedsReviewOff;

  /// No description provided for @paymentFormNeedsReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Saved, but not counted in money and debts until you clarify it.'**
  String get paymentFormNeedsReviewOn;

  /// No description provided for @paymentFormNoExpense.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get paymentFormNoExpense;

  /// No description provided for @paymentFormOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get paymentFormOrder;

  /// No description provided for @paymentFormOwes.
  ///
  /// In en, this message translates to:
  /// **'owes {amount}'**
  String paymentFormOwes(String amount);

  /// No description provided for @paymentFormPartyKind.
  ///
  /// In en, this message translates to:
  /// **'Contact or employee'**
  String get paymentFormPartyKind;

  /// No description provided for @paymentFormPartyKindsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get paymentFormPartyKindsContact;

  /// No description provided for @paymentFormPartyKindsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get paymentFormPartyKindsEmployee;

  /// No description provided for @paymentFormReference.
  ///
  /// In en, this message translates to:
  /// **'Transfer no.'**
  String get paymentFormReference;

  /// No description provided for @paymentFormSaveAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Save and more'**
  String get paymentFormSaveAndAdd;

  /// No description provided for @paymentFormWeOwe.
  ///
  /// In en, this message translates to:
  /// **'we owe {amount}'**
  String paymentFormWeOwe(String amount);

  /// No description provided for @paymentsFromExpense.
  ///
  /// In en, this message translates to:
  /// **'Paid with the expense'**
  String get paymentsFromExpense;

  /// No description provided for @paymentsIn.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get paymentsIn;

  /// No description provided for @paymentsNoParty.
  ///
  /// In en, this message translates to:
  /// **'No contact'**
  String get paymentsNoParty;

  /// No description provided for @paymentsOut.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentsOut;

  /// No description provided for @payrollIndexAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get payrollIndexAddEmployee;

  /// No description provided for @payrollIndexAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String payrollIndexAdvance(String amount);

  /// No description provided for @payrollIndexAllConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Every day up to today is confirmed.'**
  String get payrollIndexAllConfirmed;

  /// No description provided for @payrollIndexBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Days before {date}, the start of tracking, do not add to the debt: they are inside the old debt of the employee.'**
  String payrollIndexBeforeStart(String date);

  /// No description provided for @payrollIndexConfirmWeek.
  ///
  /// In en, this message translates to:
  /// **'Confirm the week'**
  String get payrollIndexConfirmWeek;

  /// No description provided for @payrollIndexConfirmed.
  ///
  /// In en, this message translates to:
  /// **'confirmed'**
  String get payrollIndexConfirmed;

  /// No description provided for @payrollIndexConfirmedToast.
  ///
  /// In en, this message translates to:
  /// **'Days confirmed: {count}'**
  String payrollIndexConfirmedToast(String count);

  /// No description provided for @payrollIndexEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get payrollIndexEmployees;

  /// No description provided for @payrollIndexEmpty.
  ///
  /// In en, this message translates to:
  /// **'not marked'**
  String get payrollIndexEmpty;

  /// No description provided for @payrollIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add each worker with a daily rate. The week then opens filled in: Monday to Saturday as worked. You only correct the exceptions and confirm.'**
  String get payrollIndexEmptyText;

  /// No description provided for @payrollIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your employees'**
  String get payrollIndexEmptyTitle;

  /// No description provided for @payrollIndexHint.
  ///
  /// In en, this message translates to:
  /// **'Days with a dashed frame are not confirmed yet and are not counted. Tap a day to change it, add a bonus or confirm it alone.'**
  String get payrollIndexHint;

  /// No description provided for @payrollIndexNoRate.
  ///
  /// In en, this message translates to:
  /// **'Set the daily rate first: {names}'**
  String payrollIndexNoRate(String names);

  /// No description provided for @payrollIndexNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'not confirmed'**
  String get payrollIndexNotConfirmed;

  /// No description provided for @payrollIndexPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payrollIndexPay;

  /// No description provided for @payrollIndexPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payrollIndexPayTitle;

  /// No description provided for @payrollIndexPending.
  ///
  /// In en, this message translates to:
  /// **'Days to confirm'**
  String get payrollIndexPending;

  /// No description provided for @payrollIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Timesheet'**
  String get payrollIndexTitle;

  /// No description provided for @payrollIndexWeOwe.
  ///
  /// In en, this message translates to:
  /// **'We owe {amount}'**
  String payrollIndexWeOwe(String amount);

  /// No description provided for @payrollIndexWeekPay.
  ///
  /// In en, this message translates to:
  /// **'Confirmed for the week'**
  String get payrollIndexWeekPay;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodNext.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get periodNext;

  /// No description provided for @periodPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get periodPrevious;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodThisWeek;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @pricingMethodsDaily.
  ///
  /// In en, this message translates to:
  /// **'By the day'**
  String get pricingMethodsDaily;

  /// No description provided for @pricingMethodsFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed price'**
  String get pricingMethodsFixed;

  /// No description provided for @pricingMethodsHourly.
  ///
  /// In en, this message translates to:
  /// **'By the hour'**
  String get pricingMethodsHourly;

  /// No description provided for @pricingMethodsPerTrip.
  ///
  /// In en, this message translates to:
  /// **'By the trip'**
  String get pricingMethodsPerTrip;

  /// No description provided for @pricingMethodsWeekly.
  ///
  /// In en, this message translates to:
  /// **'By the week'**
  String get pricingMethodsWeekly;

  /// No description provided for @pricingQuantitiesDaily0.
  ///
  /// In en, this message translates to:
  /// **'{count} day'**
  String pricingQuantitiesDaily0(String count);

  /// No description provided for @pricingQuantitiesDaily1.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String pricingQuantitiesDaily1(String count);

  /// No description provided for @pricingQuantitiesDaily2.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String pricingQuantitiesDaily2(String count);

  /// No description provided for @pricingQuantitiesFixed.
  ///
  /// In en, this message translates to:
  /// **'fixed'**
  String get pricingQuantitiesFixed;

  /// No description provided for @pricingQuantitiesHourly.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String pricingQuantitiesHourly(String count);

  /// No description provided for @pricingQuantitiesPerTrip0.
  ///
  /// In en, this message translates to:
  /// **'{count} trip'**
  String pricingQuantitiesPerTrip0(String count);

  /// No description provided for @pricingQuantitiesPerTrip1.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String pricingQuantitiesPerTrip1(String count);

  /// No description provided for @pricingQuantitiesPerTrip2.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String pricingQuantitiesPerTrip2(String count);

  /// No description provided for @pricingQuantitiesWeekly0.
  ///
  /// In en, this message translates to:
  /// **'{count} week'**
  String pricingQuantitiesWeekly0(String count);

  /// No description provided for @pricingQuantitiesWeekly1.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String pricingQuantitiesWeekly1(String count);

  /// No description provided for @pricingQuantitiesWeekly2.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String pricingQuantitiesWeekly2(String count);

  /// No description provided for @pricingRatesDaily.
  ///
  /// In en, this message translates to:
  /// **'{amount} per day'**
  String pricingRatesDaily(String amount);

  /// No description provided for @pricingRatesFixed.
  ///
  /// In en, this message translates to:
  /// **'{amount} fixed'**
  String pricingRatesFixed(String amount);

  /// No description provided for @pricingRatesHourly.
  ///
  /// In en, this message translates to:
  /// **'{amount} per hour'**
  String pricingRatesHourly(String amount);

  /// No description provided for @pricingRatesPerTrip.
  ///
  /// In en, this message translates to:
  /// **'{amount} per trip'**
  String pricingRatesPerTrip(String amount);

  /// No description provided for @pricingRatesWeekly.
  ///
  /// In en, this message translates to:
  /// **'{amount} per week'**
  String pricingRatesWeekly(String amount);

  /// No description provided for @repairFormChooseMachine.
  ///
  /// In en, this message translates to:
  /// **'Choose a machine'**
  String get repairFormChooseMachine;

  /// No description provided for @repairFormCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get repairFormCompletedOn;

  /// No description provided for @repairFormCompletedOnHelp.
  ///
  /// In en, this message translates to:
  /// **'Still going'**
  String get repairFormCompletedOnHelp;

  /// No description provided for @repairFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get repairFormDescription;

  /// No description provided for @repairFormDescriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'What broke and what was done.'**
  String get repairFormDescriptionHelp;

  /// No description provided for @repairFormMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get repairFormMachine;

  /// No description provided for @repairFormStartedOn.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get repairFormStartedOn;

  /// No description provided for @repairFormTitle.
  ///
  /// In en, this message translates to:
  /// **'What is repaired'**
  String get repairFormTitle;

  /// No description provided for @repairFormTitleHelp.
  ///
  /// In en, this message translates to:
  /// **'For example: hydraulic hose replacement.'**
  String get repairFormTitleHelp;

  /// No description provided for @repairsIdAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get repairsIdAddExpense;

  /// No description provided for @repairsIdCost.
  ///
  /// In en, this message translates to:
  /// **'Cost of the repair'**
  String get repairsIdCost;

  /// No description provided for @repairsIdDeleteHelp.
  ///
  /// In en, this message translates to:
  /// **'The expenses stay; they are only unlinked from the repair.'**
  String get repairsIdDeleteHelp;

  /// No description provided for @repairsIdDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its expenses stay in the list without a repair. The photos of the repair are removed. This cannot be undone.'**
  String get repairsIdDeleteText;

  /// No description provided for @repairsIdDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this repair?'**
  String get repairsIdDeleteTitle;

  /// No description provided for @repairsIdDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Repair deleted'**
  String get repairsIdDeletedToast;

  /// No description provided for @repairsIdEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get repairsIdEdit;

  /// No description provided for @repairsIdEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit repair'**
  String get repairsIdEditTitle;

  /// No description provided for @repairsIdExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get repairsIdExpenses;

  /// No description provided for @repairsIdMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get repairsIdMachine;

  /// No description provided for @repairsIdNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses linked yet.'**
  String get repairsIdNoExpenses;

  /// No description provided for @repairsIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get repairsIdTitle;

  /// No description provided for @repairsIndexCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get repairsIndexCompletedTitle;

  /// No description provided for @repairsIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'A repair collects several purchases into one breakdown, so you see what it cost in total.'**
  String get repairsIndexEmptyText;

  /// No description provided for @repairsIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No repairs yet'**
  String get repairsIndexEmptyTitle;

  /// No description provided for @repairsIndexOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get repairsIndexOpenTitle;

  /// No description provided for @repairsIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get repairsIndexTitle;

  /// No description provided for @repairsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New repair'**
  String get repairsNewTitle;

  /// No description provided for @repairsOpen.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get repairsOpen;

  /// No description provided for @repairsSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String repairsSince(String date);

  /// No description provided for @resendConfirmationResend.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get resendConfirmationResend;

  /// No description provided for @resendConfirmationResent.
  ///
  /// In en, this message translates to:
  /// **'The link was sent again'**
  String get resendConfirmationResent;

  /// No description provided for @settingsCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get settingsCompany;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsInviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite partner'**
  String get settingsInviteAction;

  /// No description provided for @settingsInviteText.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner so you both see the same numbers.'**
  String get settingsInviteText;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNotSet;

  /// No description provided for @settingsOpeningCash.
  ///
  /// In en, this message translates to:
  /// **'Company money that morning, {currency}'**
  String settingsOpeningCash(String currency);

  /// No description provided for @settingsOpeningCashHelp.
  ///
  /// In en, this message translates to:
  /// **'Cash plus bank accounts, one number. Leave empty if you cannot name it yet.'**
  String get settingsOpeningCashHelp;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change company settings.'**
  String get settingsReadOnly;

  /// No description provided for @settingsStart.
  ///
  /// In en, this message translates to:
  /// **'Start of tracking'**
  String get settingsStart;

  /// No description provided for @settingsStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get settingsStartDate;

  /// No description provided for @settingsStartHelp.
  ///
  /// In en, this message translates to:
  /// **'Money and debts are counted from this day. Payments earlier than this date cannot be entered.'**
  String get settingsStartHelp;

  /// No description provided for @settingsStartNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get settingsStartNote;

  /// No description provided for @settingsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get settingsTimeZone;

  /// No description provided for @settingsTimeZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get settingsTimeZoneLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @setupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create company'**
  String get setupCreate;

  /// No description provided for @setupText.
  ///
  /// In en, this message translates to:
  /// **'All equipment, work and money will be kept inside it.'**
  String get setupText;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your company'**
  String get setupTitle;

  /// No description provided for @timesheetDaySheetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get timesheetDaySheetAmount;

  /// No description provided for @timesheetDaySheetAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'For a part of a day, a paid absence or a special arrangement.'**
  String get timesheetDaySheetAmountHelp;

  /// No description provided for @timesheetDaySheetBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get timesheetDaySheetBonus;

  /// No description provided for @timesheetDaySheetBonusHelp.
  ///
  /// In en, this message translates to:
  /// **'A weekly bonus is entered once, usually on Saturday.'**
  String get timesheetDaySheetBonusHelp;

  /// No description provided for @timesheetDaySheetByRate.
  ///
  /// In en, this message translates to:
  /// **'Paid by the daily rate: {amount}'**
  String timesheetDaySheetByRate(String amount);

  /// No description provided for @timesheetDaySheetClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the day'**
  String get timesheetDaySheetClear;

  /// No description provided for @timesheetDaySheetClearedToast.
  ///
  /// In en, this message translates to:
  /// **'Day cleared'**
  String get timesheetDaySheetClearedToast;

  /// No description provided for @timesheetDaySheetClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get timesheetDaySheetClose;

  /// No description provided for @timesheetDaySheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get timesheetDaySheetConfirm;

  /// No description provided for @timesheetDaySheetConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get timesheetDaySheetConfirmedTitle;

  /// No description provided for @timesheetDaySheetConfirmedToast.
  ///
  /// In en, this message translates to:
  /// **'Day confirmed'**
  String get timesheetDaySheetConfirmedToast;

  /// No description provided for @timesheetDaySheetFrozen.
  ///
  /// In en, this message translates to:
  /// **'Confirmed with {amount}'**
  String timesheetDaySheetFrozen(String amount);

  /// No description provided for @timesheetDaySheetFutureHelp.
  ///
  /// In en, this message translates to:
  /// **'A day in the future can be marked, but not confirmed.'**
  String get timesheetDaySheetFutureHelp;

  /// No description provided for @timesheetDaySheetNoRate.
  ///
  /// In en, this message translates to:
  /// **'The daily rate is not set. Set it in the employee card before confirming.'**
  String get timesheetDaySheetNoRate;

  /// No description provided for @timesheetDaySheetNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get timesheetDaySheetNote;

  /// No description provided for @timesheetDaySheetReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get timesheetDaySheetReopen;

  /// No description provided for @timesheetDaySheetReopenHelp.
  ///
  /// In en, this message translates to:
  /// **'A confirmed day keeps its amount even if the rate changes later. Reopen it to count it again with the current rate.'**
  String get timesheetDaySheetReopenHelp;

  /// No description provided for @timesheetDaySheetSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Without confirming'**
  String get timesheetDaySheetSaveDraft;

  /// No description provided for @timesheetDaySheetStatus.
  ///
  /// In en, this message translates to:
  /// **'What happened that day'**
  String get timesheetDaySheetStatus;

  /// No description provided for @timesheetDaySheetUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get timesheetDaySheetUnpaid;

  /// No description provided for @timesheetStatusesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ready, no orders'**
  String get timesheetStatusesAvailable;

  /// No description provided for @timesheetStatusesDayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get timesheetStatusesDayOff;

  /// No description provided for @timesheetStatusesLeave.
  ///
  /// In en, this message translates to:
  /// **'Time off'**
  String get timesheetStatusesLeave;

  /// No description provided for @timesheetStatusesOther.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get timesheetStatusesOther;

  /// No description provided for @timesheetStatusesSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get timesheetStatusesSick;

  /// No description provided for @timesheetStatusesWorked.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get timesheetStatusesWorked;

  /// No description provided for @unitsDays0.
  ///
  /// In en, this message translates to:
  /// **'{count} day'**
  String unitsDays0(String count);

  /// No description provided for @unitsDays1.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String unitsDays1(String count);

  /// No description provided for @unitsDays2.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String unitsDays2(String count);

  /// No description provided for @unitsHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String unitsHours(String count);

  /// No description provided for @unitsLiters.
  ///
  /// In en, this message translates to:
  /// **'{count} L'**
  String unitsLiters(String count);

  /// No description provided for @unitsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String unitsMinutes(String count);

  /// No description provided for @unitsTrips0.
  ///
  /// In en, this message translates to:
  /// **'{count} trip'**
  String unitsTrips0(String count);

  /// No description provided for @unitsTrips1.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String unitsTrips1(String count);

  /// No description provided for @unitsTrips2.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String unitsTrips2(String count);

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get validationAmount;

  /// No description provided for @validationDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get validationDate;

  /// No description provided for @validationDateBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be earlier than the start of tracking'**
  String get validationDateBeforeStart;

  /// No description provided for @validationDateInFuture.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be later than today'**
  String get validationDateInFuture;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get validationEmail;

  /// No description provided for @validationNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get validationNumber;

  /// No description provided for @validationPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get validationPasswordMin;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @validationSignedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, for example 1500 or -1500'**
  String get validationSignedAmount;

  /// No description provided for @validationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long'**
  String get validationTooLong;

  /// No description provided for @workEntryFormAddInterval.
  ///
  /// In en, this message translates to:
  /// **'Add interval'**
  String get workEntryFormAddInterval;

  /// No description provided for @workEntryFormAddMachine.
  ///
  /// In en, this message translates to:
  /// **'Add machine'**
  String get workEntryFormAddMachine;

  /// No description provided for @workEntryFormChargedText.
  ///
  /// In en, this message translates to:
  /// **'The machine, the date, the amount of work and the order stay as they are. To change them, take the entry out of the charge first.'**
  String get workEntryFormChargedText;

  /// No description provided for @workEntryFormChargedTitle.
  ///
  /// In en, this message translates to:
  /// **'This work is charged to the client'**
  String get workEntryFormChargedTitle;

  /// No description provided for @workEntryFormChooseMachine.
  ///
  /// In en, this message translates to:
  /// **'Choose a machine'**
  String get workEntryFormChooseMachine;

  /// No description provided for @workEntryFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get workEntryFormDate;

  /// No description provided for @workEntryFormDeleteText.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the totals. This cannot be undone.'**
  String get workEntryFormDeleteText;

  /// No description provided for @workEntryFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get workEntryFormDeleteTitle;

  /// No description provided for @workEntryFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get workEntryFormDescription;

  /// No description provided for @workEntryFormEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get workEntryFormEnd;

  /// No description provided for @workEntryFormHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get workEntryFormHours;

  /// No description provided for @workEntryFormIntervals.
  ///
  /// In en, this message translates to:
  /// **'Work time'**
  String get workEntryFormIntervals;

  /// No description provided for @workEntryFormIntervalsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the start and the end of each interval'**
  String get workEntryFormIntervalsRequired;

  /// No description provided for @workEntryFormMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get workEntryFormMachine;

  /// No description provided for @workEntryFormMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get workEntryFormMinutes;

  /// No description provided for @workEntryFormModeIntervals.
  ///
  /// In en, this message translates to:
  /// **'From - to'**
  String get workEntryFormModeIntervals;

  /// No description provided for @workEntryFormModeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get workEntryFormModeTotal;

  /// No description provided for @workEntryFormModeTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get workEntryFormModeTrips;

  /// No description provided for @workEntryFormNeedsReviewOff.
  ///
  /// In en, this message translates to:
  /// **'Use it when something is missing or unclear.'**
  String get workEntryFormNeedsReviewOff;

  /// No description provided for @workEntryFormNeedsReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Saved, but not counted in totals until you clarify it.'**
  String get workEntryFormNeedsReviewOn;

  /// No description provided for @workEntryFormNetTime.
  ///
  /// In en, this message translates to:
  /// **'Net time: {amount}'**
  String workEntryFormNetTime(String amount);

  /// No description provided for @workEntryFormNoMachinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a machine first, then enter its work.'**
  String get workEntryFormNoMachinesTitle;

  /// No description provided for @workEntryFormOpenCharge.
  ///
  /// In en, this message translates to:
  /// **'Open the charge'**
  String get workEntryFormOpenCharge;

  /// No description provided for @workEntryFormOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get workEntryFormOrder;

  /// No description provided for @workEntryFormOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'This machine already has work at this time on this day.'**
  String get workEntryFormOverlapWarning;

  /// No description provided for @workEntryFormPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get workEntryFormPlace;

  /// No description provided for @workEntryFormRemoveInterval.
  ///
  /// In en, this message translates to:
  /// **'Remove interval'**
  String get workEntryFormRemoveInterval;

  /// No description provided for @workEntryFormSaveAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Save and add'**
  String get workEntryFormSaveAndAdd;

  /// No description provided for @workEntryFormSourceText.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get workEntryFormSourceText;

  /// No description provided for @workEntryFormSourceTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste the message as it is.'**
  String get workEntryFormSourceTextHelp;

  /// No description provided for @workEntryFormStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get workEntryFormStart;

  /// No description provided for @workEntryFormTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter time like 08:40'**
  String get workEntryFormTimeFormat;

  /// No description provided for @workEntryFormTotalHelp.
  ///
  /// In en, this message translates to:
  /// **'Net working time. Lunch is not subtracted again.'**
  String get workEntryFormTotalHelp;

  /// No description provided for @workEntryFormTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get workEntryFormTotalTime;

  /// No description provided for @workEntryFormTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get workEntryFormTrips;

  /// No description provided for @workEntryFormTripsSuffix.
  ///
  /// In en, this message translates to:
  /// **'for the day'**
  String get workEntryFormTripsSuffix;

  /// No description provided for @workIdDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get workIdDeletedToast;

  /// No description provided for @workIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found.'**
  String get workIdNotFound;

  /// No description provided for @workIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Work entry'**
  String get workIdTitle;

  /// No description provided for @workIndexAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get workIndexAddEntry;

  /// No description provided for @workIndexAddFor.
  ///
  /// In en, this message translates to:
  /// **'Add work: {machine}'**
  String workIndexAddFor(String machine);

  /// No description provided for @workIndexAddMachine.
  ///
  /// In en, this message translates to:
  /// **'Add machine'**
  String get workIndexAddMachine;

  /// No description provided for @workIndexCellLabel.
  ///
  /// In en, this message translates to:
  /// **'{machine}, {date}'**
  String workIndexCellLabel(String date, String machine);

  /// No description provided for @workIndexDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get workIndexDay;

  /// No description provided for @workIndexDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No work entered for this day.'**
  String get workIndexDayEmpty;

  /// No description provided for @workIndexEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your machines first. Then this screen shows hours and trips of each machine by day.'**
  String get workIndexEmptyText;

  /// No description provided for @workIndexEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No machines yet'**
  String get workIndexEmptyTitle;

  /// No description provided for @workIndexHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a cell to add work or open the day. Yellow cells have entries to clarify; they are not in the totals.'**
  String get workIndexHint;

  /// No description provided for @workIndexIdle.
  ///
  /// In en, this message translates to:
  /// **'No work yet'**
  String get workIndexIdle;

  /// No description provided for @workIndexNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get workIndexNextWeek;

  /// No description provided for @workIndexPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get workIndexPreviousWeek;

  /// No description provided for @workIndexReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Entries to clarify are not in the totals.'**
  String get workIndexReviewNote;

  /// No description provided for @workIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workIndexTitle;

  /// No description provided for @workIndexWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get workIndexWeek;

  /// No description provided for @workNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New work entry'**
  String get workNewTitle;

  /// No description provided for @workNothingToRepeat.
  ///
  /// In en, this message translates to:
  /// **'Nothing to copy: no earlier work, or this day already has entries.'**
  String get workNothingToRepeat;

  /// No description provided for @workRepeatPrevious.
  ///
  /// In en, this message translates to:
  /// **'Repeat previous day'**
  String get workRepeatPrevious;

  /// No description provided for @workRepeated.
  ///
  /// In en, this message translates to:
  /// **'Copied from {date}: {count}'**
  String workRepeated(String count, String date);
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
      <String>['en', 'ru', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
