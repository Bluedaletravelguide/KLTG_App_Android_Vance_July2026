// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ru';

  static String m0(version, buildNumber) =>
      "Версия приложения: ${version}+${buildNumber}";

  static String m1(city) => "Ежемесячные новости ${city}";

  static String m2(city) => "Проверяйте знания о ${city} каждый день.";

  static String m3(city) => "Ежедневная викторина о ${city}";

  static String m4(city) =>
      "Отмечайтесь у достопримечательностей ${city}, чтобы заполнить Паспорт.";

  static String m5(company, terms, privacy) =>
      "Продолжая, вы принимаете ${terms} и ${privacy} компании ${company}.";

  static String m6(time) => "Отправить снова через ${time}";

  static String m7(time) => "Отправить ещё раз через ${time}";

  static String m8(email) =>
      "Если аккаунт для ${email} существует, мы отправили ссылку для сброса. Проверьте входящие и папку «Спам».";

  static String m9(city) => "Бесплатно для всех гостей ${city}";

  static String m10(appName) => "Вход в ${appName}";

  static String m11(city) => "ПАСПОРТ ${city}";

  static String m12(email) =>
      "Мы отправили ссылку на ${email}. Нажмите на неё, чтобы подтвердить аккаунт.";

  static String m13(city) => "Ваш аккаунт готов. Начните знакомство с ${city}.";

  static String m14(greeting, name) => "${greeting}, ${name}!";

  static String m15(greeting) => "${greeting}!";

  static String m16(newsletter) => "Также отписаться от ${newsletter}";

  static String m22(greeting, name) => "${greeting}, ${name}";

  static String m23(feature) => "Войдите бесплатно, чтобы открыть: ${feature}.";

  static String m24(city) =>
      "Исторические переулки, ночная еда на Джалан Алор, городские спа и события выходных по всему ${city}.";

  static String m25(city) => "Откройте ${city} как местный";

  static String m26(city) => "Планируйте дни в ${city}";

  static String m27(appName) =>
      "Читайте электронные книги ${appName} в приложении и спрашивайте Travel Buddy, нашего ИИ-помощника, о советах в поездке.";

  static String m28(index, total) => "Слайд ${index} из ${total}";

  static String m29(day) => "Добавлено: ${day}";

  static String m30(day) => "Уже есть: ${day}";

  static String m31(count) =>
      "${Intl.plural(count, zero: 'Пока нет мест', one: '${count} место', few: '${count} места', many: '${count} мест', other: '${count} места')}";

  static String m32(current, total) => "Фото ${current} из ${total}";

  static String m33(points, stamps) => "${points} б. · ${stamps} штампов";

  static String m34(count) => "Сохранённое (${count})";

  static String m35(count) => "Сохранённые места (${count})";

  static String m36(method) =>
      "${Intl.select(method, {'google': 'Вход через Google', 'apple': 'Вход через Apple', 'other': 'Вход по эл. почте'})}";

  static String m37(city) => "Начните путешествие по ${city}";

  static String m38(city) => "Лучший спутник в ${city}";

  static String m39(day) => "Примерно за ${day}";

  static String m40(day) => "Перенесено: ${day}";

  static String m41(day) => "В плане поездки: ${day}";

  static String m42(time) => "Напоминание ${time}";

  static String m43(time) => "Напоминание на ${time}";

  static String m44(day) => "Удалить ${day}";

  static String m45(count) =>
      "${Intl.plural(count, zero: 'В этом дне нет мест.', one: 'Из поездки будет удалено 1 место.', few: 'Из поездки будет удалено ${count} места.', many: 'Из поездки будет удалено ${count} мест.', other: 'Из поездки будет удалено ${count} места.')}";

  static String m46(title) => "${title} удалено";

  static String m47(amount) => "Всего за поездку ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "Contest": MessageLookupByLibrary.simpleMessage("Конкурс"),
    "EventScreen": MessageLookupByLibrary.simpleMessage("Экран мероприятий"),
    "aboutUs": MessageLookupByLibrary.simpleMessage("О нас"),
    "accentColor": MessageLookupByLibrary.simpleMessage("????????? ????"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "actionClear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "actionRemove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "actionSave": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "actionSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "address": MessageLookupByLibrary.simpleMessage("адрес"),
    "aeonFantasy": MessageLookupByLibrary.simpleMessage("Aeon Fantasy"),
    "aeonFantasyHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (вс-чт), 10:00 - 23:00 (пт-сб)",
    ),
    "aeonFantasyLocation": MessageLookupByLibrary.simpleMessage(
      "F41, 1 этаж, AEON Alpha Angle Shopping Centre, Джалан R1, Секция 1, Бандар Бару Вангса Маджу, 53300 Куала-Лумпур.",
    ),
    "ampang": MessageLookupByLibrary.simpleMessage("Ампанг"),
    "ampangDescription": MessageLookupByLibrary.simpleMessage(
      "Ампанг предлагает разнообразную ночную жизнь с барами на крышах, ночными клубами и захватывающими видами на городской пейзаж Куала-Лумпура.",
    ),
    "ansa_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ansa_description": MessageLookupByLibrary.simpleMessage(""),
    "ansa_hotel": MessageLookupByLibrary.simpleMessage(
      "Отель ANSA, Куала-Лумпур",
    ),
    "ansa_location": MessageLookupByLibrary.simpleMessage(
      "101, Jalan Bukit Bintang, Bukit Bintang, 55100 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "ansa_website": MessageLookupByLibrary.simpleMessage(""),
    "appTitle": MessageLookupByLibrary.simpleMessage("KL The Guide"),
    "appVersion": m0,
    "appearance": MessageLookupByLibrary.simpleMessage("??????? ???"),
    "aseanSculptureGarden": MessageLookupByLibrary.simpleMessage(
      "Скульптурный сад АСЕАН",
    ),
    "aseanSculptureGardenLocation": MessageLookupByLibrary.simpleMessage(
      "Скульптурный сад АСЕАН, Персиаран Султан Салахуддин, Тасик Пердана, 50480 Куала-Лумпур",
    ),
    "authBack": MessageLookupByLibrary.simpleMessage("Назад"),
    "authBackToSignIn": MessageLookupByLibrary.simpleMessage(
      "Вернуться ко входу",
    ),
    "authBenefitNewsBody": MessageLookupByLibrary.simpleMessage(
      "Новые места и события по почте, только с вашего согласия.",
    ),
    "authBenefitNewsTitle": m1,
    "authBenefitQuizBody": m2,
    "authBenefitQuizTitle": m3,
    "authBenefitStampsBody": m4,
    "authBenefitStampsTitle": MessageLookupByLibrary.simpleMessage(
      "Собирайте штампы достопримечательностей",
    ),
    "authCheckInbox": MessageLookupByLibrary.simpleMessage("Проверьте почту"),
    "authChecking": MessageLookupByLibrary.simpleMessage("Проверяем…"),
    "authComingForMembers": MessageLookupByLibrary.simpleMessage(
      "Скоро для участников",
    ),
    "authContinueWithEmail": MessageLookupByLibrary.simpleMessage(
      "Продолжить с email",
    ),
    "authCreateAccount": MessageLookupByLibrary.simpleMessage(
      "Создать аккаунт",
    ),
    "authCreatePasswordHint": MessageLookupByLibrary.simpleMessage(
      "Придумайте пароль",
    ),
    "authCreateSubtitle": MessageLookupByLibrary.simpleMessage(
      "Сохраните профиль и будьте готовы к штампам Паспорта и ежедневной викторине, когда они появятся.",
    ),
    "authCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Создайте бесплатный аккаунт",
    ),
    "authCreatingAccount": MessageLookupByLibrary.simpleMessage(
      "Создаём аккаунт…",
    ),
    "authDismiss": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "authEmail": MessageLookupByLibrary.simpleMessage("Email"),
    "authEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный email.",
    ),
    "authEmailTaken": MessageLookupByLibrary.simpleMessage(
      "Этот email уже зарегистрирован.",
    ),
    "authEmailVerified": MessageLookupByLibrary.simpleMessage(
      "Email подтверждён ✓",
    ),
    "authExploreAsGuest": MessageLookupByLibrary.simpleMessage(
      "Продолжить как гость",
    ),
    "authForgotPassword": MessageLookupByLibrary.simpleMessage(
      "Забыли пароль?",
    ),
    "authFreeMembership": MessageLookupByLibrary.simpleMessage(
      "Бесплатное членство",
    ),
    "authFullName": MessageLookupByLibrary.simpleMessage("Полное имя"),
    "authFullNameHint": MessageLookupByLibrary.simpleMessage("Ваше имя"),
    "authHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Уже есть аккаунт? Войти",
    ),
    "authHidePassword": MessageLookupByLibrary.simpleMessage("Скрыть пароль"),
    "authIveVerified": MessageLookupByLibrary.simpleMessage("Я подтвердил(а)"),
    "authLegal": m5,
    "authLinkResent": MessageLookupByLibrary.simpleMessage(
      "Мы отправили ссылку ещё раз.",
    ),
    "authNameRequired": MessageLookupByLibrary.simpleMessage("Введите имя."),
    "authNewHere": MessageLookupByLibrary.simpleMessage(
      "Впервые здесь? Создайте аккаунт",
    ),
    "authNotVerifiedYet": MessageLookupByLibrary.simpleMessage(
      "Ещё не подтверждено — проверьте входящие и папку «Спам».",
    ),
    "authOffline": MessageLookupByLibrary.simpleMessage(
      "Нет подключения к интернету. Попробуйте ещё раз.",
    ),
    "authOpenEmailApp": MessageLookupByLibrary.simpleMessage("Открыть почту"),
    "authOr": MessageLookupByLibrary.simpleMessage("или"),
    "authPassword": MessageLookupByLibrary.simpleMessage("Пароль"),
    "authPasswordHint": MessageLookupByLibrary.simpleMessage("Введите пароль"),
    "authPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Введите пароль.",
    ),
    "authPasswordRule": MessageLookupByLibrary.simpleMessage(
      "Не менее 8 символов",
    ),
    "authPasswordTooLong": MessageLookupByLibrary.simpleMessage(
      "Пароль слишком длинный.",
    ),
    "authPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Используйте не менее 8 символов.",
    ),
    "authPrivacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика конфиденциальности",
    ),
    "authResend": MessageLookupByLibrary.simpleMessage("Отправить снова"),
    "authResendEmail": MessageLookupByLibrary.simpleMessage("Отправить снова"),
    "authResendEmailIn": m6,
    "authResendLink": MessageLookupByLibrary.simpleMessage("Отправить ещё раз"),
    "authResendLinkIn": m7,
    "authResetCreateAccount": MessageLookupByLibrary.simpleMessage(
      "Создать аккаунт",
    ),
    "authResetSentTo": m8,
    "authResetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Введите email, указанный при регистрации, и мы пришлём ссылку для сброса.",
    ),
    "authResetTitle": MessageLookupByLibrary.simpleMessage("Сброс пароля"),
    "authSendResetLink": MessageLookupByLibrary.simpleMessage(
      "Отправить ссылку",
    ),
    "authSending": MessageLookupByLibrary.simpleMessage("Отправляем…"),
    "authShowPassword": MessageLookupByLibrary.simpleMessage("Показать пароль"),
    "authSignIn": MessageLookupByLibrary.simpleMessage("Войти"),
    "authSignInOrJoin": MessageLookupByLibrary.simpleMessage(
      "Войти или зарегистрироваться",
    ),
    "authSignInSubtitle": m9,
    "authSignInTitle": m10,
    "authSignInWithApple": MessageLookupByLibrary.simpleMessage(
      "Вход через Apple",
    ),
    "authSigningIn": MessageLookupByLibrary.simpleMessage("Входим…"),
    "authSkipForNow": MessageLookupByLibrary.simpleMessage("Пропустить"),
    "authStampMember": MessageLookupByLibrary.simpleMessage("УЧАСТНИК"),
    "authStampPassport": m11,
    "authStampWelcome": MessageLookupByLibrary.simpleMessage(
      "ДОБРО ПОЖАЛОВАТЬ",
    ),
    "authStartExploring": MessageLookupByLibrary.simpleMessage("Начать"),
    "authTermsOfUse": MessageLookupByLibrary.simpleMessage(
      "Условия использования",
    ),
    "authUsesGoogle": MessageLookupByLibrary.simpleMessage(
      "Этот аккаунт использует вход через Google.",
    ),
    "authVerifyBanner": MessageLookupByLibrary.simpleMessage(
      "Подтвердите email — проверьте почту.",
    ),
    "authVerifyBody": m12,
    "authVerifySent": MessageLookupByLibrary.simpleMessage(
      "Письмо для подтверждения отправлено. Проверьте почту.",
    ),
    "authVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "Подтвердите email",
    ),
    "authWelcomeBackSubtitle": MessageLookupByLibrary.simpleMessage(
      "Войдите с email и паролем, указанными при регистрации.",
    ),
    "authWelcomeBackTitle": MessageLookupByLibrary.simpleMessage(
      "С возвращением",
    ),
    "authWelcomeBody": m13,
    "authWelcomeGreeting": m14,
    "authWelcomeGreetingNoName": m15,
    "authWrongCredentials": MessageLookupByLibrary.simpleMessage(
      "Неверный email или пароль.",
    ),
    "avenueKShop": MessageLookupByLibrary.simpleMessage("Магазин Avenue K"),
    "avenueKShopHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (ежедневно)",
    ),
    "avenueKShopLocation": MessageLookupByLibrary.simpleMessage(
      "156, Jalan Ampang, Kuala Lumpur City Centre, 50450 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "avenueKShopWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.avenuek.com.my/",
    ),
    "backpackersLodge": MessageLookupByLibrary.simpleMessage(
      "Хостелы для путешественников",
    ),
    "bangsar": MessageLookupByLibrary.simpleMessage("Бангсар"),
    "bangsarDescription": MessageLookupByLibrary.simpleMessage(
      "Бангсар и Мид Вэлли известны своими модными барами, пабами и коктейльными лаунжами. Основные заведения ночной жизни сосредоточены вокруг Джалан Телауи в Бангсар Бару.",
    ),
    "bangsarSouth": MessageLookupByLibrary.simpleMessage("Бангсар Саут"),
    "bangsarSouthDescription": MessageLookupByLibrary.simpleMessage(
      "Если вы предпочитаете остановиться немного дальше от загруженного и оживленного центра Куала-Лумпура...",
    ),
    "bangunanSulaimanDescription": MessageLookupByLibrary.simpleMessage(
      "Здание Сулеймана - это британский колониальный памятник, построенный в 1933 году, известный проведением заседаний шариатского суда...",
    ),
    "bars": MessageLookupByLibrary.simpleMessage("Бары"),
    "baskInHistory": MessageLookupByLibrary.simpleMessage(
      "Погрузитесь в историю в Национальном музее",
    ),
    "batuCavesTemple": MessageLookupByLibrary.simpleMessage("Храм Бату Кейвс"),
    "batuCavesTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Гомбак, 68100 Бату Кейвс, Селангор",
    ),
    "beyondKL": MessageLookupByLibrary.simpleMessage("За пределами KL"),
    "bijanBar": MessageLookupByLibrary.simpleMessage("Бар и ресторан Bijan"),
    "bijanBarHours": MessageLookupByLibrary.simpleMessage(
      "12:00 - 23:00 (ежедневно)",
    ),
    "bijanBarLocation": MessageLookupByLibrary.simpleMessage(
      "No 3, Джалан Сейлон, Букит Сейлон, 50200 Куала-Лумпур",
    ),
    "blog": MessageLookupByLibrary.simpleMessage("Блог"),
    "bookmarks": MessageLookupByLibrary.simpleMessage("Закладки"),
    "brogaHill": MessageLookupByLibrary.simpleMessage("Холм Брога, Семеньих"),
    "brogaHillContent": MessageLookupByLibrary.simpleMessage(
      "Холм Брога, известный местным жителям как «Букит Лаланг», назван в честь «лаланга», местного вида травы, который здесь растет в изобилии. Этот холм высотой 400 метров расположен в тропическом лесу в Семеньих, на краю горного хребта Титивангса, в 40 минутах езды от Куала-Лумпура. Его захватывающие панорамные виды, особенно на рассвете, известны как местным жителям, так и туристам. Популярность холма также объясняется легкостью доступа пешком. Для новичков подъем на первый пик может показаться сложным, но на деревьях есть веревки, которые помогают новым посетителям. Вид с вершины обязательно оправдает все ваши усилия.",
    ),
    "buddhistMahaViharaTemple": MessageLookupByLibrary.simpleMessage(
      "Буддийский храм Маха Вихара",
    ),
    "buddhistMahaViharaTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:00 - 14:00 / 17:00 - 21:00 (ежедневно)",
    ),
    "buddhistMahaViharaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "123 Джалан Берхала, Брикфилдс, Куала-Лумпур",
    ),
    "buddhistTao": MessageLookupByLibrary.simpleMessage("Буддийские/Даосские"),
    "budgetHotels": MessageLookupByLibrary.simpleMessage("Бюджетные отели"),
    "bukitBintang": MessageLookupByLibrary.simpleMessage("Букит Бинтанг"),
    "bukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "Если вы хотите находиться в центре всех потрясающих магазинов, ресторанов и развлечений, которые может предложить Куала-Лумпур, район Букит Бинтанг — это то место, где нужно остановиться...",
    ),
    "bukitTinggi": MessageLookupByLibrary.simpleMessage("Букит Тинги, Паханг"),
    "bukitTinggiContent": MessageLookupByLibrary.simpleMessage(
      "Колмар Тропикал — это деревня и отель в стиле французской деревни, расположенные в Букит Тинги, Паханг, Малайзия. Он занимает 80 акров природного леса на высоте 2600 футов (790 м). Дизайн вдохновлён оригинальным городом Кольмар в Эльзасе, Франция. Нет ничего более расслабляющего, чем спокойное пребывание в одном из горных курортов, где можно сидеть на открытой веранде, попивая свежезаваренный чай или наслаждаясь клубникой со сливками.",
    ),
    "bunk_bilik": MessageLookupByLibrary.simpleMessage(
      "Bunk & Bilik@Sri Petaling",
    ),
    "bunk_contact": MessageLookupByLibrary.simpleMessage("+603-9054 0040"),
    "bunk_description": MessageLookupByLibrary.simpleMessage(""),
    "bunk_location": MessageLookupByLibrary.simpleMessage(
      "No, 9, Jalan Radin Bagus, Bandar Baru Sri Petaling, 57000 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "bunk_website": MessageLookupByLibrary.simpleMessage(""),
    "cachedDataMessage": MessageLookupByLibrary.simpleMessage(
      "Показаны кэшированные данные",
    ),
    "cafes": MessageLookupByLibrary.simpleMessage("Кафе"),
    "cameronHighland": MessageLookupByLibrary.simpleMessage(
      "Кэмерон Хайлендс, Паханг",
    ),
    "cameronHighlandContent": MessageLookupByLibrary.simpleMessage(
      "Кэмерон Хайлендс — самый известный горный курорт Малайзии с мягким климатом: дневные температуры около 25°C, а ночные — около 18°C. Эти возвышенности делятся на три посёлка: Тана Рата, Бринчанг и Ринглет. В колониальный период британцы выращивали чай на плодородных склонах, и это традиция, которую продолжают местные жители. С тех пор Кэмерон Хайлендс стал крупнейшим экспортёром чая в Малайзии. Помимо чая, здесь также идеально подходят условия для выращивания деревьев, фруктов и овощей континентального климата.",
    ),
    "career_opportunity": MessageLookupByLibrary.simpleMessage(
      "Career Opportunity",
    ),
    "centralMarketDescription": MessageLookupByLibrary.simpleMessage(
      "Центральный рынок, построенный в 1892 году, является популярной туристической достопримечательностью, известной своими местными ремеслами...",
    ),
    "changkatBukitBintang": MessageLookupByLibrary.simpleMessage(
      "Чангкат, Букит Бинтанг",
    ),
    "changkatBukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "Чангкат Букит Бинтанг предлагает тематические ночи, диджеев и выступления живых групп, создавая захватывающую ночную атмосферу.",
    ),
    "chulan_contact": MessageLookupByLibrary.simpleMessage("+603-2688 9688"),
    "chulan_description": MessageLookupByLibrary.simpleMessage(""),
    "chulan_location": MessageLookupByLibrary.simpleMessage(
      "5, Jalan Conlay, Kuala Lumpur, 50450 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "chulan_website": MessageLookupByLibrary.simpleMessage(""),
    "click": MessageLookupByLibrary.simpleMessage("Нажмите"),
    "clickHereToClaim": MessageLookupByLibrary.simpleMessage(
      "Нажмите здесь, чтобы получить",
    ),
    "connaughtNightMarket": MessageLookupByLibrary.simpleMessage(
      "Ночной рынок Коннаут",
    ),
    "connaughtNightMarketDescription": MessageLookupByLibrary.simpleMessage(
      "Ночной рынок Коннаут известен своим выбором китайских закусок, а также местных десертов и закусок.",
    ),
    "connaughtNightMarketLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Джалан Чердас, Таман Коннаут, 56000 Куала-Лумпур",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Контакты"),
    "contactUs": MessageLookupByLibrary.simpleMessage("Свяжитесь с нами"),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Продолжить с Google",
    ),
    "currencyDescription": MessageLookupByLibrary.simpleMessage(
      "Денежная единица Малайзии разделена на две части. Термин \'Ringgit Malaysia (RM)\' используется для обозначения бумажных денег. Номиналы: RM1, RM5, RM10, RM20, RM50 и RM100. Монеты называются сен (центовые). Номиналы монет: 5 сен, 10 сен, 20 сен и 50 сен.",
    ),
    "currencyTitle": MessageLookupByLibrary.simpleMessage("Валюта"),
    "dark": MessageLookupByLibrary.simpleMessage("??????"),
    "dataranMerdekaDescription": MessageLookupByLibrary.simpleMessage(
      "Датаран Мердека, также известная как площадь Мердека, является самой известной достопримечательностью KL...",
    ),
    "december": MessageLookupByLibrary.simpleMessage("Декабрь"),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage(
      "Удалить мой аккаунт",
    ),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Удалить",
    ),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Ваш аккаунт будет удалён навсегда. Это действие нельзя отменить.",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить аккаунт?",
    ),
    "deleteAccountDeleting": MessageLookupByLibrary.simpleMessage(
      "Удаляем аккаунт…",
    ),
    "deleteAccountDone": MessageLookupByLibrary.simpleMessage(
      "Ваш аккаунт удалён",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось удалить аккаунт. Попробуйте ещё раз.",
    ),
    "deleteAccountItemProfile": MessageLookupByLibrary.simpleMessage(
      "Ваш аккаунт и профиль: имя, email, возрастная группа, страна и интересы",
    ),
    "deleteAccountItemSignIn": MessageLookupByLibrary.simpleMessage(
      "Вход в этот аккаунт через email, Google или Apple",
    ),
    "deleteAccountKept": MessageLookupByLibrary.simpleMessage(
      "Поездки и закладки, сохранённые на этом устройстве, останутся на нём.",
    ),
    "deleteAccountNewsletter": m16,
    "deleteAccountPasswordHelper": MessageLookupByLibrary.simpleMessage(
      "Введите пароль для подтверждения.",
    ),
    "deleteAccountSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Сеанс истёк. Войдите снова.",
    ),
    "deleteAccountWarningBody": MessageLookupByLibrary.simpleMessage(
      "После удаления аккаунт нельзя восстановить. Чтобы снова пользоваться функциями для участников, нужно будет создать новый аккаунт.",
    ),
    "deleteAccountWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Это действие нельзя отменить",
    ),
    "deleteAccountWebLink": MessageLookupByLibrary.simpleMessage(
      "Удалить аккаунт можно также на сайте",
    ),
    "deleteAccountWhatHeading": MessageLookupByLibrary.simpleMessage(
      "Что будет удалено",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Неверный пароль. Попробуйте ещё раз.",
    ),
    "dental": MessageLookupByLibrary.simpleMessage("Стоматология"),
    "dentalPro": MessageLookupByLibrary.simpleMessage(
      "DentalPro (Куала-Лумпур, Малайзия)",
    ),
    "dentalProHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 18:00 (пн-сб)",
    ),
    "dentalProLocation": MessageLookupByLibrary.simpleMessage(
      "12, Jalan Sri Semantan 1, Damansara Heights, 50490 Куала-Лумпур",
    ),
    "dentalProPhone": MessageLookupByLibrary.simpleMessage("+603-2147 1111"),
    "dermatologist": MessageLookupByLibrary.simpleMessage("Дерматология"),
    "dermlaze": MessageLookupByLibrary.simpleMessage(
      "Центр Dermlaze Skin Laser & Aesthetics",
    ),
    "dermlazeHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 18:00 (пн-сб)",
    ),
    "dermlazeLocation": MessageLookupByLibrary.simpleMessage(
      "75, Jalan SS 21/60, Damansara Utama, 47400 Петалинг-Джая, Селангор",
    ),
    "dermlazePhone": MessageLookupByLibrary.simpleMessage(""),
    "description": MessageLookupByLibrary.simpleMessage("Описание"),
    "details": MessageLookupByLibrary.simpleMessage("Детали"),
    "drJaneClinic": MessageLookupByLibrary.simpleMessage("Клиника Dr Jane"),
    "drJaneClinicHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 19:00 (пн-пт), 10:00 - 18:00 (сб-вс)",
    ),
    "drJaneClinicLocation": MessageLookupByLibrary.simpleMessage(
      "Tropicana Avenue, P01-09 (Первый этаж), Persiaran Tropicana, PJU3, 47410 Петалинг-Джая, Селангор",
    ),
    "drJaneClinicPhone": MessageLookupByLibrary.simpleMessage(""),
    "ebook": MessageLookupByLibrary.simpleMessage("Электронная книга"),
    "email": MessageLookupByLibrary.simpleMessage("Электронная почта"),
    "error": MessageLookupByLibrary.simpleMessage("Произошла ошибка"),
    "errorLoadingData": MessageLookupByLibrary.simpleMessage(
      "Ошибка загрузки данных",
    ),
    "errorLoadingVersion": MessageLookupByLibrary.simpleMessage(
      "Ошибка загрузки версии",
    ),
    "ethnologyMuseum": MessageLookupByLibrary.simpleMessage(
      "Музей этнологии Малайского мира",
    ),
    "ethnologyMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 17:00 (вт-вс), Закрыто по понедельникам",
    ),
    "ethnologyMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Дамансара, Тасик Пердана, 50480 Куала-Лумпур",
    ),
    "exploreAll": MessageLookupByLibrary.simpleMessage("Все"),
    "exploreCategories": MessageLookupByLibrary.simpleMessage("Категории"),
    "exploreEmpty": MessageLookupByLibrary.simpleMessage(
      "Здесь пока ничего нет. Потяните вниз, чтобы обновить.",
    ),
    "exploreKL": MessageLookupByLibrary.simpleMessage("Исследуйте KL"),
    "exploreLoadError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить места. Проверьте подключение и повторите попытку.",
    ),
    "exploreMyTrip": MessageLookupByLibrary.simpleMessage("Моя поездка"),
    "exploreOffline": MessageLookupByLibrary.simpleMessage(
      "Нет подключения. Показаны сохранённые места.",
    ),
    "exploreRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "extremeSports": MessageLookupByLibrary.simpleMessage(
      "Экстремальные виды спорта",
    ),
    "federalTerritoryMosque": MessageLookupByLibrary.simpleMessage(
      "Мечеть Федеральной территории Куала-Лумпур",
    ),
    "federalTerritoryMosqueLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Султан Мизан Зайнал Абидин, Комплекс Кераджан, Куала-Лумпур",
    ),
    "findUs": MessageLookupByLibrary.simpleMessage("Найдите нас"),
    "forestEcoParkDescription": MessageLookupByLibrary.simpleMessage(
      "Вы правильно прочитали! Таман Эко Римба Куала-Лумпур, также известный как Лесной Эко-парк Куала-Лумпур, находится в одном из старейших лесов Малайзии — Хутан Симпан Букит Нанас. Независимо от того, местный вы житель или гость, это место обязательно для посещения!",
    ),
    "fraserHill": MessageLookupByLibrary.simpleMessage("Фрейзер Хилл, Паханг"),
    "fraserHillContent": MessageLookupByLibrary.simpleMessage(
      "Фрейзер Хилл расположен в штате Паханг, в центральной части полуострова Малайзия. Этот прохладный курорт славится своими природными активностями и свежим воздухом и является одной из последних горных станций Малайзии, сохранивших следы британского колониального периода. Средняя высота Букит Фрейзер — 1200 метров, а его самая высокая точка — 1500 метров над уровнем моря. Температуры колеблются от 22°C до 28°C днём и от 16°C до 20°C ночью.",
    ),
    "gentingHighlands": MessageLookupByLibrary.simpleMessage(
      "Гентинг Хайлендс, Паханг",
    ),
    "gentingHighlandsContent": MessageLookupByLibrary.simpleMessage(
      "Всего в 45 минутах от Куала-Лумпура находится Гентинг Хайлендс — прохладная горная станция, окружённая свежим горным воздухом и великолепным тропическим лесом возрастом 100 миллионов лет. Если вы хотите сбежать от суеты городской жизни, Гентинг Хайлендс предлагает множество отелей с тремя и пятью звездами, ресторанами, удобствами, безупречным сервисом и роскошными номерами с потрясающим видом на горы.",
    ),
    "getAlertForNew": MessageLookupByLibrary.simpleMessage(
      "????????? ??????????? ? ????? ????????, ???????????? ? ???????????",
    ),
    "gettingAroundKL": MessageLookupByLibrary.simpleMessage(
      "Передвижение по KL",
    ),
    "gleneagles": MessageLookupByLibrary.simpleMessage(
      "Gleneagles, Куала-Лумпур",
    ),
    "gleneaglesHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 17:00 (пн-пт), Закрыто в выходные",
    ),
    "gleneaglesLocation": MessageLookupByLibrary.simpleMessage(
      "Блок A и Блок B, 286 и 288, Jalan Ampang, Kampung Berembang, 50450 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "gleneaglesPhone": MessageLookupByLibrary.simpleMessage("603-2282 6800"),
    "grandCampbellHotel": MessageLookupByLibrary.simpleMessage(
      "The Grand Campbell Hotel KL",
    ),
    "grandCampbellHotelContact": MessageLookupByLibrary.simpleMessage(
      "+6011-1301 1300",
    ),
    "grandCampbellHotelLocation": MessageLookupByLibrary.simpleMessage(
      "Ground Campbell Complex, 98, Jalan Dang Wangi, 50100 Куала-Лумпур",
    ),
    "greetingAfternoon": MessageLookupByLibrary.simpleMessage("Добрый день"),
    "greetingEvening": MessageLookupByLibrary.simpleMessage("Добрый вечер"),
    "greetingGuestName": MessageLookupByLibrary.simpleMessage("путешественник"),
    "greetingMorning": MessageLookupByLibrary.simpleMessage("Доброе утро"),
    "greetingNight": MessageLookupByLibrary.simpleMessage("Доброй ночи"),
    "greetingWithName": m22,
    "guanDiTemple": MessageLookupByLibrary.simpleMessage("Храм Гуан Ди"),
    "guanDiTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:30 - 17:30 (будние дни) / Закрыто на выходные",
    ),
    "guanDiTempleLocation": MessageLookupByLibrary.simpleMessage(
      "168, Джалан Тун Х С Ли, Центр города, 50000 Куала-Лумпур",
    ),
    "guestBecomeMember": MessageLookupByLibrary.simpleMessage(
      "Станьте участником — это бесплатно",
    ),
    "guestDailyQuiz": MessageLookupByLibrary.simpleMessage(
      "Ежедневная викторина KL",
    ),
    "guestEbooksFreeTitle": MessageLookupByLibrary.simpleMessage(
      "Читайте все электронные книги бесплатно",
    ),
    "guestEbooksLabel": MessageLookupByLibrary.simpleMessage(
      "Электронные книги KL The Guide",
    ),
    "guestEbooksTitle": MessageLookupByLibrary.simpleMessage(
      "Войдите, чтобы открыть все электронные книги",
    ),
    "guestExplorerName": MessageLookupByLibrary.simpleMessage("Путешественник"),
    "guestLockedEbooks": MessageLookupByLibrary.simpleMessage(
      "Закрытые e-книги",
    ),
    "guestMemberPitch": MessageLookupByLibrary.simpleMessage(
      "Регистрация бесплатна. Штампы достопримечательностей и викторина скоро появятся.",
    ),
    "guestMembersOnly": MessageLookupByLibrary.simpleMessage(
      "Только для участников",
    ),
    "guestMode": MessageLookupByLibrary.simpleMessage("Гостевой режим"),
    "guestNotNow": MessageLookupByLibrary.simpleMessage("Не сейчас"),
    "guestOpenForGuests": MessageLookupByLibrary.simpleMessage(
      "Открыто для гостей",
    ),
    "guestOtherSignIn": MessageLookupByLibrary.simpleMessage(
      "Другие способы входа",
    ),
    "guestPassportLabel": MessageLookupByLibrary.simpleMessage("Паспорт KL"),
    "guestPreviewHint": MessageLookupByLibrary.simpleMessage(
      "Нажмите на закрытый пункт",
    ),
    "guestPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Бесплатно и для участников",
    ),
    "guestReadEbooks": MessageLookupByLibrary.simpleMessage("Читать"),
    "guestSearchHint": MessageLookupByLibrary.simpleMessage(
      "Ищите места, еду, события...",
    ),
    "guestSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Поиск по Куала-Лумпуру",
    ),
    "guestSignInToUnlock": MessageLookupByLibrary.simpleMessage(
      "Войдите, чтобы открыть",
    ),
    "guestUnlockFeature": m23,
    "healthcare": MessageLookupByLibrary.simpleMessage("Здравоохранение"),
    "heliLoungeBar": MessageLookupByLibrary.simpleMessage("Heli Lounge Bar"),
    "heliLoungeBarLocation": MessageLookupByLibrary.simpleMessage(
      "4 этаж, Башня KH, Джалан Султан Исмаил, Букит Бинтанг, 50450 Куала-Лумпур",
    ),
    "hiking": MessageLookupByLibrary.simpleMessage("Пеший туризм"),
    "hillStation": MessageLookupByLibrary.simpleMessage("Горная станция"),
    "hindu": MessageLookupByLibrary.simpleMessage("Индуистские"),
    "historicalSites": MessageLookupByLibrary.simpleMessage(
      "Исторические места",
    ),
    "home": MessageLookupByLibrary.simpleMessage("Главная"),
    "hotel_contact": MessageLookupByLibrary.simpleMessage("+603-2022 3333"),
    "hotel_description": MessageLookupByLibrary.simpleMessage(""),
    "hotel_location": MessageLookupByLibrary.simpleMessage(
      "17 и 19, Jalan Tun H S Lee, Центр города, 50000 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "hotel_website": MessageLookupByLibrary.simpleMessage(""),
    "hotels": MessageLookupByLibrary.simpleMessage("Отели"),
    "hours1000to600Daily": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 10:00 - 18:00 (ежедневно)",
    ),
    "hours700to1000": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 7:00 - 22:00",
    ),
    "hours700to600": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 7:00 - 18:00",
    ),
    "hours700to600Daily": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 7:00 - 18:00 (ежедневно)",
    ),
    "hours830to530Weekdays": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 8:30 - 17:30 (понедельник - пятница)",
    ),
    "hours900to500Daily": MessageLookupByLibrary.simpleMessage(
      "Часы работы: 9:00 - 17:00 (ежедневно)",
    ),
    "ilhamBaruTowerDescription": MessageLookupByLibrary.simpleMessage(
      "Башня Ильхам Бару - это 58-этажный небоскреб, являющийся третьим по высоте зданием в районе KLCC...",
    ),
    "isec": MessageLookupByLibrary.simpleMessage(
      "Международный центр специализированной офтальмологии",
    ),
    "isecHours": MessageLookupByLibrary.simpleMessage(
      "8:30 - 17:30 (пн-пт), 8:30 - 13:00 (сб), Закрыто в воскресенье",
    ),
    "isecLocation": MessageLookupByLibrary.simpleMessage(
      "Centrepoint South, Lingkaran Syed Putra, Mid Valley City, 59200 Куала-Лумпур",
    ),
    "isecPhone": MessageLookupByLibrary.simpleMessage("+603-22848989"),
    "islands": MessageLookupByLibrary.simpleMessage("Острова"),
    "istanaNegara": MessageLookupByLibrary.simpleMessage("Истана Негара"),
    "istanaNegaraHours": MessageLookupByLibrary.simpleMessage(
      "Открыто 24 часа",
    ),
    "istanaNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Туанку Абдул Халим, Букит Дамансара, 50480 Куала-Лумпур",
    ),
    "jalanAlor": MessageLookupByLibrary.simpleMessage("Джалан Алор"),
    "jalanAlorLocation": MessageLookupByLibrary.simpleMessage(
      "Букит Бинтанг, Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "jeramToi": MessageLookupByLibrary.simpleMessage(
      "Джерам Тои, Негери Сембилан",
    ),
    "jeramToiContent": MessageLookupByLibrary.simpleMessage(
      "Водопады Джерам Тои расположены между Серембаном и Куала-Келауангом. После основания в 1985 году это место быстро стало популярным для расслабляющего купания и семейных пикников. Учтите, что у Джерам Тои есть отдельный выезд, который отмечен на шоссе. Здесь есть палатки, туалеты, места для барбекю и бетонная дорожка с лестницей, ведущей к ущелью. В выходные дни это место может быть многолюдным, но в течение недели здесь спокойно.",
    ),
    "jugraHill": MessageLookupByLibrary.simpleMessage("Холм Джугра"),
    "jugraHillContent": MessageLookupByLibrary.simpleMessage(
      "На смотровой площадке маяка на Холме Джугра можно испытать острые ощущения от полета на параплане. В зависимости от погодных условий, с марта по сентябрь — лучшее время для полетов.",
    ),
    "kasturiWalk": MessageLookupByLibrary.simpleMessage("Кастури Уок"),
    "kasturiWalkHours": MessageLookupByLibrary.simpleMessage("Открыто 24 часа"),
    "kasturiWalkLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Ханг Кастури, Центр города, 50050 Куала-Лумпур",
    ),
    "kkbParaglidingPark": MessageLookupByLibrary.simpleMessage(
      "Парк Парапланеризма KKB",
    ),
    "kkbParaglidingParkContent": MessageLookupByLibrary.simpleMessage(
      "Для тех, кто любит приключения, Куала Кубу Бахру предлагает лучшее из экстремальных видов спорта. Летая в воздухе, вы сможете насладиться красотами природы, окружающей Куала Кубу Бахру, с высоты птичьего полета.",
    ),
    "kl4Kids": MessageLookupByLibrary.simpleMessage("Куала-Лумпур для детей"),
    "kl4kids": MessageLookupByLibrary.simpleMessage("KL для детей"),
    "klArtScene": MessageLookupByLibrary.simpleMessage("Арт-сцена KL"),
    "klAtAGlance": MessageLookupByLibrary.simpleMessage("KL с первого взгляда"),
    "klDescription1": MessageLookupByLibrary.simpleMessage(
      "Центр Куала-Лумпура (KL) известен своими высокими футуристическими небоскребами и современными постройками. Однако, чтобы по-настоящему ощутить KL, нужно пройтись по его улицам и дорогам, чтобы оценить его во всей красе. Именно так можно почувствовать ароматы еды с уличных лотков, оценить фрески на старых зданиях. Чем больше вы гуляете, тем больше понимаете, что KL — это не просто бетонные небоскребы, а произведение архитектурного искусства. Прогуливаясь по улицам, можно лучше насладиться видами KL.",
    ),
    "klDescription2": MessageLookupByLibrary.simpleMessage(
      "Основание KL было почти случайным. В 1857 году 87 китайских старателей, ищущих олово, прибыли к месту слияния рек Кланг и Гомбак и разбили лагерь, назвав это место Куала-Лумпур, что означает \'грязное слияние\'.",
    ),
    "klHighlights": MessageLookupByLibrary.simpleMessage("Основные моменты KL"),
    "klMonorailDescription": MessageLookupByLibrary.simpleMessage(
      "Монорельс KL — это простая, но хорошо связанная система поездов, которая курсирует между транспортным узлом KL Sentral и Титивангсой в центре KL. Она действует как мост между центром Куала-Лумпура и его внутренними районами. Монорельс KL начинает работу в 6:00 и закрывается в 0:00. Справочная служба: 03-2267 9888",
    ),
    "klMonorailTitle": MessageLookupByLibrary.simpleMessage("Монорельс KL"),
    "klRailwayStationDescription": MessageLookupByLibrary.simpleMessage(
      "Железнодорожная станция Куала-Лумпур, выполненная в мавританском стиле, была основным железнодорожным узлом до 2001 года...",
    ),
    "klTower": MessageLookupByLibrary.simpleMessage(
      "Башня Куала-Лумпур / KL Tower",
    ),
    "klTowerHours": MessageLookupByLibrary.simpleMessage(
      "11:00 - 19:00 (пн-пт), 10:00 - 22:00 (сб-вс)",
    ),
    "klTowerLocation": MessageLookupByLibrary.simpleMessage(
      "No. 2, Джалан Пунчак, Off Джалан П.Рамли, 50250 Куала-Лумпур",
    ),
    "klTowerMiniZoo": MessageLookupByLibrary.simpleMessage(
      "Мини-зоопарк KL Tower",
    ),
    "klTowerMiniZooHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 21:00 (ежедневно)",
    ),
    "klTowerMiniZooLocation": MessageLookupByLibrary.simpleMessage(
      "1 этаж, Башня Куала-Лумпур, WP, Джалан Пунчак, 50250 Куала-Лумпур",
    ),
    "klUpsideDownHouse": MessageLookupByLibrary.simpleMessage(
      "Дом вверх дном KL",
    ),
    "klUpsideDownHouseHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (ежедневно)",
    ),
    "klUpsideDownHouseLocation": MessageLookupByLibrary.simpleMessage(
      "Off, Джалан П. Рамли, &, Джалан Пунчак, 50250 Куала-Лумпур",
    ),
    "klcc": MessageLookupByLibrary.simpleMessage("KLCC"),
    "klccDescription": MessageLookupByLibrary.simpleMessage(
      "Самым популярным районом для проживания в Куала-Лумпуре является Куала-Лумпур Сити Центр...",
    ),
    "klccHours": MessageLookupByLibrary.simpleMessage("10:00 - 22:00"),
    "klccLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Ампанг, Золотой треугольник, Куала-Лумпур Сити Центр, 50088",
    ),
    "klccPark": MessageLookupByLibrary.simpleMessage("Парк KLCC"),
    "klccParkLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Ампанг, Куала-Лумпур Сити Центр, 50088 Куала-Лумпур",
    ),
    "klinikPergigianBangsar": MessageLookupByLibrary.simpleMessage(
      "Стоматологическая клиника Bangsar",
    ),
    "klinikPergigianBangsarHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 18:00 (пн-пт), 9:00 - 17:00 (сб), 9:00 - 14:00 (вс)",
    ),
    "klinikPergigianBangsarLocation": MessageLookupByLibrary.simpleMessage(
      "43-1, Jalan Telawi 3, Bangsar, 59100 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "klinikPergigianBangsarPhone": MessageLookupByLibrary.simpleMessage(
      "603-2282 6800",
    ),
    "kpjTawakkal": MessageLookupByLibrary.simpleMessage(
      "Специализированная больница KPJ Tawakkal",
    ),
    "kpjTawakkalHours": MessageLookupByLibrary.simpleMessage(
      "8:00 - 18:00 (пн-пт), 9:00 - 15:00 (сб)",
    ),
    "kpjTawakkalLocation": MessageLookupByLibrary.simpleMessage(
      "1, Jalan Pahang Barat, Pekeliling, 53000 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "kpjTawakkalPhone": MessageLookupByLibrary.simpleMessage("603-2283 4567"),
    "ktmKomuterDescription": MessageLookupByLibrary.simpleMessage(
      "Старейшая железнодорожная система в Малайзии, KTM Комутер больше рассчитана на местных жителей, чем на туристов. Она является более дешевым вариантом для дальних поездок. Линии разделены на две: Раванг - Пелабухан Кланг и Бату Кейвс - Серембан. Справочная служба: 03-2267 1200",
    ),
    "ktmKomuterTitle": MessageLookupByLibrary.simpleMessage("KTM Комутер"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "leoBackpackers": MessageLookupByLibrary.simpleMessage(
      "Leo Backpackers @ Central Market",
    ),
    "leoBackpackersContact": MessageLookupByLibrary.simpleMessage(
      "+603-2031 1733",
    ),
    "leoBackpackersLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Hang Kasturi, City Centre, 50000 Куала-Лумпур",
    ),
    "light": MessageLookupByLibrary.simpleMessage("???????"),
    "lincKL": MessageLookupByLibrary.simpleMessage("The LINC KL"),
    "lincKLHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (ежедневно)",
    ),
    "lincKLLocation": MessageLookupByLibrary.simpleMessage(
      "Lingkaran Syed Putra, 59200 Куала-Лумпур",
    ),
    "lincKLWebsite": MessageLookupByLibrary.simpleMessage(
      "https://thelinckl.com.my/",
    ),
    "lisettesCafe": MessageLookupByLibrary.simpleMessage(
      "Кафе и пекарня Lisette",
    ),
    "lisettesCafeHours": MessageLookupByLibrary.simpleMessage(
      "8:00 - 22:00 (ежедневно)",
    ),
    "lisettesCafeLocation": MessageLookupByLibrary.simpleMessage(
      "No. 8, Джалан Кемуджа, Бангсар, 59000 Куала-Лумпур, Вилайя Персекутуан Куала-Лумпур",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Загрузка..."),
    "loadingData": MessageLookupByLibrary.simpleMessage("Загрузка данных..."),
    "location": MessageLookupByLibrary.simpleMessage("Местоположение"),
    "locationCityCentre": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Центр города, 50050 Куала-Лумпур",
    ),
    "locationIlhamTower": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Башня Ильхам, 8, Джалан Бинджай, 50450 Куала-Лумпур",
    ),
    "locationIstanaNegara": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Джалан Истана, 50460 Куала-Лумпур",
    ),
    "locationJalanHangKasturi": MessageLookupByLibrary.simpleMessage(
      "Местоположение: No. 10, 1-3 этажи, Джалан Ханг Кастури",
    ),
    "locationJalanRaja": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Джалан Раджа, Центр города, 50050 Куала-Лумпур",
    ),
    "locationKampungAttap": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Кампунг Аттап, 50000 Куала-Лумпур",
    ),
    "locationParliamentRoad": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Ботанический сад Пердана, Джалан Парлимен, 50480 Куала-Лумпур",
    ),
    "locationSultanHishamuddin": MessageLookupByLibrary.simpleMessage(
      "Местоположение: Джалан Султан Хишамуддин, Кампунг Аттап, 50000 Куала-Лумпур",
    ),
    "lrtDescription": MessageLookupByLibrary.simpleMessage(
      "Легкорельсовый транспорт (LRT) — один из самых распространенных видов общественного железнодорожного транспорта. LRT разделен на две линии: Ампанг/Шри Петалинг и Келана Джая. Это лучший способ передвижения, если вы хотите посетить места, находящиеся вне пешей досягаемости от центра Куала-Лумпура. Справочная служба: 03-7885 2585",
    ),
    "lrtTitle": MessageLookupByLibrary.simpleMessage(
      "Легкорельсовый транспорт (LRT)",
    ),
    "manjaOldMalaya": MessageLookupByLibrary.simpleMessage("Manja Old Malaya"),
    "manjaOldMalayaHours": MessageLookupByLibrary.simpleMessage(
      "12:00 - 0:00 (ежедневно)",
    ),
    "manjaOldMalayaLocation": MessageLookupByLibrary.simpleMessage(
      "6, Лорунг Раджа Чулан, Куала-Лумпур, 50250 Куала-Лумпур",
    ),
    "manjakaki": MessageLookupByLibrary.simpleMessage("Манжуаки"),
    "manjakakiHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (ежедневно)",
    ),
    "manjakakiLocation": MessageLookupByLibrary.simpleMessage(
      "Mid Valley Megamall, Lot No.2, LG, 59, Lingkaran Syed Putra, Mid Valley City, 59200 Куала-Лумпур",
    ),
    "manjakakiWebsite": MessageLookupByLibrary.simpleMessage(""),
    "mantananiIsland": MessageLookupByLibrary.simpleMessage("Остров Мантанани"),
    "mantananiIslandContent": MessageLookupByLibrary.simpleMessage(
      "Рядом с Кота-Белудом в Сабахе остров Мантанани предлагает одни из лучших мест для дайвинга на Борнео. Любители снорклинга и дайвинга приезжают, чтобы поплавать с морскими коньками и скатами на однодневных экскурсиях из столицы. Сертифицированные дайверы могут исследовать более 20 мест для погружений, включая три затонувших корабля. После нескольких часов на Южно-Китайском море отдохните и насладитесь знаменитым закатом Борнео на нетронутых белоснежных пляжах.",
    ),
    "marinisOn57": MessageLookupByLibrary.simpleMessage("Marinis On 57"),
    "marinisOn57Location": MessageLookupByLibrary.simpleMessage(
      "57 этаж, Башня 3 Петронас, Куала-Лумпур Сити Центр, 50088 Куала-Лумпур",
    ),
    "masjidAbdullahHukum": MessageLookupByLibrary.simpleMessage(
      "Мечеть Джамек Абдулла Хукум - KL Eco City",
    ),
    "masjidAbdullahHukumLocation": MessageLookupByLibrary.simpleMessage(
      "59200 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "masjidAlBukhari": MessageLookupByLibrary.simpleMessage(
      "Мечеть Аль-Бухари",
    ),
    "masjidAlBukhariLocation": MessageLookupByLibrary.simpleMessage(
      "1, Джалан Ханг Туах, Букит Бинтанг, 55200 Куала-Лумпур",
    ),
    "masjidAlFirdaus": MessageLookupByLibrary.simpleMessage(
      "Мечеть Аль-Фирдаус",
    ),
    "masjidAlFirdausLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Масджид Фирдаус, Джалан 1/42, Сегамбут Луар, 51200 Куала-Лумпур",
    ),
    "masjidAsySyakirin": MessageLookupByLibrary.simpleMessage(
      "Мечеть Аси-Шакиркин KLCC",
    ),
    "masjidAsySyakirinLocation": MessageLookupByLibrary.simpleMessage(
      "Lot 41, Секция 58, Джалан Пинанг, 50450 Куала-Лумпур",
    ),
    "masjidJamek": MessageLookupByLibrary.simpleMessage("Мечеть Джамек"),
    "masjidJamekHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 12:30; 14:30 - 16:00 (сб-чт) / Закрыто по пятницам",
    ),
    "masjidJamekLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Тун Перек, Центр города, 50050 Куала-Лумпур",
    ),
    "masjidJamiulEhsan": MessageLookupByLibrary.simpleMessage(
      "Мечеть Джамиул Эхсан",
    ),
    "masjidJamiulEhsanLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Паханг, Таман Сетапак Индах Джая, 53000 Куала-Лумпур",
    ),
    "masjidNegara": MessageLookupByLibrary.simpleMessage("Мечеть Негара"),
    "masjidNegaraHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 23:00 (сб-чт) / 14:45 - 18:00 (пт)",
    ),
    "masjidNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Пердана, Тасик Пердана, 50480 Куала-Лумпур",
    ),
    "maxwellHill": MessageLookupByLibrary.simpleMessage("Максвелл Хилл, Перак"),
    "maxwellHillContent": MessageLookupByLibrary.simpleMessage(
      "Кэмерон Хайлендс — самый известный горный курорт Малайзии с мягким климатом: дневные температуры около 25°C, а ночные — около 18°C. Эти возвышенности делятся на три посёлка: Тана Рата, Бринчанг и Ринглет. В колониальный период британцы выращивали чай на плодородных склонах, и это традиция, которую продолжают местные жители. С тех пор Кэмерон Хайлендс стал крупнейшим экспортёром чая в Малайзии. Помимо чая, здесь также идеально подходят условия для выращивания деревьев, фруктов и овощей континентального климата.",
    ),
    "medicalTourism": MessageLookupByLibrary.simpleMessage(
      "Медицинский туризм",
    ),
    "merchantsLane": MessageLookupByLibrary.simpleMessage("Merchants Lane"),
    "merchantsLaneHours": MessageLookupByLibrary.simpleMessage(
      "8:00 - 22:00 (ежедневно)",
    ),
    "merchantsLaneLocation": MessageLookupByLibrary.simpleMessage(
      "150, Джалан Петалинг, Центр города, 50000 Куала-Лумпур, Вилайя Персекутуан Куала-Лумпур",
    ),
    "mercureKL": MessageLookupByLibrary.simpleMessage(
      "Mercure Куала-Лумпур Гленмари",
    ),
    "mercureKLContact": MessageLookupByLibrary.simpleMessage("+603-5030 2888"),
    "mercureKLLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Kontraktor U1/14, Секция U1, 40150 Шах Алам, Селангор",
    ),
    "miles_hotel": MessageLookupByLibrary.simpleMessage("1000 Майлс Отель"),
    "mossyForest": MessageLookupByLibrary.simpleMessage(
      "Мшистый лес, Камерон Хайлендс",
    ),
    "mossyForestContent": MessageLookupByLibrary.simpleMessage(
      "Мшистый лес — это природная экосистема, которая растет только на больших высотах в Камерон Хайлендс и других горных хребтах Малайзии. Низкие облака, перемещаемые ветром, окутывают деревья постоянным туманом и влагой, создавая идеальные условия для мхов, папоротников, лишайников и орхидей. Этот влажный тропический вечнозеленый лес также является убежищем для разнообразных горных видов, включая бабочек, грызунов, лягушек, птиц и млекопитающих, которые встречаются только в этом холодном климате.",
    ),
    "mountPulai": MessageLookupByLibrary.simpleMessage("Гора Пулаи, Джохор"),
    "mountPulaiContent": MessageLookupByLibrary.simpleMessage(
      "Гора Пулаи высотой 654 метра расположена в Джохоре, на полуострове Малайзия. Благодаря близости и легкости доступа, это популярное место для походов среди сингапурцев и местных жителей. Вершина горы Пулаи закрыта для публики, так как охраняется военными и имеет две телекоммуникационные башни. Гора Пулаи — это умеренно загруженный маршрут длиной 14,3 километра недалеко от Кулая, Джохор, с водопадом и средней сложностью. Этот маршрут также используется для кемпинга, катания на велосипедах, бега и прогулок на природе.",
    ),
    "mrtDescription": MessageLookupByLibrary.simpleMessage(
      "Масс-Рапид Транспорт (MRT) разделен на две линии; первая — линия Сунгай Булох-Каянг протяженностью 51 км с 31 станцией на маршруте. Все станции начинают работу в 6:00 ежедневно. Время закрытия варьируется в зависимости от станции. Стоимость одной поездки начинается от RM1.20. Справочная служба: 1800-82-6868",
    ),
    "mrtTitle": MessageLookupByLibrary.simpleMessage(
      "Масс-Рапид Транспорт (MRT)",
    ),
    "museumOfAsianArts": MessageLookupByLibrary.simpleMessage(
      "Музей азиатского искусства",
    ),
    "museumOfAsianArtsHours": MessageLookupByLibrary.simpleMessage(
      "8:30 - 17:00 (пн-чт), 8:30 - 17:00 (пт)",
    ),
    "museumOfAsianArtsLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Илму, 50603 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "museums": MessageLookupByLibrary.simpleMessage("Музеи"),
    "muslim": MessageLookupByLibrary.simpleMessage("Мусульманские"),
    "mustVisit": MessageLookupByLibrary.simpleMessage("Обязательно посетить"),
    "nasiLemakDescription": MessageLookupByLibrary.simpleMessage(
      "Наси Лемак — это ароматный рис, традиционно приготовленный на кокосовом молоке и листьях пандана, подаваемый с острым самбалом, огурцами, жареными анчоусами, яйцом и жареными арахисами. Лучше всего сочетается с горячим стаканом те тарик. В большинстве магазинов или киосков можно добавить такие ингредиенты, как курица или говяжий ренданг, жареная курица, самбал с креветками и многое другое.",
    ),
    "nationalArtGallery": MessageLookupByLibrary.simpleMessage(
      "Национальная галерея искусств",
    ),
    "nationalArtGalleryHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 16:00 (вт-вс), Закрыто по понедельникам",
    ),
    "nationalArtGalleryLocation": MessageLookupByLibrary.simpleMessage(
      "No. 2, Джалан Темерлох, Титивангса, 53200 Куала-Лумпур",
    ),
    "nationalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "Чтобы больше узнать о малайзийской истории и культуре, а также увидеть реплики малайских домов, свадебные сцены и охотничьи экспозиции. В музее также будут представлены национальные инструменты и костюмы. Помимо постоянных экспозиций, в Центральном зале в течение года проходят временные выставки.",
    ),
    "next": MessageLookupByLibrary.simpleMessage("Следующий"),
    "nightLife": MessageLookupByLibrary.simpleMessage("Ночная жизнь"),
    "nightMarket": MessageLookupByLibrary.simpleMessage("Ночной рынок"),
    "nightOutDescription": MessageLookupByLibrary.simpleMessage(
      "Куала-Лумпур — это яркий город с потрясающей ночной жизнью. Отправляйтесь в Бангсар или Чангкат Букит Бинтанг, чтобы насладиться ночной жизнью Куала-Лумпура. Здесь множество баров с собственными коктейльными барами и диджеями, которые играют всю ночь напролет. С уникальными ресторанами, модными барами, трендовыми ночными клубами и крутыми караоке-заведениями здесь найдется что-то для каждого.",
    ),
    "noEventsFound": MessageLookupByLibrary.simpleMessage(
      "Мероприятия не найдены",
    ),
    "noEventsThisMonth": MessageLookupByLibrary.simpleMessage(
      "В этом месяце нет мероприятий",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("???????????"),
    "november": MessageLookupByLibrary.simpleMessage("Ноябрь"),
    "october": MessageLookupByLibrary.simpleMessage("Октябрь"),
    "onboardingGetStarted": MessageLookupByLibrary.simpleMessage("Начать"),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("Далее"),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("Пропустить"),
    "onboardingSlide1Body": m24,
    "onboardingSlide1Title": m25,
    "onboardingSlide2Body": MessageLookupByLibrary.simpleMessage(
      "Находите места в разделе Explore, смотрите подробности и добавляйте их в «Моя поездка» по дням, со временем и напоминаниями.",
    ),
    "onboardingSlide2Title": m26,
    "onboardingSlide3Body": m27,
    "onboardingSlide3Title": MessageLookupByLibrary.simpleMessage(
      "Читайте гид, спрашивайте Travel Buddy",
    ),
    "onboardingSlideOf": m28,
    "open24Hours": MessageLookupByLibrary.simpleMessage(
      "Открыто 24 часа (ежедневно)",
    ),
    "operatingHours": MessageLookupByLibrary.simpleMessage("Часы работы"),
    "ophthalmologist": MessageLookupByLibrary.simpleMessage("Офтальмология"),
    "others": MessageLookupByLibrary.simpleMessage("Прочие"),
    "ourArtProjects": MessageLookupByLibrary.simpleMessage(
      "OUR ArtProjects (Здание Zhongshan)",
    ),
    "ourArtProjectsHours": MessageLookupByLibrary.simpleMessage(
      "11:00 - 19:00 (вт-сб), Закрыто по вс и пн",
    ),
    "ourArtProjectsLocation": MessageLookupByLibrary.simpleMessage(
      "80А, Джалан Ротан, Кампунг Аттап, 50460 Куала-Лумпур",
    ),
    "ourCompany": MessageLookupByLibrary.simpleMessage("Наша компания"),
    "ourCompanyDescription": MessageLookupByLibrary.simpleMessage(
      "KL The Guide – это ежеквартальный путеводитель, впервые опубликованный в августе 2007 года. Мы – бесплатный путеводитель, который помогает путешественникам планировать поездки по столице Малайзии, Куала-Лумпуру. KL The Guide включает советы для путешествий, места для изучения, места для детей, отели и многое другое. С KL The Guide навигация по городу становится проще.",
    ),
    "ozmosisSpa": MessageLookupByLibrary.simpleMessage("Озмозис Спа"),
    "ozmosisSpaHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 21:00 (пн-вс)",
    ),
    "ozmosisSpaLocation": MessageLookupByLibrary.simpleMessage(
      "16-1, Jalan Telawi 2, Bangsar, 59100 Куала-Лумпур",
    ),
    "ozmosisSpaWebsite": MessageLookupByLibrary.simpleMessage(""),
    "pangkorIsland": MessageLookupByLibrary.simpleMessage("Остров Пангкор"),
    "pangkorIslandContent": MessageLookupByLibrary.simpleMessage(
      "Посетите остров Пангкор, если вы ищете место без туристов. Расположенный недалеко от побережья Перак, остров предлагает пустынные пляжи, чистую воду и густые джунгли в центре. Посетители наслаждаются возможностью загорать под пальмами в одиночестве. Также посетите голландский колониальный форт и сделайте фотографии на традиционном деревянном причале.",
    ),
    "panoramaHill": MessageLookupByLibrary.simpleMessage(
      "Холм Панорама, Сунгай Лембинг",
    ),
    "panoramaHillContent": MessageLookupByLibrary.simpleMessage(
      "Холм Панорама — это холм в Сунгай Лембинг, в 45 километрах к северо-западу от Куантана. С высотой 271 метр, на него ведет только один путь. Начните подъем с нижней ступеньки и двигайтесь вверх. Основной особенностью маршрута является лестница с перилами; лишь небольшие участки не имеют лестницы. Достигнув вершины, вы сможете увидеть панорамный вид на окружающий город. Обычно подъем на холм Панорама занимает от 30 до 45 минут.",
    ),
    "parks": MessageLookupByLibrary.simpleMessage("Парки"),
    "penangNationalPark": MessageLookupByLibrary.simpleMessage(
      "Национальный парк Пенанг, Пенанг",
    ),
    "penangNationalParkContent": MessageLookupByLibrary.simpleMessage(
      "Это самый маленький национальный парк Малайзии, площадью 23 квадратных километра, но его леса на побережье являются домом для серебристых листовых обезьян, летающих лемуров, леопардовых кошек и множества ящериц, амфибий и рептилий. Такие виды отдыха, как прогулки по джунглям и поездки на лодках к спокойным пляжам с золотым песком, могут занять весь день. В парке есть два основных маршрута для треккинга: один ведет вдоль побережья к Обезьяньему пляжу, а другой — через холмы и джунгли к более изолированным пляжам, где находится заповедник черепах.",
    ),
    "petalingStreet": MessageLookupByLibrary.simpleMessage("Петалинг Стрит"),
    "petalingStreetDescription": MessageLookupByLibrary.simpleMessage(
      "Петалинг Стрит превращается в оживленный ночной рынок, предлагая множество ночных развлечений и горячих точек.",
    ),
    "petalingStreetHours": MessageLookupByLibrary.simpleMessage(
      "Открыто 24 часа (ежедневно)",
    ),
    "petalingStreetLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Петалинг, Центр города, 50000 Куала-Лумпур, Вилайя Персекутуан Куала-Лумпур",
    ),
    "petrosainsKlcc": MessageLookupByLibrary.simpleMessage("Petrosains KLCC"),
    "petrosainsKlccHours": MessageLookupByLibrary.simpleMessage(
      "9:30 - 17:30 (вт-вс)",
    ),
    "petrosainsKlccLocation": MessageLookupByLibrary.simpleMessage(
      "4 этаж, Suria KLCC, Башни-близнецы Петронас, Куала-Лумпур Сити Центр, 50088, Куала-Лумпур",
    ),
    "phone": MessageLookupByLibrary.simpleMessage("Телефон"),
    "pickALanguage": MessageLookupByLibrary.simpleMessage("Выберите язык"),
    "placeAddToTrip": MessageLookupByLibrary.simpleMessage(
      "Добавить в «Мою поездку»",
    ),
    "placeAddedToDay": m29,
    "placeAlreadyAdded": MessageLookupByLibrary.simpleMessage("Уже добавлено"),
    "placeAlreadyInDay": m30,
    "placeBack": MessageLookupByLibrary.simpleMessage("Назад"),
    "placeChooseDay": MessageLookupByLibrary.simpleMessage(
      "В какой день добавить?",
    ),
    "placeClosed": MessageLookupByLibrary.simpleMessage("Закрыто"),
    "placeDayCount": m31,
    "placeNewDay": MessageLookupByLibrary.simpleMessage("Новый день"),
    "placeOpenInMaps": MessageLookupByLibrary.simpleMessage("Открыть в Картах"),
    "placeOpenNow": MessageLookupByLibrary.simpleMessage("Сейчас открыто"),
    "placePhotoOf": m32,
    "placeRemovedToast": MessageLookupByLibrary.simpleMessage(
      "Удалено из сохранённых",
    ),
    "placeSave": MessageLookupByLibrary.simpleMessage("Сохранить место"),
    "placeSavedToast": MessageLookupByLibrary.simpleMessage("Сохранено"),
    "placeUnsave": MessageLookupByLibrary.simpleMessage(
      "Удалить из сохранённых",
    ),
    "placeViewTrip": MessageLookupByLibrary.simpleMessage("Открыть поездку"),
    "placesOfWorship": MessageLookupByLibrary.simpleMessage("Места поклонения"),
    "placesToShop": MessageLookupByLibrary.simpleMessage("Места для шопинга"),
    "placesToStay": MessageLookupByLibrary.simpleMessage(
      "Места для проживания",
    ),
    "plasticSurgery": MessageLookupByLibrary.simpleMessage(
      "Пластическая хирургия",
    ),
    "pods_contact": MessageLookupByLibrary.simpleMessage("+603-2276 0858"),
    "pods_description": MessageLookupByLibrary.simpleMessage(""),
    "pods_hostel": MessageLookupByLibrary.simpleMessage(
      "PODs Дом и Кафе для Бэкпэкеров, Куала-Лумпур",
    ),
    "pods_location": MessageLookupByLibrary.simpleMessage(
      "G-6, 30, Jalan Thambipillay, Brickfields, 50470 Куала-Лумпур",
    ),
    "pods_website": MessageLookupByLibrary.simpleMessage(""),
    "pressBackAgainToExit": MessageLookupByLibrary.simpleMessage(
      "Нажмите еще раз, чтобы выйти",
    ),
    "previous": MessageLookupByLibrary.simpleMessage("Предыдущий"),
    "profileAccount": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "profileAgeBelow18": MessageLookupByLibrary.simpleMessage("До 18"),
    "profileAgeGroup": MessageLookupByLibrary.simpleMessage("Возраст"),
    "profileAgeRequired": MessageLookupByLibrary.simpleMessage(
      "Выберите возраст",
    ),
    "profileComingSoon": MessageLookupByLibrary.simpleMessage("Скоро"),
    "profileCompleteHint": MessageLookupByLibrary.simpleMessage(
      "Укажите возраст, страну и интересы",
    ),
    "profileCountry": MessageLookupByLibrary.simpleMessage("Страна"),
    "profileCountryRequired": MessageLookupByLibrary.simpleMessage(
      "Выберите страну",
    ),
    "profileDarkMode": MessageLookupByLibrary.simpleMessage("Тёмная тема"),
    "profileDeleteAccount": MessageLookupByLibrary.simpleMessage(
      "Удалить аккаунт",
    ),
    "profileDisplayName": MessageLookupByLibrary.simpleMessage(
      "Отображаемое имя",
    ),
    "profileDisplayNameRequired": MessageLookupByLibrary.simpleMessage(
      "Введите отображаемое имя",
    ),
    "profileEdit": MessageLookupByLibrary.simpleMessage(
      "Редактировать профиль",
    ),
    "profileInterestAttractions": MessageLookupByLibrary.simpleMessage(
      "Достопримечательности",
    ),
    "profileInterestCulture": MessageLookupByLibrary.simpleMessage("Культура"),
    "profileInterestEvents": MessageLookupByLibrary.simpleMessage("События"),
    "profileInterestFood": MessageLookupByLibrary.simpleMessage("Еда"),
    "profileInterestNature": MessageLookupByLibrary.simpleMessage("Природа"),
    "profileInterestNightlife": MessageLookupByLibrary.simpleMessage(
      "Ночная жизнь",
    ),
    "profileInterestShopping": MessageLookupByLibrary.simpleMessage("Шопинг"),
    "profileInterests": MessageLookupByLibrary.simpleMessage("Интересы"),
    "profileInterestsHint": MessageLookupByLibrary.simpleMessage(
      "Выберите сколько угодно",
    ),
    "profileLogout": MessageLookupByLibrary.simpleMessage("Выйти"),
    "profileLogoutBody": MessageLookupByLibrary.simpleMessage(
      "Сохранённые места и поездка останутся на этом устройстве.",
    ),
    "profileLogoutTitle": MessageLookupByLibrary.simpleMessage("Выйти?"),
    "profileMemberFallback": MessageLookupByLibrary.simpleMessage(
      "Участник KL Buddy",
    ),
    "profileMyTrip": MessageLookupByLibrary.simpleMessage("План поездки"),
    "profileNewsletter": MessageLookupByLibrary.simpleMessage(
      "Присылать ежемесячные новости KL",
    ),
    "profileNoCountry": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "profilePointsStamps": m33,
    "profilePrivacy": MessageLookupByLibrary.simpleMessage(
      "Настройки конфиденциальности",
    ),
    "profilePrivacyHint": MessageLookupByLibrary.simpleMessage(
      "Как реклама использует ваши данные",
    ),
    "profilePrivacyNotNeeded": MessageLookupByLibrary.simpleMessage(
      "Для вашего региона настройки не требуются.",
    ),
    "profileSaved": m34,
    "profileSavedPlaces": m35,
    "profileSearchCountry": MessageLookupByLibrary.simpleMessage(
      "Поиск страны",
    ),
    "profileSignedInWith": m36,
    "profileState": MessageLookupByLibrary.simpleMessage(
      "Штат (необязательно)",
    ),
    "profileStateNone": MessageLookupByLibrary.simpleMessage("Не указано"),
    "profileSystem": MessageLookupByLibrary.simpleMessage("Системная"),
    "profileTitle": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage("Профиль обновлён"),
    "promotionalPopups": MessageLookupByLibrary.simpleMessage(
      "????????? ??????????? ????",
    ),
    "pulauLangkawi": MessageLookupByLibrary.simpleMessage(
      "Остров Пулау Лангкави",
    ),
    "pulauLangkawiContent": MessageLookupByLibrary.simpleMessage(
      "Остров Лангкави является домом для некоторых из лучших пляжей полуострова Малайзия. Остров сочетает горы и мангровые леса с сверкающими берегами. Совершите однодневную поездку на остров Пулау Даян Бунтинг, который включен в список ЮНЕСКО, покормите орлов и посмотрите, как обезьяны плавают в поисках еды. Или возьмите полотенце и позагорайте на пляже Пантай Ченанг, прежде чем отправиться в бар на берегу. Еще одно преимущество этого острова - он безналоговый, так что не стесняйтесь предаться шопингу!",
    ),
    "pulauRedang": MessageLookupByLibrary.simpleMessage("Остров Пулау Реданг"),
    "pulauRedangContent": MessageLookupByLibrary.simpleMessage(
      "Один из крупнейших островов на восточном побережье Малайзии, Пулау Реданг славится кристально чистыми водами и белыми песчаными пляжами. Это один из девяти островов, образующих морской заповедник, предлагающий туристам возможность для снорклинга и дайвинга. Пляж покрыт мягким белым песком. Вы можете увидеть кораллы и рыб буквально в нескольких метрах от берега.",
    ),
    "pushNotification": MessageLookupByLibrary.simpleMessage(
      "Push-???????????",
    ),
    "rapidKLBusDescription": MessageLookupByLibrary.simpleMessage(
      "Автобусы RapidKL часто можно увидеть на большинстве железнодорожных станций, и они обычно используются как транзитный транспорт для пассажиров, чтобы добраться до нужных мест. Каждая поездка может стоить до RM5.00, и оплата может быть произведена с помощью точной суммы или через карту Touch n’ Go при входе и выходе. Справочная служба: 03-7885 2585",
    ),
    "rapidKLBusTitle": MessageLookupByLibrary.simpleMessage("Автобус RapidKL"),
    "readMore": MessageLookupByLibrary.simpleMessage("Читать далее"),
    "recommendations": MessageLookupByLibrary.simpleMessage("Рекомендации"),
    "restaurants": MessageLookupByLibrary.simpleMessage("Рестораны"),
    "ritz_carlton": MessageLookupByLibrary.simpleMessage("Ритц-Карлтон"),
    "ritz_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ritz_description": MessageLookupByLibrary.simpleMessage(""),
    "ritz_location": MessageLookupByLibrary.simpleMessage(
      "168, Jalan Imbi, Bukit Bintang, 55100 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "ritz_website": MessageLookupByLibrary.simpleMessage(""),
    "royalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "Королевский музей предлагает заглянуть в жизнь королевской семьи, располагаясь в бывшем Национальном дворце...",
    ),
    "royale_chulan": MessageLookupByLibrary.simpleMessage(
      "Рояль Чулан, Куала-Лумпур",
    ),
    "sampleLocalFlavour": MessageLookupByLibrary.simpleMessage(
      "Попробуйте местный вкус с Наси Лемак",
    ),
    "sanctuaryMall": MessageLookupByLibrary.simpleMessage(
      "Торговый центр Sanctuary",
    ),
    "sanctuaryMallHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (ежедневно)",
    ),
    "sanctuaryMallLocation": MessageLookupByLibrary.simpleMessage(
      "Persiaran Eco Sanctuary, 8/3, Eco Santuari, 42500, Селангор",
    ),
    "sanctuaryMallWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.facebook.com/SanctuaryMall",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "sevenWellsContent": MessageLookupByLibrary.simpleMessage(
      "Водопад Семи Колодцев, также известный как Джалан Телага Туджух, расположен примерно в 20 минутах ходьбы от знаменитого моста Лангкави Скай и является одной из самых впечатляющих природных достопримечательностей острова. Водопад ниспадает с горы Мат Чинчанг, второй по высоте вершины Лангкави, и пользуется популярностью среди туристов и местных жителей. Полная вертикальная высота водопада составляет 91 метр, но с нижнего уровня видна только небольшая часть. Согласно легенде, этот водопад является домом для фей, а вода обладает успокаивающими свойствами. Водопад выглядит волшебно, окруженный природой с богатой флорой и фауной.",
    ),
    "sevenWellsWaterfall": MessageLookupByLibrary.simpleMessage(
      "Водопад Семи Колодцев, Кедах",
    ),
    "shopLikeLocals": MessageLookupByLibrary.simpleMessage(
      "Покупки как у местных",
    ),
    "shopUntilDrop": MessageLookupByLibrary.simpleMessage(
      "Шопинг до упаду на Пелинг-стрит",
    ),
    "showAdsAndVoucher": MessageLookupByLibrary.simpleMessage(
      "?????????? ????????? ?????????? ? ??????? ??? ???????",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Показать меньше"),
    "sightseeing": MessageLookupByLibrary.simpleMessage("Экскурсии"),
    "sinSzeSiYaTemple": MessageLookupByLibrary.simpleMessage(
      "Храм Син Сзе Си Я",
    ),
    "sinSzeSiYaTempleHours": MessageLookupByLibrary.simpleMessage(
      "7:00 - 17:00 (ежедневно)",
    ),
    "sinSzeSiYaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "113А, Джалан Тун Х С Ли, Центр города, 50050 Куала-Лумпур",
    ),
    "sipadanIsland": MessageLookupByLibrary.simpleMessage("Остров Сипадан"),
    "sipadanIslandContent": MessageLookupByLibrary.simpleMessage(
      "Небольшой остров рядом с Семпорной в Сабахе считается одним из лучших мест для дайвинга в мире. На острове нет ни жилья, ни большого количества удобств. Рекомендуется взять тур во время вашей поездки. Перелет из Кота-Кинабалу в Семпорну и часовая поездка на лодке к черепахам и стаям барракуд того стоят. С момента получения охраняемого статуса в 2002 году, меньшее количество туристов может получить разрешение на посещение известнякового пика.",
    ),
    "somaPlasticSurgery": MessageLookupByLibrary.simpleMessage(
      "Пластическая хирургия Soma",
    ),
    "somaPlasticSurgeryHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 17:00 (пн-пт), 9:00 - 13:00 (сб), Закрыто в воскресенье",
    ),
    "somaPlasticSurgeryLocation": MessageLookupByLibrary.simpleMessage(
      "45B, Второй этаж, Jalan SS15/5a, SS15, 47500 Субанг Джая, Селангор",
    ),
    "somaPlasticSurgeryPhone": MessageLookupByLibrary.simpleMessage(
      "+603-5887 44229",
    ),
    "songketRestaurant": MessageLookupByLibrary.simpleMessage(
      "Ресторан Songket",
    ),
    "songketRestaurantHours": MessageLookupByLibrary.simpleMessage(
      "12:00 - 22:00 (ежедневно)",
    ),
    "songketRestaurantLocation": MessageLookupByLibrary.simpleMessage(
      "31G, Plaza Crystavilla, 1, Джалан 22а/70а, Деса Сри Хартамас, 50480 Куала-Лумпур",
    ),
    "spaTime": MessageLookupByLibrary.simpleMessage("Время для спа"),
    "spendNightOut": MessageLookupByLibrary.simpleMessage(
      "Проведите ночь вне дома",
    ),
    "splashBegin": m37,
    "splashTagline": m38,
    "sriKandaswamyTemple": MessageLookupByLibrary.simpleMessage(
      "Храм Шри Кандасвами",
    ),
    "sriKandaswamyTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Брикфилдс, 50470 Куала-Лумпур",
    ),
    "sriMahamariammanTemple": MessageLookupByLibrary.simpleMessage(
      "Храм Шри Махамариамман",
    ),
    "sriMahamariammanTempleHours": MessageLookupByLibrary.simpleMessage(
      "6:00 - 20:30 (вс-чт) / 6:00 - 21:30 (пт) / 6:00 - 21:00 (вс)",
    ),
    "sriMahamariammanTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Тун Х С Ли, Центр города, 50000 Куала-Лумпур",
    ),
    "stMarysAnglicanCathedral": MessageLookupByLibrary.simpleMessage(
      "Англиканский собор Святой Марии",
    ),
    "stMarysAnglicanCathedralLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Раджа, Центр города, 50050 Куала-Лумпур",
    ),
    "streetFood": MessageLookupByLibrary.simpleMessage("Уличная еда"),
    "sultanAbdulSamadDescription": MessageLookupByLibrary.simpleMessage(
      "Здание султана Абдул Самада, построенное в 1897 году, объединяет готическую, западную и мавританскую архитектуру...",
    ),
    "sungaiLembing": MessageLookupByLibrary.simpleMessage(
      "Сунгай Лембинг, Паханг",
    ),
    "sungaiLembingContent": MessageLookupByLibrary.simpleMessage(
      "Малайзия богата тропическими лесами, в которых есть потрясающие водопады. Водопад Радуга находится в 45 километрах к северо-западу от Куантана, полуостров Малайзия, в городе Сунгай Лембинг. Каждое утро, между 9 и 10 часами, солнце освещает воду у подножия водопада, создавая удивительную радугу. Люди со всего мира приезжают сюда на полтора часа, чтобы увидеть красоту природы. Водопад Радуга — это большой водопад, скрытый в лесах Сунгай Лембинг, к нему можно добраться на внедорожнике и пешком.",
    ),
    "sungaiPisangContent": MessageLookupByLibrary.simpleMessage(
      "Водопад Писанг — это маршрут длиной 3,1 километра рядом с водопадом в Гомбаке, Селангор, Малайзия. Он подходит для туристов любого уровня подготовки. Тропа открыта круглый год и часто используется для кемпинга, катания на велосипедах и наблюдения за птицами. Ближе к вершине водопада есть отличные места для пикников и кемпинга. Это легкий поход, который требует перехода через водопад, так что приготовьтесь к мокрой обуви.",
    ),
    "sungaiPisangWaterfall": MessageLookupByLibrary.simpleMessage(
      "Водопад Сунгай Писанг, Бату Кейвз",
    ),
    "tamanConnaught": MessageLookupByLibrary.simpleMessage(
      "Ночной рынок Таман Коннаут",
    ),
    "tamanConnaughtHours": MessageLookupByLibrary.simpleMessage(
      "18:00 - 1:00 (ср)",
    ),
    "tamanConnaughtLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Джалан Чердас, Таман Коннаут, 56000 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "tamanEkoRimba": MessageLookupByLibrary.simpleMessage(
      "Таман Эко Римба, Куала-Лумпур",
    ),
    "tamanEkoRimbaLocation": MessageLookupByLibrary.simpleMessage(
      "Куала-Лумпур, 50250 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "textilesMuseum": MessageLookupByLibrary.simpleMessage(
      "Национальный музей текстиля",
    ),
    "textilesMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9:00 - 18:00 (ежедневно)",
    ),
    "textilesMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "26, Джалан Султан Хишамуддин, Центр города, 50000 Куала-Лумпур",
    ),
    "theanHouTemple": MessageLookupByLibrary.simpleMessage("Храм Тиан Хоу"),
    "theanHouTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:00 - 14:00 / 16:00 - 22:00 (ежедневно)",
    ),
    "theanHouTempleLocation": MessageLookupByLibrary.simpleMessage(
      "65, Персиаран Эндах, Таман Персиаран Деса, 50460 Куала-Лумпур",
    ),
    "timeZoneDescription": MessageLookupByLibrary.simpleMessage(
      "Стандартное малайзийское время опережает время по Гринвичу на 8 часов (GMT +8).",
    ),
    "timeZoneTitle": MessageLookupByLibrary.simpleMessage("Часовой пояс"),
    "topPlacesToStay": MessageLookupByLibrary.simpleMessage(
      "Лучшие места для проживания",
    ),
    "travelTips": MessageLookupByLibrary.simpleMessage(
      "Советы путешественникам",
    ),
    "tripAddCost": MessageLookupByLibrary.simpleMessage("Добавить расход"),
    "tripAddDay": MessageLookupByLibrary.simpleMessage("Добавить день"),
    "tripChangeReminder": MessageLookupByLibrary.simpleMessage(
      "Изменить напоминание",
    ),
    "tripChooseDay": MessageLookupByLibrary.simpleMessage("На какой день?"),
    "tripCostInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите сумму, например 25 или 25.50",
    ),
    "tripCostTitle": MessageLookupByLibrary.simpleMessage(
      "Примерная стоимость",
    ),
    "tripCostTooLarge": MessageLookupByLibrary.simpleMessage(
      "Слишком большая сумма",
    ),
    "tripDayEmpty": MessageLookupByLibrary.simpleMessage(
      "На этот день пока ничего не запланировано.",
    ),
    "tripDayTotal": m39,
    "tripEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Откройте любое место и нажмите «Добавить в поездку», чтобы планировать дни здесь.",
    ),
    "tripEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "В поездке пока пусто",
    ),
    "tripExplorePlaces": MessageLookupByLibrary.simpleMessage("Смотреть места"),
    "tripMore": MessageLookupByLibrary.simpleMessage("Ещё"),
    "tripMoveToDay": MessageLookupByLibrary.simpleMessage(
      "Перенести на другой день",
    ),
    "tripMovedTo": m40,
    "tripReminderBody": m41,
    "tripReminderChannel": MessageLookupByLibrary.simpleMessage(
      "Напоминания о поездке",
    ),
    "tripReminderDenied": MessageLookupByLibrary.simpleMessage(
      "Уведомления KL The Guide отключены",
    ),
    "tripReminderOn": m42,
    "tripReminderPast": MessageLookupByLibrary.simpleMessage(
      "Выберите время в будущем",
    ),
    "tripReminderRemoved": MessageLookupByLibrary.simpleMessage(
      "Напоминание удалено",
    ),
    "tripReminderSet": m43,
    "tripRemoveDay": m44,
    "tripRemoveDayBody": m45,
    "tripRemoveItem": MessageLookupByLibrary.simpleMessage("Убрать из поездки"),
    "tripRemoveReminder": MessageLookupByLibrary.simpleMessage(
      "Удалить напоминание",
    ),
    "tripRemoved": m46,
    "tripReorder": MessageLookupByLibrary.simpleMessage(
      "Перетащите, чтобы изменить порядок",
    ),
    "tripSetReminder": MessageLookupByLibrary.simpleMessage("Напоминание"),
    "tripShare": MessageLookupByLibrary.simpleMessage("Поделиться поездкой"),
    "tripShareHeading": MessageLookupByLibrary.simpleMessage(
      "Моя поездка — KL The Guide",
    ),
    "tripTitle": MessageLookupByLibrary.simpleMessage("Моя поездка в KL"),
    "tripTotal": m47,
    "tuguNegaraDescription": MessageLookupByLibrary.simpleMessage(
      "Национальный монумент увековечивает память о малайзийских солдатах, погибших во время борьбы за независимость...",
    ),
    "tunkuAbdulRahmanMemorial": MessageLookupByLibrary.simpleMessage(
      "Мемориал Тунку Абдул Рахмана",
    ),
    "tunkuAbdulRahmanMemorialHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 17:30 (вт-вс), Закрыто по пятницам (12:00 - 15:00)",
    ),
    "tunkuAbdulRahmanMemorialLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Дато Онн, 50480 Куала-Лумпур",
    ),
    "uluChepor": MessageLookupByLibrary.simpleMessage("Улу Чепор, Перак"),
    "uluCheporContent": MessageLookupByLibrary.simpleMessage(
      "Лата Улу Чепор находится всего в 10 километрах от города Ипох и окружена зелеными холмами тропических лесов. Парк доступен по маршруту A1 к Чемору, недалеко от платной дороги Ипох Утара. Это место идеально подходит для отдыха на свежем воздухе и проведения пикников в выходные дни. Для гостей, желающих остаться подольше или принять участие в образовательных и развлекательных мероприятиях, здесь есть кемпинг, многоцелевой зал, молельная комната и туалет. Парк хорошо ухожен и обозначен на главной дороге.",
    ),
    "upcomingEvents": MessageLookupByLibrary.simpleMessage(
      "Предстоящие мероприятия",
    ),
    "updateAvailable": MessageLookupByLibrary.simpleMessage(
      "Доступна новая версия приложения. Пожалуйста, обновите, чтобы воспользоваться новыми функциями.",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("Обновить позже"),
    "updateNow": MessageLookupByLibrary.simpleMessage("Обновить сейчас"),
    "updateRequired": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление",
    ),
    "urbanMuseum": MessageLookupByLibrary.simpleMessage("Городской музей"),
    "urbanMuseumHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 20:30 (вт-вс), Закрыто по понедельникам",
    ),
    "urbanMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "3, Джалан Бедара, Букит Бинтанг, 50200 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "urbanRetreatSpaKL": MessageLookupByLibrary.simpleMessage(
      "Спа Urban Retreat KL",
    ),
    "urbanRetreatSpaKLHours": MessageLookupByLibrary.simpleMessage(
      "11:00 - 22:00 (ежедневно)",
    ),
    "urbanRetreatSpaKLLocation": MessageLookupByLibrary.simpleMessage(
      "No 1, Lot 15, 2-й этаж, 1 Mont Kiara, Jalan Mont Kiara, Федеральная территория Куала-Лумпур",
    ),
    "urbanRetreatSpaKLWebsite": MessageLookupByLibrary.simpleMessage(""),
    "victoriaFountainDescription": MessageLookupByLibrary.simpleMessage(
      "Фонтан королевы Виктории, завершённый в 1904 году, имеет два яруса и гаргулий на основании...",
    ),
    "viewDetails": MessageLookupByLibrary.simpleMessage("Посмотреть детали"),
    "visaAndPassportDescription": MessageLookupByLibrary.simpleMessage(
      "Паспорт должен быть действителен не менее 6 месяцев на момент въезда. Требования к визам могут меняться, поэтому лучше заранее проверить информацию в посольстве Малайзии или на сайте Иммиграционной службы.",
    ),
    "visaAndPassportTitle": MessageLookupByLibrary.simpleMessage(
      "Виза и паспорт",
    ),
    "vistaEyeSpecialist": MessageLookupByLibrary.simpleMessage(
      "Vista Eye Specialist",
    ),
    "vistaEyeSpecialistHours": MessageLookupByLibrary.simpleMessage(
      "10:00 - 22:00 (пн-вс)",
    ),
    "vistaEyeSpecialistLocation": MessageLookupByLibrary.simpleMessage(
      "Lot G217, Ground Floor, Mid Valley Megamall, 59200 Куала-Лумпур",
    ),
    "vistaEyeSpecialistPhone": MessageLookupByLibrary.simpleMessage(
      "+603-22423937",
    ),
    "vouchers": MessageLookupByLibrary.simpleMessage("Ваучеры"),
    "walkThroughForest": MessageLookupByLibrary.simpleMessage(
      "Прогуляйтесь в лесу посреди города",
    ),
    "waterfall": MessageLookupByLibrary.simpleMessage("Водопад"),
    "weatherDescription": MessageLookupByLibrary.simpleMessage(
      "Климат в Куала-Лумпуре довольно влажный на протяжении всего года. Любой путешественник в KL должен быть готов к дождям в любое время года. Тем не менее, лучшее время для посещения KL — с мая по июль или с декабря по февраль. Погода может быть довольно жаркой в период с марта по апрель. Из-за лесных пожаров в Суматре, которые обычно случаются с июня по август, в это время пыль может образовывать смог над KL, что делает это не самым лучшим временем для посещения города.",
    ),
    "weatherTitle": MessageLookupByLibrary.simpleMessage("Погода"),
    "website": MessageLookupByLibrary.simpleMessage("Веб-сайт"),
    "wesleyMethodistChurch": MessageLookupByLibrary.simpleMessage(
      "Методистская церковь Уэсли в Куала-Лумпуре",
    ),
    "wesleyMethodistChurchHours": MessageLookupByLibrary.simpleMessage(
      "8:30 - 16:30 (пн-пт) / 8:30 - 12:30 (сб) / 8:00 - 10:30 (вс)",
    ),
    "wesleyMethodistChurchLocation": MessageLookupByLibrary.simpleMessage(
      "2, Джалан Уэсли, Центр города, 50150 Куала-Лумпур",
    ),
    "whatToDo": MessageLookupByLibrary.simpleMessage("Что делать"),
    "whatToEat": MessageLookupByLibrary.simpleMessage("Что поесть"),
    "whatsapp": MessageLookupByLibrary.simpleMessage("WhatsApp"),
    "whitewaterRafting": MessageLookupByLibrary.simpleMessage(
      "Рафтинг на Белой Воде в Куала Кубу Бахру",
    ),
    "whitewaterRaftingContent": MessageLookupByLibrary.simpleMessage(
      "Рафтинг на белой воде проходит вдоль реки Хулу Селангор. Рафтинг на белой воде дарит незабываемые эмоции с захватывающим дрейфом в конце маршрута и прекрасным видом на природу вдоль берегов реки.",
    ),
    "wildflowersKL": MessageLookupByLibrary.simpleMessage("Wildflowers KL"),
    "wildflowersKLHours": MessageLookupByLibrary.simpleMessage(
      "12:00 - 0:00 (пт-сб), 12:00 - 22:00 (вс), 17:00 - 22:00 (вт-ср), Понедельник (закрыто)",
    ),
    "wildflowersKLLocation": MessageLookupByLibrary.simpleMessage(
      "Джалан Петалинг, 50000 Куала-Лумпур",
    ),
    "workingHours": MessageLookupByLibrary.simpleMessage("Понедельник-пятница"),
    "ymca_contact": MessageLookupByLibrary.simpleMessage("+603-2274 1439"),
    "ymca_description": MessageLookupByLibrary.simpleMessage(""),
    "ymca_hostel": MessageLookupByLibrary.simpleMessage(
      "Хостел YMCA в Куала-Лумпуре",
    ),
    "ymca_location": MessageLookupByLibrary.simpleMessage(
      "95, Jalan Padang Belia, Brickfields, 50470 Куала-Лумпур, Федеральная территория Куала-Лумпур",
    ),
    "ymca_website": MessageLookupByLibrary.simpleMessage(""),
    "zetaBar": MessageLookupByLibrary.simpleMessage("Zeta Bar"),
    "zetaBarLocation": MessageLookupByLibrary.simpleMessage(
      "5 этаж, 3, Джалан Сентрал, Куала-Лумпур Сентрал, 50470 Куала-Лумпур",
    ),
  };
}
