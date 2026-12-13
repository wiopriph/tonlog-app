// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appCardFieldsFill => 'Заполнить';

  @override
  String appCardFieldsMissing(String fields) {
    return '$fields: не указано';
  }

  @override
  String get appDateFieldChoose => 'Выберите дату';

  @override
  String get appDateFieldClear => 'Очистить дату';

  @override
  String get appDateFieldNextDay => 'Следующий день';

  @override
  String get appDateFieldPreviousDay => 'Предыдущий день';

  @override
  String get appDateFieldToday => 'Сегодня';

  @override
  String get appDateFieldYesterday => 'Вчера';

  @override
  String get appFilesCamera => 'Камера';

  @override
  String get appFilesPdf => 'Файл PDF';

  @override
  String get appFilesPhotos => 'Галерея';

  @override
  String get appLoadFailed =>
      'Не удалось загрузить данные. Проверьте соединение и попробуйте еще раз.';

  @override
  String get appPickerClose => 'Закрыть';

  @override
  String appPickerCreate(String name) {
    return 'Добавить \"$name\"';
  }

  @override
  String get appPickerNothingFound => 'Ничего не найдено.';

  @override
  String get appPickerRecent => 'Недавние';

  @override
  String get appPickerSearchOrCreate => 'Найдите или введите новое название';

  @override
  String get appRetry => 'Повторить';

  @override
  String get appUpdateButton => 'Обновить';

  @override
  String get appUpdateText =>
      'Эта версия Tonlog больше не поддерживается. Установите последнюю версию, чтобы продолжить.';

  @override
  String get appUpdateTitle => 'Обновите приложение';

  @override
  String get appleButtonLabel => 'Продолжить с Apple';

  @override
  String get attachmentsAdd => 'Добавить фото или файл';

  @override
  String get attachmentsBadType => 'Прикрепить можно только фото и PDF.';

  @override
  String get attachmentsCannotRead =>
      'Это фото не удалось прочитать. Сохраните его как JPEG и попробуйте еще раз.';

  @override
  String attachmentsDownload(String name) {
    return 'Скачать $name';
  }

  @override
  String get attachmentsHelp => 'До 10 файлов: фото или PDF, каждый до 10 МБ.';

  @override
  String get attachmentsNotUploaded =>
      'Сохранено, но часть файлов не загрузилась. Добавьте их здесь еще раз.';

  @override
  String get attachmentsRemove => 'Убрать файл';

  @override
  String get attachmentsRemoveTitle => 'Удалить этот файл?';

  @override
  String get attachmentsTitle => 'Фото и файлы';

  @override
  String get attachmentsTooLarge => 'Файл больше 10 МБ.';

  @override
  String get authConfirmBackToLogin => 'Назад ко входу';

  @override
  String get authConfirmConfirming => 'Подтверждаем...';

  @override
  String get authConfirmFailedText =>
      'Возможно, срок ее действия истек или ее уже использовали. Запросите новую.';

  @override
  String get authConfirmFailedTitle => 'Эта ссылка не сработала';

  @override
  String get authLoginForgotPassword => 'Забыли пароль?';

  @override
  String get authLoginNoAccount => 'Еще нет аккаунта?';

  @override
  String get authLoginNotConfirmed =>
      'Этот email еще не подтвержден. Откройте ссылку, которую мы отправили, или запросите новую.';

  @override
  String get authLoginSignIn => 'Войти';

  @override
  String get authLoginSignUp => 'Создать аккаунт';

  @override
  String get authLoginTitle => 'Вход';

  @override
  String get authResetPasswordBackToLogin => 'Назад ко входу';

  @override
  String get authResetPasswordNewPassword => 'Новый пароль';

  @override
  String get authResetPasswordNewPasswordText =>
      'С ним вы будете входить в следующий раз.';

  @override
  String get authResetPasswordNewPasswordTitle => 'Придумайте пароль';

  @override
  String get authResetPasswordPasswordHint => 'Не меньше 8 символов';

  @override
  String get authResetPasswordResetText =>
      'Введите email, и мы отправим ссылку для выбора нового пароля.';

  @override
  String get authResetPasswordResetTitle => 'Сброс пароля';

  @override
  String get authResetPasswordSavePassword => 'Сохранить пароль';

  @override
  String get authResetPasswordSendLink => 'Отправить ссылку';

  @override
  String authResetPasswordSentText(String email) {
    return 'Если для $email есть аккаунт, ссылка для сброса уже в пути.';
  }

  @override
  String get authResetPasswordSentTitle => 'Проверьте почту';

  @override
  String authSignupAgreement(String privacy, String terms) {
    return 'Создавая аккаунт, вы принимаете $terms и $privacy.';
  }

  @override
  String get authSignupBackToLogin => 'Назад ко входу';

  @override
  String authSignupCheckEmailText(String email) {
    return 'Мы отправили ссылку для подтверждения на $email. Откройте ее, чтобы завершить создание аккаунта.';
  }

  @override
  String get authSignupCheckEmailTitle => 'Проверьте почту';

  @override
  String get authSignupHaveAccount => 'Уже есть аккаунт?';

  @override
  String get authSignupPasswordHint => 'Не меньше 8 символов';

  @override
  String get authSignupPrivacy => 'Политику конфиденциальности';

  @override
  String get authSignupSignIn => 'Войти';

  @override
  String get authSignupSignUp => 'Создать аккаунт';

  @override
  String get authSignupTerms => 'Условия использования';

  @override
  String get authSignupTitle => 'Создать аккаунт';

  @override
  String chargeFormAmount(String currency) {
    return 'Сумма к оплате, $currency';
  }

  @override
  String get chargeFormBackToCalculation => 'Вернуть расчет';

  @override
  String chargeFormBeforeStart(String date) {
    return 'Раньше начала учета ($date): это начисление не попадет в долги.';
  }

  @override
  String chargeFormCalculated(String amount, String quantity) {
    return 'По записям о работе: $quantity, $amount';
  }

  @override
  String get chargeFormChargeDate => 'Дата';

  @override
  String get chargeFormChargeDateHelp => 'С этой даты клиент должен эту сумму.';

  @override
  String get chargeFormChooseMachine => 'Выберите машину';

  @override
  String get chargeFormDeleteText =>
      'Его записи о работе снова станут неначисленными, а долг клиента пересчитается.';

  @override
  String get chargeFormDeleteTitle => 'Удалить это начисление?';

  @override
  String get chargeFormDescription => 'Заметка';

  @override
  String get chargeFormMachine => 'Машина';

  @override
  String get chargeFormMachineOptional =>
      'Для фиксированной цены необязательно.';

  @override
  String get chargeFormMethod => 'Способ';

  @override
  String get chargeFormMethodTitle => 'Как начисляется';

  @override
  String get chargeFormNeedsReviewOff =>
      'Включите, если сумма или условия еще согласуются.';

  @override
  String get chargeFormNeedsReviewOn =>
      'Сохранено, но не считается в долгах, пока вы не уточните.';

  @override
  String get chargeFormNoWork =>
      'У этой машины нет неначисленной работы за период.';

  @override
  String get chargeFormPeriodFrom => 'Работа с';

  @override
  String get chargeFormPeriodTo => 'Работа по';

  @override
  String get chargeFormQuantity => 'Количество';

  @override
  String get chargeFormRateLabelsDaily => 'За день';

  @override
  String get chargeFormRateLabelsFixed => 'Ставка';

  @override
  String get chargeFormRateLabelsHourly => 'За час';

  @override
  String get chargeFormRateLabelsPerTrip => 'За рейс';

  @override
  String get chargeFormRateLabelsWeekly => 'За неделю';

  @override
  String get chargeFormReason => 'Почему отличается от расчета';

  @override
  String get chargeFormReasonHelp =>
      'Например: договорились о скидке, минимальный выезд, простой по вине клиента.';

  @override
  String chargeFormReviewSkipped(String count) {
    return 'Записи с отметкой \"Уточнить\" не предлагаются: $count. Сначала уточните их.';
  }

  @override
  String get chargeFormWorkTitle => 'Работа в этом начислении';

  @override
  String chargeListByHand(String reason) {
    return 'Изменено вручную: $reason';
  }

  @override
  String get chargesIdOrder => 'Заказ';

  @override
  String get chargesIdTitle => 'Начисление';

  @override
  String get chargesIndexAnyClient => 'Клиент';

  @override
  String get chargesIndexAnyMachine => 'Машина';

  @override
  String get chargesIndexChargeWeek => 'Начислить за неделю';

  @override
  String get chargesIndexClearFilters => 'Сбросить';

  @override
  String get chargesIndexEmpty => 'За этот период начислений нет.';

  @override
  String get chargesIndexNoMachine => 'Без машины';

  @override
  String get chargesIndexNothingFound => 'Под эти фильтры начислений нет.';

  @override
  String get chargesIndexOrders => 'Заказы';

  @override
  String get chargesIndexReviewAllDates =>
      'Начисления на уточнение за все даты.';

  @override
  String chargesIndexReviewNote(String count) {
    return 'На уточнении и не считается: $count';
  }

  @override
  String get chargesIndexTitle => 'Начисления';

  @override
  String get chargesIndexTotal => 'Начислено за период';

  @override
  String get chargesNewAddOrder => 'Добавить заказ';

  @override
  String get chargesNewChooseOrder => 'Выберите заказ, по которому начислить.';

  @override
  String get chargesNewOrder => 'Заказ';

  @override
  String get chargesNewTitle => 'Новое начисление';

  @override
  String get chargesWeekAddOrder => 'Добавить заказ';

  @override
  String chargesWeekAmount(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String get chargesWeekBackToCalculation => 'Вернуть расчет';

  @override
  String chargesWeekBeforeStart(String date) {
    return 'Эта неделя раньше начала учета ($date): ее начисления не попадут в долги.';
  }

  @override
  String chargesWeekCalculated(String amount, String quantity) {
    return 'По записям о работе: $quantity, $amount';
  }

  @override
  String get chargesWeekCharge => 'Начислить';

  @override
  String chargesWeekChargeDateText(String date) {
    return 'дата начисления $date';
  }

  @override
  String get chargesWeekChargeSelected => 'Начислить выбранное';

  @override
  String chargesWeekChargedToast(String amount, String count) {
    return 'Начислено: $count, $amount';
  }

  @override
  String get chargesWeekChooseOrder => 'Выберите заказ';

  @override
  String chargesWeekContractLeft(String left) {
    return 'осталось начислить $left';
  }

  @override
  String get chargesWeekEmptyText =>
      'Вся работа этой недели начислена, или работы не было.';

  @override
  String get chargesWeekEmptyTitle => 'Начислять нечего';

  @override
  String get chargesWeekLooseNoOrders =>
      'Активных заказов пока нет. Добавьте заказ, чтобы начислить эту работу.';

  @override
  String get chargesWeekLooseText =>
      'Выберите заказ, и работа перейдет в начисления выше.';

  @override
  String get chargesWeekLooseTitle => 'Работа без заказа';

  @override
  String get chargesWeekManualText =>
      'Фиксированные цены, по которым еще есть что начислить, и работа, которая не подходит под способ оплаты своей машины в заказе. Откройте начисление и укажите сумму сами.';

  @override
  String get chargesWeekManualTitle => 'Начисляется вручную';

  @override
  String get chargesWeekNoRate => 'Ставка пока не указана: введите ее здесь.';

  @override
  String get chargesWeekOpenReview => 'Открыть неделю работы';

  @override
  String get chargesWeekProposalsTitle => 'Готово к начислению';

  @override
  String get chargesWeekQuantity => 'Количество';

  @override
  String get chargesWeekRate => 'Ставка';

  @override
  String get chargesWeekReason => 'Почему отличается от расчета';

  @override
  String chargesWeekReviewSkipped(String count) {
    return 'Записи с отметкой \"Уточнить\" не предлагаются: $count';
  }

  @override
  String chargesWeekSelectedTotal(String count) {
    return 'Выбрано: $count';
  }

  @override
  String get chargesWeekTitle => 'Начислить за неделю';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonAll => 'Все';

  @override
  String get commonArchive => 'В архив';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonName => 'Ваше имя';

  @override
  String get commonNeedsReview => 'Уточнить';

  @override
  String get commonOr => 'или';

  @override
  String get commonPassword => 'Пароль';

  @override
  String get commonRestore => 'Восстановить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonSaved => 'Сохранено';

  @override
  String get commonSearch => 'Поиск';

  @override
  String get commonSignOut => 'Выйти';

  @override
  String get companyFieldsCurrency => 'Валюта';

  @override
  String get companyFieldsName => 'Название компании';

  @override
  String get companyFieldsTimeZone => 'Часовой пояс';

  @override
  String get contactFormContactName => 'Контакт';

  @override
  String get contactFormName => 'Название';

  @override
  String get contactFormNameHelp => 'клиент, магазин, мастерская';

  @override
  String get contactFormNotes => 'Заметки';

  @override
  String get contactFormOpeningHelp =>
      'Сколько были должны в день, когда вы начали вести учет здесь. Оставьте пустым, если ничего. Отрицательное число - это аванс.';

  @override
  String get contactFormOpeningNote => 'За что';

  @override
  String get contactFormOpeningPayable => 'Должны мы';

  @override
  String get contactFormOpeningReceivable => 'Должны нам';

  @override
  String get contactFormOpeningTitle => 'Старые долги на начало учета';

  @override
  String get contactFormPhone => 'Телефон';

  @override
  String get contactsIdAdvanceFromContact => 'Аванс от контакта';

  @override
  String get contactsIdArchiveHelp =>
      'Контакт в архиве не предлагается в новых записях. Его история остается.';

  @override
  String get contactsIdArchivedText =>
      'Не предлагается в новых записях. История по-прежнему его показывает.';

  @override
  String contactsIdArchivedTitle(String date) {
    return 'В архиве с $date';
  }

  @override
  String get contactsIdChargesTitle => 'Начисления';

  @override
  String get contactsIdContactName => 'Контакт';

  @override
  String get contactsIdEditTitle => 'Изменить контакт';

  @override
  String get contactsIdNetOurs => 'Итого, в нашу пользу';

  @override
  String get contactsIdNetTheirs => 'Итого, в их пользу';

  @override
  String get contactsIdNetZero => 'Итого';

  @override
  String get contactsIdNoOrders => 'У этого контакта пока нет заказов.';

  @override
  String get contactsIdNoPayments => 'С этим контактом пока нет платежей.';

  @override
  String get contactsIdNoPurchases => 'У этого контакта пока нет покупок.';

  @override
  String get contactsIdNotes => 'Заметки';

  @override
  String get contactsIdOldDebts => 'Старые долги';

  @override
  String contactsIdOldOwesUs(String amount) {
    return 'были должны нам $amount';
  }

  @override
  String contactsIdOldWeOwe(String amount) {
    return 'были должны мы $amount';
  }

  @override
  String get contactsIdOrderAdvance => 'аванс';

  @override
  String get contactsIdOrderOwes => 'должен';

  @override
  String get contactsIdOrdersTitle => 'Заказы';

  @override
  String get contactsIdOurAdvance => 'Наш аванс';

  @override
  String get contactsIdOwesUs => 'Должен нам';

  @override
  String contactsIdPayableParts(String opening, String paid, String purchased) {
    return 'На начало $opening, куплено $purchased, оплачено $paid';
  }

  @override
  String get contactsIdPaymentsTitle => 'Платежи';

  @override
  String get contactsIdPhone => 'Телефон';

  @override
  String get contactsIdPurchases => 'Покупки';

  @override
  String contactsIdPurchasesTotal(String amount) {
    return 'Всего куплено: $amount';
  }

  @override
  String contactsIdReceivableParts(
    String charged,
    String opening,
    String received,
  ) {
    return 'На начало $opening, начислено $charged, получено $received';
  }

  @override
  String contactsIdRecentOnly(String count) {
    return 'Показаны последние $count.';
  }

  @override
  String get contactsIdTitle => 'Контакт';

  @override
  String get contactsIdWeOwe => 'Мы должны';

  @override
  String get contactsIndexClients => 'Клиенты';

  @override
  String get contactsIndexEmptyText =>
      'Клиенты, магазины, мастерские и владельцы техники живут в одном списке. Контакт можно добавить и прямо в форме расхода.';

  @override
  String get contactsIndexEmptyTitle => 'Контактов пока нет';

  @override
  String get contactsIndexNothingFound => 'Ничего не найдено.';

  @override
  String get contactsIndexSearchPlaceholder => 'Название или телефон';

  @override
  String get contactsIndexShowActive => 'Показать активные';

  @override
  String contactsIndexShowArchived(String count) {
    return 'Показать архив ($count)';
  }

  @override
  String get contactsIndexSuppliers => 'У кого покупаем';

  @override
  String get contactsIndexTitle => 'Контакты';

  @override
  String get contactsNewTitle => 'Новый контакт';

  @override
  String get dashboardAddMenuClose => 'Закрыть';

  @override
  String get dashboardAddMenuExpense => 'Расход';

  @override
  String get dashboardAddMenuPayment => 'Платеж';

  @override
  String get dashboardAddMenuReceipt => 'Сфотографировать чек';

  @override
  String get dashboardAddMenuTitle => 'Что добавить';

  @override
  String get dashboardAddMenuWork => 'Работа';

  @override
  String get dashboardMachinesArchived => 'В архиве';

  @override
  String get dashboardMachinesChargedShared => 'Начислено без машины';

  @override
  String get dashboardMachinesChargedSharedHelp =>
      'Фиксированные цены, доставка и дополнительные работы без указания машины.';

  @override
  String get dashboardMachinesColumnsCharged => 'Начислено';

  @override
  String get dashboardMachinesColumnsExpenses => 'Расходы';

  @override
  String get dashboardMachinesColumnsMinutes => 'Часы';

  @override
  String get dashboardMachinesColumnsName => 'Машина';

  @override
  String get dashboardMachinesColumnsPerDay => 'Расходы на день работы';

  @override
  String get dashboardMachinesColumnsResult => 'Результат';

  @override
  String get dashboardMachinesColumnsTrips => 'Рейсы';

  @override
  String get dashboardMachinesColumnsWorkDays => 'Дни с работой';

  @override
  String get dashboardMachinesCompany => 'Компания';

  @override
  String dashboardMachinesCompanyFormula(
    String charged,
    String machines,
    String shared,
  ) {
    return 'Техника $machines + без машины $charged - общие $shared';
  }

  @override
  String get dashboardMachinesCompanyResult => 'Результат компании';

  @override
  String get dashboardMachinesExternal => 'Арендованная';

  @override
  String dashboardMachinesFuelPart(String amount) {
    return 'топливо $amount';
  }

  @override
  String dashboardMachinesHours(String amount) {
    return 'часы: $amount';
  }

  @override
  String dashboardMachinesMoneyLine(String charged, String expenses) {
    return 'начислено $charged · расходы $expenses';
  }

  @override
  String dashboardMachinesRepairsPart(String amount) {
    return 'ремонты $amount';
  }

  @override
  String get dashboardMachinesSharedExpenses => 'Общие расходы';

  @override
  String dashboardMachinesSharedPurchases(String amount) {
    return 'без машины $amount';
  }

  @override
  String dashboardMachinesSharedSalary(String amount) {
    return 'зарплата $amount';
  }

  @override
  String get dashboardMachinesSortBy => 'Сортировать по';

  @override
  String dashboardMachinesTrips(String count) {
    return 'рейсы: $count';
  }

  @override
  String dashboardMachinesWorkDays(String count) {
    return 'Дни с работой: $count';
  }

  @override
  String get dashboardTasksCashMissing => 'Укажите деньги на начало';

  @override
  String get dashboardTasksReviewCharges => 'Начисления на уточнение';

  @override
  String get dashboardTasksReviewExpenses => 'Расходы на уточнение';

  @override
  String get dashboardTasksReviewPayments => 'Платежи на уточнение';

  @override
  String get dashboardTasksReviewWork => 'Работа на уточнение';

  @override
  String get dashboardTasksStartMissing =>
      'Укажите дату начала и деньги на начало';

  @override
  String get dashboardTasksTimesheet => 'Неподтвержденные дни табеля';

  @override
  String get dashboardTasksTitle => 'Проверить';

  @override
  String get dashboardTasksWorkNotCharged => 'Работа, не начисленная клиенту';

  @override
  String get debtsHelp =>
      'Долг - это купленное, начисленное или заработанное минус оплаченное. Списки никогда не зачитываются друг против друга.';

  @override
  String debtsOnDate(String date) {
    return 'На конец $date';
  }

  @override
  String get debtsPayableAdvance => 'Наш аванс';

  @override
  String debtsPayableAdvances(String amount) {
    return 'Наши авансы, еще не использованные: $amount';
  }

  @override
  String get debtsPayableEmpty => 'Компания никому не должна.';

  @override
  String get debtsPayableTitle => 'Мы должны';

  @override
  String get debtsReceivableAdvance => 'Аванс от контакта';

  @override
  String debtsReceivableAdvances(String amount) {
    return 'Авансы получены и еще не отработаны: $amount';
  }

  @override
  String get debtsReceivableEmpty => 'Компании никто не должен.';

  @override
  String get debtsReceivableTitle => 'Нам должны';

  @override
  String get debtsShowToday => 'Показать сегодня';

  @override
  String get debtsStaffAdvance => 'Аванс сотруднику';

  @override
  String debtsStaffAdvances(String amount) {
    return 'Авансы сотрудникам, еще не отработанные: $amount';
  }

  @override
  String get debtsStaffEmpty => 'Долга по зарплате перед сотрудниками нет.';

  @override
  String get debtsStaffTitle => 'Мы должны сотрудникам';

  @override
  String get debtsTitle => 'Долги';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountDoneToast => 'Аккаунт удален';

  @override
  String get deleteAccountManagerText =>
      'Ваш аккаунт будет удален. Компания и все записи в ней останутся. Это нельзя отменить.';

  @override
  String get deleteAccountMembersText =>
      'У компании есть другие участники. Сначала отзовите их доступ, затем удалите аккаунт.';

  @override
  String get deleteAccountNameLabel =>
      'Введите название компании для подтверждения';

  @override
  String get deleteAccountNameMismatch =>
      'Название не совпадает с названием компании.';

  @override
  String deleteAccountOwnerText(String company) {
    return 'Компания $company будет удалена со всеми записями, фото и файлами, вместе с вашим аккаунтом. Это нельзя отменить.';
  }

  @override
  String get deleteAccountPlainText =>
      'Ваш аккаунт будет удален. Это нельзя отменить.';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт';

  @override
  String get employeeFormDailyRate => 'Ставка';

  @override
  String get employeeFormDailyRateHelp =>
      'Новая ставка действует на дни, которые еще не подтверждены. Подтвержденные дни сохраняют сумму, с которой их подтвердили.';

  @override
  String get employeeFormName => 'Имя';

  @override
  String get employeeFormNotes => 'Заметки';

  @override
  String get employeeFormOpeningBalance => 'Были должны';

  @override
  String get employeeFormOpeningHelp =>
      'Сколько компания была должна этому сотруднику в день, когда вы начали вести учет здесь. Оставьте пустым, если ничего. Отрицательное число - это аванс.';

  @override
  String get employeeFormOpeningNote => 'За что';

  @override
  String get employeeFormOpeningTitle => 'Старый долг на начало учета';

  @override
  String employeeFormPerDay(String currency) {
    return '$currency в день';
  }

  @override
  String get employeeFormPhone => 'Телефон';

  @override
  String get employeesIdAdvance => 'Аванс сотруднику';

  @override
  String get employeesIdArchiveHelp =>
      'Сотрудник в архиве не предлагается в табеле. История и долг остаются.';

  @override
  String get employeesIdArchivedText =>
      'Не предлагается в табеле. История и долг остаются.';

  @override
  String employeesIdArchivedTitle(String date) {
    return 'В архиве с $date';
  }

  @override
  String employeesIdBalanceParts(String accrued, String opening, String paid) {
    return 'На начало $opening, заработано $accrued, выплачено $paid';
  }

  @override
  String employeesIdBonus(String amount) {
    return 'премия $amount';
  }

  @override
  String get employeesIdDailyRate => 'Ставка';

  @override
  String employeesIdDaysTitle(String month) {
    return 'Дни за $month';
  }

  @override
  String get employeesIdEditTitle => 'Изменить сотрудника';

  @override
  String employeesIdMonthPay(String amount) {
    return 'Подтвержденная зарплата за месяц: $amount';
  }

  @override
  String get employeesIdNoDays => 'В этом месяце дни пока не отмечены.';

  @override
  String get employeesIdNoPayments =>
      'Этому сотруднику пока ничего не выплачивали.';

  @override
  String get employeesIdNotConfirmed => 'Не подтвержден';

  @override
  String get employeesIdNotes => 'Заметки';

  @override
  String get employeesIdOpeningBalance => 'Старый долг';

  @override
  String get employeesIdPay => 'Выплатить';

  @override
  String get employeesIdPaymentsTitle => 'Выплаты';

  @override
  String employeesIdPerDay(String amount) {
    return '$amount в день';
  }

  @override
  String get employeesIdPhone => 'Телефон';

  @override
  String employeesIdRecentOnly(String count) {
    return 'Показаны последние $count.';
  }

  @override
  String get employeesIdTimesheet => 'Табель';

  @override
  String get employeesIdTitle => 'Сотрудник';

  @override
  String get employeesIdWeOwe => 'Мы должны';

  @override
  String get employeesIndexEmptyText =>
      'Добавьте каждого работника с дневной ставкой. Сотрудники не входят в Tonlog: табель за них ведете вы.';

  @override
  String get employeesIndexEmptyTitle => 'Сотрудников пока нет';

  @override
  String get employeesIndexNoRate => 'Ставка не указана';

  @override
  String get employeesIndexNothingFound => 'Ничего не найдено.';

  @override
  String employeesIndexPerDay(String amount) {
    return '$amount в день';
  }

  @override
  String get employeesIndexShowActive => 'Показать активных';

  @override
  String employeesIndexShowArchived(String count) {
    return 'Показать архив ($count)';
  }

  @override
  String get employeesIndexTitle => 'Сотрудники';

  @override
  String get employeesIndexToTimesheet => 'Табель';

  @override
  String get employeesNewTitle => 'Новый сотрудник';

  @override
  String get equipmentCostsExpenses => 'Расходы';

  @override
  String get equipmentCostsFuelPart => 'Из них топливо';

  @override
  String get equipmentCostsNoRepairs => 'Ремонтов пока нет.';

  @override
  String get equipmentCostsPerWorkDay => 'На день работы';

  @override
  String get equipmentCostsRepairs => 'Ремонты';

  @override
  String get equipmentCostsRepairsPart => 'Из них ремонты';

  @override
  String get equipmentCostsShowExpenses => 'Показать эти расходы';

  @override
  String get equipmentCostsTitle => 'Затраты';

  @override
  String equipmentCostsWorkDays(String count) {
    return 'Дни с работой: $count';
  }

  @override
  String get equipmentFormAliasesAdd => 'добавить';

  @override
  String get equipmentFormAliasesHelp => 'Другие названия, для поиска';

  @override
  String get equipmentFormBrand => 'Марка';

  @override
  String get equipmentFormIsExternal => 'Арендована у других';

  @override
  String get equipmentFormIsExternalHelp => 'Не ваша собственная машина.';

  @override
  String get equipmentFormModel => 'Модель';

  @override
  String get equipmentFormName => 'Название';

  @override
  String get equipmentFormNameHelp => 'как машину зовет команда';

  @override
  String get equipmentFormNotes => 'Заметки';

  @override
  String get equipmentFormPassport => 'Паспорт машины, необязательно';

  @override
  String get equipmentFormPlateNumber => 'Госномер';

  @override
  String get equipmentFormType => 'Тип';

  @override
  String get equipmentIdAliases => 'Другие названия';

  @override
  String get equipmentIdArchiveHelp =>
      'Машина в архиве не предлагается в новых записях. Ее история остается.';

  @override
  String get equipmentIdArchivedText =>
      'Не предлагается в новых записях. История и отчеты по-прежнему ее показывают.';

  @override
  String equipmentIdArchivedTitle(String date) {
    return 'В архиве с $date';
  }

  @override
  String get equipmentIdArchivedToast => 'Машина в архиве';

  @override
  String get equipmentIdBrand => 'Марка';

  @override
  String get equipmentIdEditTitle => 'Изменить машину';

  @override
  String get equipmentIdExternal => 'арендованная';

  @override
  String get equipmentIdModel => 'Модель';

  @override
  String get equipmentIdNoWork => 'Работа пока не внесена.';

  @override
  String get equipmentIdNotes => 'Заметки';

  @override
  String get equipmentIdPlateNumber => 'Госномер';

  @override
  String get equipmentIdRecentWork => 'Недавняя работа';

  @override
  String get equipmentIdRestoredToast => 'Машина восстановлена';

  @override
  String get equipmentIdTitle => 'Машина';

  @override
  String get equipmentIdType => 'Тип';

  @override
  String get equipmentIndexEmptyText =>
      'Добавьте каждую машину под названием, которым ее зовет команда. После этого можно вносить ее работу.';

  @override
  String get equipmentIndexEmptyTitle => 'Техники пока нет';

  @override
  String get equipmentIndexExternal => 'арендованная';

  @override
  String get equipmentIndexNothingFound => 'Ничего не найдено.';

  @override
  String get equipmentIndexSearchPlaceholder => 'Название или другое название';

  @override
  String get equipmentIndexShowActive => 'Показать активные';

  @override
  String equipmentIndexShowArchived(String count) {
    return 'Показать архив ($count)';
  }

  @override
  String get equipmentIndexTitle => 'Техника';

  @override
  String get equipmentNewTitle => 'Новая машина';

  @override
  String get equipmentTypesCrane => 'Кран';

  @override
  String get equipmentTypesExcavator => 'Экскаватор';

  @override
  String get equipmentTypesOther => 'Другое';

  @override
  String get equipmentTypesTractor => 'Трактор';

  @override
  String get equipmentTypesTruck => 'Грузовик';

  @override
  String get errorsAlreadyHasCompany => 'У вас уже есть компания.';

  @override
  String get errorsAlreadyMember => 'Этот пользователь уже участник.';

  @override
  String get errorsCannotInviteSelf => 'Это ваш собственный email.';

  @override
  String get errorsChargeAmountRequired => 'Введите сумму больше нуля.';

  @override
  String get errorsChargeEquipmentRequired =>
      'Выберите машину для этого начисления.';

  @override
  String get errorsChargeNotFound => 'Начисление не найдено.';

  @override
  String get errorsChargeQuantityRequired => 'Введите количество больше нуля.';

  @override
  String get errorsChargeRateRequired => 'Введите ставку.';

  @override
  String get errorsChargeReasonRequired =>
      'Количество или сумма отличаются от расчета. Напишите причину.';

  @override
  String get errorsContactExists => 'Контакт с таким названием уже есть.';

  @override
  String get errorsContactNotFound => 'Контакт не найден.';

  @override
  String get errorsContactRequiredForUnpaid =>
      'Выберите, кому вы должны: неоплаченному расходу нужен контакт.';

  @override
  String get errorsCurrencyLocked =>
      'Валюту нельзя менять после того, как записаны суммы.';

  @override
  String get errorsDailyRateRequired =>
      'Сначала укажите дневную ставку сотрудника.';

  @override
  String get errorsDateInFuture => 'Дата не может быть позже сегодняшней.';

  @override
  String get errorsDayMinutesExceeded =>
      'У этой машины получилось бы больше 24 часов за день.';

  @override
  String get errorsEmailNotConfirmed => 'Сначала подтвердите email.';

  @override
  String get errorsEmployeeExists => 'Сотрудник с таким именем уже есть.';

  @override
  String get errorsEmployeeNotFound => 'Сотрудник не найден.';

  @override
  String get errorsEquipmentNotFound => 'Машина не найдена.';

  @override
  String get errorsExpenseAlreadyPaid =>
      'Этот расход уже отмечен как оплаченный сразу.';

  @override
  String get errorsExpenseAmountRequired =>
      'Введите сумму или отметьте расход \"Уточнить\".';

  @override
  String get errorsExpenseHasPayments =>
      'У этого расхода есть платежи. Сначала удалите или отвяжите их.';

  @override
  String get errorsExpenseNotFound => 'Расход не найден.';

  @override
  String get errorsFuelLitersRequired =>
      'Введите литры или отметьте расход \"Уточнить\".';

  @override
  String get errorsIncompleteWorkEntry =>
      'Укажите время или рейсы, либо отметьте запись \"Уточнить\".';

  @override
  String get errorsIntervalsOverlap => 'Интервалы времени пересекаются.';

  @override
  String get errorsInvalidAliases =>
      'Слишком много других названий, или одно из них слишком длинное.';

  @override
  String get errorsInvalidAttachment => 'Файл не удалось прикрепить.';

  @override
  String get errorsInvalidCharge =>
      'Начисление не удалось сохранить. Проверьте поля.';

  @override
  String get errorsInvalidChargePeriod =>
      'Период должен заканчиваться не раньше дня начала.';

  @override
  String get errorsInvalidCredentials => 'Неверный email или пароль.';

  @override
  String get errorsInvalidEmail => 'Введите правильный email.';

  @override
  String get errorsInvalidIntervals =>
      'Проверьте время: начало каждого интервала должно быть раньше конца.';

  @override
  String get errorsInvalidOrderDates =>
      'Дата окончания не может быть раньше даты начала.';

  @override
  String get errorsInvalidOrderRates =>
      'Проверьте ставки по машинам: каждая машина указывается один раз.';

  @override
  String get errorsInvalidRepairDates =>
      'Дата окончания не может быть раньше даты начала.';

  @override
  String get errorsInvalidTimeZone => 'Выберите часовой пояс из списка.';

  @override
  String get errorsInvalidWeek => 'Неделя должна начинаться с понедельника.';

  @override
  String get errorsInvalidWorkEntry =>
      'Эту запись нельзя сохранить. Проверьте поля.';

  @override
  String get errorsInviteFailed =>
      'Приглашение не удалось отправить. Попробуйте еще раз.';

  @override
  String get errorsMemberNotFound => 'Участник не найден.';

  @override
  String get errorsNotAuthenticated => 'Войдите еще раз.';

  @override
  String get errorsNotOwner => 'Это может делать только владелец.';

  @override
  String get errorsOrderInUse =>
      'У этого заказа есть начисления или платежи. Лучше отметьте его завершенным.';

  @override
  String get errorsOrderNotFound => 'Заказ не найден.';

  @override
  String get errorsOtpExpired => 'Срок действия ссылки истек.';

  @override
  String get errorsOverEmailSendRateLimit =>
      'Слишком много писем. Попробуйте позже.';

  @override
  String get errorsOverRequestRateLimit =>
      'Слишком много попыток. Попробуйте позже.';

  @override
  String get errorsPaymentBeforeStart => 'Платеж раньше начала учета.';

  @override
  String get errorsPaymentExpenseMismatch =>
      'Платеж за покупку должен идти контакту этой покупки.';

  @override
  String get errorsPaymentNotFound => 'Платеж не найден.';

  @override
  String get errorsPaymentOrderMismatch =>
      'Заказ можно указать только в деньгах, полученных от его клиента.';

  @override
  String get errorsPaymentPartyRequired => 'Выберите, от кого или кому платеж.';

  @override
  String get errorsProviderDisabled => 'Вход через Google пока недоступен.';

  @override
  String get errorsRepairNotFound => 'Ремонт не найден.';

  @override
  String get errorsSamePassword => 'Новый пароль должен отличаться от старого.';

  @override
  String get errorsStartAfterPayments =>
      'Есть платежи раньше этой даты. Удалите их или выберите более раннюю дату.';

  @override
  String get errorsStartDateRequired => 'Сначала выберите дату начала.';

  @override
  String get errorsTimesheetAmountRequired => 'Введите сумму за этот день.';

  @override
  String get errorsTimesheetNoteRequired =>
      'Добавьте заметку, которая объясняет сумму.';

  @override
  String get errorsTooManyAttachments => 'Не больше 10 файлов.';

  @override
  String get errorsUnknown => 'Что-то пошло не так. Попробуйте еще раз.';

  @override
  String get errorsUserHasCompany => 'У этого пользователя уже есть компания.';

  @override
  String get errorsWeakPassword => 'Этот пароль слишком простой.';

  @override
  String get errorsWorkDateInFuture => 'Дата не может быть позже сегодняшней.';

  @override
  String get errorsWorkEntryCharged =>
      'Эта работа уже в начислении. Сначала уберите ее из начисления.';

  @override
  String get errorsWorkEntryNotChargeable =>
      'Часть записей о работе здесь уже нельзя начислить. Обновите страницу и проверьте список.';

  @override
  String get expenseCategoriesDisposal => 'Свалка и утилизация';

  @override
  String get expenseCategoriesFuel => 'Топливо';

  @override
  String get expenseCategoriesHiredEquipment => 'Аренда техники';

  @override
  String get expenseCategoriesMaintenance => 'Обслуживание';

  @override
  String get expenseCategoriesOther => 'Другое';

  @override
  String get expenseCategoriesParts => 'Запчасти';

  @override
  String get expenseCategoriesRepairService => 'Услуги ремонта';

  @override
  String get expenseCategoriesTransport => 'Доставка и перевозка';

  @override
  String expenseFormAmount(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String get expenseFormCategory => 'Категория';

  @override
  String get expenseFormChooseCategory => 'Выберите';

  @override
  String get expenseFormContact => 'Магазин';

  @override
  String get expenseFormDate => 'Дата';

  @override
  String get expenseFormDeleteText =>
      'Расход, его фото и его платеж будут удалены. Это нельзя отменить.';

  @override
  String get expenseFormDeleteTitle => 'Удалить этот расход?';

  @override
  String get expenseFormDescription => 'Что купили';

  @override
  String get expenseFormDescriptionHelp =>
      'Например: гидравлический шланг PC 70.';

  @override
  String get expenseFormLiters => 'Литры';

  @override
  String get expenseFormMachine => 'Машина';

  @override
  String get expenseFormNeedsReviewOff =>
      'Включите, если непонятна сумма, дата или машина.';

  @override
  String get expenseFormNeedsReviewOn =>
      'Сохранено, но не считается в итогах, пока вы не уточните.';

  @override
  String get expenseFormNoContact => 'Не указан';

  @override
  String get expenseFormNoMachine => 'Общий расход';

  @override
  String get expenseFormNoRepair => 'Без ремонта';

  @override
  String get expenseFormNotes => 'Заметки';

  @override
  String get expenseFormOrder => 'Заказ';

  @override
  String get expenseFormPaidNow => 'Оплачено сразу';

  @override
  String get expenseFormPaidNowOff =>
      'Еще не оплачено: компания должна эту сумму контакту.';

  @override
  String get expenseFormPaidNowOn => 'Деньги уже ушли из компании.';

  @override
  String expenseFormPricePerLiter(String price) {
    return '$price за литр';
  }

  @override
  String get expenseFormRepair => 'Ремонт';

  @override
  String get expenseFormSaveAndAdd => 'Сохранить и еще';

  @override
  String get expenseFormSourceText => 'Исходное сообщение';

  @override
  String get expenseFormSourceTextHelp => 'Вставьте сообщение как есть.';

  @override
  String get expenseListHasFiles => 'Есть фото или файлы';

  @override
  String expenseListLeft(String amount) {
    return 'осталось $amount';
  }

  @override
  String get expenseListPaid => 'Оплачено позже';

  @override
  String get expenseListUnpaid => 'Не оплачено';

  @override
  String get expensesIdDeletedToast => 'Расход удален';

  @override
  String expensesIdLeftToPay(String amount) {
    return 'Осталось оплатить $amount';
  }

  @override
  String expensesIdPaid(String paid, String total) {
    return 'Оплачено $paid из $total';
  }

  @override
  String get expensesIdPaidInFull => 'Оплачено полностью';

  @override
  String get expensesIdPay => 'Оплатить';

  @override
  String get expensesIdTitle => 'Расход';

  @override
  String get expensesIndexAnyCategory => 'Категория';

  @override
  String get expensesIndexAnyContact => 'Контакт';

  @override
  String get expensesIndexAnyMachine => 'Машина';

  @override
  String get expensesIndexAnyRepair => 'Ремонт';

  @override
  String get expensesIndexClearFilters => 'Сбросить';

  @override
  String get expensesIndexEmpty => 'За этот период расходов нет.';

  @override
  String get expensesIndexNothingFound =>
      'С этими фильтрами ничего не найдено.';

  @override
  String get expensesIndexPhotographReceipt => 'Сфотографировать чек';

  @override
  String get expensesIndexRepairs => 'Ремонты';

  @override
  String get expensesIndexReviewAllDates =>
      'Расходы на уточнение за все даты. В итогах они не считаются.';

  @override
  String expensesIndexReviewNote(String count) {
    return 'Не считается, на уточнении: $count';
  }

  @override
  String get expensesIndexSharedOnly => 'Без машины (общие)';

  @override
  String get expensesIndexSummary => 'Итого за период';

  @override
  String expensesIndexSummaryFuel(String liters) {
    return 'Итого за период · топливо $liters';
  }

  @override
  String get expensesIndexTitle => 'Расходы';

  @override
  String get expensesIndexUnpaidOnly => 'Не оплачено';

  @override
  String get expensesNewTitle => 'Новый расход';

  @override
  String get googleButtonLabel => 'Продолжить с Google';

  @override
  String get homeAddMachine => 'Добавить машину';

  @override
  String homeAdvancesPayable(String amount) {
    return 'Наши авансы, еще не использованные: $amount';
  }

  @override
  String homeAdvancesReceivable(String amount) {
    return 'Авансы получены и еще не отработаны: $amount';
  }

  @override
  String homeAdvancesStaff(String amount) {
    return 'Авансы сотрудникам, еще не отработанные: $amount';
  }

  @override
  String homeBeforeStart(String date) {
    return 'Деньги и долги считаются с $date.';
  }

  @override
  String get homeCharged => 'Начислено клиентам';

  @override
  String get homeDebtsPayable => 'Мы должны';

  @override
  String get homeDebtsReceivable => 'Нам должны';

  @override
  String get homeDebtsStaff => 'Мы должны сотрудникам';

  @override
  String homeFuelBought(String liters) {
    return 'Куплено топлива: $liters';
  }

  @override
  String get homeMachines => 'Техника за период';

  @override
  String get homeMachinesHelp =>
      'День без работы - это день простоя. Нажмите на машину, чтобы увидеть ее записи.';

  @override
  String homeMoneyFlow(String paid, String received) {
    return 'За период: получено $received, выплачено $paid';
  }

  @override
  String get homeMoneyNotSet => 'Не указано';

  @override
  String homeMoneyOn(String date) {
    return 'Деньги компании на $date';
  }

  @override
  String get homeMoneyToday => 'Деньги компании сегодня';

  @override
  String get homePurchases => 'Покупки и счета';

  @override
  String get homeResultHelp =>
      'Налоги, износ техники и покупка техники в результат не входят.';

  @override
  String get homeResultTitle => 'Результат за период';

  @override
  String get homeSalary => 'Зарплата';

  @override
  String get homeSalaryHelp => 'Подтвержденные дни табеля.';

  @override
  String get homeStartText =>
      'Добавьте каждую машину под названием, которым ее зовет команда. Потом вносите ее работу и расходы, и на этой странице появятся итоги.';

  @override
  String get homeStartTitle => 'Начните с техники';

  @override
  String get homeTitle => 'Главная';

  @override
  String get layoutAppExpenses => 'Расходы';

  @override
  String get layoutAppHome => 'Главная';

  @override
  String get layoutAppMoney => 'Деньги';

  @override
  String get layoutAppMore => 'Еще';

  @override
  String get layoutAppWork => 'Работа';

  @override
  String membersAddedToast(String email) {
    return 'У $email теперь есть доступ';
  }

  @override
  String get membersInvite => 'Пригласить';

  @override
  String get membersInviteText =>
      'Он будет видеть и менять все в компании, кроме настроек и участников.';

  @override
  String get membersInviteTitle => 'Пригласить партнера';

  @override
  String membersInvitedToast(String email) {
    return 'Приглашение отправлено на $email';
  }

  @override
  String get membersResend => 'Отправить еще раз';

  @override
  String get membersRevoke => 'Отозвать доступ';

  @override
  String membersRevokeText(String name) {
    return '$name больше не сможет ничего видеть и менять в этой компании.';
  }

  @override
  String get membersRevokeTitle => 'Отозвать доступ?';

  @override
  String get membersRevokedToast => 'Доступ отозван';

  @override
  String get membersRoleManager => 'Менеджер';

  @override
  String get membersRoleOwner => 'Владелец';

  @override
  String membersSince(String date) {
    return 'с $date';
  }

  @override
  String get membersStatusInvited => 'Приглашен';

  @override
  String get membersStatusRevoked => 'Доступ отозван';

  @override
  String get membersTitle => 'Участники';

  @override
  String get membersYou => 'вы';

  @override
  String get menuChargeWeek => 'Начислить за неделю';

  @override
  String get menuCharges => 'Начисления';

  @override
  String get menuContacts => 'Контакты';

  @override
  String get menuDebts => 'Долги';

  @override
  String get menuEmployees => 'Сотрудники';

  @override
  String get menuEquipment => 'Техника';

  @override
  String get menuGuide => 'Руководство';

  @override
  String get menuMembers => 'Участники';

  @override
  String get menuOrders => 'Заказы';

  @override
  String get menuPayroll => 'Табель и зарплата';

  @override
  String get menuPrivacy => 'Политика конфиденциальности';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get menuTerms => 'Условия использования';

  @override
  String get moneyIdAutoText =>
      'Этот платеж создан расходом с отметкой \"Оплачено сразу\". Сумму, дату и контакт меняйте в расходе.';

  @override
  String get moneyIdDeletedToast => 'Платеж удален';

  @override
  String get moneyIdOpenExpense => 'Открыть расход';

  @override
  String get moneyIdTitle => 'Платеж';

  @override
  String get moneyIndexAnyContact => 'Контакт';

  @override
  String get moneyIndexAnyDirection => 'Все платежи';

  @override
  String get moneyIndexAtStart => 'На начало';

  @override
  String get moneyIndexChange => 'Изменение';

  @override
  String get moneyIndexClearFilters => 'Сбросить';

  @override
  String get moneyIndexDebts => 'Долги';

  @override
  String get moneyIndexEmpty => 'За этот период платежей нет.';

  @override
  String moneyIndexListed(String paid, String received) {
    return 'В списке: получено $received, выплачено $paid';
  }

  @override
  String get moneyIndexNotSet => 'Не указано';

  @override
  String get moneyIndexNotSetManager =>
      'Владелец еще не указал сумму на начало. До этого показывается только движение.';

  @override
  String get moneyIndexNotSetOwner =>
      'Укажите дату начала и деньги, которые были у компании в то утро. До этого показывается только движение.';

  @override
  String get moneyIndexNothingFound => 'С этими фильтрами ничего не найдено.';

  @override
  String get moneyIndexOpenSettings => 'Открыть настройки';

  @override
  String get moneyIndexPaid => 'Выплачено';

  @override
  String get moneyIndexReceived => 'Получено';

  @override
  String get moneyIndexReviewAllDates =>
      'Платежи на уточнение за все даты. В деньгах и долгах они не считаются.';

  @override
  String moneyIndexSince(String date) {
    return 'Считается с $date';
  }

  @override
  String get moneyIndexTitle => 'Деньги';

  @override
  String get moneyIndexToday => 'Деньги компании сегодня';

  @override
  String get moneyNewTitle => 'Новый платеж';

  @override
  String get moreTitle => 'Еще';

  @override
  String get orderFormAddRate => 'Добавить машину';

  @override
  String get orderFormChooseClient => 'Выберите клиента';

  @override
  String get orderFormChooseMachine => 'Выберите машину';

  @override
  String get orderFormClient => 'Клиент';

  @override
  String get orderFormContractAmount => 'Сумма';

  @override
  String get orderFormDeleteText =>
      'Его записи о работе останутся без заказа, его файлы будут удалены. Заказ с начислениями или платежами удалить нельзя: отметьте его завершенным.';

  @override
  String get orderFormDeleteTitle => 'Удалить этот заказ?';

  @override
  String get orderFormEndsOn => 'Окончание';

  @override
  String get orderFormMachine => 'Машина';

  @override
  String get orderFormMethod => 'Как платит';

  @override
  String get orderFormMethodHelpDaily =>
      'Каждая дата с работой считается как один день.';

  @override
  String get orderFormMethodHelpFixed =>
      'Сумма согласована заранее. Вы начисляете ее вручную, целиком или частями.';

  @override
  String get orderFormMethodHelpHourly =>
      'Рабочие минуты за день складываются и один раз округляются вверх, потом умножаются на ставку.';

  @override
  String get orderFormMethodHelpPerTrip =>
      'Рейсы, записанные для машины, умножаются на ставку.';

  @override
  String get orderFormMethodHelpWeekly =>
      'Неделя - это шесть рабочих дней: каждая дата с работой равна одной шестой недельной ставки.';

  @override
  String get orderFormNoRounding => 'Без округления';

  @override
  String get orderFormNotSet => 'не указано';

  @override
  String get orderFormPlace => 'Место';

  @override
  String get orderFormRate => 'Ставка';

  @override
  String get orderFormRatesHelp =>
      'Для случаев, когда машины одного заказа оплачиваются по-разному: экскаватор по часам, грузовик по рейсам. Машина, которой нет в списке, считается по способу и ставке заказа.';

  @override
  String get orderFormRatesTitle => 'Ставки по машинам';

  @override
  String get orderFormRemoveRate => 'Убрать ставку';

  @override
  String get orderFormRounding => 'Округление';

  @override
  String get orderFormRoundingTitle => 'Округлять день вверх до';

  @override
  String get orderFormStartsOn => 'Начало';

  @override
  String get orderFormTerms => 'О чем договорились';

  @override
  String get orderFormTermsHelp =>
      'Доставка, свалка, минимальный выезд, что делать, если машина сломается.';

  @override
  String get orderFormTitle => 'Название';

  @override
  String get orderFormTitleHelp => 'по клиенту и месту';

  @override
  String get ordersCharged => 'Начислено';

  @override
  String get ordersCompleted => 'Завершен';

  @override
  String get ordersIdAdvance => 'Аванс от клиента';

  @override
  String ordersIdBalanceParts(String charged, String received) {
    return 'Начислено $charged, получено $received';
  }

  @override
  String get ordersIdCharge => 'Начислить';

  @override
  String get ordersIdChargesTitle => 'Начисления';

  @override
  String get ordersIdClient => 'Клиент';

  @override
  String get ordersIdComplete => 'Отметить завершенным';

  @override
  String get ordersIdCompleteHelp =>
      'Завершенный заказ не предлагается в новых записях о работе. Его история и долг остаются.';

  @override
  String get ordersIdCompletedText =>
      'Не предлагается в новых записях о работе. История и долг остаются.';

  @override
  String ordersIdContractLeft(String left, String total) {
    return 'Согласовано $total, осталось начислить $left';
  }

  @override
  String ordersIdContractOver(String over, String total) {
    return 'Согласовано $total, начислено на $over больше';
  }

  @override
  String get ordersIdDates => 'Сроки';

  @override
  String get ordersIdEditTitle => 'Изменить заказ';

  @override
  String get ordersIdFilesText =>
      'Оффер, который дали клиенту, итоговый чек, фото объекта.';

  @override
  String get ordersIdFilesTitle => 'Оффер и файлы';

  @override
  String get ordersIdMethod => 'Как платит';

  @override
  String get ordersIdNoCharges =>
      'Пока ничего не начислено. Начисление - это то, что клиент должен заплатить за работу.';

  @override
  String get ordersIdNoPayments => 'По этому заказу денег пока не получали.';

  @override
  String get ordersIdNoWork => 'По этому заказу пока нет записей о работе.';

  @override
  String get ordersIdOwes => 'Клиент должен';

  @override
  String get ordersIdPaymentsTitle => 'Полученные деньги';

  @override
  String get ordersIdPlace => 'Место';

  @override
  String get ordersIdRates => 'По машинам';

  @override
  String ordersIdRecentOnly(String count) {
    return 'Показаны последние $count.';
  }

  @override
  String get ordersIdReopen => 'Вернуть в активные';

  @override
  String get ordersIdRounding => 'Округление';

  @override
  String get ordersIdTerms => 'Условия';

  @override
  String get ordersIdTitle => 'Заказ';

  @override
  String get ordersIdWorkTitle => 'Работа';

  @override
  String get ordersIndexAdvance => 'аванс';

  @override
  String get ordersIndexAmountHelp =>
      'Сумма справа - это то, что клиент еще должен по заказу.';

  @override
  String get ordersIndexChargeWeek => 'Начислить за неделю';

  @override
  String get ordersIndexCharges => 'Начисления';

  @override
  String get ordersIndexEmptyText =>
      'Заказ - это одна работа для клиента: кто платит, где работает техника и по какой цене. Записи о работе потом начисляются клиенту из заказа.';

  @override
  String get ordersIndexEmptyTitle => 'Заказов пока нет';

  @override
  String get ordersIndexNoActive => 'Активных заказов нет.';

  @override
  String get ordersIndexNoCompleted => 'Завершенных заказов нет.';

  @override
  String get ordersIndexOwes => 'должен';

  @override
  String get ordersIndexShowActive => 'Показать активные';

  @override
  String ordersIndexShowCompleted(String count) {
    return 'Показать завершенные ($count)';
  }

  @override
  String get ordersIndexTitle => 'Заказы';

  @override
  String get ordersNewTitle => 'Новый заказ';

  @override
  String get ordersNoOrder => 'Без заказа';

  @override
  String ordersUncharged(String count) {
    return 'Работа без начисления: $count';
  }

  @override
  String paymentFormAdvance(String amount) {
    return 'аванс $amount';
  }

  @override
  String paymentFormAmount(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String get paymentFormChooseContact => 'Выберите контакт';

  @override
  String get paymentFormChooseEmployee => 'Выберите сотрудника';

  @override
  String get paymentFormContactFrom => 'От кого';

  @override
  String get paymentFormContactTo => 'Кому';

  @override
  String get paymentFormDate => 'Дата';

  @override
  String get paymentFormDeleteText =>
      'Деньги и долги будут пересчитаны. Это нельзя отменить.';

  @override
  String get paymentFormDeleteTitle => 'Удалить этот платеж?';

  @override
  String get paymentFormDescription => 'Заметка';

  @override
  String get paymentFormDirection => 'Получено или выплачено';

  @override
  String get paymentFormEmployeeInHelp =>
      'Деньги, которые сотрудник вернул. Увеличивает то, что мы ему должны.';

  @override
  String get paymentFormEmployeeOutHelp =>
      'Зарплата или аванс. Уменьшает то, что мы должны этому сотруднику.';

  @override
  String get paymentFormExpense => 'Покупка';

  @override
  String paymentFormLeftToPay(String amount) {
    return 'осталось оплатить $amount';
  }

  @override
  String get paymentFormNeedsReviewOff =>
      'Включите, если непонятна сумма, дата или получатель.';

  @override
  String get paymentFormNeedsReviewOn =>
      'Сохранено, но не считается в деньгах и долгах, пока вы не уточните.';

  @override
  String get paymentFormNoExpense => 'Не указана';

  @override
  String get paymentFormOrder => 'Заказ';

  @override
  String paymentFormOwes(String amount) {
    return 'должен $amount';
  }

  @override
  String get paymentFormPartyKind => 'Контакт или сотрудник';

  @override
  String get paymentFormPartyKindsContact => 'Контакт';

  @override
  String get paymentFormPartyKindsEmployee => 'Сотрудник';

  @override
  String get paymentFormReference => 'Перевод №';

  @override
  String get paymentFormSaveAndAdd => 'Сохранить и еще';

  @override
  String paymentFormWeOwe(String amount) {
    return 'мы должны $amount';
  }

  @override
  String get paymentsFromExpense => 'Оплачено вместе с расходом';

  @override
  String get paymentsIn => 'Получено';

  @override
  String get paymentsNoParty => 'Без контакта';

  @override
  String get paymentsOut => 'Выплачено';

  @override
  String get payrollIndexAddEmployee => 'Добавить сотрудника';

  @override
  String payrollIndexAdvance(String amount) {
    return 'Аванс $amount';
  }

  @override
  String get payrollIndexAllConfirmed =>
      'Все дни до сегодняшнего подтверждены.';

  @override
  String payrollIndexBeforeStart(String date) {
    return 'Дни до $date, начала учета, не увеличивают долг: они уже внутри старого долга сотрудника.';
  }

  @override
  String get payrollIndexConfirmWeek => 'Подтвердить неделю';

  @override
  String get payrollIndexConfirmed => 'подтверждено';

  @override
  String payrollIndexConfirmedToast(String count) {
    return 'Подтверждено дней: $count';
  }

  @override
  String get payrollIndexEmployees => 'Сотрудники';

  @override
  String get payrollIndexEmpty => 'не отмечено';

  @override
  String get payrollIndexEmptyText =>
      'Добавьте каждого работника с дневной ставкой. После этого неделя открывается уже заполненной: с понедельника по субботу стоит \"Работал\". Вы правите только исключения и подтверждаете.';

  @override
  String get payrollIndexEmptyTitle => 'Начните с сотрудников';

  @override
  String get payrollIndexHint =>
      'Дни с пунктирной рамкой еще не подтверждены и не считаются. Нажмите на день, чтобы изменить его, добавить премию или подтвердить отдельно.';

  @override
  String payrollIndexNoRate(String names) {
    return 'Сначала укажите дневную ставку: $names';
  }

  @override
  String get payrollIndexNotConfirmed => 'не подтверждено';

  @override
  String get payrollIndexPay => 'Выплатить';

  @override
  String get payrollIndexPayTitle => 'Выплаты';

  @override
  String get payrollIndexPending => 'Дней к подтверждению';

  @override
  String get payrollIndexTitle => 'Табель';

  @override
  String payrollIndexWeOwe(String amount) {
    return 'Мы должны $amount';
  }

  @override
  String get payrollIndexWeekPay => 'Подтверждено за неделю';

  @override
  String get periodMonth => 'Месяц';

  @override
  String get periodNext => 'Следующий период';

  @override
  String get periodPrevious => 'Предыдущий период';

  @override
  String get periodThisMonth => 'Этот месяц';

  @override
  String get periodThisWeek => 'Эта неделя';

  @override
  String get periodWeek => 'Неделя';

  @override
  String get pricingMethodsDaily => 'По дням';

  @override
  String get pricingMethodsFixed => 'Фиксированная цена';

  @override
  String get pricingMethodsHourly => 'По часам';

  @override
  String get pricingMethodsPerTrip => 'По рейсам';

  @override
  String get pricingMethodsWeekly => 'По неделям';

  @override
  String pricingQuantitiesDaily0(String count) {
    return '$count день';
  }

  @override
  String pricingQuantitiesDaily1(String count) {
    return '$count дня';
  }

  @override
  String pricingQuantitiesDaily2(String count) {
    return '$count дней';
  }

  @override
  String get pricingQuantitiesFixed => 'фиксированно';

  @override
  String pricingQuantitiesHourly(String count) {
    return '$count ч';
  }

  @override
  String pricingQuantitiesPerTrip0(String count) {
    return '$count рейс';
  }

  @override
  String pricingQuantitiesPerTrip1(String count) {
    return '$count рейса';
  }

  @override
  String pricingQuantitiesPerTrip2(String count) {
    return '$count рейсов';
  }

  @override
  String pricingQuantitiesWeekly0(String count) {
    return '$count неделя';
  }

  @override
  String pricingQuantitiesWeekly1(String count) {
    return '$count недели';
  }

  @override
  String pricingQuantitiesWeekly2(String count) {
    return '$count недель';
  }

  @override
  String pricingRatesDaily(String amount) {
    return '$amount за день';
  }

  @override
  String pricingRatesFixed(String amount) {
    return '$amount фиксированно';
  }

  @override
  String pricingRatesHourly(String amount) {
    return '$amount за час';
  }

  @override
  String pricingRatesPerTrip(String amount) {
    return '$amount за рейс';
  }

  @override
  String pricingRatesWeekly(String amount) {
    return '$amount за неделю';
  }

  @override
  String get repairFormChooseMachine => 'Выберите машину';

  @override
  String get repairFormCompletedOn => 'Закончен';

  @override
  String get repairFormCompletedOnHelp => 'Еще идет';

  @override
  String get repairFormDescription => 'Описание';

  @override
  String get repairFormDescriptionHelp => 'Что сломалось и что сделали.';

  @override
  String get repairFormMachine => 'Машина';

  @override
  String get repairFormStartedOn => 'Начат';

  @override
  String get repairFormTitle => 'Что ремонтируется';

  @override
  String get repairFormTitleHelp => 'Например: замена гидравлического шланга.';

  @override
  String get repairsIdAddExpense => 'Добавить расход';

  @override
  String get repairsIdCost => 'Стоимость ремонта';

  @override
  String get repairsIdDeleteHelp =>
      'Расходы останутся; они только отвяжутся от ремонта.';

  @override
  String get repairsIdDeleteText =>
      'Его расходы останутся в списке без ремонта. Фото ремонта будут удалены. Это нельзя отменить.';

  @override
  String get repairsIdDeleteTitle => 'Удалить этот ремонт?';

  @override
  String get repairsIdDeletedToast => 'Ремонт удален';

  @override
  String get repairsIdEdit => 'Изменить';

  @override
  String get repairsIdEditTitle => 'Изменить ремонт';

  @override
  String get repairsIdExpenses => 'Расходы';

  @override
  String get repairsIdMachine => 'Машина';

  @override
  String get repairsIdNoExpenses => 'Расходы пока не привязаны.';

  @override
  String get repairsIdTitle => 'Ремонт';

  @override
  String get repairsIndexCompletedTitle => 'Закончены';

  @override
  String get repairsIndexEmptyText =>
      'Ремонт собирает несколько покупок в одну поломку, и вы видите, во сколько она обошлась в сумме.';

  @override
  String get repairsIndexEmptyTitle => 'Ремонтов пока нет';

  @override
  String get repairsIndexOpenTitle => 'В работе';

  @override
  String get repairsIndexTitle => 'Ремонты';

  @override
  String get repairsNewTitle => 'Новый ремонт';

  @override
  String get repairsOpen => 'В работе';

  @override
  String repairsSince(String date) {
    return 'С $date';
  }

  @override
  String get resendConfirmationResend => 'Отправить ссылку еще раз';

  @override
  String get resendConfirmationResent => 'Ссылка отправлена еще раз';

  @override
  String get settingsCompany => 'Компания';

  @override
  String get settingsCurrency => 'Валюта';

  @override
  String get settingsInviteAction => 'Пригласить партнера';

  @override
  String get settingsInviteText =>
      'Пригласите партнера, чтобы вы оба видели одни и те же цифры.';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsName => 'Название';

  @override
  String get settingsNotSet => 'Не указана';

  @override
  String settingsOpeningCash(String currency) {
    return 'Деньги компании в то утро, $currency';
  }

  @override
  String get settingsOpeningCashHelp =>
      'Наличные плюс счета в банке, одним числом. Оставьте пустым, если пока не можете назвать.';

  @override
  String get settingsProfile => 'Профиль';

  @override
  String get settingsReadOnly =>
      'Настройки компании может менять только владелец.';

  @override
  String get settingsStart => 'Начало учета';

  @override
  String get settingsStartDate => 'Дата начала';

  @override
  String get settingsStartHelp =>
      'Деньги и долги считаются с этого дня. Платежи раньше этой даты внести нельзя.';

  @override
  String get settingsStartNote => 'Заметка';

  @override
  String get settingsTimeZone => 'Часовой пояс';

  @override
  String get settingsTimeZoneLabel => 'Пояс';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get setupCreate => 'Создать компанию';

  @override
  String get setupText => 'Вся техника, работа и деньги будут храниться в ней.';

  @override
  String get setupTitle => 'Создайте компанию';

  @override
  String get timesheetDaySheetAmount => 'Сумма';

  @override
  String get timesheetDaySheetAmountHelp =>
      'Для неполного дня, оплачиваемого отсутствия или особой договоренности.';

  @override
  String get timesheetDaySheetBonus => 'Премия';

  @override
  String get timesheetDaySheetBonusHelp =>
      'Недельная премия вносится один раз, обычно в субботу.';

  @override
  String timesheetDaySheetByRate(String amount) {
    return 'Оплачивается по дневной ставке: $amount';
  }

  @override
  String get timesheetDaySheetClear => 'Очистить день';

  @override
  String get timesheetDaySheetClearedToast => 'День очищен';

  @override
  String get timesheetDaySheetClose => 'Закрыть';

  @override
  String get timesheetDaySheetConfirm => 'Подтвердить';

  @override
  String get timesheetDaySheetConfirmedTitle => 'Подтверждено';

  @override
  String get timesheetDaySheetConfirmedToast => 'День подтвержден';

  @override
  String timesheetDaySheetFrozen(String amount) {
    return 'Подтверждено с суммой $amount';
  }

  @override
  String get timesheetDaySheetFutureHelp =>
      'День в будущем можно отметить, но нельзя подтвердить.';

  @override
  String get timesheetDaySheetNoRate =>
      'Дневная ставка не указана. Укажите ее в карточке сотрудника перед подтверждением.';

  @override
  String get timesheetDaySheetNote => 'Заметка';

  @override
  String get timesheetDaySheetReopen => 'Открыть заново';

  @override
  String get timesheetDaySheetReopenHelp =>
      'Подтвержденный день сохраняет свою сумму, даже если ставка потом изменится. Откройте его заново, чтобы пересчитать по текущей ставке.';

  @override
  String get timesheetDaySheetSaveDraft => 'Без подтверждения';

  @override
  String get timesheetDaySheetStatus => 'Что было в этот день';

  @override
  String get timesheetDaySheetUnpaid => 'Не оплачивается';

  @override
  String get timesheetStatusesAvailable => 'Готов, заказов нет';

  @override
  String get timesheetStatusesDayOff => 'Выходной';

  @override
  String get timesheetStatusesLeave => 'Отгул';

  @override
  String get timesheetStatusesOther => 'Другая сумма';

  @override
  String get timesheetStatusesSick => 'Болел';

  @override
  String get timesheetStatusesWorked => 'Работал';

  @override
  String unitsDays0(String count) {
    return '$count день';
  }

  @override
  String unitsDays1(String count) {
    return '$count дня';
  }

  @override
  String unitsDays2(String count) {
    return '$count дней';
  }

  @override
  String unitsHours(String count) {
    return '$count ч';
  }

  @override
  String unitsLiters(String count) {
    return '$count л';
  }

  @override
  String unitsMinutes(String count) {
    return '$count мин';
  }

  @override
  String unitsTrips0(String count) {
    return '$count рейс';
  }

  @override
  String unitsTrips1(String count) {
    return '$count рейса';
  }

  @override
  String unitsTrips2(String count) {
    return '$count рейсов';
  }

  @override
  String get validationAmount => 'Введите сумму больше нуля';

  @override
  String get validationDate => 'Выберите дату';

  @override
  String get validationDateBeforeStart =>
      'Дата не может быть раньше начала учета';

  @override
  String get validationDateInFuture => 'Дата не может быть позже сегодняшней';

  @override
  String get validationEmail => 'Введите правильный email';

  @override
  String get validationNumber => 'Введите число';

  @override
  String get validationPasswordMin => 'Не меньше 8 символов';

  @override
  String get validationRequired => 'Обязательное поле';

  @override
  String get validationSignedAmount => 'Введите сумму, например 1500 или -1500';

  @override
  String get validationTooLong => 'Слишком длинно';

  @override
  String get workEntryFormAddInterval => 'Добавить интервал';

  @override
  String get workEntryFormAddMachine => 'Добавить машину';

  @override
  String get workEntryFormChargedText =>
      'Машина, дата, объем работы и заказ остаются как есть. Чтобы изменить их, сначала уберите запись из начисления.';

  @override
  String get workEntryFormChargedTitle => 'Эта работа начислена клиенту';

  @override
  String get workEntryFormChooseMachine => 'Выберите машину';

  @override
  String get workEntryFormDate => 'Дата';

  @override
  String get workEntryFormDeleteText =>
      'Она будет убрана из итогов. Это нельзя отменить.';

  @override
  String get workEntryFormDeleteTitle => 'Удалить эту запись?';

  @override
  String get workEntryFormDescription => 'Описание';

  @override
  String get workEntryFormEnd => 'Конец';

  @override
  String get workEntryFormHours => 'ч';

  @override
  String get workEntryFormIntervals => 'Время работы';

  @override
  String get workEntryFormIntervalsRequired =>
      'Укажите начало и конец каждого интервала';

  @override
  String get workEntryFormMachine => 'Машина';

  @override
  String get workEntryFormMinutes => 'мин';

  @override
  String get workEntryFormModeIntervals => 'С - по';

  @override
  String get workEntryFormModeTotal => 'Общее время';

  @override
  String get workEntryFormModeTrips => 'Рейсы';

  @override
  String get workEntryFormNeedsReviewOff =>
      'Включите, если чего-то не хватает или что-то непонятно.';

  @override
  String get workEntryFormNeedsReviewOn =>
      'Сохранено, но не считается в итогах, пока вы не уточните.';

  @override
  String workEntryFormNetTime(String amount) {
    return 'Чистое время: $amount';
  }

  @override
  String get workEntryFormNoMachinesTitle =>
      'Сначала добавьте машину, потом вносите ее работу.';

  @override
  String get workEntryFormOpenCharge => 'Открыть начисление';

  @override
  String get workEntryFormOrder => 'Заказ';

  @override
  String get workEntryFormOverlapWarning =>
      'У этой машины уже есть работа в это время в этот день.';

  @override
  String get workEntryFormPlace => 'Место';

  @override
  String get workEntryFormRemoveInterval => 'Убрать интервал';

  @override
  String get workEntryFormSaveAndAdd => 'Сохранить и еще';

  @override
  String get workEntryFormSourceText => 'Исходное сообщение';

  @override
  String get workEntryFormSourceTextHelp => 'Вставьте сообщение как есть.';

  @override
  String get workEntryFormStart => 'Начало';

  @override
  String get workEntryFormTimeFormat => 'Введите время в виде 08:40';

  @override
  String get workEntryFormTotalHelp =>
      'Чистое рабочее время. Обед повторно не вычитается.';

  @override
  String get workEntryFormTotalTime => 'Отработано';

  @override
  String get workEntryFormTrips => 'Рейсов';

  @override
  String get workEntryFormTripsSuffix => 'за день';

  @override
  String get workIdDeletedToast => 'Запись удалена';

  @override
  String get workIdNotFound => 'Запись не найдена.';

  @override
  String get workIdTitle => 'Запись о работе';

  @override
  String get workIndexAddEntry => 'Добавить запись';

  @override
  String workIndexAddFor(String machine) {
    return 'Добавить работу: $machine';
  }

  @override
  String get workIndexAddMachine => 'Добавить машину';

  @override
  String workIndexCellLabel(String date, String machine) {
    return '$machine, $date';
  }

  @override
  String get workIndexDay => 'День';

  @override
  String get workIndexDayEmpty => 'За этот день работа не внесена.';

  @override
  String get workIndexEmptyText =>
      'Сначала добавьте технику. После этого экран покажет часы и рейсы каждой машины по дням.';

  @override
  String get workIndexEmptyTitle => 'Техники пока нет';

  @override
  String get workIndexHint =>
      'Нажмите на ячейку, чтобы добавить работу или открыть день. В желтых ячейках есть записи на уточнение; в итоги они не входят.';

  @override
  String get workIndexIdle => 'Без работы';

  @override
  String get workIndexNextWeek => 'Следующая неделя';

  @override
  String get workIndexPreviousWeek => 'Предыдущая неделя';

  @override
  String get workIndexReviewNote => 'Записи на уточнении в итог не входят.';

  @override
  String get workIndexTitle => 'Работа';

  @override
  String get workIndexWeek => 'Неделя';

  @override
  String get workNewTitle => 'Новая запись о работе';

  @override
  String get workNothingToRepeat =>
      'Копировать нечего: раньше работы не было, или в этом дне уже есть записи.';

  @override
  String get workRepeatPrevious => 'Повторить предыдущий день';

  @override
  String workRepeated(String count, String date) {
    return 'Скопировано с $date: $count';
  }
}
