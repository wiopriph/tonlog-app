// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appCardFieldsFill => 'Fill in';

  @override
  String appCardFieldsMissing(String fields) {
    return '$fields: not set';
  }

  @override
  String get appDateFieldChoose => 'Choose a date';

  @override
  String get appDateFieldClear => 'Clear the date';

  @override
  String get appDateFieldNextDay => 'Next day';

  @override
  String get appDateFieldPreviousDay => 'Previous day';

  @override
  String get appDateFieldToday => 'Today';

  @override
  String get appDateFieldYesterday => 'Yesterday';

  @override
  String get appFilesCamera => 'Camera';

  @override
  String get appFilesPdf => 'PDF file';

  @override
  String get appFilesPhotos => 'Photos';

  @override
  String get appLoadFailed =>
      'Could not load the data. Check the connection and try again.';

  @override
  String get appPickerClose => 'Close';

  @override
  String appPickerCreate(String name) {
    return 'Add \"$name\"';
  }

  @override
  String get appPickerNothingFound => 'Nothing found.';

  @override
  String get appPickerRecent => 'Recent';

  @override
  String get appPickerSearchOrCreate => 'Find or type a new name';

  @override
  String get appRetry => 'Try again';

  @override
  String get appUpdateButton => 'Update';

  @override
  String get appUpdateText =>
      'This version of Tonlog is no longer supported. Install the latest version to continue.';

  @override
  String get appUpdateTitle => 'Update the app';

  @override
  String get appleButtonLabel => 'Continue with Apple';

  @override
  String get attachmentsAdd => 'Add photo or file';

  @override
  String get attachmentsBadType => 'Only photos and PDF files can be attached.';

  @override
  String get attachmentsCannotRead =>
      'This photo could not be read. Save it as JPEG and try again.';

  @override
  String attachmentsDownload(String name) {
    return 'Download $name';
  }

  @override
  String get attachmentsHelp => 'Up to 10 files: photos or PDF, 10 MB each.';

  @override
  String get attachmentsNotUploaded =>
      'Saved, but some files were not uploaded. Add them again here.';

  @override
  String get attachmentsRemove => 'Remove file';

  @override
  String get attachmentsRemoveTitle => 'Delete this file?';

  @override
  String get attachmentsTitle => 'Photos and files';

  @override
  String get attachmentsTooLarge => 'The file is larger than 10 MB.';

  @override
  String get authConfirmBackToLogin => 'Back to sign in';

  @override
  String get authConfirmConfirming => 'Confirming...';

  @override
  String get authConfirmFailedText =>
      'It may have expired or been used already. Request a new one.';

  @override
  String get authConfirmFailedTitle => 'This link did not work';

  @override
  String get authLoginForgotPassword => 'Forgot password?';

  @override
  String get authLoginNoAccount => 'No account yet?';

  @override
  String get authLoginNotConfirmed =>
      'This email is not confirmed yet. Open the link we sent you, or request a new one.';

  @override
  String get authLoginSignIn => 'Sign in';

  @override
  String get authLoginSignUp => 'Create account';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authResetPasswordBackToLogin => 'Back to sign in';

  @override
  String get authResetPasswordNewPassword => 'New password';

  @override
  String get authResetPasswordNewPasswordText =>
      'You will use it to sign in next time.';

  @override
  String get authResetPasswordNewPasswordTitle => 'Choose a password';

  @override
  String get authResetPasswordPasswordHint => 'At least 8 characters';

  @override
  String get authResetPasswordResetText =>
      'Enter your email and we will send you a link to choose a new password.';

  @override
  String get authResetPasswordResetTitle => 'Reset password';

  @override
  String get authResetPasswordSavePassword => 'Save password';

  @override
  String get authResetPasswordSendLink => 'Send link';

  @override
  String authResetPasswordSentText(String email) {
    return 'If an account exists for $email, a reset link is on its way.';
  }

  @override
  String get authResetPasswordSentTitle => 'Check your email';

  @override
  String authSignupAgreement(String privacy, String terms) {
    return 'By creating an account you agree to the $terms and the $privacy.';
  }

  @override
  String get authSignupBackToLogin => 'Back to sign in';

  @override
  String authSignupCheckEmailText(String email) {
    return 'We sent a confirmation link to $email. Open it to finish creating your account.';
  }

  @override
  String get authSignupCheckEmailTitle => 'Check your email';

  @override
  String get authSignupHaveAccount => 'Already have an account?';

  @override
  String get authSignupPasswordHint => 'At least 8 characters';

  @override
  String get authSignupPrivacy => 'Privacy Policy';

  @override
  String get authSignupSignIn => 'Sign in';

  @override
  String get authSignupSignUp => 'Create account';

  @override
  String get authSignupTerms => 'Terms of Service';

  @override
  String get authSignupTitle => 'Create account';

  @override
  String chargeFormAmount(String currency) {
    return 'Amount to pay, $currency';
  }

  @override
  String get chargeFormBackToCalculation => 'Back to the calculation';

  @override
  String chargeFormBeforeStart(String date) {
    return 'Earlier than the start of tracking ($date): this charge will not be counted in debts.';
  }

  @override
  String chargeFormCalculated(String amount, String quantity) {
    return 'By the work entries: $quantity, $amount';
  }

  @override
  String get chargeFormChargeDate => 'Date';

  @override
  String get chargeFormChargeDateHelp =>
      'From this date the client owes the amount.';

  @override
  String get chargeFormChooseMachine => 'Choose a machine';

  @override
  String get chargeFormDeleteText =>
      'Its work entries become not charged again and the client\'s debt is recalculated.';

  @override
  String get chargeFormDeleteTitle => 'Delete this charge?';

  @override
  String get chargeFormDescription => 'Note';

  @override
  String get chargeFormMachine => 'Machine';

  @override
  String get chargeFormMachineOptional => 'Optional for a fixed price.';

  @override
  String get chargeFormMethod => 'Method';

  @override
  String get chargeFormMethodTitle => 'How it is charged';

  @override
  String get chargeFormNeedsReviewOff =>
      'Use it when the amount or the terms are still being agreed.';

  @override
  String get chargeFormNeedsReviewOn =>
      'Saved, but not counted in debts until you clarify it.';

  @override
  String get chargeFormNoWork =>
      'This machine has no uncharged work in the period.';

  @override
  String get chargeFormPeriodFrom => 'Work from';

  @override
  String get chargeFormPeriodTo => 'Work to';

  @override
  String get chargeFormQuantity => 'Quantity';

  @override
  String get chargeFormRateLabelsDaily => 'Per day';

  @override
  String get chargeFormRateLabelsFixed => 'Rate';

  @override
  String get chargeFormRateLabelsHourly => 'Per hour';

  @override
  String get chargeFormRateLabelsPerTrip => 'Per trip';

  @override
  String get chargeFormRateLabelsWeekly => 'Per week';

  @override
  String get chargeFormReason => 'Why it differs from the calculation';

  @override
  String get chargeFormReasonHelp =>
      'For example: agreed a discount, minimum call-out, downtime at the client\'s fault.';

  @override
  String chargeFormReviewSkipped(String count) {
    return 'Entries marked \"To clarify\" are not offered: $count. Clarify them first.';
  }

  @override
  String get chargeFormWorkTitle => 'Work in this charge';

  @override
  String chargeListByHand(String reason) {
    return 'Changed by hand: $reason';
  }

  @override
  String get chargesIdOrder => 'Order';

  @override
  String get chargesIdTitle => 'Charge';

  @override
  String get chargesIndexAnyClient => 'Client';

  @override
  String get chargesIndexAnyMachine => 'Machine';

  @override
  String get chargesIndexChargeWeek => 'Charge the week';

  @override
  String get chargesIndexClearFilters => 'Clear';

  @override
  String get chargesIndexEmpty => 'No charges in this period.';

  @override
  String get chargesIndexNoMachine => 'No machine';

  @override
  String get chargesIndexNothingFound => 'No charges match the filters.';

  @override
  String get chargesIndexOrders => 'Orders';

  @override
  String get chargesIndexReviewAllDates => 'Charges to clarify for all dates.';

  @override
  String chargesIndexReviewNote(String count) {
    return 'To clarify and not counted: $count';
  }

  @override
  String get chargesIndexTitle => 'Charges';

  @override
  String get chargesIndexTotal => 'Charged for the period';

  @override
  String get chargesNewAddOrder => 'Add an order';

  @override
  String get chargesNewChooseOrder => 'Choose the order to charge.';

  @override
  String get chargesNewOrder => 'Order';

  @override
  String get chargesNewTitle => 'New charge';

  @override
  String get chargesWeekAddOrder => 'Add an order';

  @override
  String chargesWeekAmount(String currency) {
    return 'Amount, $currency';
  }

  @override
  String get chargesWeekBackToCalculation => 'Back to the calculation';

  @override
  String chargesWeekBeforeStart(String date) {
    return 'This week is earlier than the start of tracking ($date): its charges will not be counted in debts.';
  }

  @override
  String chargesWeekCalculated(String amount, String quantity) {
    return 'By the work entries: $quantity, $amount';
  }

  @override
  String get chargesWeekCharge => 'Charge';

  @override
  String chargesWeekChargeDateText(String date) {
    return 'charge date $date';
  }

  @override
  String get chargesWeekChargeSelected => 'Charge the chosen';

  @override
  String chargesWeekChargedToast(String amount, String count) {
    return 'Charged: $count, $amount';
  }

  @override
  String get chargesWeekChooseOrder => 'Choose an order';

  @override
  String chargesWeekContractLeft(String left) {
    return 'still to charge $left';
  }

  @override
  String get chargesWeekEmptyText =>
      'All work of this week is charged, or there was no work.';

  @override
  String get chargesWeekEmptyTitle => 'Nothing to charge';

  @override
  String get chargesWeekLooseNoOrders =>
      'There are no active orders yet. Add an order to charge this work.';

  @override
  String get chargesWeekLooseText =>
      'Choose an order and the work joins the charges above.';

  @override
  String get chargesWeekLooseTitle => 'Work without an order';

  @override
  String get chargesWeekManualText =>
      'Fixed prices with something left to charge, and work that does not fit the pricing of its machine in the order. Open the charge and set the amount yourself.';

  @override
  String get chargesWeekManualTitle => 'Charged by hand';

  @override
  String get chargesWeekNoRate => 'No rate is set yet: type the rate here.';

  @override
  String get chargesWeekOpenReview => 'Open the work week';

  @override
  String get chargesWeekProposalsTitle => 'Ready to charge';

  @override
  String get chargesWeekQuantity => 'Quantity';

  @override
  String get chargesWeekRate => 'Rate';

  @override
  String get chargesWeekReason => 'Why it differs from the calculation';

  @override
  String chargesWeekReviewSkipped(String count) {
    return 'Entries marked \"To clarify\" are not offered: $count';
  }

  @override
  String chargesWeekSelectedTotal(String count) {
    return 'Chosen: $count';
  }

  @override
  String get chargesWeekTitle => 'Charge the week';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonAll => 'All';

  @override
  String get commonArchive => 'Archive';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonName => 'Your name';

  @override
  String get commonNeedsReview => 'To clarify';

  @override
  String get commonOr => 'or';

  @override
  String get commonPassword => 'Password';

  @override
  String get commonRestore => 'Restore';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSignOut => 'Sign out';

  @override
  String get companyFieldsCurrency => 'Currency';

  @override
  String get companyFieldsName => 'Company name';

  @override
  String get companyFieldsTimeZone => 'Time zone';

  @override
  String get contactFormContactName => 'Contact';

  @override
  String get contactFormName => 'Name';

  @override
  String get contactFormNameHelp => 'client, shop, workshop';

  @override
  String get contactFormNotes => 'Notes';

  @override
  String get contactFormOpeningHelp =>
      'What was owed on the day you started keeping the books here. Leave empty if nothing. A negative number is an advance.';

  @override
  String get contactFormOpeningNote => 'For what';

  @override
  String get contactFormOpeningPayable => 'We owed';

  @override
  String get contactFormOpeningReceivable => 'Owed us';

  @override
  String get contactFormOpeningTitle => 'Old debts at the start of tracking';

  @override
  String get contactFormPhone => 'Phone';

  @override
  String get contactsIdAdvanceFromContact => 'Advance from the contact';

  @override
  String get contactsIdArchiveHelp =>
      'An archived contact is not offered in new entries. Its history stays.';

  @override
  String get contactsIdArchivedText =>
      'Not offered in new entries. The history still shows it.';

  @override
  String contactsIdArchivedTitle(String date) {
    return 'Archived on $date';
  }

  @override
  String get contactsIdChargesTitle => 'Charges';

  @override
  String get contactsIdContactName => 'Contact';

  @override
  String get contactsIdEditTitle => 'Edit contact';

  @override
  String get contactsIdNetOurs => 'Net, in our favour';

  @override
  String get contactsIdNetTheirs => 'Net, in their favour';

  @override
  String get contactsIdNetZero => 'Net';

  @override
  String get contactsIdNoOrders => 'No orders for this contact yet.';

  @override
  String get contactsIdNoPayments => 'No payments with this contact yet.';

  @override
  String get contactsIdNoPurchases => 'No purchases from this contact yet.';

  @override
  String get contactsIdNotes => 'Notes';

  @override
  String get contactsIdOldDebts => 'Old debts';

  @override
  String contactsIdOldOwesUs(String amount) {
    return 'owed us $amount';
  }

  @override
  String contactsIdOldWeOwe(String amount) {
    return 'we owed $amount';
  }

  @override
  String get contactsIdOrderAdvance => 'advance';

  @override
  String get contactsIdOrderOwes => 'owes';

  @override
  String get contactsIdOrdersTitle => 'Orders';

  @override
  String get contactsIdOurAdvance => 'Our advance';

  @override
  String get contactsIdOwesUs => 'Owes us';

  @override
  String contactsIdPayableParts(String opening, String paid, String purchased) {
    return 'At the start $opening, bought $purchased, paid $paid';
  }

  @override
  String get contactsIdPaymentsTitle => 'Payments';

  @override
  String get contactsIdPhone => 'Phone';

  @override
  String get contactsIdPurchases => 'Purchases';

  @override
  String contactsIdPurchasesTotal(String amount) {
    return 'Bought in total: $amount';
  }

  @override
  String contactsIdReceivableParts(
    String charged,
    String opening,
    String received,
  ) {
    return 'At the start $opening, charged $charged, received $received';
  }

  @override
  String contactsIdRecentOnly(String count) {
    return 'The latest $count are shown.';
  }

  @override
  String get contactsIdTitle => 'Contact';

  @override
  String get contactsIdWeOwe => 'We owe';

  @override
  String get contactsIndexClients => 'Clients';

  @override
  String get contactsIndexEmptyText =>
      'Clients, shops, workshops and machine owners live in one list. You can also add a contact right in the expense form.';

  @override
  String get contactsIndexEmptyTitle => 'No contacts yet';

  @override
  String get contactsIndexNothingFound => 'Nothing found.';

  @override
  String get contactsIndexSearchPlaceholder => 'Name or phone';

  @override
  String get contactsIndexShowActive => 'Show active';

  @override
  String contactsIndexShowArchived(String count) {
    return 'Show archived ($count)';
  }

  @override
  String get contactsIndexSuppliers => 'We buy from';

  @override
  String get contactsIndexTitle => 'Contacts';

  @override
  String get contactsNewTitle => 'New contact';

  @override
  String get dashboardAddMenuClose => 'Close';

  @override
  String get dashboardAddMenuExpense => 'Expense';

  @override
  String get dashboardAddMenuPayment => 'Payment';

  @override
  String get dashboardAddMenuReceipt => 'Photograph receipt';

  @override
  String get dashboardAddMenuTitle => 'What to add';

  @override
  String get dashboardAddMenuWork => 'Work';

  @override
  String get dashboardMachinesArchived => 'In archive';

  @override
  String get dashboardMachinesChargedShared => 'Charged without a machine';

  @override
  String get dashboardMachinesChargedSharedHelp =>
      'Fixed prices, delivery and extras with no machine named.';

  @override
  String get dashboardMachinesColumnsCharged => 'Charged';

  @override
  String get dashboardMachinesColumnsExpenses => 'Expenses';

  @override
  String get dashboardMachinesColumnsMinutes => 'Hours';

  @override
  String get dashboardMachinesColumnsName => 'Machine';

  @override
  String get dashboardMachinesColumnsPerDay => 'Expenses per day of work';

  @override
  String get dashboardMachinesColumnsResult => 'Result';

  @override
  String get dashboardMachinesColumnsTrips => 'Trips';

  @override
  String get dashboardMachinesColumnsWorkDays => 'Days with work';

  @override
  String get dashboardMachinesCompany => 'Company';

  @override
  String dashboardMachinesCompanyFormula(
    String charged,
    String machines,
    String shared,
  ) {
    return 'Machines $machines + without a machine $charged - shared $shared';
  }

  @override
  String get dashboardMachinesCompanyResult => 'Company result';

  @override
  String get dashboardMachinesExternal => 'Hired';

  @override
  String dashboardMachinesFuelPart(String amount) {
    return 'fuel $amount';
  }

  @override
  String dashboardMachinesHours(String amount) {
    return 'hours: $amount';
  }

  @override
  String dashboardMachinesMoneyLine(String charged, String expenses) {
    return 'charged $charged · expenses $expenses';
  }

  @override
  String dashboardMachinesRepairsPart(String amount) {
    return 'repairs $amount';
  }

  @override
  String get dashboardMachinesSharedExpenses => 'Shared expenses';

  @override
  String dashboardMachinesSharedPurchases(String amount) {
    return 'no machine $amount';
  }

  @override
  String dashboardMachinesSharedSalary(String amount) {
    return 'salary $amount';
  }

  @override
  String get dashboardMachinesSortBy => 'Sort by';

  @override
  String dashboardMachinesTrips(String count) {
    return 'trips: $count';
  }

  @override
  String dashboardMachinesWorkDays(String count) {
    return 'Days with work: $count';
  }

  @override
  String get dashboardTasksCashMissing => 'Set the money at the start';

  @override
  String get dashboardTasksReviewCharges => 'Charges to clarify';

  @override
  String get dashboardTasksReviewExpenses => 'Expenses to clarify';

  @override
  String get dashboardTasksReviewPayments => 'Payments to clarify';

  @override
  String get dashboardTasksReviewWork => 'Work to clarify';

  @override
  String get dashboardTasksStartMissing =>
      'Set the start date and the money at the start';

  @override
  String get dashboardTasksTimesheet => 'Timesheet days not confirmed';

  @override
  String get dashboardTasksTitle => 'To check';

  @override
  String get dashboardTasksWorkNotCharged => 'Work not charged to a client';

  @override
  String get debtsHelp =>
      'A debt is what was bought, charged or earned minus what was paid. The lists are never set off against each other.';

  @override
  String debtsOnDate(String date) {
    return 'At the end of $date';
  }

  @override
  String get debtsPayableAdvance => 'Our advance';

  @override
  String debtsPayableAdvances(String amount) {
    return 'Our advances not used yet: $amount';
  }

  @override
  String get debtsPayableEmpty => 'The company owes nobody.';

  @override
  String get debtsPayableTitle => 'We owe';

  @override
  String get debtsReceivableAdvance => 'Advance from the contact';

  @override
  String debtsReceivableAdvances(String amount) {
    return 'Advances received and not worked off yet: $amount';
  }

  @override
  String get debtsReceivableEmpty => 'Nobody owes the company.';

  @override
  String get debtsReceivableTitle => 'They owe us';

  @override
  String get debtsShowToday => 'Show today';

  @override
  String get debtsStaffAdvance => 'Advance to the employee';

  @override
  String debtsStaffAdvances(String amount) {
    return 'Advances to employees not worked off yet: $amount';
  }

  @override
  String get debtsStaffEmpty => 'No salary debt to employees.';

  @override
  String get debtsStaffTitle => 'We owe employees';

  @override
  String get debtsTitle => 'Debts';

  @override
  String get deleteAccountConfirmTitle => 'Delete the account?';

  @override
  String get deleteAccountDoneToast => 'Account deleted';

  @override
  String get deleteAccountManagerText =>
      'Your account will be deleted. The company and everything recorded in it stay. This cannot be undone.';

  @override
  String get deleteAccountMembersText =>
      'Other people still have access to the company. Revoke their access first, then delete the account.';

  @override
  String get deleteAccountNameLabel => 'Type the company name to confirm';

  @override
  String get deleteAccountNameMismatch =>
      'The name does not match the company name.';

  @override
  String deleteAccountOwnerText(String company) {
    return 'The company $company will be deleted with all its records, photos and files, together with your account. This cannot be undone.';
  }

  @override
  String get deleteAccountPlainText =>
      'Your account will be deleted. This cannot be undone.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get employeeFormDailyRate => 'Rate';

  @override
  String get employeeFormDailyRateHelp =>
      'A new rate applies to days that are not confirmed yet. Confirmed days keep the amount they were confirmed with.';

  @override
  String get employeeFormName => 'Name';

  @override
  String get employeeFormNotes => 'Notes';

  @override
  String get employeeFormOpeningBalance => 'We owed';

  @override
  String get employeeFormOpeningHelp =>
      'What the company owed this employee on the day you started keeping the books here. Leave empty if nothing. A negative number is an advance.';

  @override
  String get employeeFormOpeningNote => 'For what';

  @override
  String get employeeFormOpeningTitle => 'Old debt at the start of tracking';

  @override
  String employeeFormPerDay(String currency) {
    return '$currency per day';
  }

  @override
  String get employeeFormPhone => 'Phone';

  @override
  String get employeesIdAdvance => 'Advance to the employee';

  @override
  String get employeesIdArchiveHelp =>
      'An archived employee is not offered in the timesheet. The history and the debt stay.';

  @override
  String get employeesIdArchivedText =>
      'Not offered in the timesheet. The history and the debt stay.';

  @override
  String employeesIdArchivedTitle(String date) {
    return 'Archived on $date';
  }

  @override
  String employeesIdBalanceParts(String accrued, String opening, String paid) {
    return 'At the start $opening, earned $accrued, paid $paid';
  }

  @override
  String employeesIdBonus(String amount) {
    return 'bonus $amount';
  }

  @override
  String get employeesIdDailyRate => 'Rate';

  @override
  String employeesIdDaysTitle(String month) {
    return 'Days in $month';
  }

  @override
  String get employeesIdEditTitle => 'Edit employee';

  @override
  String employeesIdMonthPay(String amount) {
    return 'Confirmed salary for the month: $amount';
  }

  @override
  String get employeesIdNoDays => 'No days marked this month yet.';

  @override
  String get employeesIdNoPayments => 'No payments to this employee yet.';

  @override
  String get employeesIdNotConfirmed => 'Not confirmed';

  @override
  String get employeesIdNotes => 'Notes';

  @override
  String get employeesIdOpeningBalance => 'Old debt';

  @override
  String get employeesIdPay => 'Pay';

  @override
  String get employeesIdPaymentsTitle => 'Payments';

  @override
  String employeesIdPerDay(String amount) {
    return '$amount per day';
  }

  @override
  String get employeesIdPhone => 'Phone';

  @override
  String employeesIdRecentOnly(String count) {
    return 'The latest $count are shown.';
  }

  @override
  String get employeesIdTimesheet => 'Timesheet';

  @override
  String get employeesIdTitle => 'Employee';

  @override
  String get employeesIdWeOwe => 'We owe';

  @override
  String get employeesIndexEmptyText =>
      'Add each worker with a daily rate. Employees do not sign in to Tonlog: you keep their timesheet.';

  @override
  String get employeesIndexEmptyTitle => 'No employees yet';

  @override
  String get employeesIndexNoRate => 'Rate not set';

  @override
  String get employeesIndexNothingFound => 'Nothing found.';

  @override
  String employeesIndexPerDay(String amount) {
    return '$amount per day';
  }

  @override
  String get employeesIndexShowActive => 'Show active';

  @override
  String employeesIndexShowArchived(String count) {
    return 'Show archived ($count)';
  }

  @override
  String get employeesIndexTitle => 'Employees';

  @override
  String get employeesIndexToTimesheet => 'Timesheet';

  @override
  String get employeesNewTitle => 'New employee';

  @override
  String get equipmentCostsExpenses => 'Expenses';

  @override
  String get equipmentCostsFuelPart => 'Of that, fuel';

  @override
  String get equipmentCostsNoRepairs => 'No repairs recorded.';

  @override
  String get equipmentCostsPerWorkDay => 'Per day of work';

  @override
  String get equipmentCostsRepairs => 'Repairs';

  @override
  String get equipmentCostsRepairsPart => 'Of that, repairs';

  @override
  String get equipmentCostsShowExpenses => 'Show these expenses';

  @override
  String get equipmentCostsTitle => 'Costs';

  @override
  String equipmentCostsWorkDays(String count) {
    return 'Days with work: $count';
  }

  @override
  String get equipmentFormAliasesAdd => 'add';

  @override
  String get equipmentFormAliasesHelp => 'Other names, for search';

  @override
  String get equipmentFormBrand => 'Brand';

  @override
  String get equipmentFormIsExternal => 'Hired from someone else';

  @override
  String get equipmentFormIsExternalHelp => 'Not your own machine.';

  @override
  String get equipmentFormModel => 'Model';

  @override
  String get equipmentFormName => 'Name';

  @override
  String get equipmentFormNameHelp => 'what the team calls it';

  @override
  String get equipmentFormNotes => 'Notes';

  @override
  String get equipmentFormPassport => 'Machine papers, optional';

  @override
  String get equipmentFormPlateNumber => 'Plate number';

  @override
  String get equipmentFormType => 'Type';

  @override
  String get equipmentIdAliases => 'Other names';

  @override
  String get equipmentIdArchiveHelp =>
      'An archived machine is not offered for new entries. Its history stays.';

  @override
  String get equipmentIdArchivedText =>
      'Not offered for new entries. The history and reports still show it.';

  @override
  String equipmentIdArchivedTitle(String date) {
    return 'Archived on $date';
  }

  @override
  String get equipmentIdArchivedToast => 'Machine archived';

  @override
  String get equipmentIdBrand => 'Brand';

  @override
  String get equipmentIdEditTitle => 'Edit machine';

  @override
  String get equipmentIdExternal => 'hired';

  @override
  String get equipmentIdModel => 'Model';

  @override
  String get equipmentIdNoWork => 'No work entered yet.';

  @override
  String get equipmentIdNotes => 'Notes';

  @override
  String get equipmentIdPlateNumber => 'Plate number';

  @override
  String get equipmentIdRecentWork => 'Recent work';

  @override
  String get equipmentIdRestoredToast => 'Machine restored';

  @override
  String get equipmentIdTitle => 'Machine';

  @override
  String get equipmentIdType => 'Type';

  @override
  String get equipmentIndexEmptyText =>
      'Add each machine with the nickname your team uses. Then you can enter its work.';

  @override
  String get equipmentIndexEmptyTitle => 'No machines yet';

  @override
  String get equipmentIndexExternal => 'hired';

  @override
  String get equipmentIndexNothingFound => 'Nothing found.';

  @override
  String get equipmentIndexSearchPlaceholder => 'Name or other name';

  @override
  String get equipmentIndexShowActive => 'Show active';

  @override
  String equipmentIndexShowArchived(String count) {
    return 'Show archived ($count)';
  }

  @override
  String get equipmentIndexTitle => 'Machines';

  @override
  String get equipmentNewTitle => 'New machine';

  @override
  String get equipmentTypesCrane => 'Crane';

  @override
  String get equipmentTypesExcavator => 'Excavator';

  @override
  String get equipmentTypesOther => 'Other';

  @override
  String get equipmentTypesTractor => 'Tractor';

  @override
  String get equipmentTypesTruck => 'Truck';

  @override
  String get errorsAlreadyHasCompany => 'You already have a company.';

  @override
  String get errorsAlreadyMember => 'This user is already a member.';

  @override
  String get errorsCannotInviteSelf => 'This is your own email.';

  @override
  String get errorsChargeAmountRequired => 'Enter an amount greater than zero.';

  @override
  String get errorsChargeEquipmentRequired =>
      'Choose a machine for this charge.';

  @override
  String get errorsChargeNotFound => 'Charge not found.';

  @override
  String get errorsChargeQuantityRequired =>
      'Enter a quantity greater than zero.';

  @override
  String get errorsChargeRateRequired => 'Enter the rate.';

  @override
  String get errorsChargeReasonRequired =>
      'The quantity or the amount differs from the calculation. Add the reason.';

  @override
  String get errorsContactExists => 'A contact with this name already exists.';

  @override
  String get errorsContactNotFound => 'Contact not found.';

  @override
  String get errorsContactRequiredForUnpaid =>
      'Choose who you owe: an unpaid expense needs a contact.';

  @override
  String get errorsCurrencyLocked =>
      'The currency cannot be changed once amounts are recorded.';

  @override
  String get errorsDailyRateRequired =>
      'Set the daily rate of the employee first.';

  @override
  String get errorsDateInFuture => 'The date cannot be later than today.';

  @override
  String get errorsDayMinutesExceeded =>
      'This machine would have more than 24 hours on this day.';

  @override
  String get errorsEmailNotConfirmed => 'Confirm your email first.';

  @override
  String get errorsEmployeeExists =>
      'An employee with this name already exists.';

  @override
  String get errorsEmployeeNotFound => 'Employee not found.';

  @override
  String get errorsEquipmentNotFound => 'Machine not found.';

  @override
  String get errorsExpenseAlreadyPaid =>
      'This expense is already marked as paid at once.';

  @override
  String get errorsExpenseAmountRequired =>
      'Enter the amount, or mark the expense to clarify.';

  @override
  String get errorsExpenseHasPayments =>
      'This expense has payments. Remove or unlink them first.';

  @override
  String get errorsExpenseNotFound => 'Expense not found.';

  @override
  String get errorsFuelLitersRequired =>
      'Enter the liters, or mark the expense to clarify.';

  @override
  String get errorsIncompleteWorkEntry =>
      'Fill in the time or trips, or mark the entry to clarify.';

  @override
  String get errorsIntervalsOverlap => 'The time intervals overlap.';

  @override
  String get errorsInvalidAliases =>
      'Too many other names, or one of them is too long.';

  @override
  String get errorsInvalidAttachment => 'The file could not be attached.';

  @override
  String get errorsInvalidCharge =>
      'The charge could not be saved. Check the fields.';

  @override
  String get errorsInvalidChargePeriod =>
      'The period must end on or after the day it starts.';

  @override
  String get errorsInvalidCredentials => 'Wrong email or password.';

  @override
  String get errorsInvalidEmail => 'Enter a valid email.';

  @override
  String get errorsInvalidIntervals =>
      'Check the times: each start must be earlier than its end.';

  @override
  String get errorsInvalidOrderDates =>
      'The end date cannot be earlier than the start date.';

  @override
  String get errorsInvalidOrderRates =>
      'Check the rates by machine: each machine can be listed once.';

  @override
  String get errorsInvalidRepairDates =>
      'The end date cannot be earlier than the start date.';

  @override
  String get errorsInvalidTimeZone => 'Choose a time zone from the list.';

  @override
  String get errorsInvalidWeek => 'The week must start on Monday.';

  @override
  String get errorsInvalidWorkEntry =>
      'This entry cannot be saved. Check the fields.';

  @override
  String get errorsInviteFailed =>
      'The invitation could not be sent. Please try again.';

  @override
  String get errorsMemberNotFound => 'Member not found.';

  @override
  String get errorsNotAuthenticated => 'Please sign in again.';

  @override
  String get errorsNotOwner => 'Only the owner can do this.';

  @override
  String get errorsOrderInUse =>
      'This order has charges or payments. Mark it completed instead.';

  @override
  String get errorsOrderNotFound => 'Order not found.';

  @override
  String get errorsOtpExpired => 'This link has expired.';

  @override
  String get errorsOverEmailSendRateLimit =>
      'Too many emails. Please try again later.';

  @override
  String get errorsOverRequestRateLimit =>
      'Too many attempts. Please try again later.';

  @override
  String get errorsPaymentBeforeStart =>
      'The payment is earlier than the start of tracking.';

  @override
  String get errorsPaymentExpenseMismatch =>
      'A payment for a purchase must go to the contact of that purchase.';

  @override
  String get errorsPaymentNotFound => 'Payment not found.';

  @override
  String get errorsPaymentOrderMismatch =>
      'An order can only be named in money received from its own client.';

  @override
  String get errorsPaymentPartyRequired =>
      'Choose who the payment is from or to.';

  @override
  String get errorsProviderDisabled => 'Google sign-in is not available yet.';

  @override
  String get errorsRepairNotFound => 'Repair not found.';

  @override
  String get errorsSamePassword =>
      'The new password must differ from the old one.';

  @override
  String get errorsStartAfterPayments =>
      'There are payments earlier than this date. Delete them or choose an earlier date.';

  @override
  String get errorsStartDateRequired => 'Choose the start date first.';

  @override
  String get errorsTimesheetAmountRequired => 'Enter the amount for this day.';

  @override
  String get errorsTimesheetNoteRequired =>
      'Add a note that explains the amount.';

  @override
  String get errorsTooManyAttachments => 'No more than 10 files.';

  @override
  String get errorsUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorsUserHasCompany => 'This user already has a company.';

  @override
  String get errorsWeakPassword => 'This password is too weak.';

  @override
  String get errorsWorkDateInFuture => 'The date cannot be later than today.';

  @override
  String get errorsWorkEntryCharged =>
      'This work is already in a charge. Take it out of the charge first.';

  @override
  String get errorsWorkEntryNotChargeable =>
      'Some work entries can no longer be charged here. Reload the page and check the list.';

  @override
  String get expenseCategoriesDisposal => 'Dump and disposal';

  @override
  String get expenseCategoriesFuel => 'Fuel';

  @override
  String get expenseCategoriesHiredEquipment => 'Hired machines';

  @override
  String get expenseCategoriesMaintenance => 'Maintenance';

  @override
  String get expenseCategoriesOther => 'Other';

  @override
  String get expenseCategoriesParts => 'Parts';

  @override
  String get expenseCategoriesRepairService => 'Repair services';

  @override
  String get expenseCategoriesTransport => 'Delivery and transport';

  @override
  String expenseFormAmount(String currency) {
    return 'Amount, $currency';
  }

  @override
  String get expenseFormCategory => 'Category';

  @override
  String get expenseFormChooseCategory => 'Choose';

  @override
  String get expenseFormContact => 'Shop';

  @override
  String get expenseFormDate => 'Date';

  @override
  String get expenseFormDeleteText =>
      'The expense, its photos and its payment will be removed. This cannot be undone.';

  @override
  String get expenseFormDeleteTitle => 'Delete this expense?';

  @override
  String get expenseFormDescription => 'Bought';

  @override
  String get expenseFormDescriptionHelp => 'For example: hydraulic hose PC 70.';

  @override
  String get expenseFormLiters => 'Liters';

  @override
  String get expenseFormMachine => 'Machine';

  @override
  String get expenseFormNeedsReviewOff =>
      'Use it when the amount, the date or the machine is unclear.';

  @override
  String get expenseFormNeedsReviewOn =>
      'Saved, but not counted in totals until you clarify it.';

  @override
  String get expenseFormNoContact => 'Not set';

  @override
  String get expenseFormNoMachine => 'Shared expense';

  @override
  String get expenseFormNoRepair => 'No repair';

  @override
  String get expenseFormNotes => 'Notes';

  @override
  String get expenseFormOrder => 'Order';

  @override
  String get expenseFormPaidNow => 'Paid at once';

  @override
  String get expenseFormPaidNowOff =>
      'Not paid yet: the company owes this amount to the contact.';

  @override
  String get expenseFormPaidNowOn => 'The money has already left the company.';

  @override
  String expenseFormPricePerLiter(String price) {
    return '$price per liter';
  }

  @override
  String get expenseFormRepair => 'Repair';

  @override
  String get expenseFormSaveAndAdd => 'Save and add';

  @override
  String get expenseFormSourceText => 'Original message';

  @override
  String get expenseFormSourceTextHelp => 'Paste the message as it is.';

  @override
  String get expenseListHasFiles => 'Has photos or files';

  @override
  String expenseListLeft(String amount) {
    return 'left $amount';
  }

  @override
  String get expenseListPaid => 'Paid later';

  @override
  String get expenseListUnpaid => 'Not paid';

  @override
  String get expensesIdDeletedToast => 'Expense deleted';

  @override
  String expensesIdLeftToPay(String amount) {
    return 'Left to pay $amount';
  }

  @override
  String expensesIdPaid(String paid, String total) {
    return 'Paid $paid of $total';
  }

  @override
  String get expensesIdPaidInFull => 'Paid in full';

  @override
  String get expensesIdPay => 'Pay';

  @override
  String get expensesIdTitle => 'Expense';

  @override
  String get expensesIndexAnyCategory => 'Category';

  @override
  String get expensesIndexAnyContact => 'Contact';

  @override
  String get expensesIndexAnyMachine => 'Machine';

  @override
  String get expensesIndexAnyRepair => 'Repair';

  @override
  String get expensesIndexClearFilters => 'Clear';

  @override
  String get expensesIndexEmpty => 'No expenses in this period.';

  @override
  String get expensesIndexNothingFound => 'Nothing found with these filters.';

  @override
  String get expensesIndexPhotographReceipt => 'Photograph receipt';

  @override
  String get expensesIndexRepairs => 'Repairs';

  @override
  String get expensesIndexReviewAllDates =>
      'Expenses to clarify for all dates. They are not counted in totals.';

  @override
  String expensesIndexReviewNote(String count) {
    return 'Not counted, to clarify: $count';
  }

  @override
  String get expensesIndexSharedOnly => 'No machine (shared)';

  @override
  String get expensesIndexSummary => 'Total for the period';

  @override
  String expensesIndexSummaryFuel(String liters) {
    return 'Total for the period · fuel $liters';
  }

  @override
  String get expensesIndexTitle => 'Expenses';

  @override
  String get expensesIndexUnpaidOnly => 'Not paid';

  @override
  String get expensesNewTitle => 'New expense';

  @override
  String get googleButtonLabel => 'Continue with Google';

  @override
  String get homeAddMachine => 'Add machine';

  @override
  String homeAdvancesPayable(String amount) {
    return 'Our advances not used yet: $amount';
  }

  @override
  String homeAdvancesReceivable(String amount) {
    return 'Advances received and not worked off yet: $amount';
  }

  @override
  String homeAdvancesStaff(String amount) {
    return 'Advances to employees not worked off yet: $amount';
  }

  @override
  String homeBeforeStart(String date) {
    return 'Money and debts are counted from $date.';
  }

  @override
  String get homeCharged => 'Charged to clients';

  @override
  String get homeDebtsPayable => 'We owe';

  @override
  String get homeDebtsReceivable => 'They owe us';

  @override
  String get homeDebtsStaff => 'We owe employees';

  @override
  String homeFuelBought(String liters) {
    return 'Fuel bought: $liters';
  }

  @override
  String get homeMachines => 'Machines in the period';

  @override
  String get homeMachinesHelp =>
      'A day without work is a day of downtime. Tap a machine to see its records.';

  @override
  String homeMoneyFlow(String paid, String received) {
    return 'In the period: received $received, paid $paid';
  }

  @override
  String get homeMoneyNotSet => 'Not set';

  @override
  String homeMoneyOn(String date) {
    return 'Company money on $date';
  }

  @override
  String get homeMoneyToday => 'Company money today';

  @override
  String get homePurchases => 'Purchases and bills';

  @override
  String get homeResultHelp =>
      'Taxes, wear of the machines and buying machines are not in the result.';

  @override
  String get homeResultTitle => 'Result for the period';

  @override
  String get homeSalary => 'Salary';

  @override
  String get homeSalaryHelp => 'Confirmed days of the timesheet.';

  @override
  String get homeStartText =>
      'Add each machine with the nickname your team uses. Then enter its work and expenses, and this page will show the totals.';

  @override
  String get homeStartTitle => 'Start with your machines';

  @override
  String get homeTitle => 'Home';

  @override
  String get layoutAppExpenses => 'Expenses';

  @override
  String get layoutAppHome => 'Home';

  @override
  String get layoutAppMoney => 'Money';

  @override
  String get layoutAppMore => 'More';

  @override
  String get layoutAppWork => 'Work';

  @override
  String membersAddedToast(String email) {
    return '$email now has access';
  }

  @override
  String get membersInvite => 'Invite';

  @override
  String get membersInviteText =>
      'They will see and edit everything in the company except settings and members.';

  @override
  String get membersInviteTitle => 'Invite a partner';

  @override
  String membersInvitedToast(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get membersResend => 'Send again';

  @override
  String get membersRevoke => 'Revoke access';

  @override
  String membersRevokeText(String name) {
    return '$name will no longer see or change anything in this company.';
  }

  @override
  String get membersRevokeTitle => 'Revoke access?';

  @override
  String get membersRevokedToast => 'Access revoked';

  @override
  String get membersRoleManager => 'Manager';

  @override
  String get membersRoleOwner => 'Owner';

  @override
  String membersSince(String date) {
    return 'since $date';
  }

  @override
  String get membersStatusInvited => 'Invited';

  @override
  String get membersStatusRevoked => 'Access revoked';

  @override
  String get membersTitle => 'Members';

  @override
  String get membersYou => 'you';

  @override
  String get menuChargeWeek => 'Charge the week';

  @override
  String get menuCharges => 'Charges';

  @override
  String get menuContacts => 'Contacts';

  @override
  String get menuDebts => 'Debts';

  @override
  String get menuEmployees => 'Employees';

  @override
  String get menuEquipment => 'Machines';

  @override
  String get menuGuide => 'Guide';

  @override
  String get menuMembers => 'Members';

  @override
  String get menuOrders => 'Orders';

  @override
  String get menuPayroll => 'Timesheet and salary';

  @override
  String get menuPrivacy => 'Privacy Policy';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuTerms => 'Terms of Service';

  @override
  String get moneyIdAutoText =>
      'This payment was created by an expense marked \"paid at once\". Change the amount, the date or the contact in the expense.';

  @override
  String get moneyIdDeletedToast => 'Payment deleted';

  @override
  String get moneyIdOpenExpense => 'Open the expense';

  @override
  String get moneyIdTitle => 'Payment';

  @override
  String get moneyIndexAnyContact => 'Contact';

  @override
  String get moneyIndexAnyDirection => 'All payments';

  @override
  String get moneyIndexAtStart => 'At the start';

  @override
  String get moneyIndexChange => 'Change';

  @override
  String get moneyIndexClearFilters => 'Clear';

  @override
  String get moneyIndexDebts => 'Debts';

  @override
  String get moneyIndexEmpty => 'No payments in this period.';

  @override
  String moneyIndexListed(String paid, String received) {
    return 'In the list: received $received, paid $paid';
  }

  @override
  String get moneyIndexNotSet => 'Not set';

  @override
  String get moneyIndexNotSetManager =>
      'The owner has not entered the opening amount yet. Until then only the movement is shown.';

  @override
  String get moneyIndexNotSetOwner =>
      'Enter the start date and the money the company had that morning. Until then only the movement is shown.';

  @override
  String get moneyIndexNothingFound => 'Nothing found with these filters.';

  @override
  String get moneyIndexOpenSettings => 'Open settings';

  @override
  String get moneyIndexPaid => 'Paid';

  @override
  String get moneyIndexReceived => 'Received';

  @override
  String get moneyIndexReviewAllDates =>
      'Payments to clarify for all dates. They are not counted in money and debts.';

  @override
  String moneyIndexSince(String date) {
    return 'Counted from $date';
  }

  @override
  String get moneyIndexTitle => 'Money';

  @override
  String get moneyIndexToday => 'Company money today';

  @override
  String get moneyNewTitle => 'New payment';

  @override
  String get moreTitle => 'More';

  @override
  String get orderFormAddRate => 'Add a machine';

  @override
  String get orderFormChooseClient => 'Choose a client';

  @override
  String get orderFormChooseMachine => 'Choose a machine';

  @override
  String get orderFormClient => 'Client';

  @override
  String get orderFormContractAmount => 'Total';

  @override
  String get orderFormDeleteText =>
      'Its work entries stay and lose the order, its files are deleted. An order with charges or payments cannot be deleted: mark it completed.';

  @override
  String get orderFormDeleteTitle => 'Delete this order?';

  @override
  String get orderFormEndsOn => 'End';

  @override
  String get orderFormMachine => 'Machine';

  @override
  String get orderFormMethod => 'Pricing';

  @override
  String get orderFormMethodHelpDaily =>
      'Every date with work counts as one day.';

  @override
  String get orderFormMethodHelpFixed =>
      'The total is agreed in advance. You charge it by hand, in one piece or in parts.';

  @override
  String get orderFormMethodHelpHourly =>
      'The working minutes of a day are added up and rounded up once, then multiplied by the rate.';

  @override
  String get orderFormMethodHelpPerTrip =>
      'The trips entered for the machine are multiplied by the rate.';

  @override
  String get orderFormMethodHelpWeekly =>
      'A week is six working days: each date with work is one sixth of the weekly rate.';

  @override
  String get orderFormNoRounding => 'No rounding';

  @override
  String get orderFormNotSet => 'not set';

  @override
  String get orderFormPlace => 'Place';

  @override
  String get orderFormRate => 'Rate';

  @override
  String get orderFormRatesHelp =>
      'For when machines of one order are paid differently: an excavator by the hour, a truck by the trip. A machine that is not listed is charged by the pricing of the order.';

  @override
  String get orderFormRatesTitle => 'Rates by machine';

  @override
  String get orderFormRemoveRate => 'Remove the rate';

  @override
  String get orderFormRounding => 'Rounding';

  @override
  String get orderFormRoundingTitle => 'Round a day up to';

  @override
  String get orderFormStartsOn => 'Start';

  @override
  String get orderFormTerms => 'What was agreed';

  @override
  String get orderFormTermsHelp =>
      'Delivery, dumping, the minimum call-out, what happens if a machine breaks down.';

  @override
  String get orderFormTitle => 'Name';

  @override
  String get orderFormTitleHelp => 'by client and place';

  @override
  String get ordersCharged => 'Charged';

  @override
  String get ordersCompleted => 'Completed';

  @override
  String get ordersIdAdvance => 'Advance from the client';

  @override
  String ordersIdBalanceParts(String charged, String received) {
    return 'Charged $charged, received $received';
  }

  @override
  String get ordersIdCharge => 'Charge';

  @override
  String get ordersIdChargesTitle => 'Charges';

  @override
  String get ordersIdClient => 'Client';

  @override
  String get ordersIdComplete => 'Mark as completed';

  @override
  String get ordersIdCompleteHelp =>
      'A completed order is not offered in new work entries. Its history and the debt stay.';

  @override
  String get ordersIdCompletedText =>
      'Not offered in new work entries. The history and the debt stay.';

  @override
  String ordersIdContractLeft(String left, String total) {
    return 'Agreed $total, still to charge $left';
  }

  @override
  String ordersIdContractOver(String over, String total) {
    return 'Agreed $total, charged $over more';
  }

  @override
  String get ordersIdDates => 'Dates';

  @override
  String get ordersIdEditTitle => 'Edit order';

  @override
  String get ordersIdFilesText =>
      'The offer given to the client, the final receipt, photos of the site.';

  @override
  String get ordersIdFilesTitle => 'Offer and files';

  @override
  String get ordersIdMethod => 'Pricing';

  @override
  String get ordersIdNoCharges =>
      'Nothing charged yet. A charge is what the client has to pay for the work.';

  @override
  String get ordersIdNoPayments => 'No money received for this order yet.';

  @override
  String get ordersIdNoWork => 'No work entries for this order yet.';

  @override
  String get ordersIdOwes => 'The client owes';

  @override
  String get ordersIdPaymentsTitle => 'Money received';

  @override
  String get ordersIdPlace => 'Place';

  @override
  String get ordersIdRates => 'By machine';

  @override
  String ordersIdRecentOnly(String count) {
    return 'The latest $count are shown.';
  }

  @override
  String get ordersIdReopen => 'Return to active';

  @override
  String get ordersIdRounding => 'Rounding';

  @override
  String get ordersIdTerms => 'Agreed';

  @override
  String get ordersIdTitle => 'Order';

  @override
  String get ordersIdWorkTitle => 'Work';

  @override
  String get ordersIndexAdvance => 'advance';

  @override
  String get ordersIndexAmountHelp =>
      'The amount on the right is what the client still owes for the order.';

  @override
  String get ordersIndexChargeWeek => 'Charge the week';

  @override
  String get ordersIndexCharges => 'Charges';

  @override
  String get ordersIndexEmptyText =>
      'An order is one job for a client: who pays, where the machines work and at what price. Work entries are then charged to the client from the order.';

  @override
  String get ordersIndexEmptyTitle => 'No orders yet';

  @override
  String get ordersIndexNoActive => 'No active orders.';

  @override
  String get ordersIndexNoCompleted => 'No completed orders.';

  @override
  String get ordersIndexOwes => 'owes';

  @override
  String get ordersIndexShowActive => 'Show active';

  @override
  String ordersIndexShowCompleted(String count) {
    return 'Show completed ($count)';
  }

  @override
  String get ordersIndexTitle => 'Orders';

  @override
  String get ordersNewTitle => 'New order';

  @override
  String get ordersNoOrder => 'No order';

  @override
  String ordersUncharged(String count) {
    return 'Work not charged: $count';
  }

  @override
  String paymentFormAdvance(String amount) {
    return 'advance $amount';
  }

  @override
  String paymentFormAmount(String currency) {
    return 'Amount, $currency';
  }

  @override
  String get paymentFormChooseContact => 'Choose a contact';

  @override
  String get paymentFormChooseEmployee => 'Choose an employee';

  @override
  String get paymentFormContactFrom => 'From whom';

  @override
  String get paymentFormContactTo => 'To whom';

  @override
  String get paymentFormDate => 'Date';

  @override
  String get paymentFormDeleteText =>
      'Money and debts will be recalculated. This cannot be undone.';

  @override
  String get paymentFormDeleteTitle => 'Delete this payment?';

  @override
  String get paymentFormDescription => 'Note';

  @override
  String get paymentFormDirection => 'Received or paid';

  @override
  String get paymentFormEmployeeInHelp =>
      'Money the employee gave back. It increases what we owe them.';

  @override
  String get paymentFormEmployeeOutHelp =>
      'Salary or an advance. It reduces what we owe this employee.';

  @override
  String get paymentFormExpense => 'Purchase';

  @override
  String paymentFormLeftToPay(String amount) {
    return 'left to pay $amount';
  }

  @override
  String get paymentFormNeedsReviewOff =>
      'Use it when the amount, the date or the recipient is unclear.';

  @override
  String get paymentFormNeedsReviewOn =>
      'Saved, but not counted in money and debts until you clarify it.';

  @override
  String get paymentFormNoExpense => 'Not set';

  @override
  String get paymentFormOrder => 'Order';

  @override
  String paymentFormOwes(String amount) {
    return 'owes $amount';
  }

  @override
  String get paymentFormPartyKind => 'Contact or employee';

  @override
  String get paymentFormPartyKindsContact => 'Contact';

  @override
  String get paymentFormPartyKindsEmployee => 'Employee';

  @override
  String get paymentFormReference => 'Transfer no.';

  @override
  String get paymentFormSaveAndAdd => 'Save and more';

  @override
  String paymentFormWeOwe(String amount) {
    return 'we owe $amount';
  }

  @override
  String get paymentsFromExpense => 'Paid with the expense';

  @override
  String get paymentsIn => 'Received';

  @override
  String get paymentsNoParty => 'No contact';

  @override
  String get paymentsOut => 'Paid';

  @override
  String get payrollIndexAddEmployee => 'Add employee';

  @override
  String payrollIndexAdvance(String amount) {
    return 'Advance $amount';
  }

  @override
  String get payrollIndexAllConfirmed => 'Every day up to today is confirmed.';

  @override
  String payrollIndexBeforeStart(String date) {
    return 'Days before $date, the start of tracking, do not add to the debt: they are inside the old debt of the employee.';
  }

  @override
  String get payrollIndexConfirmWeek => 'Confirm the week';

  @override
  String get payrollIndexConfirmed => 'confirmed';

  @override
  String payrollIndexConfirmedToast(String count) {
    return 'Days confirmed: $count';
  }

  @override
  String get payrollIndexEmployees => 'Employees';

  @override
  String get payrollIndexEmpty => 'not marked';

  @override
  String get payrollIndexEmptyText =>
      'Add each worker with a daily rate. The week then opens filled in: Monday to Saturday as worked. You only correct the exceptions and confirm.';

  @override
  String get payrollIndexEmptyTitle => 'Start with your employees';

  @override
  String get payrollIndexHint =>
      'Days with a dashed frame are not confirmed yet and are not counted. Tap a day to change it, add a bonus or confirm it alone.';

  @override
  String payrollIndexNoRate(String names) {
    return 'Set the daily rate first: $names';
  }

  @override
  String get payrollIndexNotConfirmed => 'not confirmed';

  @override
  String get payrollIndexPay => 'Pay';

  @override
  String get payrollIndexPayTitle => 'Pay';

  @override
  String get payrollIndexPending => 'Days to confirm';

  @override
  String get payrollIndexTitle => 'Timesheet';

  @override
  String payrollIndexWeOwe(String amount) {
    return 'We owe $amount';
  }

  @override
  String get payrollIndexWeekPay => 'Confirmed for the week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodNext => 'Next period';

  @override
  String get periodPrevious => 'Previous period';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodThisWeek => 'This week';

  @override
  String get periodWeek => 'Week';

  @override
  String get pricingMethodsDaily => 'By the day';

  @override
  String get pricingMethodsFixed => 'Fixed price';

  @override
  String get pricingMethodsHourly => 'By the hour';

  @override
  String get pricingMethodsPerTrip => 'By the trip';

  @override
  String get pricingMethodsWeekly => 'By the week';

  @override
  String pricingQuantitiesDaily0(String count) {
    return '$count day';
  }

  @override
  String pricingQuantitiesDaily1(String count) {
    return '$count days';
  }

  @override
  String pricingQuantitiesDaily2(String count) {
    return '$count days';
  }

  @override
  String get pricingQuantitiesFixed => 'fixed';

  @override
  String pricingQuantitiesHourly(String count) {
    return '$count h';
  }

  @override
  String pricingQuantitiesPerTrip0(String count) {
    return '$count trip';
  }

  @override
  String pricingQuantitiesPerTrip1(String count) {
    return '$count trips';
  }

  @override
  String pricingQuantitiesPerTrip2(String count) {
    return '$count trips';
  }

  @override
  String pricingQuantitiesWeekly0(String count) {
    return '$count week';
  }

  @override
  String pricingQuantitiesWeekly1(String count) {
    return '$count weeks';
  }

  @override
  String pricingQuantitiesWeekly2(String count) {
    return '$count weeks';
  }

  @override
  String pricingRatesDaily(String amount) {
    return '$amount per day';
  }

  @override
  String pricingRatesFixed(String amount) {
    return '$amount fixed';
  }

  @override
  String pricingRatesHourly(String amount) {
    return '$amount per hour';
  }

  @override
  String pricingRatesPerTrip(String amount) {
    return '$amount per trip';
  }

  @override
  String pricingRatesWeekly(String amount) {
    return '$amount per week';
  }

  @override
  String get repairFormChooseMachine => 'Choose a machine';

  @override
  String get repairFormCompletedOn => 'Finished';

  @override
  String get repairFormCompletedOnHelp => 'Still going';

  @override
  String get repairFormDescription => 'Description';

  @override
  String get repairFormDescriptionHelp => 'What broke and what was done.';

  @override
  String get repairFormMachine => 'Machine';

  @override
  String get repairFormStartedOn => 'Started';

  @override
  String get repairFormTitle => 'What is repaired';

  @override
  String get repairFormTitleHelp => 'For example: hydraulic hose replacement.';

  @override
  String get repairsIdAddExpense => 'Add expense';

  @override
  String get repairsIdCost => 'Cost of the repair';

  @override
  String get repairsIdDeleteHelp =>
      'The expenses stay; they are only unlinked from the repair.';

  @override
  String get repairsIdDeleteText =>
      'Its expenses stay in the list without a repair. The photos of the repair are removed. This cannot be undone.';

  @override
  String get repairsIdDeleteTitle => 'Delete this repair?';

  @override
  String get repairsIdDeletedToast => 'Repair deleted';

  @override
  String get repairsIdEdit => 'Edit';

  @override
  String get repairsIdEditTitle => 'Edit repair';

  @override
  String get repairsIdExpenses => 'Expenses';

  @override
  String get repairsIdMachine => 'Machine';

  @override
  String get repairsIdNoExpenses => 'No expenses linked yet.';

  @override
  String get repairsIdTitle => 'Repair';

  @override
  String get repairsIndexCompletedTitle => 'Finished';

  @override
  String get repairsIndexEmptyText =>
      'A repair collects several purchases into one breakdown, so you see what it cost in total.';

  @override
  String get repairsIndexEmptyTitle => 'No repairs yet';

  @override
  String get repairsIndexOpenTitle => 'In progress';

  @override
  String get repairsIndexTitle => 'Repairs';

  @override
  String get repairsNewTitle => 'New repair';

  @override
  String get repairsOpen => 'In progress';

  @override
  String repairsSince(String date) {
    return 'Since $date';
  }

  @override
  String get resendConfirmationResend => 'Send the link again';

  @override
  String get resendConfirmationResent => 'The link was sent again';

  @override
  String get settingsCompany => 'Company';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsInviteAction => 'Invite partner';

  @override
  String get settingsInviteText =>
      'Invite your partner so you both see the same numbers.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsNotSet => 'Not set';

  @override
  String settingsOpeningCash(String currency) {
    return 'Company money that morning, $currency';
  }

  @override
  String get settingsOpeningCashHelp =>
      'Cash plus bank accounts, one number. Leave empty if you cannot name it yet.';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsReadOnly => 'Only the owner can change company settings.';

  @override
  String get settingsStart => 'Start of tracking';

  @override
  String get settingsStartDate => 'Start date';

  @override
  String get settingsStartHelp =>
      'Money and debts are counted from this day. Payments earlier than this date cannot be entered.';

  @override
  String get settingsStartNote => 'Note';

  @override
  String get settingsTimeZone => 'Time zone';

  @override
  String get settingsTimeZoneLabel => 'Time zone';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get setupCreate => 'Create company';

  @override
  String get setupText =>
      'All equipment, work and money will be kept inside it.';

  @override
  String get setupTitle => 'Create your company';

  @override
  String get timesheetDaySheetAmount => 'Amount';

  @override
  String get timesheetDaySheetAmountHelp =>
      'For a part of a day, a paid absence or a special arrangement.';

  @override
  String get timesheetDaySheetBonus => 'Bonus';

  @override
  String get timesheetDaySheetBonusHelp =>
      'A weekly bonus is entered once, usually on Saturday.';

  @override
  String timesheetDaySheetByRate(String amount) {
    return 'Paid by the daily rate: $amount';
  }

  @override
  String get timesheetDaySheetClear => 'Clear the day';

  @override
  String get timesheetDaySheetClearedToast => 'Day cleared';

  @override
  String get timesheetDaySheetClose => 'Close';

  @override
  String get timesheetDaySheetConfirm => 'Confirm';

  @override
  String get timesheetDaySheetConfirmedTitle => 'Confirmed';

  @override
  String get timesheetDaySheetConfirmedToast => 'Day confirmed';

  @override
  String timesheetDaySheetFrozen(String amount) {
    return 'Confirmed with $amount';
  }

  @override
  String get timesheetDaySheetFutureHelp =>
      'A day in the future can be marked, but not confirmed.';

  @override
  String get timesheetDaySheetNoRate =>
      'The daily rate is not set. Set it in the employee card before confirming.';

  @override
  String get timesheetDaySheetNote => 'Note';

  @override
  String get timesheetDaySheetReopen => 'Reopen';

  @override
  String get timesheetDaySheetReopenHelp =>
      'A confirmed day keeps its amount even if the rate changes later. Reopen it to count it again with the current rate.';

  @override
  String get timesheetDaySheetSaveDraft => 'Without confirming';

  @override
  String get timesheetDaySheetStatus => 'What happened that day';

  @override
  String get timesheetDaySheetUnpaid => 'Not paid';

  @override
  String get timesheetStatusesAvailable => 'Ready, no orders';

  @override
  String get timesheetStatusesDayOff => 'Day off';

  @override
  String get timesheetStatusesLeave => 'Time off';

  @override
  String get timesheetStatusesOther => 'Other amount';

  @override
  String get timesheetStatusesSick => 'Sick';

  @override
  String get timesheetStatusesWorked => 'Worked';

  @override
  String unitsDays0(String count) {
    return '$count day';
  }

  @override
  String unitsDays1(String count) {
    return '$count days';
  }

  @override
  String unitsDays2(String count) {
    return '$count days';
  }

  @override
  String unitsHours(String count) {
    return '$count h';
  }

  @override
  String unitsLiters(String count) {
    return '$count L';
  }

  @override
  String unitsMinutes(String count) {
    return '$count min';
  }

  @override
  String unitsTrips0(String count) {
    return '$count trip';
  }

  @override
  String unitsTrips1(String count) {
    return '$count trips';
  }

  @override
  String unitsTrips2(String count) {
    return '$count trips';
  }

  @override
  String get validationAmount => 'Enter an amount greater than zero';

  @override
  String get validationDate => 'Choose a date';

  @override
  String get validationDateBeforeStart =>
      'The date cannot be earlier than the start of tracking';

  @override
  String get validationDateInFuture => 'The date cannot be later than today';

  @override
  String get validationEmail => 'Enter a valid email';

  @override
  String get validationNumber => 'Enter a number';

  @override
  String get validationPasswordMin => 'At least 8 characters';

  @override
  String get validationRequired => 'Required';

  @override
  String get validationSignedAmount =>
      'Enter an amount, for example 1500 or -1500';

  @override
  String get validationTooLong => 'Too long';

  @override
  String get workEntryFormAddInterval => 'Add interval';

  @override
  String get workEntryFormAddMachine => 'Add machine';

  @override
  String get workEntryFormChargedText =>
      'The machine, the date, the amount of work and the order stay as they are. To change them, take the entry out of the charge first.';

  @override
  String get workEntryFormChargedTitle => 'This work is charged to the client';

  @override
  String get workEntryFormChooseMachine => 'Choose a machine';

  @override
  String get workEntryFormDate => 'Date';

  @override
  String get workEntryFormDeleteText =>
      'It will be removed from the totals. This cannot be undone.';

  @override
  String get workEntryFormDeleteTitle => 'Delete this entry?';

  @override
  String get workEntryFormDescription => 'Description';

  @override
  String get workEntryFormEnd => 'End';

  @override
  String get workEntryFormHours => 'h';

  @override
  String get workEntryFormIntervals => 'Work time';

  @override
  String get workEntryFormIntervalsRequired =>
      'Enter the start and the end of each interval';

  @override
  String get workEntryFormMachine => 'Machine';

  @override
  String get workEntryFormMinutes => 'min';

  @override
  String get workEntryFormModeIntervals => 'From - to';

  @override
  String get workEntryFormModeTotal => 'Total time';

  @override
  String get workEntryFormModeTrips => 'Trips';

  @override
  String get workEntryFormNeedsReviewOff =>
      'Use it when something is missing or unclear.';

  @override
  String get workEntryFormNeedsReviewOn =>
      'Saved, but not counted in totals until you clarify it.';

  @override
  String workEntryFormNetTime(String amount) {
    return 'Net time: $amount';
  }

  @override
  String get workEntryFormNoMachinesTitle =>
      'Add a machine first, then enter its work.';

  @override
  String get workEntryFormOpenCharge => 'Open the charge';

  @override
  String get workEntryFormOrder => 'Order';

  @override
  String get workEntryFormOverlapWarning =>
      'This machine already has work at this time on this day.';

  @override
  String get workEntryFormPlace => 'Place';

  @override
  String get workEntryFormRemoveInterval => 'Remove interval';

  @override
  String get workEntryFormSaveAndAdd => 'Save and add';

  @override
  String get workEntryFormSourceText => 'Original message';

  @override
  String get workEntryFormSourceTextHelp => 'Paste the message as it is.';

  @override
  String get workEntryFormStart => 'Start';

  @override
  String get workEntryFormTimeFormat => 'Enter time like 08:40';

  @override
  String get workEntryFormTotalHelp =>
      'Net working time. Lunch is not subtracted again.';

  @override
  String get workEntryFormTotalTime => 'Worked';

  @override
  String get workEntryFormTrips => 'Trips';

  @override
  String get workEntryFormTripsSuffix => 'for the day';

  @override
  String get workIdDeletedToast => 'Entry deleted';

  @override
  String get workIdNotFound => 'Entry not found.';

  @override
  String get workIdTitle => 'Work entry';

  @override
  String get workIndexAddEntry => 'Add entry';

  @override
  String workIndexAddFor(String machine) {
    return 'Add work: $machine';
  }

  @override
  String get workIndexAddMachine => 'Add machine';

  @override
  String workIndexCellLabel(String date, String machine) {
    return '$machine, $date';
  }

  @override
  String get workIndexDay => 'Day';

  @override
  String get workIndexDayEmpty => 'No work entered for this day.';

  @override
  String get workIndexEmptyText =>
      'Add your machines first. Then this screen shows hours and trips of each machine by day.';

  @override
  String get workIndexEmptyTitle => 'No machines yet';

  @override
  String get workIndexHint =>
      'Tap a cell to add work or open the day. Yellow cells have entries to clarify; they are not in the totals.';

  @override
  String get workIndexIdle => 'No work yet';

  @override
  String get workIndexNextWeek => 'Next week';

  @override
  String get workIndexPreviousWeek => 'Previous week';

  @override
  String get workIndexReviewNote => 'Entries to clarify are not in the totals.';

  @override
  String get workIndexTitle => 'Work';

  @override
  String get workIndexWeek => 'Week';

  @override
  String get workNewTitle => 'New work entry';

  @override
  String get workNothingToRepeat =>
      'Nothing to copy: no earlier work, or this day already has entries.';

  @override
  String get workRepeatPrevious => 'Repeat previous day';

  @override
  String workRepeated(String count, String date) {
    return 'Copied from $date: $count';
  }
}
