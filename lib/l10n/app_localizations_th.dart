// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appCardFieldsFill => 'กรอก';

  @override
  String appCardFieldsMissing(String fields) {
    return '$fields: ยังไม่ระบุ';
  }

  @override
  String get appDateFieldChoose => 'เลือกวันที่';

  @override
  String get appDateFieldClear => 'ล้างวันที่';

  @override
  String get appDateFieldNextDay => 'วันถัดไป';

  @override
  String get appDateFieldPreviousDay => 'วันก่อนหน้า';

  @override
  String get appDateFieldToday => 'วันนี้';

  @override
  String get appDateFieldYesterday => 'เมื่อวาน';

  @override
  String get appFilesCamera => 'กล้อง';

  @override
  String get appFilesPdf => 'ไฟล์ PDF';

  @override
  String get appFilesPhotos => 'รูปภาพ';

  @override
  String get appLoadFailed =>
      'โหลดข้อมูลไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get appPickerClose => 'ปิด';

  @override
  String appPickerCreate(String name) {
    return 'เพิ่ม \"$name\"';
  }

  @override
  String get appPickerNothingFound => 'ไม่พบรายการ';

  @override
  String get appPickerRecent => 'ล่าสุด';

  @override
  String get appPickerSearchOrCreate => 'ค้นหาหรือพิมพ์ชื่อใหม่';

  @override
  String get appRetry => 'ลองอีกครั้ง';

  @override
  String get appUpdateButton => 'อัปเดต';

  @override
  String get appUpdateText =>
      'Tonlog เวอร์ชันนี้ไม่รองรับแล้ว ติดตั้งเวอร์ชันล่าสุดเพื่อใช้งานต่อ';

  @override
  String get appUpdateTitle => 'อัปเดตแอป';

  @override
  String get appleButtonLabel => 'ดำเนินการต่อด้วย Apple';

  @override
  String get attachmentsAdd => 'เพิ่มรูปหรือไฟล์';

  @override
  String get attachmentsBadType => 'แนบได้เฉพาะรูปและไฟล์ PDF';

  @override
  String get attachmentsCannotRead =>
      'อ่านรูปนี้ไม่ได้ บันทึกเป็น JPEG แล้วลองอีกครั้ง';

  @override
  String attachmentsDownload(String name) {
    return 'ดาวน์โหลด $name';
  }

  @override
  String get attachmentsHelp =>
      'ได้สูงสุด 10 ไฟล์: รูปหรือ PDF ไฟล์ละไม่เกิน 10 MB';

  @override
  String get attachmentsNotUploaded =>
      'บันทึกแล้ว แต่บางไฟล์อัปโหลดไม่สำเร็จ เพิ่มอีกครั้งได้ที่นี่';

  @override
  String get attachmentsRemove => 'ลบไฟล์';

  @override
  String get attachmentsRemoveTitle => 'ลบไฟล์นี้?';

  @override
  String get attachmentsTitle => 'รูปและไฟล์';

  @override
  String get attachmentsTooLarge => 'ไฟล์มีขนาดเกิน 10 MB';

  @override
  String get authConfirmBackToLogin => 'กลับไปหน้าเข้าสู่ระบบ';

  @override
  String get authConfirmConfirming => 'กำลังยืนยัน...';

  @override
  String get authConfirmFailedText =>
      'ลิงก์อาจหมดอายุหรือถูกใช้ไปแล้ว กรุณาขอลิงก์ใหม่';

  @override
  String get authConfirmFailedTitle => 'ลิงก์นี้ใช้ไม่ได้';

  @override
  String get authLoginForgotPassword => 'ลืมรหัสผ่าน?';

  @override
  String get authLoginNoAccount => 'ยังไม่มีบัญชี?';

  @override
  String get authLoginNotConfirmed =>
      'อีเมลนี้ยังไม่ได้ยืนยัน เปิดลิงก์ที่เราส่งให้ หรือขอลิงก์ใหม่';

  @override
  String get authLoginSignIn => 'เข้าสู่ระบบ';

  @override
  String get authLoginSignUp => 'สร้างบัญชี';

  @override
  String get authLoginTitle => 'เข้าสู่ระบบ';

  @override
  String get authResetPasswordBackToLogin => 'กลับไปหน้าเข้าสู่ระบบ';

  @override
  String get authResetPasswordNewPassword => 'รหัสผ่านใหม่';

  @override
  String get authResetPasswordNewPasswordText =>
      'คุณจะใช้รหัสนี้เข้าสู่ระบบครั้งต่อไป';

  @override
  String get authResetPasswordNewPasswordTitle => 'ตั้งรหัสผ่าน';

  @override
  String get authResetPasswordPasswordHint => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get authResetPasswordResetText =>
      'กรอกอีเมล แล้วเราจะส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ให้';

  @override
  String get authResetPasswordResetTitle => 'รีเซ็ตรหัสผ่าน';

  @override
  String get authResetPasswordSavePassword => 'บันทึกรหัสผ่าน';

  @override
  String get authResetPasswordSendLink => 'ส่งลิงก์';

  @override
  String authResetPasswordSentText(String email) {
    return 'หากมีบัญชีสำหรับ $email ลิงก์รีเซ็ตกำลังถูกส่งไป';
  }

  @override
  String get authResetPasswordSentTitle => 'ตรวจสอบอีเมลของคุณ';

  @override
  String authSignupAgreement(String privacy, String terms) {
    return 'เมื่อสร้างบัญชี ถือว่าคุณยอมรับ$termsและ$privacy';
  }

  @override
  String get authSignupBackToLogin => 'กลับไปหน้าเข้าสู่ระบบ';

  @override
  String authSignupCheckEmailText(String email) {
    return 'เราส่งลิงก์ยืนยันไปที่ $email แล้ว เปิดลิงก์เพื่อสร้างบัญชีให้เสร็จ';
  }

  @override
  String get authSignupCheckEmailTitle => 'ตรวจสอบอีเมลของคุณ';

  @override
  String get authSignupHaveAccount => 'มีบัญชีอยู่แล้ว?';

  @override
  String get authSignupPasswordHint => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get authSignupPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get authSignupSignIn => 'เข้าสู่ระบบ';

  @override
  String get authSignupSignUp => 'สร้างบัญชี';

  @override
  String get authSignupTerms => 'ข้อกำหนดการใช้งาน';

  @override
  String get authSignupTitle => 'สร้างบัญชี';

  @override
  String chargeFormAmount(String currency) {
    return 'ยอดที่ต้องจ่าย $currency';
  }

  @override
  String get chargeFormBackToCalculation => 'กลับไปใช้ยอดที่คำนวณ';

  @override
  String chargeFormBeforeStart(String date) {
    return 'ก่อนวันเริ่มบันทึก ($date): รายการนี้จะไม่นับรวมในยอดค้าง';
  }

  @override
  String chargeFormCalculated(String amount, String quantity) {
    return 'ตามรายการงาน: $quantity $amount';
  }

  @override
  String get chargeFormChargeDate => 'วันที่';

  @override
  String get chargeFormChargeDateHelp => 'ลูกค้าค้างยอดนี้ตั้งแต่วันที่นี้';

  @override
  String get chargeFormChooseMachine => 'เลือกเครื่องจักร';

  @override
  String get chargeFormDeleteText =>
      'รายการงานจะกลับเป็นยังไม่เรียกเก็บ และยอดค้างของลูกค้าจะคำนวณใหม่';

  @override
  String get chargeFormDeleteTitle => 'ลบรายการเรียกเก็บนี้?';

  @override
  String get chargeFormDescription => 'หมายเหตุ';

  @override
  String get chargeFormMachine => 'เครื่องจักร';

  @override
  String get chargeFormMachineOptional => 'ไม่บังคับสำหรับราคาเหมา';

  @override
  String get chargeFormMethod => 'วิธีคิด';

  @override
  String get chargeFormMethodTitle => 'คิดเงินแบบไหน';

  @override
  String get chargeFormNeedsReviewOff =>
      'ใช้เมื่อยอดเงินหรือเงื่อนไขยังตกลงกันไม่เสร็จ';

  @override
  String get chargeFormNeedsReviewOn =>
      'บันทึกแล้ว แต่ยังไม่นับรวมในยอดค้างจนกว่าจะตรวจสอบ';

  @override
  String get chargeFormNoWork =>
      'เครื่องจักรนี้ไม่มีงานที่ยังไม่เรียกเก็บในช่วงนี้';

  @override
  String get chargeFormPeriodFrom => 'งานตั้งแต่';

  @override
  String get chargeFormPeriodTo => 'งานถึง';

  @override
  String get chargeFormQuantity => 'จำนวน';

  @override
  String get chargeFormRateLabelsDaily => 'ต่อวัน';

  @override
  String get chargeFormRateLabelsFixed => 'ราคา';

  @override
  String get chargeFormRateLabelsHourly => 'ต่อชั่วโมง';

  @override
  String get chargeFormRateLabelsPerTrip => 'ต่อเที่ยว';

  @override
  String get chargeFormRateLabelsWeekly => 'ต่อสัปดาห์';

  @override
  String get chargeFormReason => 'ทำไมไม่ตรงกับที่คำนวณ';

  @override
  String get chargeFormReasonHelp =>
      'เช่น ตกลงส่วนลด ขั้นต่ำต่อครั้ง หรือเครื่องจอดรอเพราะลูกค้า';

  @override
  String chargeFormReviewSkipped(String count) {
    return 'รายการที่ \"ต้องตรวจสอบ\" จะไม่แสดงให้เลือก: $count ตรวจสอบให้เรียบร้อยก่อน';
  }

  @override
  String get chargeFormWorkTitle => 'งานในรายการเรียกเก็บนี้';

  @override
  String chargeListByHand(String reason) {
    return 'แก้ไขเอง: $reason';
  }

  @override
  String get chargesIdOrder => 'ออเดอร์';

  @override
  String get chargesIdTitle => 'รายการเรียกเก็บ';

  @override
  String get chargesIndexAnyClient => 'ลูกค้า';

  @override
  String get chargesIndexAnyMachine => 'เครื่องจักร';

  @override
  String get chargesIndexChargeWeek => 'เรียกเก็บประจำสัปดาห์';

  @override
  String get chargesIndexClearFilters => 'ล้าง';

  @override
  String get chargesIndexEmpty => 'ไม่มีรายการเรียกเก็บในช่วงนี้';

  @override
  String get chargesIndexNoMachine => 'ไม่ระบุเครื่องจักร';

  @override
  String get chargesIndexNothingFound => 'ไม่มีรายการเรียกเก็บที่ตรงกับตัวกรอง';

  @override
  String get chargesIndexOrders => 'ออเดอร์';

  @override
  String get chargesIndexReviewAllDates =>
      'รายการเรียกเก็บที่ต้องตรวจสอบ ทุกวันที่';

  @override
  String chargesIndexReviewNote(String count) {
    return 'ต้องตรวจสอบและยังไม่นับ: $count';
  }

  @override
  String get chargesIndexTitle => 'รายการเรียกเก็บ';

  @override
  String get chargesIndexTotal => 'เรียกเก็บในช่วงนี้';

  @override
  String get chargesNewAddOrder => 'เพิ่มออเดอร์';

  @override
  String get chargesNewChooseOrder => 'เลือกออเดอร์ที่จะเรียกเก็บ';

  @override
  String get chargesNewOrder => 'ออเดอร์';

  @override
  String get chargesNewTitle => 'รายการเรียกเก็บใหม่';

  @override
  String get chargesWeekAddOrder => 'เพิ่มออเดอร์';

  @override
  String chargesWeekAmount(String currency) {
    return 'ยอดเงิน $currency';
  }

  @override
  String get chargesWeekBackToCalculation => 'กลับไปใช้ยอดที่คำนวณ';

  @override
  String chargesWeekBeforeStart(String date) {
    return 'สัปดาห์นี้อยู่ก่อนวันเริ่มบันทึก ($date): รายการเรียกเก็บจะไม่นับรวมในยอดค้าง';
  }

  @override
  String chargesWeekCalculated(String amount, String quantity) {
    return 'ตามรายการงาน: $quantity $amount';
  }

  @override
  String get chargesWeekCharge => 'เรียกเก็บ';

  @override
  String chargesWeekChargeDateText(String date) {
    return 'วันที่เรียกเก็บ $date';
  }

  @override
  String get chargesWeekChargeSelected => 'เรียกเก็บรายการที่เลือก';

  @override
  String chargesWeekChargedToast(String amount, String count) {
    return 'เรียกเก็บแล้ว: $count รายการ $amount';
  }

  @override
  String get chargesWeekChooseOrder => 'เลือกออเดอร์';

  @override
  String chargesWeekContractLeft(String left) {
    return 'เหลือเรียกเก็บ $left';
  }

  @override
  String get chargesWeekEmptyText =>
      'งานของสัปดาห์นี้เรียกเก็บครบแล้ว หรือไม่มีงาน';

  @override
  String get chargesWeekEmptyTitle => 'ไม่มีอะไรต้องเรียกเก็บ';

  @override
  String get chargesWeekLooseNoOrders =>
      'ยังไม่มีออเดอร์ที่กำลังทำ เพิ่มออเดอร์เพื่อเรียกเก็บงานนี้';

  @override
  String get chargesWeekLooseText =>
      'เลือกออเดอร์ แล้วงานจะไปรวมกับรายการเรียกเก็บด้านบน';

  @override
  String get chargesWeekLooseTitle => 'งานที่ไม่มีออเดอร์';

  @override
  String get chargesWeekManualText =>
      'ราคาเหมาที่ยังเรียกเก็บไม่ครบ และงานที่ไม่ตรงกับวิธีคิดราคาของเครื่องจักรในออเดอร์ เปิดรายการเรียกเก็บแล้วกำหนดยอดเอง';

  @override
  String get chargesWeekManualTitle => 'เรียกเก็บเอง';

  @override
  String get chargesWeekNoRate => 'ยังไม่ได้กำหนดราคา พิมพ์ราคาที่นี่';

  @override
  String get chargesWeekOpenReview => 'เปิดสัปดาห์งาน';

  @override
  String get chargesWeekProposalsTitle => 'พร้อมเรียกเก็บ';

  @override
  String get chargesWeekQuantity => 'จำนวน';

  @override
  String get chargesWeekRate => 'ราคา';

  @override
  String get chargesWeekReason => 'ทำไมไม่ตรงกับที่คำนวณ';

  @override
  String chargesWeekReviewSkipped(String count) {
    return 'รายการที่ \"ต้องตรวจสอบ\" จะไม่แสดงให้เลือก: $count';
  }

  @override
  String chargesWeekSelectedTotal(String count) {
    return 'เลือกแล้ว: $count';
  }

  @override
  String get chargesWeekTitle => 'เรียกเก็บประจำสัปดาห์';

  @override
  String get commonAdd => 'เพิ่ม';

  @override
  String get commonAll => 'ทั้งหมด';

  @override
  String get commonArchive => 'เก็บถาวร';

  @override
  String get commonBack => 'กลับ';

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get commonDelete => 'ลบ';

  @override
  String get commonEdit => 'แก้ไข';

  @override
  String get commonEmail => 'อีเมล';

  @override
  String get commonName => 'ชื่อของคุณ';

  @override
  String get commonNeedsReview => 'ต้องตรวจสอบ';

  @override
  String get commonOr => 'หรือ';

  @override
  String get commonPassword => 'รหัสผ่าน';

  @override
  String get commonRestore => 'กู้คืน';

  @override
  String get commonSave => 'บันทึก';

  @override
  String get commonSaved => 'บันทึกแล้ว';

  @override
  String get commonSearch => 'ค้นหา';

  @override
  String get commonSignOut => 'ออกจากระบบ';

  @override
  String get companyFieldsCurrency => 'สกุลเงิน';

  @override
  String get companyFieldsName => 'ชื่อบริษัท';

  @override
  String get companyFieldsTimeZone => 'เขตเวลา';

  @override
  String get contactFormContactName => 'ผู้ติดต่อ';

  @override
  String get contactFormName => 'ชื่อ';

  @override
  String get contactFormNameHelp => 'ลูกค้า ร้านค้า อู่ซ่อม';

  @override
  String get contactFormNotes => 'หมายเหตุ';

  @override
  String get contactFormOpeningHelp =>
      'ยอดที่ค้างกันในวันที่เริ่มบันทึกบัญชีที่นี่ เว้นว่างถ้าไม่มี ตัวเลขติดลบคือเงินล่วงหน้า';

  @override
  String get contactFormOpeningNote => 'ค่าอะไร';

  @override
  String get contactFormOpeningPayable => 'เราค้างเขา';

  @override
  String get contactFormOpeningReceivable => 'เขาค้างเรา';

  @override
  String get contactFormOpeningTitle => 'ยอดค้างเก่า ณ วันเริ่มบันทึกบัญชี';

  @override
  String get contactFormPhone => 'โทรศัพท์';

  @override
  String get contactsIdAdvanceFromContact => 'เงินล่วงหน้าจากผู้ติดต่อ';

  @override
  String get contactsIdArchiveHelp =>
      'ผู้ติดต่อที่เก็บถาวรจะไม่แสดงให้เลือกในรายการใหม่ ประวัติยังคงอยู่';

  @override
  String get contactsIdArchivedText =>
      'ไม่แสดงให้เลือกในรายการใหม่ ประวัติยังแสดงอยู่';

  @override
  String contactsIdArchivedTitle(String date) {
    return 'เก็บถาวรเมื่อ $date';
  }

  @override
  String get contactsIdChargesTitle => 'รายการเรียกเก็บ';

  @override
  String get contactsIdContactName => 'ผู้ติดต่อ';

  @override
  String get contactsIdEditTitle => 'แก้ไขผู้ติดต่อ';

  @override
  String get contactsIdNetOurs => 'สุทธิ เขาค้างเรา';

  @override
  String get contactsIdNetTheirs => 'สุทธิ เราค้างเขา';

  @override
  String get contactsIdNetZero => 'สุทธิ';

  @override
  String get contactsIdNoOrders => 'ยังไม่มีออเดอร์ของผู้ติดต่อนี้';

  @override
  String get contactsIdNoPayments => 'ยังไม่มีรายการเงินกับผู้ติดต่อนี้';

  @override
  String get contactsIdNoPurchases => 'ยังไม่มีรายการซื้อจากผู้ติดต่อนี้';

  @override
  String get contactsIdNotes => 'หมายเหตุ';

  @override
  String get contactsIdOldDebts => 'ยอดค้างเก่า';

  @override
  String contactsIdOldOwesUs(String amount) {
    return 'เขาค้างเรา $amount';
  }

  @override
  String contactsIdOldWeOwe(String amount) {
    return 'เราค้างเขา $amount';
  }

  @override
  String get contactsIdOrderAdvance => 'รับล่วงหน้า';

  @override
  String get contactsIdOrderOwes => 'ค้าง';

  @override
  String get contactsIdOrdersTitle => 'ออเดอร์';

  @override
  String get contactsIdOurAdvance => 'เงินล่วงหน้าของเรา';

  @override
  String get contactsIdOwesUs => 'เขาค้างเรา';

  @override
  String contactsIdPayableParts(String opening, String paid, String purchased) {
    return 'ยอดเริ่มต้น $opening ซื้อ $purchased จ่ายแล้ว $paid';
  }

  @override
  String get contactsIdPaymentsTitle => 'รายการเงิน';

  @override
  String get contactsIdPhone => 'โทรศัพท์';

  @override
  String get contactsIdPurchases => 'รายการซื้อ';

  @override
  String contactsIdPurchasesTotal(String amount) {
    return 'ซื้อรวมทั้งหมด: $amount';
  }

  @override
  String contactsIdReceivableParts(
    String charged,
    String opening,
    String received,
  ) {
    return 'ยอดเริ่มต้น $opening เรียกเก็บ $charged รับแล้ว $received';
  }

  @override
  String contactsIdRecentOnly(String count) {
    return 'แสดง $count รายการล่าสุด';
  }

  @override
  String get contactsIdTitle => 'ผู้ติดต่อ';

  @override
  String get contactsIdWeOwe => 'เราค้างเขา';

  @override
  String get contactsIndexClients => 'ลูกค้า';

  @override
  String get contactsIndexEmptyText =>
      'ลูกค้า ร้านค้า อู่ซ่อม และเจ้าของเครื่องจักรอยู่ในรายการเดียวกัน เพิ่มผู้ติดต่อได้จากแบบฟอร์มค่าใช้จ่ายเช่นกัน';

  @override
  String get contactsIndexEmptyTitle => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get contactsIndexNothingFound => 'ไม่พบรายการ';

  @override
  String get contactsIndexSearchPlaceholder => 'ชื่อหรือโทรศัพท์';

  @override
  String get contactsIndexShowActive => 'แสดงที่ใช้งานอยู่';

  @override
  String contactsIndexShowArchived(String count) {
    return 'แสดงที่เก็บถาวร ($count)';
  }

  @override
  String get contactsIndexSuppliers => 'ที่เราซื้อของ';

  @override
  String get contactsIndexTitle => 'ผู้ติดต่อ';

  @override
  String get contactsNewTitle => 'ผู้ติดต่อใหม่';

  @override
  String get dashboardAddMenuClose => 'ปิด';

  @override
  String get dashboardAddMenuExpense => 'ค่าใช้จ่าย';

  @override
  String get dashboardAddMenuPayment => 'รายการเงิน';

  @override
  String get dashboardAddMenuReceipt => 'ถ่ายรูปใบเสร็จ';

  @override
  String get dashboardAddMenuTitle => 'เพิ่มอะไร';

  @override
  String get dashboardAddMenuWork => 'งาน';

  @override
  String get dashboardMachinesArchived => 'เก็บถาวร';

  @override
  String get dashboardMachinesChargedShared => 'เรียกเก็บโดยไม่ระบุเครื่องจักร';

  @override
  String get dashboardMachinesChargedSharedHelp =>
      'ราคาเหมา ค่าขนส่ง และค่าบริการเพิ่มที่ไม่ได้ระบุเครื่องจักร';

  @override
  String get dashboardMachinesColumnsCharged => 'เรียกเก็บ';

  @override
  String get dashboardMachinesColumnsExpenses => 'ค่าใช้จ่าย';

  @override
  String get dashboardMachinesColumnsMinutes => 'ชั่วโมง';

  @override
  String get dashboardMachinesColumnsName => 'เครื่องจักร';

  @override
  String get dashboardMachinesColumnsPerDay => 'ค่าใช้จ่ายต่อวันทำงาน';

  @override
  String get dashboardMachinesColumnsResult => 'ผลลัพธ์';

  @override
  String get dashboardMachinesColumnsTrips => 'เที่ยว';

  @override
  String get dashboardMachinesColumnsWorkDays => 'วันที่มีงาน';

  @override
  String get dashboardMachinesCompany => 'บริษัท';

  @override
  String dashboardMachinesCompanyFormula(
    String charged,
    String machines,
    String shared,
  ) {
    return 'เครื่องจักร $machines + ไม่ระบุเครื่องจักร $charged - ค่าใช้จ่ายรวม $shared';
  }

  @override
  String get dashboardMachinesCompanyResult => 'ผลลัพธ์ของบริษัท';

  @override
  String get dashboardMachinesExternal => 'เช่ามา';

  @override
  String dashboardMachinesFuelPart(String amount) {
    return 'น้ำมัน $amount';
  }

  @override
  String dashboardMachinesHours(String amount) {
    return 'ชั่วโมง: $amount';
  }

  @override
  String dashboardMachinesMoneyLine(String charged, String expenses) {
    return 'เรียกเก็บ $charged · ค่าใช้จ่าย $expenses';
  }

  @override
  String dashboardMachinesRepairsPart(String amount) {
    return 'ซ่อม $amount';
  }

  @override
  String get dashboardMachinesSharedExpenses => 'ค่าใช้จ่ายรวม';

  @override
  String dashboardMachinesSharedPurchases(String amount) {
    return 'ไม่ระบุเครื่องจักร $amount';
  }

  @override
  String dashboardMachinesSharedSalary(String amount) {
    return 'ค่าแรง $amount';
  }

  @override
  String get dashboardMachinesSortBy => 'เรียงตาม';

  @override
  String dashboardMachinesTrips(String count) {
    return 'เที่ยว: $count';
  }

  @override
  String dashboardMachinesWorkDays(String count) {
    return 'วันที่มีงาน: $count';
  }

  @override
  String get dashboardTasksCashMissing =>
      'กำหนดเงินของบริษัท ณ วันเริ่มบันทึกบัญชี';

  @override
  String get dashboardTasksReviewCharges => 'รายการเรียกเก็บที่ต้องตรวจสอบ';

  @override
  String get dashboardTasksReviewExpenses => 'ค่าใช้จ่ายที่ต้องตรวจสอบ';

  @override
  String get dashboardTasksReviewPayments => 'รายการเงินที่ต้องตรวจสอบ';

  @override
  String get dashboardTasksReviewWork => 'งานที่ต้องตรวจสอบ';

  @override
  String get dashboardTasksStartMissing =>
      'กำหนดวันเริ่มบันทึกบัญชีและเงินของบริษัท ณ วันนั้น';

  @override
  String get dashboardTasksTimesheet => 'วันในตารางลงเวลาที่ยังไม่ยืนยัน';

  @override
  String get dashboardTasksTitle => 'ต้องตรวจ';

  @override
  String get dashboardTasksWorkNotCharged =>
      'งานที่ยังไม่ได้เรียกเก็บจากลูกค้า';

  @override
  String get debtsHelp =>
      'ยอดค้างคือยอดที่ซื้อ เรียกเก็บ หรือค่าแรง ลบด้วยยอดที่จ่ายแล้ว แต่ละรายการไม่หักกลบกัน';

  @override
  String debtsOnDate(String date) {
    return 'ณ สิ้นวันที่ $date';
  }

  @override
  String get debtsPayableAdvance => 'เงินล่วงหน้าของเรา';

  @override
  String debtsPayableAdvances(String amount) {
    return 'เงินล่วงหน้าของเราที่ยังไม่ได้ใช้: $amount';
  }

  @override
  String get debtsPayableEmpty => 'บริษัทไม่ค้างใคร';

  @override
  String get debtsPayableTitle => 'เราค้างเขา';

  @override
  String get debtsReceivableAdvance => 'เงินล่วงหน้าจากผู้ติดต่อ';

  @override
  String debtsReceivableAdvances(String amount) {
    return 'เงินล่วงหน้าที่รับมาและยังไม่ได้ทำงาน: $amount';
  }

  @override
  String get debtsReceivableEmpty => 'ไม่มีใครค้างบริษัท';

  @override
  String get debtsReceivableTitle => 'เขาค้างเรา';

  @override
  String get debtsShowToday => 'ดูของวันนี้';

  @override
  String get debtsStaffAdvance => 'เงินเบิกล่วงหน้าของพนักงาน';

  @override
  String debtsStaffAdvances(String amount) {
    return 'เงินเบิกล่วงหน้าของพนักงานที่ยังไม่ได้ทำงาน: $amount';
  }

  @override
  String get debtsStaffEmpty => 'ไม่มีค่าแรงค้างจ่ายพนักงาน';

  @override
  String get debtsStaffTitle => 'เราค้างพนักงาน';

  @override
  String get debtsTitle => 'ยอดค้าง';

  @override
  String get deleteAccountConfirmTitle => 'ลบบัญชีหรือไม่';

  @override
  String get deleteAccountDoneToast => 'ลบบัญชีแล้ว';

  @override
  String get deleteAccountManagerText =>
      'บัญชีของคุณจะถูกลบ บริษัทและข้อมูลที่บันทึกไว้ทั้งหมดยังคงอยู่ ไม่สามารถย้อนกลับได้';

  @override
  String get deleteAccountMembersText =>
      'ยังมีคนอื่นเข้าถึงบริษัทนี้ได้ ยกเลิกสิทธิ์ของพวกเขาก่อน แล้วจึงลบบัญชี';

  @override
  String get deleteAccountNameLabel => 'พิมพ์ชื่อบริษัทเพื่อยืนยัน';

  @override
  String get deleteAccountNameMismatch => 'ชื่อไม่ตรงกับชื่อบริษัท';

  @override
  String deleteAccountOwnerText(String company) {
    return 'บริษัท $company จะถูกลบพร้อมรายการ รูปภาพ และไฟล์ทั้งหมด รวมถึงบัญชีของคุณ ไม่สามารถย้อนกลับได้';
  }

  @override
  String get deleteAccountPlainText =>
      'บัญชีของคุณจะถูกลบ ไม่สามารถย้อนกลับได้';

  @override
  String get deleteAccountTitle => 'ลบบัญชี';

  @override
  String get employeeFormDailyRate => 'ค่าแรง';

  @override
  String get employeeFormDailyRateHelp =>
      'ค่าแรงใหม่ใช้กับวันที่ยังไม่ได้ยืนยัน วันที่ยืนยันแล้วคงจำนวนเงินเดิมไว้';

  @override
  String get employeeFormName => 'ชื่อ';

  @override
  String get employeeFormNotes => 'หมายเหตุ';

  @override
  String get employeeFormOpeningBalance => 'เราค้างเขา';

  @override
  String get employeeFormOpeningHelp =>
      'ยอดที่บริษัทค้างจ่ายพนักงานคนนี้ในวันที่เริ่มบันทึกบัญชีที่นี่ เว้นว่างถ้าไม่มี ตัวเลขติดลบคือเงินเบิกล่วงหน้า';

  @override
  String get employeeFormOpeningNote => 'ค่าอะไร';

  @override
  String get employeeFormOpeningTitle => 'ยอดค้างเก่า ณ วันเริ่มบันทึกบัญชี';

  @override
  String employeeFormPerDay(String currency) {
    return '$currency ต่อวัน';
  }

  @override
  String get employeeFormPhone => 'โทรศัพท์';

  @override
  String get employeesIdAdvance => 'เงินเบิกล่วงหน้าของพนักงาน';

  @override
  String get employeesIdArchiveHelp =>
      'พนักงานที่เก็บถาวรจะไม่แสดงในตารางลงเวลา ประวัติและยอดค้างยังคงอยู่';

  @override
  String get employeesIdArchivedText =>
      'ไม่แสดงในตารางลงเวลา ประวัติและยอดค้างยังคงอยู่';

  @override
  String employeesIdArchivedTitle(String date) {
    return 'เก็บถาวรเมื่อ $date';
  }

  @override
  String employeesIdBalanceParts(String accrued, String opening, String paid) {
    return 'ยอดเริ่มต้น $opening ค่าแรง $accrued จ่ายแล้ว $paid';
  }

  @override
  String employeesIdBonus(String amount) {
    return 'โบนัส $amount';
  }

  @override
  String get employeesIdDailyRate => 'ค่าแรง';

  @override
  String employeesIdDaysTitle(String month) {
    return 'วันใน$month';
  }

  @override
  String get employeesIdEditTitle => 'แก้ไขพนักงาน';

  @override
  String employeesIdMonthPay(String amount) {
    return 'ค่าแรงที่ยืนยันแล้วของเดือนนี้: $amount';
  }

  @override
  String get employeesIdNoDays => 'เดือนนี้ยังไม่มีวันที่ระบุ';

  @override
  String get employeesIdNoPayments => 'ยังไม่มีรายการเงินกับพนักงานคนนี้';

  @override
  String get employeesIdNotConfirmed => 'ยังไม่ยืนยัน';

  @override
  String get employeesIdNotes => 'หมายเหตุ';

  @override
  String get employeesIdOpeningBalance => 'ยอดค้างเก่า';

  @override
  String get employeesIdPay => 'จ่าย';

  @override
  String get employeesIdPaymentsTitle => 'รายการเงิน';

  @override
  String employeesIdPerDay(String amount) {
    return '$amount ต่อวัน';
  }

  @override
  String get employeesIdPhone => 'โทรศัพท์';

  @override
  String employeesIdRecentOnly(String count) {
    return 'แสดง $count รายการล่าสุด';
  }

  @override
  String get employeesIdTimesheet => 'ตารางลงเวลา';

  @override
  String get employeesIdTitle => 'พนักงาน';

  @override
  String get employeesIdWeOwe => 'เราค้างเขา';

  @override
  String get employeesIndexEmptyText =>
      'เพิ่มพนักงานแต่ละคนพร้อมค่าแรงรายวัน พนักงานไม่ต้องเข้าใช้ Tonlog คุณเป็นคนบันทึกตารางลงเวลา';

  @override
  String get employeesIndexEmptyTitle => 'ยังไม่มีพนักงาน';

  @override
  String get employeesIndexNoRate => 'ยังไม่ได้กำหนดค่าแรง';

  @override
  String get employeesIndexNothingFound => 'ไม่พบรายการ';

  @override
  String employeesIndexPerDay(String amount) {
    return '$amount ต่อวัน';
  }

  @override
  String get employeesIndexShowActive => 'แสดงที่ใช้งานอยู่';

  @override
  String employeesIndexShowArchived(String count) {
    return 'แสดงที่เก็บถาวร ($count)';
  }

  @override
  String get employeesIndexTitle => 'พนักงาน';

  @override
  String get employeesIndexToTimesheet => 'ตารางลงเวลา';

  @override
  String get employeesNewTitle => 'พนักงานใหม่';

  @override
  String get equipmentCostsExpenses => 'ค่าใช้จ่าย';

  @override
  String get equipmentCostsFuelPart => 'ในจำนวนนี้เป็นค่าน้ำมัน';

  @override
  String get equipmentCostsNoRepairs => 'ยังไม่มีงานซ่อม';

  @override
  String get equipmentCostsPerWorkDay => 'ต่อวันทำงาน';

  @override
  String get equipmentCostsRepairs => 'งานซ่อม';

  @override
  String get equipmentCostsRepairsPart => 'ในจำนวนนี้เป็นค่าซ่อม';

  @override
  String get equipmentCostsShowExpenses => 'ดูค่าใช้จ่ายเหล่านี้';

  @override
  String get equipmentCostsTitle => 'ต้นทุน';

  @override
  String equipmentCostsWorkDays(String count) {
    return 'วันที่มีงาน: $count';
  }

  @override
  String get equipmentFormAliasesAdd => 'เพิ่ม';

  @override
  String get equipmentFormAliasesHelp => 'ชื่อเรียกอื่น สำหรับค้นหา';

  @override
  String get equipmentFormBrand => 'ยี่ห้อ';

  @override
  String get equipmentFormIsExternal => 'เช่าจากผู้อื่น';

  @override
  String get equipmentFormIsExternalHelp => 'ไม่ใช่เครื่องจักรของคุณเอง';

  @override
  String get equipmentFormModel => 'รุ่น';

  @override
  String get equipmentFormName => 'ชื่อ';

  @override
  String get equipmentFormNameHelp => 'ชื่อที่ทีมใช้เรียก';

  @override
  String get equipmentFormNotes => 'หมายเหตุ';

  @override
  String get equipmentFormPassport => 'ข้อมูลเครื่องจักร ไม่บังคับ';

  @override
  String get equipmentFormPlateNumber => 'ทะเบียน';

  @override
  String get equipmentFormType => 'ประเภท';

  @override
  String get equipmentIdAliases => 'ชื่อเรียกอื่น';

  @override
  String get equipmentIdArchiveHelp =>
      'เครื่องจักรที่เก็บถาวรจะไม่แสดงให้เลือกในรายการใหม่ ประวัติยังคงอยู่';

  @override
  String get equipmentIdArchivedText =>
      'ไม่แสดงให้เลือกในรายการใหม่ ประวัติและรายงานยังแสดงอยู่';

  @override
  String equipmentIdArchivedTitle(String date) {
    return 'เก็บถาวรเมื่อ $date';
  }

  @override
  String get equipmentIdArchivedToast => 'เก็บเครื่องจักรถาวรแล้ว';

  @override
  String get equipmentIdBrand => 'ยี่ห้อ';

  @override
  String get equipmentIdEditTitle => 'แก้ไขเครื่องจักร';

  @override
  String get equipmentIdExternal => 'เช่ามา';

  @override
  String get equipmentIdModel => 'รุ่น';

  @override
  String get equipmentIdNoWork => 'ยังไม่มีการบันทึกงาน';

  @override
  String get equipmentIdNotes => 'หมายเหตุ';

  @override
  String get equipmentIdPlateNumber => 'ทะเบียน';

  @override
  String get equipmentIdRecentWork => 'งานล่าสุด';

  @override
  String get equipmentIdRestoredToast => 'กู้คืนเครื่องจักรแล้ว';

  @override
  String get equipmentIdTitle => 'เครื่องจักร';

  @override
  String get equipmentIdType => 'ประเภท';

  @override
  String get equipmentIndexEmptyText =>
      'เพิ่มเครื่องจักรแต่ละคันด้วยชื่อเล่นที่ทีมใช้ แล้วจึงบันทึกงานได้';

  @override
  String get equipmentIndexEmptyTitle => 'ยังไม่มีเครื่องจักร';

  @override
  String get equipmentIndexExternal => 'เช่ามา';

  @override
  String get equipmentIndexNothingFound => 'ไม่พบรายการ';

  @override
  String get equipmentIndexSearchPlaceholder => 'ชื่อหรือชื่อเรียกอื่น';

  @override
  String get equipmentIndexShowActive => 'แสดงที่ใช้งานอยู่';

  @override
  String equipmentIndexShowArchived(String count) {
    return 'แสดงที่เก็บถาวร ($count)';
  }

  @override
  String get equipmentIndexTitle => 'เครื่องจักร';

  @override
  String get equipmentNewTitle => 'เครื่องจักรใหม่';

  @override
  String get equipmentTypesCrane => 'รถเครน';

  @override
  String get equipmentTypesExcavator => 'รถขุด';

  @override
  String get equipmentTypesOther => 'อื่น ๆ';

  @override
  String get equipmentTypesTractor => 'รถแทรกเตอร์';

  @override
  String get equipmentTypesTruck => 'รถบรรทุก';

  @override
  String get errorsAlreadyHasCompany => 'คุณมีบริษัทอยู่แล้ว';

  @override
  String get errorsAlreadyMember => 'ผู้ใช้นี้เป็นสมาชิกอยู่แล้ว';

  @override
  String get errorsCannotInviteSelf => 'นี่คืออีเมลของคุณเอง';

  @override
  String get errorsChargeAmountRequired => 'กรอกจำนวนเงินที่มากกว่าศูนย์';

  @override
  String get errorsChargeEquipmentRequired =>
      'เลือกเครื่องจักรสำหรับรายการเรียกเก็บนี้';

  @override
  String get errorsChargeNotFound => 'ไม่พบรายการเรียกเก็บ';

  @override
  String get errorsChargeQuantityRequired => 'กรอกจำนวนที่มากกว่าศูนย์';

  @override
  String get errorsChargeRateRequired => 'กรอกราคาต่อหน่วย';

  @override
  String get errorsChargeReasonRequired =>
      'จำนวนหรือยอดเงินต่างจากที่คำนวณ กรุณาระบุเหตุผล';

  @override
  String get errorsContactExists => 'มีผู้ติดต่อชื่อนี้อยู่แล้ว';

  @override
  String get errorsContactNotFound => 'ไม่พบผู้ติดต่อ';

  @override
  String get errorsContactRequiredForUnpaid =>
      'เลือกผู้ที่ค้างจ่าย: ค่าใช้จ่ายที่ยังไม่จ่ายต้องมีผู้ติดต่อ';

  @override
  String get errorsCurrencyLocked =>
      'เปลี่ยนสกุลเงินไม่ได้เมื่อมีการบันทึกจำนวนเงินแล้ว';

  @override
  String get errorsDailyRateRequired => 'กำหนดค่าแรงรายวันของพนักงานก่อน';

  @override
  String get errorsDateInFuture => 'วันที่ต้องไม่เกินวันนี้';

  @override
  String get errorsDayMinutesExceeded =>
      'เครื่องจักรนี้จะมีเวลาทำงานเกิน 24 ชั่วโมงในวันนี้';

  @override
  String get errorsEmailNotConfirmed => 'กรุณายืนยันอีเมลก่อน';

  @override
  String get errorsEmployeeExists => 'มีพนักงานชื่อนี้อยู่แล้ว';

  @override
  String get errorsEmployeeNotFound => 'ไม่พบพนักงาน';

  @override
  String get errorsEquipmentNotFound => 'ไม่พบเครื่องจักร';

  @override
  String get errorsExpenseAlreadyPaid => 'ค่าใช้จ่ายนี้ระบุว่าจ่ายแล้วทันที';

  @override
  String get errorsExpenseAmountRequired =>
      'กรอกจำนวนเงิน หรือทำเครื่องหมายว่าต้องตรวจสอบ';

  @override
  String get errorsExpenseHasPayments =>
      'ค่าใช้จ่ายนี้มีรายการจ่ายเงิน ลบหรือยกเลิกการเชื่อมก่อน';

  @override
  String get errorsExpenseNotFound => 'ไม่พบค่าใช้จ่าย';

  @override
  String get errorsFuelLitersRequired =>
      'กรอกจำนวนลิตร หรือทำเครื่องหมายว่าต้องตรวจสอบ';

  @override
  String get errorsIncompleteWorkEntry =>
      'กรอกเวลาหรือจำนวนเที่ยว หรือทำเครื่องหมายว่าต้องตรวจสอบ';

  @override
  String get errorsIntervalsOverlap => 'ช่วงเวลาซ้อนทับกัน';

  @override
  String get errorsInvalidAliases =>
      'ชื่อเรียกอื่นมากเกินไป หรือมีชื่อที่ยาวเกินไป';

  @override
  String get errorsInvalidAttachment => 'แนบไฟล์ไม่สำเร็จ';

  @override
  String get errorsInvalidCharge =>
      'บันทึกรายการเรียกเก็บไม่ได้ กรุณาตรวจสอบข้อมูล';

  @override
  String get errorsInvalidChargePeriod =>
      'วันสิ้นสุดของช่วงต้องไม่ก่อนวันเริ่ม';

  @override
  String get errorsInvalidCredentials => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get errorsInvalidEmail => 'กรอกอีเมลที่ถูกต้อง';

  @override
  String get errorsInvalidIntervals =>
      'ตรวจสอบเวลา: เวลาเริ่มต้องมาก่อนเวลาสิ้นสุด';

  @override
  String get errorsInvalidOrderDates => 'วันสิ้นสุดต้องไม่ก่อนวันเริ่ม';

  @override
  String get errorsInvalidOrderRates =>
      'ตรวจราคาแยกตามเครื่องจักร แต่ละเครื่องใส่ได้ครั้งเดียว';

  @override
  String get errorsInvalidRepairDates => 'วันที่เสร็จต้องไม่ก่อนวันที่เริ่ม';

  @override
  String get errorsInvalidTimeZone => 'เลือกเขตเวลาจากรายการ';

  @override
  String get errorsInvalidWeek => 'สัปดาห์ต้องเริ่มวันจันทร์';

  @override
  String get errorsInvalidWorkEntry =>
      'บันทึกรายการนี้ไม่ได้ กรุณาตรวจสอบข้อมูล';

  @override
  String get errorsInviteFailed => 'ส่งคำเชิญไม่สำเร็จ กรุณาลองอีกครั้ง';

  @override
  String get errorsMemberNotFound => 'ไม่พบสมาชิก';

  @override
  String get errorsNotAuthenticated => 'กรุณาเข้าสู่ระบบอีกครั้ง';

  @override
  String get errorsNotOwner => 'เฉพาะเจ้าของเท่านั้นที่ทำได้';

  @override
  String get errorsOrderInUse =>
      'ออเดอร์นี้มีรายการเรียกเก็บหรือรายการเงินแล้ว ให้เปลี่ยนสถานะเป็นเสร็จแล้วแทน';

  @override
  String get errorsOrderNotFound => 'ไม่พบออเดอร์';

  @override
  String get errorsOtpExpired => 'ลิงก์นี้หมดอายุแล้ว';

  @override
  String get errorsOverEmailSendRateLimit =>
      'ส่งอีเมลมากเกินไป กรุณาลองใหม่ภายหลัง';

  @override
  String get errorsOverRequestRateLimit =>
      'ลองหลายครั้งเกินไป กรุณาลองใหม่ภายหลัง';

  @override
  String get errorsPaymentBeforeStart =>
      'วันที่ของรายการอยู่ก่อนวันเริ่มบันทึกบัญชี';

  @override
  String get errorsPaymentExpenseMismatch =>
      'รายการจ่ายสำหรับการซื้อต้องจ่ายให้ผู้ติดต่อของการซื้อนั้น';

  @override
  String get errorsPaymentNotFound => 'ไม่พบรายการเงิน';

  @override
  String get errorsPaymentOrderMismatch =>
      'ระบุออเดอร์ได้เฉพาะเงินที่รับจากลูกค้าของออเดอร์นั้น';

  @override
  String get errorsPaymentPartyRequired =>
      'เลือกว่ารับเงินจากใครหรือจ่ายให้ใคร';

  @override
  String get errorsProviderDisabled => 'ยังไม่สามารถเข้าสู่ระบบด้วย Google ได้';

  @override
  String get errorsRepairNotFound => 'ไม่พบงานซ่อม';

  @override
  String get errorsSamePassword => 'รหัสผ่านใหม่ต้องไม่ซ้ำกับรหัสเดิม';

  @override
  String get errorsStartAfterPayments =>
      'มีรายการเงินก่อนวันที่นี้ ลบรายการเหล่านั้นหรือเลือกวันที่เร็วกว่า';

  @override
  String get errorsStartDateRequired => 'เลือกวันเริ่มต้นก่อน';

  @override
  String get errorsTimesheetAmountRequired => 'กรอกจำนวนเงินของวันนี้';

  @override
  String get errorsTimesheetNoteRequired => 'เพิ่มหมายเหตุอธิบายจำนวนเงิน';

  @override
  String get errorsTooManyAttachments => 'ได้ไม่เกิน 10 ไฟล์';

  @override
  String get errorsUnknown => 'เกิดข้อผิดพลาด กรุณาลองอีกครั้ง';

  @override
  String get errorsUserHasCompany => 'ผู้ใช้นี้มีบริษัทอยู่แล้ว';

  @override
  String get errorsWeakPassword => 'รหัสผ่านนี้คาดเดาง่ายเกินไป';

  @override
  String get errorsWorkDateInFuture => 'วันที่ต้องไม่เกินวันนี้';

  @override
  String get errorsWorkEntryCharged =>
      'งานนี้อยู่ในรายการเรียกเก็บแล้ว ต้องนำออกจากรายการเรียกเก็บก่อน';

  @override
  String get errorsWorkEntryNotChargeable =>
      'บางรายการงานเรียกเก็บที่นี่ไม่ได้แล้ว โหลดหน้าใหม่แล้วตรวจสอบรายการ';

  @override
  String get expenseCategoriesDisposal => 'ค่าทิ้งขยะ';

  @override
  String get expenseCategoriesFuel => 'น้ำมัน';

  @override
  String get expenseCategoriesHiredEquipment => 'เช่าเครื่องจักร';

  @override
  String get expenseCategoriesMaintenance => 'บำรุงรักษา';

  @override
  String get expenseCategoriesOther => 'อื่นๆ';

  @override
  String get expenseCategoriesParts => 'อะไหล่';

  @override
  String get expenseCategoriesRepairService => 'ค่าแรงซ่อม';

  @override
  String get expenseCategoriesTransport => 'ขนส่ง';

  @override
  String expenseFormAmount(String currency) {
    return 'จำนวนเงิน $currency';
  }

  @override
  String get expenseFormCategory => 'หมวด';

  @override
  String get expenseFormChooseCategory => 'เลือก';

  @override
  String get expenseFormContact => 'ร้านค้า';

  @override
  String get expenseFormDate => 'วันที่';

  @override
  String get expenseFormDeleteText =>
      'ค่าใช้จ่าย รูป และรายการจ่ายเงินของรายการนี้จะถูกลบ และไม่สามารถกู้คืนได้';

  @override
  String get expenseFormDeleteTitle => 'ลบค่าใช้จ่ายนี้?';

  @override
  String get expenseFormDescription => 'ซื้ออะไร';

  @override
  String get expenseFormDescriptionHelp => 'เช่น สายไฮดรอลิก PC 70';

  @override
  String get expenseFormLiters => 'ลิตร';

  @override
  String get expenseFormMachine => 'เครื่องจักร';

  @override
  String get expenseFormNeedsReviewOff =>
      'ใช้เมื่อจำนวนเงิน วันที่ หรือเครื่องจักรยังไม่ชัดเจน';

  @override
  String get expenseFormNeedsReviewOn =>
      'บันทึกแล้ว แต่ยังไม่นับรวมจนกว่าจะตรวจสอบ';

  @override
  String get expenseFormNoContact => 'ไม่ระบุ';

  @override
  String get expenseFormNoMachine => 'ค่าใช้จ่ายรวม';

  @override
  String get expenseFormNoRepair => 'ไม่ใช่งานซ่อม';

  @override
  String get expenseFormNotes => 'หมายเหตุ';

  @override
  String get expenseFormOrder => 'ออเดอร์';

  @override
  String get expenseFormPaidNow => 'จ่ายแล้วทันที';

  @override
  String get expenseFormPaidNowOff =>
      'ยังไม่จ่าย: บริษัทค้างจ่ายยอดนี้กับผู้ติดต่อ';

  @override
  String get expenseFormPaidNowOn => 'เงินออกจากบริษัทแล้ว';

  @override
  String expenseFormPricePerLiter(String price) {
    return '$price ต่อลิตร';
  }

  @override
  String get expenseFormRepair => 'งานซ่อม';

  @override
  String get expenseFormSaveAndAdd => 'บันทึกและเพิ่ม';

  @override
  String get expenseFormSourceText => 'ข้อความต้นฉบับ';

  @override
  String get expenseFormSourceTextHelp => 'วางข้อความตามเดิม';

  @override
  String get expenseListHasFiles => 'มีรูปหรือไฟล์';

  @override
  String expenseListLeft(String amount) {
    return 'ค้าง $amount';
  }

  @override
  String get expenseListPaid => 'จ่ายภายหลังแล้ว';

  @override
  String get expenseListUnpaid => 'ยังไม่จ่าย';

  @override
  String get expensesIdDeletedToast => 'ลบค่าใช้จ่ายแล้ว';

  @override
  String expensesIdLeftToPay(String amount) {
    return 'เหลือต้องจ่าย $amount';
  }

  @override
  String expensesIdPaid(String paid, String total) {
    return 'จ่ายแล้ว $paid จาก $total';
  }

  @override
  String get expensesIdPaidInFull => 'จ่ายครบแล้ว';

  @override
  String get expensesIdPay => 'จ่าย';

  @override
  String get expensesIdTitle => 'ค่าใช้จ่าย';

  @override
  String get expensesIndexAnyCategory => 'หมวด';

  @override
  String get expensesIndexAnyContact => 'ผู้ติดต่อ';

  @override
  String get expensesIndexAnyMachine => 'เครื่องจักร';

  @override
  String get expensesIndexAnyRepair => 'งานซ่อม';

  @override
  String get expensesIndexClearFilters => 'ล้าง';

  @override
  String get expensesIndexEmpty => 'ไม่มีค่าใช้จ่ายในช่วงนี้';

  @override
  String get expensesIndexNothingFound => 'ไม่พบรายการตามตัวกรองนี้';

  @override
  String get expensesIndexPhotographReceipt => 'ถ่ายรูปใบเสร็จ';

  @override
  String get expensesIndexRepairs => 'งานซ่อม';

  @override
  String get expensesIndexReviewAllDates =>
      'ค่าใช้จ่ายที่ต้องตรวจสอบของทุกวันที่ ยังไม่นับรวมในยอด';

  @override
  String expensesIndexReviewNote(String count) {
    return 'ยังไม่นับ ต้องตรวจสอบ: $count';
  }

  @override
  String get expensesIndexSharedOnly => 'ไม่ระบุเครื่องจักร (รวม)';

  @override
  String get expensesIndexSummary => 'รวมในช่วงนี้';

  @override
  String expensesIndexSummaryFuel(String liters) {
    return 'รวมในช่วงนี้ · น้ำมัน $liters';
  }

  @override
  String get expensesIndexTitle => 'ค่าใช้จ่าย';

  @override
  String get expensesIndexUnpaidOnly => 'ยังไม่จ่าย';

  @override
  String get expensesNewTitle => 'ค่าใช้จ่ายใหม่';

  @override
  String get googleButtonLabel => 'ดำเนินการต่อด้วย Google';

  @override
  String get homeAddMachine => 'เพิ่มเครื่องจักร';

  @override
  String homeAdvancesPayable(String amount) {
    return 'เงินล่วงหน้าของเราที่ยังไม่ได้ใช้: $amount';
  }

  @override
  String homeAdvancesReceivable(String amount) {
    return 'เงินล่วงหน้าที่รับมาและยังไม่ได้ทำงาน: $amount';
  }

  @override
  String homeAdvancesStaff(String amount) {
    return 'เงินเบิกล่วงหน้าของพนักงานที่ยังไม่ได้ทำงาน: $amount';
  }

  @override
  String homeBeforeStart(String date) {
    return 'เงินและยอดค้างนับตั้งแต่วันที่ $date';
  }

  @override
  String get homeCharged => 'เรียกเก็บจากลูกค้า';

  @override
  String get homeDebtsPayable => 'เราค้างเขา';

  @override
  String get homeDebtsReceivable => 'เขาค้างเรา';

  @override
  String get homeDebtsStaff => 'เราค้างพนักงาน';

  @override
  String homeFuelBought(String liters) {
    return 'น้ำมันที่ซื้อ: $liters';
  }

  @override
  String get homeMachines => 'เครื่องจักรในช่วงนี้';

  @override
  String get homeMachinesHelp =>
      'วันที่ไม่มีงานคือวันที่เครื่องจักรหยุด แตะเครื่องจักรเพื่อดูรายการ';

  @override
  String homeMoneyFlow(String paid, String received) {
    return 'ในช่วงนี้: รับ $received จ่าย $paid';
  }

  @override
  String get homeMoneyNotSet => 'ยังไม่ได้กำหนด';

  @override
  String homeMoneyOn(String date) {
    return 'เงินของบริษัท ณ วันที่ $date';
  }

  @override
  String get homeMoneyToday => 'เงินของบริษัทวันนี้';

  @override
  String get homePurchases => 'ซื้อและบิล';

  @override
  String get homeResultHelp =>
      'ผลลัพธ์ยังไม่รวมภาษี ค่าเสื่อมของเครื่องจักร และการซื้อเครื่องจักร';

  @override
  String get homeResultTitle => 'ผลลัพธ์ในช่วงนี้';

  @override
  String get homeSalary => 'ค่าแรง';

  @override
  String get homeSalaryHelp => 'วันที่ยืนยันแล้วในตารางลงเวลา';

  @override
  String get homeStartText =>
      'เพิ่มเครื่องจักรแต่ละคันด้วยชื่อเล่นที่ทีมใช้ แล้วบันทึกงานและค่าใช้จ่าย หน้านี้จะแสดงยอดรวม';

  @override
  String get homeStartTitle => 'เริ่มจากเครื่องจักรของคุณ';

  @override
  String get homeTitle => 'หน้าหลัก';

  @override
  String get layoutAppExpenses => 'ค่าใช้จ่าย';

  @override
  String get layoutAppHome => 'หน้าหลัก';

  @override
  String get layoutAppMoney => 'เงิน';

  @override
  String get layoutAppMore => 'เพิ่มเติม';

  @override
  String get layoutAppWork => 'งาน';

  @override
  String membersAddedToast(String email) {
    return '$email เข้าถึงได้แล้ว';
  }

  @override
  String get membersInvite => 'เชิญ';

  @override
  String get membersInviteText =>
      'เขาจะเห็นและแก้ไขทุกอย่างในบริษัทได้ ยกเว้นการตั้งค่าและสมาชิก';

  @override
  String get membersInviteTitle => 'เชิญหุ้นส่วน';

  @override
  String membersInvitedToast(String email) {
    return 'ส่งคำเชิญไปที่ $email แล้ว';
  }

  @override
  String get membersResend => 'ส่งอีกครั้ง';

  @override
  String get membersRevoke => 'ยกเลิกสิทธิ์';

  @override
  String membersRevokeText(String name) {
    return '$name จะไม่เห็นและแก้ไขข้อมูลในบริษัทนี้ได้อีก';
  }

  @override
  String get membersRevokeTitle => 'ยกเลิกสิทธิ์การเข้าถึง?';

  @override
  String get membersRevokedToast => 'ยกเลิกสิทธิ์แล้ว';

  @override
  String get membersRoleManager => 'ผู้จัดการ';

  @override
  String get membersRoleOwner => 'เจ้าของ';

  @override
  String membersSince(String date) {
    return 'ตั้งแต่ $date';
  }

  @override
  String get membersStatusInvited => 'เชิญแล้ว';

  @override
  String get membersStatusRevoked => 'ถูกยกเลิกสิทธิ์';

  @override
  String get membersTitle => 'สมาชิก';

  @override
  String get membersYou => 'คุณ';

  @override
  String get menuChargeWeek => 'เรียกเก็บประจำสัปดาห์';

  @override
  String get menuCharges => 'รายการเรียกเก็บ';

  @override
  String get menuContacts => 'ผู้ติดต่อ';

  @override
  String get menuDebts => 'ยอดค้าง';

  @override
  String get menuEmployees => 'พนักงาน';

  @override
  String get menuEquipment => 'เครื่องจักร';

  @override
  String get menuGuide => 'คู่มือ';

  @override
  String get menuMembers => 'สมาชิก';

  @override
  String get menuOrders => 'ออเดอร์';

  @override
  String get menuPayroll => 'ตารางลงเวลาและค่าแรง';

  @override
  String get menuPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get menuSettings => 'การตั้งค่า';

  @override
  String get menuTerms => 'ข้อกำหนดการใช้งาน';

  @override
  String get moneyIdAutoText =>
      'รายการนี้สร้างจากค่าใช้จ่ายที่ระบุว่า \"จ่ายแล้วทันที\" แก้จำนวนเงิน วันที่ หรือผู้ติดต่อได้ที่ค่าใช้จ่าย';

  @override
  String get moneyIdDeletedToast => 'ลบรายการเงินแล้ว';

  @override
  String get moneyIdOpenExpense => 'เปิดค่าใช้จ่าย';

  @override
  String get moneyIdTitle => 'รายการเงิน';

  @override
  String get moneyIndexAnyContact => 'ผู้ติดต่อ';

  @override
  String get moneyIndexAnyDirection => 'ทุกรายการ';

  @override
  String get moneyIndexAtStart => 'ต้นช่วง';

  @override
  String get moneyIndexChange => 'เปลี่ยนแปลง';

  @override
  String get moneyIndexClearFilters => 'ล้าง';

  @override
  String get moneyIndexDebts => 'ยอดค้าง';

  @override
  String get moneyIndexEmpty => 'ไม่มีรายการเงินในช่วงนี้';

  @override
  String moneyIndexListed(String paid, String received) {
    return 'ในรายการ: รับ $received จ่าย $paid';
  }

  @override
  String get moneyIndexNotSet => 'ยังไม่ได้กำหนด';

  @override
  String get moneyIndexNotSetManager =>
      'เจ้าของยังไม่ได้กรอกยอดเงินเริ่มต้น ก่อนหน้านั้นจะแสดงเฉพาะเงินเข้าออก';

  @override
  String get moneyIndexNotSetOwner =>
      'กรอกวันเริ่มต้นและจำนวนเงินที่บริษัทมีในเช้าวันนั้น ก่อนหน้านั้นจะแสดงเฉพาะเงินเข้าออก';

  @override
  String get moneyIndexNothingFound => 'ไม่พบรายการตามตัวกรองนี้';

  @override
  String get moneyIndexOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get moneyIndexPaid => 'จ่ายเงิน';

  @override
  String get moneyIndexReceived => 'รับเงิน';

  @override
  String get moneyIndexReviewAllDates =>
      'รายการเงินที่ต้องตรวจสอบของทุกวันที่ ยังไม่นับรวมในเงินและยอดค้าง';

  @override
  String moneyIndexSince(String date) {
    return 'นับตั้งแต่ $date';
  }

  @override
  String get moneyIndexTitle => 'เงิน';

  @override
  String get moneyIndexToday => 'เงินของบริษัทวันนี้';

  @override
  String get moneyNewTitle => 'รายการเงินใหม่';

  @override
  String get moreTitle => 'เพิ่มเติม';

  @override
  String get orderFormAddRate => 'เพิ่มเครื่องจักร';

  @override
  String get orderFormChooseClient => 'เลือกลูกค้า';

  @override
  String get orderFormChooseMachine => 'เลือกเครื่องจักร';

  @override
  String get orderFormClient => 'ลูกค้า';

  @override
  String get orderFormContractAmount => 'ยอดรวม';

  @override
  String get orderFormDeleteText =>
      'รายการงานยังอยู่แต่จะไม่ผูกกับออเดอร์ ไฟล์ของออเดอร์จะถูกลบ ออเดอร์ที่มีรายการเรียกเก็บหรือรายการเงินลบไม่ได้ ให้เปลี่ยนเป็นเสร็จแล้ว';

  @override
  String get orderFormDeleteTitle => 'ลบออเดอร์นี้?';

  @override
  String get orderFormEndsOn => 'สิ้นสุด';

  @override
  String get orderFormMachine => 'เครื่องจักร';

  @override
  String get orderFormMethod => 'คิดราคา';

  @override
  String get orderFormMethodHelpDaily => 'ทุกวันที่มีงานนับเป็นหนึ่งวัน';

  @override
  String get orderFormMethodHelpFixed =>
      'ตกลงยอดรวมไว้ล่วงหน้า คุณเรียกเก็บเอง ครั้งเดียวหรือแบ่งเป็นงวด';

  @override
  String get orderFormMethodHelpHourly =>
      'รวมนาทีทำงานของทั้งวัน ปัดขึ้นครั้งเดียว แล้วคูณราคาต่อชั่วโมง';

  @override
  String get orderFormMethodHelpPerTrip =>
      'จำนวนเที่ยวที่บันทึกของเครื่องจักรคูณราคาต่อเที่ยว';

  @override
  String get orderFormMethodHelpWeekly =>
      'หนึ่งสัปดาห์คือหกวันทำงาน แต่ละวันที่มีงานคือหนึ่งในหกของราคาต่อสัปดาห์';

  @override
  String get orderFormNoRounding => 'ไม่ปัด';

  @override
  String get orderFormNotSet => 'ไม่ระบุ';

  @override
  String get orderFormPlace => 'หน้างาน';

  @override
  String get orderFormRate => 'ราคา';

  @override
  String get orderFormRatesHelp =>
      'ใช้เมื่อเครื่องจักรในออเดอร์เดียวกันคิดราคาไม่เหมือนกัน เช่น รถขุดคิดรายชั่วโมง รถบรรทุกคิดรายเที่ยว เครื่องจักรที่ไม่อยู่ในรายการจะคิดตามราคาของออเดอร์';

  @override
  String get orderFormRatesTitle => 'ราคาแยกตามเครื่องจักร';

  @override
  String get orderFormRemoveRate => 'ลบราคานี้';

  @override
  String get orderFormRounding => 'ปัดเวลา';

  @override
  String get orderFormRoundingTitle => 'ปัดเวลาของวันขึ้นเป็น';

  @override
  String get orderFormStartsOn => 'เริ่ม';

  @override
  String get orderFormTerms => 'ตกลงอะไรกันไว้';

  @override
  String get orderFormTermsHelp =>
      'ค่าขนส่ง ค่าทิ้งดิน ขั้นต่ำต่อครั้ง และถ้าเครื่องจักรเสียจะทำอย่างไร';

  @override
  String get orderFormTitle => 'ชื่อ';

  @override
  String get orderFormTitleHelp => 'ตามลูกค้าและหน้างาน';

  @override
  String get ordersCharged => 'เรียกเก็บแล้ว';

  @override
  String get ordersCompleted => 'เสร็จแล้ว';

  @override
  String get ordersIdAdvance => 'เงินล่วงหน้าจากลูกค้า';

  @override
  String ordersIdBalanceParts(String charged, String received) {
    return 'เรียกเก็บ $charged รับแล้ว $received';
  }

  @override
  String get ordersIdCharge => 'เรียกเก็บ';

  @override
  String get ordersIdChargesTitle => 'รายการเรียกเก็บ';

  @override
  String get ordersIdClient => 'ลูกค้า';

  @override
  String get ordersIdComplete => 'เปลี่ยนเป็นเสร็จแล้ว';

  @override
  String get ordersIdCompleteHelp =>
      'ออเดอร์ที่เสร็จแล้วจะไม่แสดงให้เลือกในรายการงานใหม่ ประวัติและยอดค้างยังคงอยู่';

  @override
  String get ordersIdCompletedText =>
      'ไม่แสดงให้เลือกในรายการงานใหม่ ประวัติและยอดค้างยังคงอยู่';

  @override
  String ordersIdContractLeft(String left, String total) {
    return 'ตกลงไว้ $total เหลือเรียกเก็บ $left';
  }

  @override
  String ordersIdContractOver(String over, String total) {
    return 'ตกลงไว้ $total เรียกเก็บเกิน $over';
  }

  @override
  String get ordersIdDates => 'ช่วงเวลา';

  @override
  String get ordersIdEditTitle => 'แก้ไขออเดอร์';

  @override
  String get ordersIdFilesText =>
      'ใบเสนอราคาที่ให้ลูกค้า ใบเสร็จตอนจบงาน รูปหน้างาน';

  @override
  String get ordersIdFilesTitle => 'ใบเสนอราคาและไฟล์';

  @override
  String get ordersIdMethod => 'คิดราคา';

  @override
  String get ordersIdNoCharges =>
      'ยังไม่ได้เรียกเก็บ รายการเรียกเก็บคือยอดที่ลูกค้าต้องจ่ายสำหรับงาน';

  @override
  String get ordersIdNoPayments => 'ยังไม่ได้รับเงินสำหรับออเดอร์นี้';

  @override
  String get ordersIdNoWork => 'ยังไม่มีรายการงานของออเดอร์นี้';

  @override
  String get ordersIdOwes => 'ลูกค้าค้าง';

  @override
  String get ordersIdPaymentsTitle => 'เงินที่รับแล้ว';

  @override
  String get ordersIdPlace => 'หน้างาน';

  @override
  String get ordersIdRates => 'รายเครื่อง';

  @override
  String ordersIdRecentOnly(String count) {
    return 'แสดง $count รายการล่าสุด';
  }

  @override
  String get ordersIdReopen => 'กลับไปเป็นกำลังทำ';

  @override
  String get ordersIdRounding => 'ปัดเวลา';

  @override
  String get ordersIdTerms => 'ข้อตกลง';

  @override
  String get ordersIdTitle => 'ออเดอร์';

  @override
  String get ordersIdWorkTitle => 'งาน';

  @override
  String get ordersIndexAdvance => 'รับล่วงหน้า';

  @override
  String get ordersIndexAmountHelp =>
      'ยอดทางขวาคือยอดที่ลูกค้ายังค้างสำหรับออเดอร์นั้น';

  @override
  String get ordersIndexChargeWeek => 'เรียกเก็บประจำสัปดาห์';

  @override
  String get ordersIndexCharges => 'รายการเรียกเก็บ';

  @override
  String get ordersIndexEmptyText =>
      'ออเดอร์คืองานหนึ่งงานของลูกค้า: ใครจ่าย เครื่องจักรทำงานที่ไหน และราคาเท่าไร จากนั้นรายการงานจะถูกเรียกเก็บจากลูกค้าผ่านออเดอร์';

  @override
  String get ordersIndexEmptyTitle => 'ยังไม่มีออเดอร์';

  @override
  String get ordersIndexNoActive => 'ไม่มีออเดอร์ที่กำลังทำ';

  @override
  String get ordersIndexNoCompleted => 'ไม่มีออเดอร์ที่เสร็จแล้ว';

  @override
  String get ordersIndexOwes => 'ค้าง';

  @override
  String get ordersIndexShowActive => 'แสดงที่กำลังทำ';

  @override
  String ordersIndexShowCompleted(String count) {
    return 'แสดงที่เสร็จแล้ว ($count)';
  }

  @override
  String get ordersIndexTitle => 'ออเดอร์';

  @override
  String get ordersNewTitle => 'ออเดอร์ใหม่';

  @override
  String get ordersNoOrder => 'ไม่ระบุออเดอร์';

  @override
  String ordersUncharged(String count) {
    return 'งานที่ยังไม่เรียกเก็บ: $count';
  }

  @override
  String paymentFormAdvance(String amount) {
    return 'เบิกล่วงหน้า $amount';
  }

  @override
  String paymentFormAmount(String currency) {
    return 'จำนวนเงิน $currency';
  }

  @override
  String get paymentFormChooseContact => 'เลือกผู้ติดต่อ';

  @override
  String get paymentFormChooseEmployee => 'เลือกพนักงาน';

  @override
  String get paymentFormContactFrom => 'รับจากใคร';

  @override
  String get paymentFormContactTo => 'จ่ายให้ใคร';

  @override
  String get paymentFormDate => 'วันที่';

  @override
  String get paymentFormDeleteText =>
      'เงินและยอดค้างจะคำนวณใหม่ และไม่สามารถกู้คืนได้';

  @override
  String get paymentFormDeleteTitle => 'ลบรายการเงินนี้?';

  @override
  String get paymentFormDescription => 'หมายเหตุ';

  @override
  String get paymentFormDirection => 'รับเงินหรือจ่ายเงิน';

  @override
  String get paymentFormEmployeeInHelp =>
      'เงินที่พนักงานคืนให้ เพิ่มยอดที่เราค้างเขา';

  @override
  String get paymentFormEmployeeOutHelp =>
      'ค่าแรงหรือเงินเบิกล่วงหน้า ลดยอดที่เราค้างพนักงานคนนี้';

  @override
  String get paymentFormExpense => 'รายการซื้อ';

  @override
  String paymentFormLeftToPay(String amount) {
    return 'เหลือต้องจ่าย $amount';
  }

  @override
  String get paymentFormNeedsReviewOff =>
      'ใช้เมื่อจำนวนเงิน วันที่ หรือผู้ติดต่อยังไม่ชัดเจน';

  @override
  String get paymentFormNeedsReviewOn =>
      'บันทึกแล้ว แต่ยังไม่นับรวมในเงินและยอดค้างจนกว่าจะตรวจสอบ';

  @override
  String get paymentFormNoExpense => 'ไม่ระบุ';

  @override
  String get paymentFormOrder => 'ออเดอร์';

  @override
  String paymentFormOwes(String amount) {
    return 'ค้าง $amount';
  }

  @override
  String get paymentFormPartyKind => 'ผู้ติดต่อหรือพนักงาน';

  @override
  String get paymentFormPartyKindsContact => 'ผู้ติดต่อ';

  @override
  String get paymentFormPartyKindsEmployee => 'พนักงาน';

  @override
  String get paymentFormReference => 'เลขที่โอน';

  @override
  String get paymentFormSaveAndAdd => 'บันทึกและเพิ่ม';

  @override
  String paymentFormWeOwe(String amount) {
    return 'เราค้าง $amount';
  }

  @override
  String get paymentsFromExpense => 'จ่ายพร้อมค่าใช้จ่าย';

  @override
  String get paymentsIn => 'รับเงิน';

  @override
  String get paymentsNoParty => 'ไม่ระบุผู้ติดต่อ';

  @override
  String get paymentsOut => 'จ่ายเงิน';

  @override
  String get payrollIndexAddEmployee => 'เพิ่มพนักงาน';

  @override
  String payrollIndexAdvance(String amount) {
    return 'เบิกล่วงหน้า $amount';
  }

  @override
  String get payrollIndexAllConfirmed => 'ยืนยันครบทุกวันจนถึงวันนี้แล้ว';

  @override
  String payrollIndexBeforeStart(String date) {
    return 'วันก่อน $date ซึ่งเป็นวันเริ่มบันทึก ไม่เพิ่มยอดค้าง เพราะรวมอยู่ในยอดค้างเดิมของพนักงานแล้ว';
  }

  @override
  String get payrollIndexConfirmWeek => 'ยืนยันทั้งสัปดาห์';

  @override
  String get payrollIndexConfirmed => 'ยืนยันแล้ว';

  @override
  String payrollIndexConfirmedToast(String count) {
    return 'ยืนยันแล้ว $count วัน';
  }

  @override
  String get payrollIndexEmployees => 'พนักงาน';

  @override
  String get payrollIndexEmpty => 'ยังไม่ได้ระบุ';

  @override
  String get payrollIndexEmptyText =>
      'เพิ่มพนักงานแต่ละคนพร้อมค่าแรงรายวัน สัปดาห์จะเปิดมาพร้อมข้อมูล: จันทร์ถึงเสาร์เป็นวันทำงาน คุณแก้เฉพาะวันที่ต่างออกไปแล้วยืนยัน';

  @override
  String get payrollIndexEmptyTitle => 'เริ่มจากพนักงานของคุณ';

  @override
  String get payrollIndexHint =>
      'วันที่มีกรอบเส้นประยังไม่ได้ยืนยันและยังไม่นับรวม แตะที่วันเพื่อแก้ไข เพิ่มโบนัส หรือยืนยันเฉพาะวันนั้น';

  @override
  String payrollIndexNoRate(String names) {
    return 'กำหนดค่าแรงรายวันก่อน: $names';
  }

  @override
  String get payrollIndexNotConfirmed => 'ยังไม่ยืนยัน';

  @override
  String get payrollIndexPay => 'จ่าย';

  @override
  String get payrollIndexPayTitle => 'จ่ายเงิน';

  @override
  String get payrollIndexPending => 'วันที่รอยืนยัน';

  @override
  String get payrollIndexTitle => 'ตารางลงเวลา';

  @override
  String payrollIndexWeOwe(String amount) {
    return 'เราค้างเขา $amount';
  }

  @override
  String get payrollIndexWeekPay => 'ยืนยันแล้วในสัปดาห์นี้';

  @override
  String get periodMonth => 'เดือน';

  @override
  String get periodNext => 'ช่วงถัดไป';

  @override
  String get periodPrevious => 'ช่วงก่อนหน้า';

  @override
  String get periodThisMonth => 'เดือนนี้';

  @override
  String get periodThisWeek => 'สัปดาห์นี้';

  @override
  String get periodWeek => 'สัปดาห์';

  @override
  String get pricingMethodsDaily => 'รายวัน';

  @override
  String get pricingMethodsFixed => 'ราคาเหมา';

  @override
  String get pricingMethodsHourly => 'รายชั่วโมง';

  @override
  String get pricingMethodsPerTrip => 'รายเที่ยว';

  @override
  String get pricingMethodsWeekly => 'รายสัปดาห์';

  @override
  String pricingQuantitiesDaily0(String count) {
    return '$count วัน';
  }

  @override
  String pricingQuantitiesDaily1(String count) {
    return '$count วัน';
  }

  @override
  String pricingQuantitiesDaily2(String count) {
    return '$count วัน';
  }

  @override
  String get pricingQuantitiesFixed => 'เหมา';

  @override
  String pricingQuantitiesHourly(String count) {
    return '$count ชม.';
  }

  @override
  String pricingQuantitiesPerTrip0(String count) {
    return '$count เที่ยว';
  }

  @override
  String pricingQuantitiesPerTrip1(String count) {
    return '$count เที่ยว';
  }

  @override
  String pricingQuantitiesPerTrip2(String count) {
    return '$count เที่ยว';
  }

  @override
  String pricingQuantitiesWeekly0(String count) {
    return '$count สัปดาห์';
  }

  @override
  String pricingQuantitiesWeekly1(String count) {
    return '$count สัปดาห์';
  }

  @override
  String pricingQuantitiesWeekly2(String count) {
    return '$count สัปดาห์';
  }

  @override
  String pricingRatesDaily(String amount) {
    return '$amount ต่อวัน';
  }

  @override
  String pricingRatesFixed(String amount) {
    return 'เหมา $amount';
  }

  @override
  String pricingRatesHourly(String amount) {
    return '$amount ต่อชั่วโมง';
  }

  @override
  String pricingRatesPerTrip(String amount) {
    return '$amount ต่อเที่ยว';
  }

  @override
  String pricingRatesWeekly(String amount) {
    return '$amount ต่อสัปดาห์';
  }

  @override
  String get repairFormChooseMachine => 'เลือกเครื่องจักร';

  @override
  String get repairFormCompletedOn => 'เสร็จ';

  @override
  String get repairFormCompletedOnHelp => 'ยังซ่อมอยู่';

  @override
  String get repairFormDescription => 'รายละเอียด';

  @override
  String get repairFormDescriptionHelp => 'อะไรเสียและซ่อมอะไรไป';

  @override
  String get repairFormMachine => 'เครื่องจักร';

  @override
  String get repairFormStartedOn => 'เริ่ม';

  @override
  String get repairFormTitle => 'ซ่อมอะไร';

  @override
  String get repairFormTitleHelp => 'เช่น เปลี่ยนสายไฮดรอลิก';

  @override
  String get repairsIdAddExpense => 'เพิ่มค่าใช้จ่าย';

  @override
  String get repairsIdCost => 'ค่าใช้จ่ายของงานซ่อม';

  @override
  String get repairsIdDeleteHelp =>
      'ค่าใช้จ่ายยังคงอยู่ เพียงแต่ไม่เชื่อมกับงานซ่อมนี้';

  @override
  String get repairsIdDeleteText =>
      'ค่าใช้จ่ายยังอยู่ในรายการโดยไม่มีงานซ่อม รูปของงานซ่อมจะถูกลบ และไม่สามารถกู้คืนได้';

  @override
  String get repairsIdDeleteTitle => 'ลบงานซ่อมนี้?';

  @override
  String get repairsIdDeletedToast => 'ลบงานซ่อมแล้ว';

  @override
  String get repairsIdEdit => 'แก้ไข';

  @override
  String get repairsIdEditTitle => 'แก้ไขงานซ่อม';

  @override
  String get repairsIdExpenses => 'ค่าใช้จ่าย';

  @override
  String get repairsIdMachine => 'เครื่องจักร';

  @override
  String get repairsIdNoExpenses => 'ยังไม่มีค่าใช้จ่ายที่เชื่อมไว้';

  @override
  String get repairsIdTitle => 'งานซ่อม';

  @override
  String get repairsIndexCompletedTitle => 'ซ่อมเสร็จแล้ว';

  @override
  String get repairsIndexEmptyText =>
      'งานซ่อมรวมการซื้อหลายรายการไว้ในการเสียครั้งเดียว เพื่อให้เห็นค่าใช้จ่ายรวม';

  @override
  String get repairsIndexEmptyTitle => 'ยังไม่มีงานซ่อม';

  @override
  String get repairsIndexOpenTitle => 'กำลังซ่อม';

  @override
  String get repairsIndexTitle => 'งานซ่อม';

  @override
  String get repairsNewTitle => 'งานซ่อมใหม่';

  @override
  String get repairsOpen => 'กำลังซ่อม';

  @override
  String repairsSince(String date) {
    return 'ตั้งแต่ $date';
  }

  @override
  String get resendConfirmationResend => 'ส่งลิงก์อีกครั้ง';

  @override
  String get resendConfirmationResent => 'ส่งลิงก์อีกครั้งแล้ว';

  @override
  String get settingsCompany => 'บริษัท';

  @override
  String get settingsCurrency => 'สกุลเงิน';

  @override
  String get settingsInviteAction => 'เชิญหุ้นส่วน';

  @override
  String get settingsInviteText =>
      'เชิญหุ้นส่วนของคุณ เพื่อให้ทั้งสองคนเห็นตัวเลขเดียวกัน';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get settingsName => 'ชื่อบริษัท';

  @override
  String get settingsNotSet => 'ยังไม่ได้กำหนด';

  @override
  String settingsOpeningCash(String currency) {
    return 'เงินของบริษัทในเช้าวันนั้น $currency';
  }

  @override
  String get settingsOpeningCashHelp =>
      'เงินสดรวมกับเงินในบัญชีธนาคาร เป็นตัวเลขเดียว เว้นว่างถ้ายังบอกไม่ได้';

  @override
  String get settingsProfile => 'โปรไฟล์';

  @override
  String get settingsReadOnly =>
      'เฉพาะเจ้าของเท่านั้นที่เปลี่ยนการตั้งค่าบริษัทได้';

  @override
  String get settingsStart => 'วันเริ่มบันทึกบัญชี';

  @override
  String get settingsStartDate => 'วันเริ่มต้น';

  @override
  String get settingsStartHelp =>
      'เงินและยอดค้างนับตั้งแต่วันนี้ ไม่สามารถบันทึกรายการเงินก่อนวันที่นี้';

  @override
  String get settingsStartNote => 'หมายเหตุ';

  @override
  String get settingsTimeZone => 'เขตเวลา';

  @override
  String get settingsTimeZoneLabel => 'เขตเวลา';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get setupCreate => 'สร้างบริษัท';

  @override
  String get setupText =>
      'เครื่องจักร งาน และเงินทั้งหมดจะถูกเก็บไว้ในบริษัทนี้';

  @override
  String get setupTitle => 'สร้างบริษัทของคุณ';

  @override
  String get timesheetDaySheetAmount => 'จำนวนเงิน';

  @override
  String get timesheetDaySheetAmountHelp =>
      'สำหรับทำงานไม่เต็มวัน ลาแบบได้ค่าแรง หรือข้อตกลงพิเศษ';

  @override
  String get timesheetDaySheetBonus => 'โบนัส';

  @override
  String get timesheetDaySheetBonusHelp =>
      'โบนัสประจำสัปดาห์กรอกครั้งเดียว ปกติเป็นวันเสาร์';

  @override
  String timesheetDaySheetByRate(String amount) {
    return 'จ่ายตามค่าแรงรายวัน: $amount';
  }

  @override
  String get timesheetDaySheetClear => 'ล้างวันนี้';

  @override
  String get timesheetDaySheetClearedToast => 'ล้างวันแล้ว';

  @override
  String get timesheetDaySheetClose => 'ปิด';

  @override
  String get timesheetDaySheetConfirm => 'ยืนยัน';

  @override
  String get timesheetDaySheetConfirmedTitle => 'ยืนยันแล้ว';

  @override
  String get timesheetDaySheetConfirmedToast => 'ยืนยันวันแล้ว';

  @override
  String timesheetDaySheetFrozen(String amount) {
    return 'ยืนยันไว้ที่ $amount';
  }

  @override
  String get timesheetDaySheetFutureHelp =>
      'วันในอนาคตระบุได้ แต่ยังยืนยันไม่ได้';

  @override
  String get timesheetDaySheetNoRate =>
      'ยังไม่ได้กำหนดค่าแรงรายวัน กำหนดในหน้าพนักงานก่อนยืนยัน';

  @override
  String get timesheetDaySheetNote => 'หมายเหตุ';

  @override
  String get timesheetDaySheetReopen => 'เปิดแก้ไขใหม่';

  @override
  String get timesheetDaySheetReopenHelp =>
      'วันที่ยืนยันแล้วคงจำนวนเงินเดิมแม้ค่าแรงจะเปลี่ยนภายหลัง เปิดแก้ไขใหม่เพื่อคิดตามค่าแรงปัจจุบัน';

  @override
  String get timesheetDaySheetSaveDraft => 'ยังไม่ยืนยัน';

  @override
  String get timesheetDaySheetStatus => 'วันนั้นเป็นอย่างไร';

  @override
  String get timesheetDaySheetUnpaid => 'ไม่จ่าย';

  @override
  String get timesheetStatusesAvailable => 'พร้อมทำงาน ไม่มีงาน';

  @override
  String get timesheetStatusesDayOff => 'วันหยุด';

  @override
  String get timesheetStatusesLeave => 'ลา';

  @override
  String get timesheetStatusesOther => 'จำนวนเงินอื่น';

  @override
  String get timesheetStatusesSick => 'ป่วย';

  @override
  String get timesheetStatusesWorked => 'ทำงาน';

  @override
  String unitsDays0(String count) {
    return '$count วัน';
  }

  @override
  String unitsDays1(String count) {
    return '$count วัน';
  }

  @override
  String unitsDays2(String count) {
    return '$count วัน';
  }

  @override
  String unitsHours(String count) {
    return '$count ชม.';
  }

  @override
  String unitsLiters(String count) {
    return '$count ลิตร';
  }

  @override
  String unitsMinutes(String count) {
    return '$count นาที';
  }

  @override
  String unitsTrips0(String count) {
    return '$count เที่ยว';
  }

  @override
  String unitsTrips1(String count) {
    return '$count เที่ยว';
  }

  @override
  String unitsTrips2(String count) {
    return '$count เที่ยว';
  }

  @override
  String get validationAmount => 'กรอกจำนวนเงินที่มากกว่าศูนย์';

  @override
  String get validationDate => 'เลือกวันที่';

  @override
  String get validationDateBeforeStart =>
      'วันที่ต้องไม่ก่อนวันเริ่มบันทึกบัญชี';

  @override
  String get validationDateInFuture => 'วันที่ต้องไม่เกินวันนี้';

  @override
  String get validationEmail => 'กรอกอีเมลที่ถูกต้อง';

  @override
  String get validationNumber => 'กรอกตัวเลข';

  @override
  String get validationPasswordMin => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get validationRequired => 'จำเป็นต้องกรอก';

  @override
  String get validationSignedAmount => 'กรอกจำนวนเงิน เช่น 1500 หรือ -1500';

  @override
  String get validationTooLong => 'ยาวเกินไป';

  @override
  String get workEntryFormAddInterval => 'เพิ่มช่วงเวลา';

  @override
  String get workEntryFormAddMachine => 'เพิ่มเครื่องจักร';

  @override
  String get workEntryFormChargedText =>
      'เครื่องจักร วันที่ ปริมาณงาน และออเดอร์จะแก้ไขไม่ได้ ถ้าต้องการแก้ ให้นำรายการออกจากรายการเรียกเก็บก่อน';

  @override
  String get workEntryFormChargedTitle => 'งานนี้เรียกเก็บจากลูกค้าแล้ว';

  @override
  String get workEntryFormChooseMachine => 'เลือกเครื่องจักร';

  @override
  String get workEntryFormDate => 'วันที่';

  @override
  String get workEntryFormDeleteText =>
      'รายการจะถูกลบออกจากยอดรวม และไม่สามารถกู้คืนได้';

  @override
  String get workEntryFormDeleteTitle => 'ลบรายการนี้?';

  @override
  String get workEntryFormDescription => 'รายละเอียด';

  @override
  String get workEntryFormEnd => 'เลิก';

  @override
  String get workEntryFormHours => 'ชม.';

  @override
  String get workEntryFormIntervals => 'เวลาทำงาน';

  @override
  String get workEntryFormIntervalsRequired =>
      'กรอกเวลาเริ่มและเวลาเลิกของทุกช่วง';

  @override
  String get workEntryFormMachine => 'เครื่องจักร';

  @override
  String get workEntryFormMinutes => 'นาที';

  @override
  String get workEntryFormModeIntervals => 'เริ่ม - เลิก';

  @override
  String get workEntryFormModeTotal => 'เวลารวม';

  @override
  String get workEntryFormModeTrips => 'เที่ยว';

  @override
  String get workEntryFormNeedsReviewOff => 'ใช้เมื่อข้อมูลไม่ครบหรือไม่ชัดเจน';

  @override
  String get workEntryFormNeedsReviewOn =>
      'บันทึกแล้ว แต่ยังไม่นับรวมจนกว่าจะตรวจสอบ';

  @override
  String workEntryFormNetTime(String amount) {
    return 'เวลาสุทธิ: $amount';
  }

  @override
  String get workEntryFormNoMachinesTitle =>
      'เพิ่มเครื่องจักรก่อน แล้วจึงบันทึกงาน';

  @override
  String get workEntryFormOpenCharge => 'เปิดรายการเรียกเก็บ';

  @override
  String get workEntryFormOrder => 'ออเดอร์';

  @override
  String get workEntryFormOverlapWarning =>
      'เครื่องจักรนี้มีงานในช่วงเวลานี้ของวันนี้อยู่แล้ว';

  @override
  String get workEntryFormPlace => 'หน้างาน';

  @override
  String get workEntryFormRemoveInterval => 'ลบช่วงเวลา';

  @override
  String get workEntryFormSaveAndAdd => 'บันทึกและเพิ่ม';

  @override
  String get workEntryFormSourceText => 'ข้อความต้นฉบับ';

  @override
  String get workEntryFormSourceTextHelp => 'วางข้อความตามเดิม';

  @override
  String get workEntryFormStart => 'เริ่ม';

  @override
  String get workEntryFormTimeFormat => 'กรอกเวลาแบบ 08:40';

  @override
  String get workEntryFormTotalHelp => 'เวลาทำงานสุทธิ ไม่หักพักเที่ยงซ้ำ';

  @override
  String get workEntryFormTotalTime => 'ทำงาน';

  @override
  String get workEntryFormTrips => 'จำนวนเที่ยว';

  @override
  String get workEntryFormTripsSuffix => 'ของวัน';

  @override
  String get workIdDeletedToast => 'ลบรายการแล้ว';

  @override
  String get workIdNotFound => 'ไม่พบรายการ';

  @override
  String get workIdTitle => 'รายการงาน';

  @override
  String get workIndexAddEntry => 'เพิ่มรายการ';

  @override
  String workIndexAddFor(String machine) {
    return 'เพิ่มงาน: $machine';
  }

  @override
  String get workIndexAddMachine => 'เพิ่มเครื่องจักร';

  @override
  String workIndexCellLabel(String date, String machine) {
    return '$machine, $date';
  }

  @override
  String get workIndexDay => 'วัน';

  @override
  String get workIndexDayEmpty => 'ยังไม่มีการบันทึกงานของวันนี้';

  @override
  String get workIndexEmptyText =>
      'เพิ่มเครื่องจักรก่อน แล้วหน้านี้จะแสดงชั่วโมงและเที่ยวของแต่ละคันในแต่ละวัน';

  @override
  String get workIndexEmptyTitle => 'ยังไม่มีเครื่องจักร';

  @override
  String get workIndexHint =>
      'แตะช่องเพื่อเพิ่มงานหรือเปิดดูวันนั้น ช่องสีเหลืองมีรายการที่ต้องตรวจสอบ และยังไม่นับรวม';

  @override
  String get workIndexIdle => 'ยังไม่มีงาน';

  @override
  String get workIndexNextWeek => 'สัปดาห์ถัดไป';

  @override
  String get workIndexPreviousWeek => 'สัปดาห์ก่อน';

  @override
  String get workIndexReviewNote => 'รายการที่ต้องตรวจสอบยังไม่นับรวม';

  @override
  String get workIndexTitle => 'งาน';

  @override
  String get workIndexWeek => 'สัปดาห์';

  @override
  String get workNewTitle => 'บันทึกงานใหม่';

  @override
  String get workNothingToRepeat =>
      'ไม่มีรายการให้คัดลอก: ไม่มีงานก่อนหน้า หรือวันนี้มีรายการอยู่แล้ว';

  @override
  String get workRepeatPrevious => 'ทำซ้ำวันก่อนหน้า';

  @override
  String workRepeated(String count, String date) {
    return 'คัดลอกจาก $date: $count รายการ';
  }
}
