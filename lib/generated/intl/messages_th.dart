// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a th locale. All the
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
  String get localeName => 'th';

  static String m0(version, buildNumber) =>
      "เวอร์ชันแอป: ${version}+${buildNumber}";

  static String m1(city) => "ข่าวสาร ${city} รายเดือน";

  static String m2(city) => "ทดสอบความรู้เกี่ยวกับ ${city} ทุกวัน";

  static String m3(city) => "ควิซ ${city} รายวัน";

  static String m4(city) =>
      "เช็กอินที่แลนด์มาร์กใน ${city} เพื่อสะสมในพาสปอร์ตของคุณ";

  static String m5(company, terms, privacy) =>
      "เมื่อดำเนินการต่อ แสดงว่าคุณยอมรับ${terms}และ${privacy}ของ ${company}";

  static String m6(time) => "ส่งอีกครั้งใน ${time}";

  static String m7(time) => "ส่งอีกครั้งใน ${time}";

  static String m8(email) =>
      "หากมีบัญชีสำหรับ ${email} เราได้ส่งลิงก์รีเซ็ตแล้ว โปรดตรวจสอบกล่องจดหมายและโฟลเดอร์สแปม";

  static String m9(city) => "ฟรีสำหรับทุกคนที่มาเยือน ${city}";

  static String m10(appName) => "ลงชื่อเข้าใช้ ${appName}";

  static String m11(city) => "พาสปอร์ต ${city}";

  static String m12(email) =>
      "เราส่งลิงก์ไปที่ ${email} แล้ว แตะลิงก์เพื่อยืนยันบัญชีของคุณ";

  static String m13(city) => "บัญชีของคุณพร้อมแล้ว เริ่มสำรวจ ${city} ได้เลย";

  static String m14(greeting, name) => "${greeting} ${name}!";

  static String m15(greeting) => "${greeting}!";

  static String m16(newsletter) => "หยุดรับ ${newsletter} ด้วย";

  static String m22(greeting, name) => "${greeting} ${name}";

  static String m23(feature) => "ลงชื่อเข้าใช้ฟรีเพื่อปลดล็อก ${feature}";

  static String m24(city) =>
      "ตรอกเก่าแก่ ของกินยามดึกที่ Jalan Alor สปาในเมือง และอีเวนต์สุดสัปดาห์ทั่ว${city}";

  static String m25(city) => "ค้นพบ${city}แบบคนท้องถิ่น";

  static String m26(city) => "วางแผนวันของคุณใน${city}";

  static String m27(appName) =>
      "อ่านอีบุ๊ก ${appName} ในแอป และถาม Travel Buddy ผู้ช่วย AI ของเรา เพื่อรับเคล็ดลับการเดินทางอย่างรวดเร็ว";

  static String m28(index, total) => "สไลด์ ${index} จาก ${total}";

  static String m29(day) => "เพิ่มใน ${day} แล้ว";

  static String m30(day) => "มีอยู่ใน ${day} แล้ว";

  static String m31(count) =>
      "${Intl.plural(count, zero: 'ยังไม่มีสถานที่', one: '1 สถานที่', other: '${count} สถานที่')}";

  static String m32(current, total) => "รูปที่ ${current} จาก ${total}";

  static String m33(points, stamps) => "${points} คะแนน · ${stamps} แสตมป์";

  static String m34(count) => "ที่บันทึกไว้ (${count})";

  static String m35(count) => "สถานที่ที่บันทึก (${count})";

  static String m36(method) =>
      "${Intl.select(method, {'google': 'ลงชื่อเข้าใช้ด้วย Google', 'apple': 'ลงชื่อเข้าใช้ด้วย Apple', 'other': 'ลงชื่อเข้าใช้ด้วยอีเมล'})}";

  static String m37(city) => "เริ่มต้นการเดินทางใน${city}";

  static String m38(city) => "เพื่อนคู่ใจใน${city}";

  static String m39(day) => "ยอดรวมโดยประมาณของ ${day}";

  static String m40(day) => "ย้ายไป ${day} แล้ว";

  static String m41(day) => "ในแผนทริปของคุณ: ${day}";

  static String m42(time) => "แจ้งเตือน ${time}";

  static String m43(time) => "ตั้งแจ้งเตือนไว้ที่ ${time}";

  static String m44(day) => "ลบ ${day}";

  static String m45(count) =>
      "${Intl.plural(count, zero: 'วันนี้ไม่มีสถานที่', other: 'จะลบ ${count} สถานที่ออกจากทริปของคุณ')}";

  static String m46(title) => "ลบ ${title} แล้ว";

  static String m47(amount) => "รวมทั้งทริป ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "Contest": MessageLookupByLibrary.simpleMessage("การแข่งขัน"),
    "EventScreen": MessageLookupByLibrary.simpleMessage("กิจกรรม"),
    "aboutUs": MessageLookupByLibrary.simpleMessage("เกี่ยวกับเรา"),
    "accentColor": MessageLookupByLibrary.simpleMessage("??????"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("ยกเลิก"),
    "actionClear": MessageLookupByLibrary.simpleMessage("ล้าง"),
    "actionRemove": MessageLookupByLibrary.simpleMessage("ลบ"),
    "actionSave": MessageLookupByLibrary.simpleMessage("บันทึก"),
    "actionSettings": MessageLookupByLibrary.simpleMessage("การตั้งค่า"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("เลิกทำ"),
    "address": MessageLookupByLibrary.simpleMessage("ที่อยู่"),
    "aeonFantasy": MessageLookupByLibrary.simpleMessage("เอออน แฟนตาซี"),
    "aeonFantasyHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (อาทิตย์-พฤหัสบดี), 10:00 น. - 23:00 น. (ศุกร์-เสาร์)",
    ),
    "aeonFantasyLocation": MessageLookupByLibrary.simpleMessage(
      "F41, ชั้น 1, ห้างสรรพสินค้าเอออน อัลฟาแองเกิล, Jalan R1, Seksyen 1, Bandar Baru Wangsa Maju, 53300 กัวลาลัมเปอร์",
    ),
    "ampang": MessageLookupByLibrary.simpleMessage("อัมปัง"),
    "ampangDescription": MessageLookupByLibrary.simpleMessage(
      "อัมปังมีชีวิตกลางคืนที่หลากหลาย มีบาร์บนดาดฟ้า และคลับที่เปิดดึก...",
    ),
    "ansa_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ansa_description": MessageLookupByLibrary.simpleMessage(""),
    "ansa_hotel": MessageLookupByLibrary.simpleMessage(
      "โรงแรมแอนซา, กัวลาลัมเปอร์",
    ),
    "ansa_location": MessageLookupByLibrary.simpleMessage(
      "101, Jalan Bukit Bintang, Bukit Bintang, 55100 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "ansa_website": MessageLookupByLibrary.simpleMessage(""),
    "appTitle": MessageLookupByLibrary.simpleMessage("คู่มือกรุงเทพ"),
    "appVersion": m0,
    "appearance": MessageLookupByLibrary.simpleMessage("??????????????"),
    "aseanSculptureGarden": MessageLookupByLibrary.simpleMessage(
      "สวนประติมากรรมอาเซียน",
    ),
    "aseanSculptureGardenLocation": MessageLookupByLibrary.simpleMessage(
      "สวนประติมากรรมอาเซียน, Persiaran Sultan Salahuddin, สวนตาซิกเปอรดานา, 50480 กัวลาลัมเปอร์",
    ),
    "authBack": MessageLookupByLibrary.simpleMessage("ย้อนกลับ"),
    "authBackToSignIn": MessageLookupByLibrary.simpleMessage(
      "กลับไปลงชื่อเข้าใช้",
    ),
    "authBenefitNewsBody": MessageLookupByLibrary.simpleMessage(
      "สถานที่และอีเวนต์ใหม่ทางอีเมล เฉพาะเมื่อคุณเลือกรับ",
    ),
    "authBenefitNewsTitle": m1,
    "authBenefitQuizBody": m2,
    "authBenefitQuizTitle": m3,
    "authBenefitStampsBody": m4,
    "authBenefitStampsTitle": MessageLookupByLibrary.simpleMessage(
      "สะสมแสตมป์แลนด์มาร์ก",
    ),
    "authCheckInbox": MessageLookupByLibrary.simpleMessage(
      "ตรวจสอบกล่องจดหมายของคุณ",
    ),
    "authChecking": MessageLookupByLibrary.simpleMessage("กำลังตรวจสอบ…"),
    "authComingForMembers": MessageLookupByLibrary.simpleMessage(
      "เร็ว ๆ นี้สำหรับสมาชิก",
    ),
    "authContinueWithEmail": MessageLookupByLibrary.simpleMessage(
      "ดำเนินการต่อด้วยอีเมล",
    ),
    "authCreateAccount": MessageLookupByLibrary.simpleMessage("สร้างบัญชี"),
    "authCreatePasswordHint": MessageLookupByLibrary.simpleMessage(
      "สร้างรหัสผ่าน",
    ),
    "authCreateSubtitle": MessageLookupByLibrary.simpleMessage(
      "บันทึกโปรไฟล์ของคุณ และพร้อมรับแสตมป์พาสปอร์ตและควิซรายวันเมื่อเปิดตัว",
    ),
    "authCreateTitle": MessageLookupByLibrary.simpleMessage(
      "สร้างบัญชีฟรีของคุณ",
    ),
    "authCreatingAccount": MessageLookupByLibrary.simpleMessage(
      "กำลังสร้างบัญชี…",
    ),
    "authDismiss": MessageLookupByLibrary.simpleMessage("ปิด"),
    "authEmail": MessageLookupByLibrary.simpleMessage("อีเมล"),
    "authEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "ป้อนอีเมลที่ถูกต้อง",
    ),
    "authEmailTaken": MessageLookupByLibrary.simpleMessage(
      "อีเมลนี้ลงทะเบียนแล้ว",
    ),
    "authEmailVerified": MessageLookupByLibrary.simpleMessage(
      "ยืนยันอีเมลแล้ว ✓",
    ),
    "authExploreAsGuest": MessageLookupByLibrary.simpleMessage(
      "สำรวจในฐานะผู้เยี่ยมชม",
    ),
    "authForgotPassword": MessageLookupByLibrary.simpleMessage("ลืมรหัสผ่าน?"),
    "authFreeMembership": MessageLookupByLibrary.simpleMessage("สมาชิกฟรี"),
    "authFullName": MessageLookupByLibrary.simpleMessage("ชื่อ-นามสกุล"),
    "authFullNameHint": MessageLookupByLibrary.simpleMessage("ชื่อของคุณ"),
    "authHaveAccount": MessageLookupByLibrary.simpleMessage(
      "มีบัญชีแล้ว? ลงชื่อเข้าใช้",
    ),
    "authHidePassword": MessageLookupByLibrary.simpleMessage("ซ่อนรหัสผ่าน"),
    "authIveVerified": MessageLookupByLibrary.simpleMessage("ยืนยันแล้ว"),
    "authLegal": m5,
    "authLinkResent": MessageLookupByLibrary.simpleMessage(
      "เราส่งลิงก์อีกครั้งแล้ว",
    ),
    "authNameRequired": MessageLookupByLibrary.simpleMessage(
      "โปรดป้อนชื่อของคุณ",
    ),
    "authNewHere": MessageLookupByLibrary.simpleMessage("มาใหม่? สร้างบัญชี"),
    "authNotVerifiedYet": MessageLookupByLibrary.simpleMessage(
      "ยังไม่ได้ยืนยัน — ตรวจสอบกล่องจดหมายและโฟลเดอร์สแปม",
    ),
    "authOffline": MessageLookupByLibrary.simpleMessage(
      "ไม่มีการเชื่อมต่ออินเทอร์เน็ต โปรดลองอีกครั้ง",
    ),
    "authOpenEmailApp": MessageLookupByLibrary.simpleMessage("เปิดแอปอีเมล"),
    "authOr": MessageLookupByLibrary.simpleMessage("หรือ"),
    "authPassword": MessageLookupByLibrary.simpleMessage("รหัสผ่าน"),
    "authPasswordHint": MessageLookupByLibrary.simpleMessage(
      "ป้อนรหัสผ่านของคุณ",
    ),
    "authPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "ป้อนรหัสผ่านของคุณ",
    ),
    "authPasswordRule": MessageLookupByLibrary.simpleMessage(
      "อย่างน้อย 8 ตัวอักษร",
    ),
    "authPasswordTooLong": MessageLookupByLibrary.simpleMessage(
      "รหัสผ่านยาวเกินไป",
    ),
    "authPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "ใช้อย่างน้อย 8 ตัวอักษร",
    ),
    "authPrivacyPolicy": MessageLookupByLibrary.simpleMessage(
      "นโยบายความเป็นส่วนตัว",
    ),
    "authResend": MessageLookupByLibrary.simpleMessage("ส่งอีกครั้ง"),
    "authResendEmail": MessageLookupByLibrary.simpleMessage("ส่งอีเมลอีกครั้ง"),
    "authResendEmailIn": m6,
    "authResendLink": MessageLookupByLibrary.simpleMessage("ส่งลิงก์อีกครั้ง"),
    "authResendLinkIn": m7,
    "authResetCreateAccount": MessageLookupByLibrary.simpleMessage(
      "สร้างบัญชี",
    ),
    "authResetSentTo": m8,
    "authResetSubtitle": MessageLookupByLibrary.simpleMessage(
      "ป้อนอีเมลที่ใช้สมัคร แล้วเราจะส่งลิงก์รีเซ็ตให้คุณ",
    ),
    "authResetTitle": MessageLookupByLibrary.simpleMessage(
      "รีเซ็ตรหัสผ่านของคุณ",
    ),
    "authSendResetLink": MessageLookupByLibrary.simpleMessage("ส่งลิงก์รีเซ็ต"),
    "authSending": MessageLookupByLibrary.simpleMessage("กำลังส่ง…"),
    "authShowPassword": MessageLookupByLibrary.simpleMessage("แสดงรหัสผ่าน"),
    "authSignIn": MessageLookupByLibrary.simpleMessage("ลงชื่อเข้าใช้"),
    "authSignInOrJoin": MessageLookupByLibrary.simpleMessage(
      "ลงชื่อเข้าใช้หรือสมัครฟรี",
    ),
    "authSignInSubtitle": m9,
    "authSignInTitle": m10,
    "authSignInWithApple": MessageLookupByLibrary.simpleMessage(
      "ลงชื่อเข้าใช้ด้วย Apple",
    ),
    "authSigningIn": MessageLookupByLibrary.simpleMessage(
      "กำลังลงชื่อเข้าใช้…",
    ),
    "authSkipForNow": MessageLookupByLibrary.simpleMessage("ข้ามไปก่อน"),
    "authStampMember": MessageLookupByLibrary.simpleMessage("สมาชิก"),
    "authStampPassport": m11,
    "authStampWelcome": MessageLookupByLibrary.simpleMessage("ยินดีต้อนรับ"),
    "authStartExploring": MessageLookupByLibrary.simpleMessage("เริ่มสำรวจ"),
    "authTermsOfUse": MessageLookupByLibrary.simpleMessage("ข้อกำหนดการใช้งาน"),
    "authUsesGoogle": MessageLookupByLibrary.simpleMessage(
      "บัญชีนี้ใช้การลงชื่อเข้าใช้ด้วย Google",
    ),
    "authVerifyBanner": MessageLookupByLibrary.simpleMessage(
      "โปรดยืนยันอีเมลของคุณ — ตรวจสอบกล่องจดหมาย",
    ),
    "authVerifyBody": m12,
    "authVerifySent": MessageLookupByLibrary.simpleMessage(
      "ส่งอีเมลยืนยันแล้ว ตรวจสอบกล่องจดหมายของคุณ",
    ),
    "authVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "ยืนยันอีเมลของคุณ",
    ),
    "authWelcomeBackSubtitle": MessageLookupByLibrary.simpleMessage(
      "ลงชื่อเข้าใช้ด้วยอีเมลและรหัสผ่านที่คุณใช้สมัคร",
    ),
    "authWelcomeBackTitle": MessageLookupByLibrary.simpleMessage(
      "ยินดีต้อนรับกลับ",
    ),
    "authWelcomeBody": m13,
    "authWelcomeGreeting": m14,
    "authWelcomeGreetingNoName": m15,
    "authWrongCredentials": MessageLookupByLibrary.simpleMessage(
      "อีเมลหรือรหัสผ่านไม่ถูกต้อง",
    ),
    "avenueKShop": MessageLookupByLibrary.simpleMessage("Avenue K Shop"),
    "avenueKShopHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "avenueKShopLocation": MessageLookupByLibrary.simpleMessage(
      "156, Jalan Ampang, ใจกลางเมืองกัวลาลัมเปอร์, 50450 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "avenueKShopWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.avenuek.com.my/",
    ),
    "backpackersLodge": MessageLookupByLibrary.simpleMessage(
      "ที่พักนักเดินทางแบ็คแพ็คเกอร์",
    ),
    "bangsar": MessageLookupByLibrary.simpleMessage("บังซาร์"),
    "bangsarDescription": MessageLookupByLibrary.simpleMessage(
      "บังซาร์และมิดวัลเลย์มีบาร์สุดทันสมัย ผับ และเลาจ์ค็อกเทล...",
    ),
    "bangsarSouth": MessageLookupByLibrary.simpleMessage("บางซาร์ใต้"),
    "bangsarSouthDescription": MessageLookupByLibrary.simpleMessage(
      "ถ้าคุณต้องการอยู่ในพื้นที่ที่ไม่วุ่นวายเหมือนใจกลางเมือง KL...",
    ),
    "bangunanSulaimanDescription": MessageLookupByLibrary.simpleMessage(
      "บังกูนันสุไลมาน เป็นอนุสาวรีย์ยุคอาณานิคมอังกฤษ...",
    ),
    "bars": MessageLookupByLibrary.simpleMessage("บาร์"),
    "baskInHistory": MessageLookupByLibrary.simpleMessage(
      "สำรวจประวัติศาสตร์ที่พิพิธภัณฑสถานแห่งชาติ",
    ),
    "batuCavesTemple": MessageLookupByLibrary.simpleMessage("วัดถ้ำบาตู"),
    "batuCavesTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Gombak, 68100 ถ้ำบาตู, เซลังงอร์",
    ),
    "beyondKL": MessageLookupByLibrary.simpleMessage("นอกกรุงเทพ"),
    "bijanBar": MessageLookupByLibrary.simpleMessage(
      "บิจัน บาร์ & เรสเตอรองต์",
    ),
    "bijanBarHours": MessageLookupByLibrary.simpleMessage(
      "12:00 น. - 23:00 น. (ทุกวัน)",
    ),
    "bijanBarLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 3, Jalan Ceylon, บูกิตซีลอน, 50200 กัวลาลัมเปอร์",
    ),
    "blog": MessageLookupByLibrary.simpleMessage("บล็อก"),
    "bookmarks": MessageLookupByLibrary.simpleMessage("ที่คั่นหนังสือ"),
    "brogaHill": MessageLookupByLibrary.simpleMessage("เขาบรอกา, เซอเมนยิห์"),
    "brogaHillContent": MessageLookupByLibrary.simpleMessage(
      "เขาบรอกา หรือที่รู้จักในชื่อ \'บูกิต ลาลัง\' ตามที่คนท้องถิ่นเรียกกัน ได้รับชื่อนี้ตาม \'ลาลัง\' ซึ่งเป็นพืชพื้นเมืองที่พบมากในพื้นที่นี้ เขาลูกนี้สูง 400 เมตร ตั้งอยู่ในป่าฝนเขตร้อนอันเขียวขจีในเซอเมนยิห์ ใกล้กับแนวเทือกเขาติติวังซา ห่างจากกัวลาลัมเปอร์ประมาณ 40 นาที จุดชมวิวที่สวยงาม โดยเฉพาะช่วงรุ่งสาง เป็นที่นิยมของทั้งคนในพื้นที่และนักท่องเที่ยว ความโดดเด่นของที่นี่คือความง่ายในการเข้าถึงด้วยการเดินเท้า สำหรับผู้ที่มาครั้งแรก การปีนขึ้นสู่ยอดแรกอาจจะดูยากไปหน่อย แต่มีเชือกที่ผูกไว้กับต้นไม้เพื่อช่วยผู้มาใหม่ ทิวทัศน์ที่รอคุณอยู่บนยอดนั้นจะทำให้คุณคุ้มค่ากับความพยายามแน่นอน",
    ),
    "buddhistMahaViharaTemple": MessageLookupByLibrary.simpleMessage(
      "วัดพุทธมหาวิหาร",
    ),
    "buddhistMahaViharaTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:00 น. - 14:00 น. / 17:00 น. - 21:00 น. (ทุกวัน)",
    ),
    "buddhistMahaViharaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "123 Jalan Berhala, บริกฟิลด์, กัวลาลัมเปอร์",
    ),
    "buddhistTao": MessageLookupByLibrary.simpleMessage("พุทธ/เต๋า"),
    "budgetHotels": MessageLookupByLibrary.simpleMessage("โรงแรมราคาประหยัด"),
    "bukitBintang": MessageLookupByLibrary.simpleMessage("บูกิตบินตัง"),
    "bukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "ถ้าคุณต้องการอยู่ใจกลางของการช้อปปิ้ง การทานอาหาร และความบันเทิงที่ยอดเยี่ยมทั้งหมดที่กัวลาลัมเปอร์มีให้...",
    ),
    "bukitTinggi": MessageLookupByLibrary.simpleMessage("บูกิต ติงกี, ปาหัง"),
    "bukitTinggiContent": MessageLookupByLibrary.simpleMessage(
      "โคลมาร์ ทรอปิคัลเป็นหมู่บ้านและโรงแรมที่มีธีมฝรั่งเศส ตั้งอยู่ในบูกิต ติงกี ปาหัง มาเลเซีย ตั้งอยู่บนพื้นที่ป่าธรรมชาติขนาด 80 เอเคอร์ ที่ระดับความสูง 2,600 ฟุต (790 เมตร) ออกแบบโดยได้รับแรงบันดาลใจจากเมืองโคลมาร์ในแคว้นอาลซัส ประเทศฝรั่งเศส ไม่มีอะไรจะผ่อนคลายไปกว่าการพักในรีสอร์ทบนภูเขาที่เงียบสงบ ที่ซึ่งคุณสามารถนั่งจิบชาสดในระเบียงเปิดโล่ง หรือเพลิดเพลินกับสตรอเบอร์รี่สดที่มีครีมปาดอยู่",
    ),
    "bunk_bilik": MessageLookupByLibrary.simpleMessage(
      "บังค์แอนด์บิลิกที่ศรีเปตาลิง",
    ),
    "bunk_contact": MessageLookupByLibrary.simpleMessage("+603-9054 0040"),
    "bunk_description": MessageLookupByLibrary.simpleMessage(""),
    "bunk_location": MessageLookupByLibrary.simpleMessage(
      "No, 9, Jalan Radin Bagus, Bandar Baru Sri Petaling, 57000 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "bunk_website": MessageLookupByLibrary.simpleMessage(""),
    "cachedDataMessage": MessageLookupByLibrary.simpleMessage(
      "แสดงข้อมูลที่แคชไว้",
    ),
    "cafes": MessageLookupByLibrary.simpleMessage("คาเฟ่"),
    "cameronHighland": MessageLookupByLibrary.simpleMessage(
      "คาเมรอน ไฮแลนด์, ปาหัง",
    ),
    "cameronHighlandContent": MessageLookupByLibrary.simpleMessage(
      "คาเมรอน ไฮแลนด์ เป็นสถานที่พักผ่อนบนภูเขาที่มีชื่อเสียงที่สุดของมาเลเซีย มีอากาศเย็นสบาย อุณหภูมิในช่วงกลางวันประมาณ 25°C และในช่วงกลางคืนประมาณ 18°C พื้นที่สูงนี้แบ่งออกเป็นสามเขต: ทานาห์ ราตะ บรินชาง และริงเล็ต ในยุคอาณานิคม ชาวอังกฤษปลูกชาบนเนินเขาที่อุดมสมบูรณ์ และปัจจุบันกลายเป็นผู้ส่งออกชารายใหญ่ที่สุดของมาเลเซีย นอกจากชาแล้ว คาเมรอนยังเหมาะสำหรับการปลูกต้นไม้ ผลไม้ และผักแบบทวีป",
    ),
    "career_opportunity": MessageLookupByLibrary.simpleMessage(
      "Career Opportunity",
    ),
    "centralMarketDescription": MessageLookupByLibrary.simpleMessage(
      "ตลาดเซ็นทรัลมาร์เก็ต สร้างในปี พ.ศ. 2435...",
    ),
    "changkatBukitBintang": MessageLookupByLibrary.simpleMessage(
      "ชางกัต บูกิตบินตัง",
    ),
    "changkatBukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "ชางกัต บูกิตบินตังมีบาร์ธีมต่าง ๆ พร้อมดีเจและวงดนตรีสด...",
    ),
    "chulan_contact": MessageLookupByLibrary.simpleMessage("+603-2688 9688"),
    "chulan_description": MessageLookupByLibrary.simpleMessage(""),
    "chulan_location": MessageLookupByLibrary.simpleMessage(
      "5, Jalan Conlay, Kuala Lumpur, 50450 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "chulan_website": MessageLookupByLibrary.simpleMessage(""),
    "click": MessageLookupByLibrary.simpleMessage("คลิก"),
    "clickHereToClaim": MessageLookupByLibrary.simpleMessage(
      "คลิกที่นี่เพื่อรับสิทธิ์",
    ),
    "connaughtNightMarket": MessageLookupByLibrary.simpleMessage(
      "ตลาดกลางคืนคอนนอต",
    ),
    "connaughtNightMarketDescription": MessageLookupByLibrary.simpleMessage(
      "ตลาดกลางคืนคอนนอตเป็นที่รู้จักในเรื่องอาหารริมทางของจีน...",
    ),
    "connaughtNightMarketLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Jalan Cerdas, Taman Connaught, 56000 กัวลาลัมเปอร์",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("ติดต่อ"),
    "contactUs": MessageLookupByLibrary.simpleMessage("ติดต่อเรา"),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "ดำเนินการต่อด้วย Google",
    ),
    "currencyDescription": MessageLookupByLibrary.simpleMessage(
      "สกุลเงินของมาเลเซียแบ่งออกเป็นสองประเภท ได้แก่ ริงกิตมาเลเซีย (RM) ใช้เรียกธนบัตร และเซน (sen) ใช้เรียกเหรียญ...",
    ),
    "currencyTitle": MessageLookupByLibrary.simpleMessage("สกุลเงิน"),
    "dark": MessageLookupByLibrary.simpleMessage("???"),
    "dataranMerdekaDescription": MessageLookupByLibrary.simpleMessage(
      "ดาตารันเมอร์เดกา หรือที่รู้จักกันในชื่อเมอร์เดกาสแควร์...",
    ),
    "december": MessageLookupByLibrary.simpleMessage("ธันวาคม"),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage(
      "ลบบัญชีของฉัน",
    ),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage("ลบ"),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "บัญชีของคุณจะถูกลบอย่างถาวร การดำเนินการนี้ย้อนกลับไม่ได้",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "ลบบัญชีของคุณใช่ไหม",
    ),
    "deleteAccountDeleting": MessageLookupByLibrary.simpleMessage(
      "กำลังลบบัญชีของคุณ…",
    ),
    "deleteAccountDone": MessageLookupByLibrary.simpleMessage(
      "ลบบัญชีของคุณแล้ว",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "ไม่สามารถลบบัญชีของคุณได้ โปรดลองอีกครั้ง",
    ),
    "deleteAccountItemProfile": MessageLookupByLibrary.simpleMessage(
      "บัญชีและโปรไฟล์ของคุณ: ชื่อ อีเมล ช่วงอายุ ประเทศ และความสนใจ",
    ),
    "deleteAccountItemSignIn": MessageLookupByLibrary.simpleMessage(
      "การลงชื่อเข้าใช้บัญชีนี้ด้วยอีเมล Google หรือ Apple",
    ),
    "deleteAccountKept": MessageLookupByLibrary.simpleMessage(
      "ทริปและบุ๊กมาร์กที่บันทึกไว้ในอุปกรณ์นี้จะยังอยู่ในอุปกรณ์นี้",
    ),
    "deleteAccountNewsletter": m16,
    "deleteAccountPasswordHelper": MessageLookupByLibrary.simpleMessage(
      "ป้อนรหัสผ่านเพื่อยืนยัน",
    ),
    "deleteAccountSessionExpired": MessageLookupByLibrary.simpleMessage(
      "เซสชันของคุณหมดอายุแล้ว โปรดลงชื่อเข้าใช้อีกครั้ง",
    ),
    "deleteAccountWarningBody": MessageLookupByLibrary.simpleMessage(
      "เมื่อลบบัญชีแล้วจะกู้คืนไม่ได้ หากต้องการใช้ฟีเจอร์สมาชิกอีกครั้ง คุณจะต้องสร้างบัญชีใหม่",
    ),
    "deleteAccountWarningTitle": MessageLookupByLibrary.simpleMessage(
      "การดำเนินการนี้ย้อนกลับไม่ได้",
    ),
    "deleteAccountWebLink": MessageLookupByLibrary.simpleMessage(
      "คุณสามารถลบบัญชีบนเว็บได้เช่นกัน",
    ),
    "deleteAccountWhatHeading": MessageLookupByLibrary.simpleMessage(
      "สิ่งที่จะถูกลบ",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "รหัสผ่านไม่ถูกต้อง โปรดลองอีกครั้ง",
    ),
    "dental": MessageLookupByLibrary.simpleMessage("ทันตกรรม"),
    "dentalPro": MessageLookupByLibrary.simpleMessage(
      "เดนทัลโปร (กัวลาลัมเปอร์ มาเลเซีย)",
    ),
    "dentalProHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 18:00 น. (จันทร์ - เสาร์)",
    ),
    "dentalProLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 12, Jalan Sri Semantan 1, Damansara Heights, 50490 กัวลาลัมเปอร์",
    ),
    "dentalProPhone": MessageLookupByLibrary.simpleMessage("+603-2147 1111"),
    "dermatologist": MessageLookupByLibrary.simpleMessage("แพทย์ผิวหนัง"),
    "dermlaze": MessageLookupByLibrary.simpleMessage(
      "เดิร์มเลซ สกินเลเซอร์ & ศูนย์ศัลยกรรมความงาม",
    ),
    "dermlazeHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 18:00 น. (จันทร์ - เสาร์)",
    ),
    "dermlazeLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 75, Jalan SS 21/60, Damansara Utama, 47400 ปตาลิงจายา, เซลังงอร์",
    ),
    "dermlazePhone": MessageLookupByLibrary.simpleMessage(""),
    "description": MessageLookupByLibrary.simpleMessage("คำอธิบาย"),
    "details": MessageLookupByLibrary.simpleMessage("รายละเอียด"),
    "drJaneClinic": MessageLookupByLibrary.simpleMessage("คลินิกดร.เจน"),
    "drJaneClinicHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 19:00 น. (จันทร์ - ศุกร์), 10:00 น. - 18:00 น. (เสาร์ - อาทิตย์)",
    ),
    "drJaneClinicLocation": MessageLookupByLibrary.simpleMessage(
      "Tropicana Avenue, P01-09 (ชั้น 1), Persiaran Tropicana, PJU3, 47410 ปตาลิงจายา, เซลังงอร์",
    ),
    "drJaneClinicPhone": MessageLookupByLibrary.simpleMessage(""),
    "ebook": MessageLookupByLibrary.simpleMessage("อีบุ๊ค"),
    "email": MessageLookupByLibrary.simpleMessage("อีเมล"),
    "error": MessageLookupByLibrary.simpleMessage("เกิดข้อผิดพลาด"),
    "errorLoadingData": MessageLookupByLibrary.simpleMessage(
      "เกิดข้อผิดพลาดในการโหลดข้อมูล",
    ),
    "errorLoadingVersion": MessageLookupByLibrary.simpleMessage(
      "เกิดข้อผิดพลาดในการโหลดเวอร์ชัน",
    ),
    "ethnologyMuseum": MessageLookupByLibrary.simpleMessage(
      "พิพิธภัณฑ์ชาติพันธุ์วิทยาแห่งโลกมลายู",
    ),
    "ethnologyMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 17:00 น. (อังคาร - อาทิตย์), ปิดวันจันทร์",
    ),
    "ethnologyMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Damansara, สวนตาซิกเปอร์ดานา, 50480 กัวลาลัมเปอร์",
    ),
    "exploreAll": MessageLookupByLibrary.simpleMessage("ทั้งหมด"),
    "exploreCategories": MessageLookupByLibrary.simpleMessage(
      "หมวดหมู่การสำรวจ",
    ),
    "exploreEmpty": MessageLookupByLibrary.simpleMessage(
      "ยังไม่มีข้อมูลที่นี่ ดึงลงเพื่อรีเฟรช",
    ),
    "exploreKL": MessageLookupByLibrary.simpleMessage("สำรวจกรุงเทพ"),
    "exploreLoadError": MessageLookupByLibrary.simpleMessage(
      "โหลดสถานที่ไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง",
    ),
    "exploreMyTrip": MessageLookupByLibrary.simpleMessage("ทริปของฉัน"),
    "exploreOffline": MessageLookupByLibrary.simpleMessage(
      "คุณออฟไลน์อยู่ กำลังแสดงสถานที่ที่บันทึกไว้",
    ),
    "exploreRetry": MessageLookupByLibrary.simpleMessage("ลองอีกครั้ง"),
    "extremeSports": MessageLookupByLibrary.simpleMessage("กีฬาผาดโผน"),
    "federalTerritoryMosque": MessageLookupByLibrary.simpleMessage(
      "มัสยิดเขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "federalTerritoryMosqueLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Sultan Mizan Zainal Abidin, Kompleks Kerajaan, กัวลาลัมเปอร์",
    ),
    "findUs": MessageLookupByLibrary.simpleMessage("ค้นหาเรา"),
    "forestEcoParkDescription": MessageLookupByLibrary.simpleMessage(
      "ใช่แล้ว! ตำบลเอกอิมบา กัวลาลัมเปอร์ หรือที่รู้จักในชื่อ KL Forest Eco Park ตั้งอยู่ในป่าสงวนบูกิตนานาส หนึ่งในป่าที่เก่าแก่ที่สุดของมาเลเซีย ไม่ว่าคุณจะเป็นคนท้องถิ่นหรือชาวต่างชาติ นี่คือสถานที่ที่ต้องไปเยี่ยมชม!",
    ),
    "fraserHill": MessageLookupByLibrary.simpleMessage("เฟรเซอร์ ฮิลล์, ปาหัง"),
    "fraserHillContent": MessageLookupByLibrary.simpleMessage(
      "เฟรเซอร์ ฮิลล์ ตั้งอยู่ในรัฐปาหัง ในภูมิภาคกลางของคาบสมุทรมาเลเซีย รีสอร์ทพักผ่อนที่เย็นสบายแห่งนี้มีชื่อเสียงด้านกิจกรรมทางธรรมชาติและอากาศเย็น และเป็นหนึ่งในสถานีภูเขาสุดท้ายของมาเลเซีย ซึ่งสะท้อนถึงอิทธิพลของอาณานิคมอังกฤษในอดีต บูกิต เฟรเซอร์มีความสูงเฉลี่ย 1,200 เมตร และจุดสูงสุดคือ 1,500 เมตรเหนือระดับน้ำทะเลที่วงจรของเทเลคอม อุณหภูมิส่วนใหญ่จะอยู่ระหว่าง 22°C ถึง 28°C ในตอนกลางวัน และระหว่าง 16°C ถึง 20°C ในตอนกลางคืน",
    ),
    "gentingHighlands": MessageLookupByLibrary.simpleMessage(
      "เก็นติ้งไฮแลนด์ส, ปาหัง",
    ),
    "gentingHighlandsContent": MessageLookupByLibrary.simpleMessage(
      "ห่างจากกัวลาลัมเปอร์เพียง 45 นาที เก็นติ้งไฮแลนด์สเป็นสถานีภูเขาที่เย็นสบาย ล้อมรอบด้วยอากาศภูเขาสดชื่นและป่าฝนอันงดงามอายุกว่า 100 ล้านปี หากคุณต้องการหลีกหนีจากความวุ่นวายของชีวิตในเมือง เก็นติ้งไฮแลนด์สมีโรงแรมระดับสามถึงห้าดาวมากมายพร้อมร้านอาหาร สิ่งอำนวยความสะดวก บริการที่ยอดเยี่ยม และห้องพักสุดหรูที่มีวิวภูเขาที่งดงาม",
    ),
    "getAlertForNew": MessageLookupByLibrary.simpleMessage(
      "????????????????????????????? ??????? ?????????????",
    ),
    "gettingAroundKL": MessageLookupByLibrary.simpleMessage(
      "การเดินทางในกรุงเทพ",
    ),
    "gleneagles": MessageLookupByLibrary.simpleMessage(
      "โรงพยาบาลเกลนีเกิลส์ กัวลาลัมเปอร์",
    ),
    "gleneaglesHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 17:00 น. (จันทร์ - ศุกร์), ปิดในวันหยุดสุดสัปดาห์",
    ),
    "gleneaglesLocation": MessageLookupByLibrary.simpleMessage(
      "Block A & Block B, 286 & 288, Jalan Ampang, Kampung Berembang, 50450 กัวลาลัมเปอร์",
    ),
    "gleneaglesPhone": MessageLookupByLibrary.simpleMessage("603-2282 6800"),
    "grandCampbellHotel": MessageLookupByLibrary.simpleMessage(
      "The Grand Campbell Hotel KL",
    ),
    "grandCampbellHotelContact": MessageLookupByLibrary.simpleMessage(
      "+6011-1301 1300",
    ),
    "grandCampbellHotelLocation": MessageLookupByLibrary.simpleMessage(
      "Ground Campbell Complex, 98, Jalan Dang Wangi, 50100 กัวลาลัมเปอร์",
    ),
    "greetingAfternoon": MessageLookupByLibrary.simpleMessage("สวัสดีตอนบ่าย"),
    "greetingEvening": MessageLookupByLibrary.simpleMessage("สวัสดีตอนเย็น"),
    "greetingGuestName": MessageLookupByLibrary.simpleMessage("นักเดินทาง"),
    "greetingMorning": MessageLookupByLibrary.simpleMessage("สวัสดีตอนเช้า"),
    "greetingNight": MessageLookupByLibrary.simpleMessage("สวัสดีตอนค่ำ"),
    "greetingWithName": m22,
    "guanDiTemple": MessageLookupByLibrary.simpleMessage("วัดกวนตี่"),
    "guanDiTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:30 น. - 17:30 น. (วันธรรมดา) / ปิดในวันหยุดสุดสัปดาห์",
    ),
    "guanDiTempleLocation": MessageLookupByLibrary.simpleMessage(
      "168, Jalan Tun H S Lee, ใจกลางเมือง, 50000 กัวลาลัมเปอร์",
    ),
    "guestBecomeMember": MessageLookupByLibrary.simpleMessage("สมัครสมาชิกฟรี"),
    "guestDailyQuiz": MessageLookupByLibrary.simpleMessage("ควิซ KL รายวัน"),
    "guestEbooksFreeTitle": MessageLookupByLibrary.simpleMessage(
      "อ่านอีบุ๊กทุกเล่มฟรี",
    ),
    "guestEbooksLabel": MessageLookupByLibrary.simpleMessage(
      "อีบุ๊ก KL The Guide",
    ),
    "guestEbooksTitle": MessageLookupByLibrary.simpleMessage(
      "ลงชื่อเข้าใช้เพื่อปลดล็อกอีบุ๊กทั้งหมด",
    ),
    "guestExplorerName": MessageLookupByLibrary.simpleMessage("นักสำรวจ"),
    "guestLockedEbooks": MessageLookupByLibrary.simpleMessage(
      "อีบุ๊กที่ล็อกไว้",
    ),
    "guestMemberPitch": MessageLookupByLibrary.simpleMessage(
      "สมัครฟรี แสตมป์แลนด์มาร์กและควิซรายวันจะมาเร็ว ๆ นี้",
    ),
    "guestMembersOnly": MessageLookupByLibrary.simpleMessage("เฉพาะสมาชิก"),
    "guestMode": MessageLookupByLibrary.simpleMessage("โหมดผู้เยี่ยมชม"),
    "guestNotNow": MessageLookupByLibrary.simpleMessage("ไว้ทีหลัง"),
    "guestOpenForGuests": MessageLookupByLibrary.simpleMessage(
      "เปิดให้ผู้เยี่ยมชม",
    ),
    "guestOtherSignIn": MessageLookupByLibrary.simpleMessage(
      "ตัวเลือกการลงชื่อเข้าใช้อื่นๆ",
    ),
    "guestPassportLabel": MessageLookupByLibrary.simpleMessage("พาสปอร์ต KL"),
    "guestPreviewHint": MessageLookupByLibrary.simpleMessage(
      "แตะรายการที่ล็อกไว้",
    ),
    "guestPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "ตัวอย่างฟรีและสำหรับสมาชิก",
    ),
    "guestReadEbooks": MessageLookupByLibrary.simpleMessage("อ่านอีบุ๊ก"),
    "guestSearchHint": MessageLookupByLibrary.simpleMessage(
      "ค้นหาสถานที่ อาหาร อีเวนต์...",
    ),
    "guestSearchLabel": MessageLookupByLibrary.simpleMessage(
      "ค้นหาในกัวลาลัมเปอร์",
    ),
    "guestSignInToUnlock": MessageLookupByLibrary.simpleMessage(
      "ลงชื่อเข้าใช้เพื่อปลดล็อก",
    ),
    "guestUnlockFeature": m23,
    "healthcare": MessageLookupByLibrary.simpleMessage("บริการสุขภาพ"),
    "heliLoungeBar": MessageLookupByLibrary.simpleMessage("เฮลิ เลานจ์ บาร์"),
    "heliLoungeBarLocation": MessageLookupByLibrary.simpleMessage(
      "4 Menara KH, Jalan Sultan Ismail, บูกิตบินตัง, 50450 กัวลาลัมเปอร์",
    ),
    "hiking": MessageLookupByLibrary.simpleMessage("เดินป่า"),
    "hillStation": MessageLookupByLibrary.simpleMessage("สถานีเขา"),
    "hindu": MessageLookupByLibrary.simpleMessage("ฮินดู"),
    "historicalSites": MessageLookupByLibrary.simpleMessage(
      "สถานที่ประวัติศาสตร์",
    ),
    "home": MessageLookupByLibrary.simpleMessage("หน้าแรก"),
    "hotel_contact": MessageLookupByLibrary.simpleMessage("+603-2022 3333"),
    "hotel_description": MessageLookupByLibrary.simpleMessage(""),
    "hotel_location": MessageLookupByLibrary.simpleMessage(
      "17 และ 19, Jalan Tun H S Lee, City Centre, 50000 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "hotel_website": MessageLookupByLibrary.simpleMessage(""),
    "hotels": MessageLookupByLibrary.simpleMessage("โรงแรม"),
    "hours1000to600Daily": MessageLookupByLibrary.simpleMessage(
      "เวลา: 10:00 น. - 18:00 น. (ทุกวัน)",
    ),
    "hours700to1000": MessageLookupByLibrary.simpleMessage(
      "เวลา: 7:00 น. - 22:00 น.",
    ),
    "hours700to600": MessageLookupByLibrary.simpleMessage(
      "เวลา: 7:00 น. - 18:00 น.",
    ),
    "hours700to600Daily": MessageLookupByLibrary.simpleMessage(
      "เวลา: 7:00 น. - 18:00 น. (ทุกวัน)",
    ),
    "hours830to530Weekdays": MessageLookupByLibrary.simpleMessage(
      "เวลา: 8:30 น. - 17:30 น. (จันทร์ - ศุกร์)",
    ),
    "hours900to500Daily": MessageLookupByLibrary.simpleMessage(
      "เวลา: 9:00 น. - 17:00 น. (ทุกวัน)",
    ),
    "ilhamBaruTowerDescription": MessageLookupByLibrary.simpleMessage(
      "อาคารอิลฮามบารู เป็นตึกสูง 58 ชั้น...",
    ),
    "isec": MessageLookupByLibrary.simpleMessage("ศูนย์จักษุเฉพาะทางนานาชาติ"),
    "isecHours": MessageLookupByLibrary.simpleMessage(
      "8:30 น. - 17:30 น. (จันทร์ - ศุกร์), 8:30 น. - 13:00 น. (เสาร์), ปิดวันอาทิตย์",
    ),
    "isecLocation": MessageLookupByLibrary.simpleMessage(
      "Centrepoint South, Lingkaran Syed Putra, เมืองมิดวัลเลย์, 59200 กัวลาลัมเปอร์",
    ),
    "isecPhone": MessageLookupByLibrary.simpleMessage("+603-2284 8989"),
    "islands": MessageLookupByLibrary.simpleMessage("หมู่เกาะ"),
    "istanaNegara": MessageLookupByLibrary.simpleMessage("พระราชวังอิสตานา"),
    "istanaNegaraHours": MessageLookupByLibrary.simpleMessage(
      "เปิด 24 ชั่วโมง",
    ),
    "istanaNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tuanku Abdul Halim, Bukit Damansara, 50480 กัวลาลัมเปอร์",
    ),
    "jalanAlor": MessageLookupByLibrary.simpleMessage("ถนนจาลันอาลอร์"),
    "jalanAlorLocation": MessageLookupByLibrary.simpleMessage(
      "บูกิตบินตัง, กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "jeramToi": MessageLookupByLibrary.simpleMessage(
      "เจรัม ตอย, เนเกรี เซมบีลัน",
    ),
    "jeramToiContent": MessageLookupByLibrary.simpleMessage(
      "น้ำตกเจรัม ตอยตั้งอยู่ครึ่งทางระหว่างเสรีมบันและกัวล่าเกอลาวัง ได้กลายเป็นจุดหมายยอดนิยมสำหรับการอาบน้ำและปิกนิกสำหรับครอบครัวหลังจากก่อตั้งในปี 1985 โปรดทราบว่ามีทางออกแยกสำหรับเจรัม ตอยที่มีป้ายบอกทางผ่านทางหลวง ที่นี่มีเต็นท์ ห้องน้ำ เตาปิ้งบาร์บีคิว และทางเดินซีเมนต์ที่มีขั้นบันไดขึ้นไปยังหุบเขา ที่นี่อาจมีคนมากในวันหยุดสุดสัปดาห์แต่เงียบสงบในช่วงสัปดาห์",
    ),
    "jugraHill": MessageLookupByLibrary.simpleMessage("เขาจูกรา"),
    "jugraHillContent": MessageLookupByLibrary.simpleMessage(
      "ที่จุดชมวิวของประภาคารบนเขาจูกรา คุณสามารถสัมผัสความตื่นเต้นของการร่อนร่ม ช่วงเดือนมีนาคมถึงกันยายนมักเป็นช่วงเวลาที่ดีที่สุดในการทำกิจกรรมนี้ ขึ้นอยู่กับสภาพลม",
    ),
    "kasturiWalk": MessageLookupByLibrary.simpleMessage("ทางเดินกัสตูรี"),
    "kasturiWalkHours": MessageLookupByLibrary.simpleMessage("เปิด 24 ชั่วโมง"),
    "kasturiWalkLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Hang Kasturi, ใจกลางเมือง, 50050 กัวลาลัมเปอร์",
    ),
    "kkbParaglidingPark": MessageLookupByLibrary.simpleMessage(
      "สวนร่มร่อน KKB",
    ),
    "kkbParaglidingParkContent": MessageLookupByLibrary.simpleMessage(
      "สำหรับผู้ที่มีใจรักการผจญภัย, กัวลาคูบูบารูมีสิ่งที่ดีที่สุดของกีฬาผาดโผนให้เสนอ เมื่อคุณลอยอยู่ในอากาศ คุณจะมีโอกาสได้ชมความงามของธรรมชาติที่ล้อมรอบกัวลาคูบูบารูจากมุมมองที่สูง",
    ),
    "kl4Kids": MessageLookupByLibrary.simpleMessage("กัวลาลัมเปอร์สำหรับเด็ก"),
    "kl4kids": MessageLookupByLibrary.simpleMessage("กรุงเทพฯ สำหรับเด็ก"),
    "klArtScene": MessageLookupByLibrary.simpleMessage("ศิลปะกัวลาลัมเปอร์"),
    "klAtAGlance": MessageLookupByLibrary.simpleMessage("กรุงเทพในพริบตา"),
    "klDescription1": MessageLookupByLibrary.simpleMessage(
      "ใจกลางเมืองกัวลาลัมเปอร์ (KL) เป็นที่รู้จักในเรื่องของตึกสูงระฟ้าที่ทันสมัย...",
    ),
    "klDescription2": MessageLookupByLibrary.simpleMessage(
      "การก่อตั้ง KL เกิดขึ้นเกือบจะโดยบังเอิญ ในปี 1857 กลุ่มนักขุดแร่ชาวจีน 87 คนที่กำลังมองหาดีบุก...",
    ),
    "klHighlights": MessageLookupByLibrary.simpleMessage("ไฮไลท์กรุงเทพ"),
    "klMonorailDescription": MessageLookupByLibrary.simpleMessage(
      "รถไฟลอยฟ้ากัวลาลัมเปอร์เป็นระบบรถไฟที่เชื่อมต่อระหว่าง KL Sentral และ Titiwangsa...",
    ),
    "klMonorailTitle": MessageLookupByLibrary.simpleMessage(
      "รถไฟลอยฟ้ากัวลาลัมเปอร์",
    ),
    "klRailwayStationDescription": MessageLookupByLibrary.simpleMessage(
      "สถานีรถไฟกรุงเทพ สร้างในสไตล์มัวริช...",
    ),
    "klTower": MessageLookupByLibrary.simpleMessage(
      "หอคอยกัวลาลัมเปอร์ (Menara KL)",
    ),
    "klTowerHours": MessageLookupByLibrary.simpleMessage(
      "11:00 น. - 19:00 น. (จันทร์ - ศุกร์), 10:00 น. - 22:00 น. (เสาร์ - อาทิตย์)",
    ),
    "klTowerLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 2 Jalan Punchak Off Jalan P.Ramlee 50250 กัวลาลัมเปอร์",
    ),
    "klTowerMiniZoo": MessageLookupByLibrary.simpleMessage(
      "สวนสัตว์ขนาดเล็กหอคอยกัวลาลัมเปอร์",
    ),
    "klTowerMiniZooHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 21:00 น. (ทุกวัน)",
    ),
    "klTowerMiniZooLocation": MessageLookupByLibrary.simpleMessage(
      "ชั้นล่าง, หอคอยกัวลาลัมเปอร์, Jalan Puncak, 50250 กัวลาลัมเปอร์",
    ),
    "klUpsideDownHouse": MessageLookupByLibrary.simpleMessage(
      "บ้านกลับหัวกัวลาลัมเปอร์",
    ),
    "klUpsideDownHouseHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "klUpsideDownHouseLocation": MessageLookupByLibrary.simpleMessage(
      "Off, Jalan P Ramlee, &, Jalan Puncak, 50250 กัวลาลัมเปอร์",
    ),
    "klcc": MessageLookupByLibrary.simpleMessage(
      "กัวลาลัมเปอร์ซิตี้เซ็นเตอร์ (KLCC)",
    ),
    "klccDescription": MessageLookupByLibrary.simpleMessage(
      "พื้นที่ยอดนิยมที่สุดในการพักอาศัยในกัวลาลัมเปอร์คือกัวลาลัมเปอร์ซิตี้เซ็นเตอร์ (KLCC)...",
    ),
    "klccHours": MessageLookupByLibrary.simpleMessage("10:00 น. - 22:00 น."),
    "klccLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ampang, โกลเด้นไทรแองเกิล, ใจกลางเมืองกัวลาลัมเปอร์, 50088",
    ),
    "klccPark": MessageLookupByLibrary.simpleMessage(
      "สวนกัวลาลัมเปอร์ซิตี้เซ็นเตอร์ (KLCC)",
    ),
    "klccParkLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ampang, ใจกลางเมืองกัวลาลัมเปอร์, 50088 กัวลาลัมเปอร์",
    ),
    "klinikPergigianBangsar": MessageLookupByLibrary.simpleMessage(
      "คลินิกทันตกรรมบางซาร์",
    ),
    "klinikPergigianBangsarHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 18:00 น. (จันทร์ - ศุกร์), 9:00 น. - 17:00 น. (เสาร์), 9:00 น. - 14:00 น. (อาทิตย์)",
    ),
    "klinikPergigianBangsarLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 43-1, Jalan Telawi 3, บางซาร์, 59100 กัวลาลัมเปอร์",
    ),
    "klinikPergigianBangsarPhone": MessageLookupByLibrary.simpleMessage(
      "603-2282 6800",
    ),
    "kpjTawakkal": MessageLookupByLibrary.simpleMessage(
      "โรงพยาบาลเฉพาะทาง KPJ ตาวักกัล",
    ),
    "kpjTawakkalHours": MessageLookupByLibrary.simpleMessage(
      "8:00 น. - 18:00 น. (จันทร์ - ศุกร์), 9:00 น. - 15:00 น. (เสาร์)",
    ),
    "kpjTawakkalLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 1, Jalan Pahang Barat, เปเกอลิลิง, 53000 กัวลาลัมเปอร์",
    ),
    "kpjTawakkalPhone": MessageLookupByLibrary.simpleMessage("603-2283 4567"),
    "ktmKomuterDescription": MessageLookupByLibrary.simpleMessage(
      "รถไฟ KTM เป็นระบบรถไฟที่เก่าแก่ที่สุดในมาเลเซียและเหมาะกับคนท้องถิ่นมากกว่านักท่องเที่ยว...",
    ),
    "ktmKomuterTitle": MessageLookupByLibrary.simpleMessage(
      "รถไฟคอมมิวเตอร์ KTM",
    ),
    "language": MessageLookupByLibrary.simpleMessage("ภาษา"),
    "leoBackpackers": MessageLookupByLibrary.simpleMessage(
      "Leo Backpackers @ Central Market",
    ),
    "leoBackpackersContact": MessageLookupByLibrary.simpleMessage(
      "+603-2031 1733",
    ),
    "leoBackpackersLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Hang Kasturi, ใจกลางเมือง, 50000 กัวลาลัมเปอร์",
    ),
    "light": MessageLookupByLibrary.simpleMessage("?????"),
    "lincKL": MessageLookupByLibrary.simpleMessage("The LINC KL"),
    "lincKLHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "lincKLLocation": MessageLookupByLibrary.simpleMessage(
      "Lingkaran Syed Putra, 59200 กัวลาลัมเปอร์",
    ),
    "lincKLWebsite": MessageLookupByLibrary.simpleMessage(
      "https://thelinckl.com.my/",
    ),
    "lisettesCafe": MessageLookupByLibrary.simpleMessage(
      "ลิซเซตต์ คาเฟ่ & เบเกอรี่",
    ),
    "lisettesCafeHours": MessageLookupByLibrary.simpleMessage(
      "08:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "lisettesCafeLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 8, Jalan Kemuja, บูกิตบินตัง, 59000 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("กำลังโหลด..."),
    "loadingData": MessageLookupByLibrary.simpleMessage("กำลังโหลดข้อมูล..."),
    "location": MessageLookupByLibrary.simpleMessage("ที่ตั้ง"),
    "locationCityCentre": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: ใจกลางเมือง, 50050 กรุงเทพฯ",
    ),
    "locationIlhamTower": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: อาคารอิลฮาม, 8, Jalan Binjai, 50450 กรุงเทพฯ",
    ),
    "locationIstanaNegara": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: ถนนอิสตานา, 50460 กรุงเทพฯ",
    ),
    "locationJalanHangKasturi": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: เลขที่ 10, ชั้น 1-3, Jalan Hang Kasturi",
    ),
    "locationJalanRaja": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: ถนนราจา, ใจกลางเมือง, 50050 กรุงเทพฯ",
    ),
    "locationKampungAttap": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: Kampung Attap, 50000 กรุงเทพฯ",
    ),
    "locationParliamentRoad": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: สวนพฤกษศาสตร์เปอร์ดานา, ถนนสภา, 50480 กรุงเทพฯ",
    ),
    "locationSultanHishamuddin": MessageLookupByLibrary.simpleMessage(
      "ที่ตั้ง: ถนนสุลต่านฮิชามุดดิน, Kampung Attap, 50000 กรุงเทพฯ",
    ),
    "lrtDescription": MessageLookupByLibrary.simpleMessage(
      "รถไฟขนส่งทางด่วน (LRT) เป็นระบบรถไฟที่มีการใช้งานแพร่หลาย โดยแบ่งเป็นสองสาย: สายอัมปัง/ศรีเปตาลิง และสายเกลานา จายา...",
    ),
    "lrtTitle": MessageLookupByLibrary.simpleMessage(
      "ระบบรถไฟขนส่งทางด่วน (LRT)",
    ),
    "manjaOldMalaya": MessageLookupByLibrary.simpleMessage("มันจา โอลด์ มลายา"),
    "manjaOldMalayaHours": MessageLookupByLibrary.simpleMessage(
      "12:00 น. - 24:00 น. (ทุกวัน)",
    ),
    "manjaOldMalayaLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 6, Lorong Raja Chulan, กัวลาลัมเปอร์, 50250 กัวลาลัมเปอร์",
    ),
    "manjakaki": MessageLookupByLibrary.simpleMessage("Manjakaki"),
    "manjakakiHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "manjakakiLocation": MessageLookupByLibrary.simpleMessage(
      "Mid Valley Megamall, Lot No.2, LG, 59, Lingkaran Syed Putra, Mid Valley City, 59200 กัวลาลัมเปอร์",
    ),
    "manjakakiWebsite": MessageLookupByLibrary.simpleMessage(""),
    "mantananiIsland": MessageLookupByLibrary.simpleMessage("เกาะมันตานานี"),
    "mantananiIslandContent": MessageLookupByLibrary.simpleMessage(
      "ใกล้กับเมืองโคตาเบลุดในรัฐซาบาห์ เกาะมันตานานีมีจุดดำน้ำที่ดีที่สุดบางแห่งในเกาะบอร์เนียว นักดำน้ำและผู้ดำน้ำตื้นมาที่นี่เพื่อว่ายน้ำกับม้าน้ำและปลากระเบนในการท่องเที่ยวแบบไปเช้าเย็นกลับจากเมืองหลวง ผู้ที่ได้รับการรับรองการดำน้ำสามารถดำน้ำในสถานที่มากกว่า 20 แห่ง รวมถึงซากเรือจมสามลำ หลังจากใช้เวลาหลายชั่วโมงในทะเลจีนใต้ ผ่อนคลายและเพลิดเพลินกับพระอาทิตย์ตกที่มีชื่อเสียงของบอร์เนียวบนชายหาดทรายขาวบริสุทธิ์",
    ),
    "marinisOn57": MessageLookupByLibrary.simpleMessage("มารินิส ออน 57"),
    "marinisOn57Location": MessageLookupByLibrary.simpleMessage(
      "57 Menara 3 Petronas Persiaran, ใจกลางเมืองกัวลาลัมเปอร์, 50088 กัวลาลัมเปอร์",
    ),
    "masjidAbdullahHukum": MessageLookupByLibrary.simpleMessage(
      "มัสยิดจาเมกอับดุลลาห์ฮุกุม - กรุงกัวลาลัมเปอร์",
    ),
    "masjidAbdullahHukumLocation": MessageLookupByLibrary.simpleMessage(
      "59200 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "masjidAlBukhari": MessageLookupByLibrary.simpleMessage("มัสยิดอัลบูคอรี"),
    "masjidAlBukhariLocation": MessageLookupByLibrary.simpleMessage(
      "1, Jalan Hang Tuah, บูกิตบินตัง, 55200 กัวลาลัมเปอร์",
    ),
    "masjidAlFirdaus": MessageLookupByLibrary.simpleMessage(
      "มัสยิดอัลฟิรเดาส์",
    ),
    "masjidAlFirdausLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Masjid Firdaus, Jalan 1/42, Segambut Luar, 51200 กัวลาลัมเปอร์",
    ),
    "masjidAsySyakirin": MessageLookupByLibrary.simpleMessage(
      "มัสยิดอัสยชากีรีน KLCC",
    ),
    "masjidAsySyakirinLocation": MessageLookupByLibrary.simpleMessage(
      "Lot 41, Seksyen, 58, Jalan Pinang, 50450 กัวลาลัมเปอร์",
    ),
    "masjidJamek": MessageLookupByLibrary.simpleMessage("มัสยิดจาเมก"),
    "masjidJamekHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 12:30 น.; 14:30 น. - 16:00 น. (เสาร์-พฤหัสบดี) / ปิดในวันศุกร์",
    ),
    "masjidJamekLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tun Perak, ใจกลางเมือง, 50050 กัวลาลัมเปอร์",
    ),
    "masjidJamiulEhsan": MessageLookupByLibrary.simpleMessage(
      "มัสยิดจามิอุลอีฮ์ซาน",
    ),
    "masjidJamiulEhsanLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Pahang, Taman Setapak Indah Jaya, 53000 กัวลาลัมเปอร์",
    ),
    "masjidNegara": MessageLookupByLibrary.simpleMessage("มัสยิดแห่งชาติ"),
    "masjidNegaraHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 23:00 น. (เสาร์-พฤหัสบดี) / 14:45 น. - 18:00 น. (ศุกร์)",
    ),
    "masjidNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Perdana, Tasik Perdana, 50480 กัวลาลัมเปอร์",
    ),
    "maxwellHill": MessageLookupByLibrary.simpleMessage(
      "แม็กซ์เวลล์ ฮิลล์, เปรัค",
    ),
    "maxwellHillContent": MessageLookupByLibrary.simpleMessage(
      "คาเมรอน ไฮแลนด์ เป็นสถานที่พักผ่อนบนภูเขาที่มีชื่อเสียงที่สุดของมาเลเซีย มีอากาศเย็นสบาย อุณหภูมิในช่วงกลางวันประมาณ 25°C และในช่วงกลางคืนประมาณ 18°C พื้นที่สูงนี้แบ่งออกเป็นสามเขต: ทานาห์ ราตะ บรินชาง และริงเล็ต ในยุคอาณานิคม ชาวอังกฤษปลูกชาบนเนินเขาที่อุดมสมบูรณ์ และปัจจุบันกลายเป็นผู้ส่งออกชารายใหญ่ที่สุดของมาเลเซีย นอกจากชาแล้ว คาเมรอนยังเหมาะสำหรับการปลูกต้นไม้ ผลไม้ และผักแบบทวีป",
    ),
    "medicalTourism": MessageLookupByLibrary.simpleMessage(
      "การท่องเที่ยวเพื่อการแพทย์",
    ),
    "merchantsLane": MessageLookupByLibrary.simpleMessage("เมอร์แชนต์ เลน"),
    "merchantsLaneHours": MessageLookupByLibrary.simpleMessage(
      "08:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "merchantsLaneLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 150, Jalan Petaling, ใจกลางเมือง, 50000 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "mercureKL": MessageLookupByLibrary.simpleMessage(
      "Mercure กัวลาลัมเปอร์ เกลนมารี",
    ),
    "mercureKLContact": MessageLookupByLibrary.simpleMessage("+603-5030 2888"),
    "mercureKLLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Kontraktor U1/14, Seksyen U1, 40150 ชาห์อาลัม, เซลังงอร์",
    ),
    "miles_hotel": MessageLookupByLibrary.simpleMessage("โรงแรม 1000 ไมล์"),
    "mossyForest": MessageLookupByLibrary.simpleMessage(
      "ป่ามอสซี่, คาเมรอน ไฮแลนด์",
    ),
    "mossyForestContent": MessageLookupByLibrary.simpleMessage(
      "ป่ามอสซี่เป็นระบบนิเวศธรรมชาติที่พบได้เฉพาะในที่สูงของคาเมรอน ไฮแลนด์และภูเขาอื่นๆ ของมาเลเซีย เมฆที่อยู่ต่ำถูกลมพัดมาปกคลุมต้นไม้ด้วยหมอกและความชื้นที่ต่อเนื่อง ทำให้เกิดสภาพแวดล้อมที่เหมาะสมสำหรับมอสส์ เฟิร์น ไลเคน และกล้วยไม้ ป่าดิบชื้นแห่งนี้ยังเป็นที่หลบภัยของสัตว์ป่าที่หลากหลายชนิด ทั้งผีเสื้อ หนู กบ นก และสัตว์เลี้ยงลูกด้วยนมที่มีเฉพาะในสภาพอากาศหนาวเย็น",
    ),
    "mountPulai": MessageLookupByLibrary.simpleMessage("ภูเขาพูลาย, ยะโฮร์"),
    "mountPulaiContent": MessageLookupByLibrary.simpleMessage(
      "ภูเขาพูลายเป็นภูเขาที่มีความสูง 654 เมตร ในรัฐยะโฮร์ ประเทศมาเลเซีย โดยเป็นที่นิยมสำหรับการเดินป่าในหมู่ชาวสิงคโปร์และคนในพื้นที่เพราะอยู่ใกล้และเข้าถึงได้ง่าย ยอดเขาพูลายไม่เปิดให้สาธารณชนเข้าชม เนื่องจากอยู่ภายใต้การดูแลของทหารและมีหอคอยสื่อสารสองแห่ง ภูเขาพูลายมีเส้นทางวน 14.3 กิโลเมตร ที่มีน้ำตกและระดับความยากปานกลาง ซึ่งใช้สำหรับการตั้งแคมป์ ปั่นจักรยาน วิ่ง และการเดินชมธรรมชาติ",
    ),
    "mrtDescription": MessageLookupByLibrary.simpleMessage(
      "ระบบรถไฟขนส่งมวลชน (MRT) มีสองสาย โดยสายแรกคือสายซุงไกบูโลห์-กาจัง ซึ่งยาว 51 กิโลเมตร...",
    ),
    "mrtTitle": MessageLookupByLibrary.simpleMessage(
      "ระบบรถไฟขนส่งมวลชน (MRT)",
    ),
    "museumOfAsianArts": MessageLookupByLibrary.simpleMessage(
      "พิพิธภัณฑ์ศิลปะเอเชีย",
    ),
    "museumOfAsianArtsHours": MessageLookupByLibrary.simpleMessage(
      "8:30 น. - 17:00 น. (จันทร์ - พฤหัสบดี), 8:30 น. - 17:00 น. (ศุกร์)",
    ),
    "museumOfAsianArtsLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ilmu, 50603 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "museums": MessageLookupByLibrary.simpleMessage("พิพิธภัณฑ์"),
    "muslim": MessageLookupByLibrary.simpleMessage("มุสลิม"),
    "mustVisit": MessageLookupByLibrary.simpleMessage("สถานที่ที่ต้องไปเยือน"),
    "nasiLemakDescription": MessageLookupByLibrary.simpleMessage(
      "นาซิเลอมักเป็นข้าวที่หุงด้วยน้ำกะทิและใบเตย เสิร์ฟพร้อมกับซัมบัลเผ็ด แตงกวา ปลาทูทอด ไข่ และถั่วลิสงทอด ซึ่งเข้ากันได้ดีที่สุดกับชาเตะห์ร้อน ๆ ส่วนใหญ่จะมีตัวเลือกเพิ่มเติมเช่น เรนดังไก่หรือเนื้อ ไก่ทอด และซัมบัลกุ้ง",
    ),
    "nationalArtGallery": MessageLookupByLibrary.simpleMessage(
      "หอศิลป์แห่งชาติ",
    ),
    "nationalArtGalleryHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 16:00 น. (อังคาร - อาทิตย์), ปิดวันจันทร์",
    ),
    "nationalArtGalleryLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 2, Jalan Temerloh, ติติวังสา, 53200 กัวลาลัมเปอร์",
    ),
    "nationalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "เพื่อเข้าใจประวัติศาสตร์และวัฒนธรรมของมาเลเซียเพิ่มเติม และดูแบบจำลองของบ้านชาวมาเลย์ ฉากงานแต่งงาน และการล่าสัตว์ รวมถึงเครื่องดนตรีท้องถิ่นและเครื่องแต่งกายประจำชาติ นอกจากนี้ยังมีนิทรรศการหมุนเวียนเป็นบางช่วงที่จัดแสดงในห้องโถงกลางตลอดทั้งปี",
    ),
    "next": MessageLookupByLibrary.simpleMessage("ถัดไป"),
    "nightLife": MessageLookupByLibrary.simpleMessage("ชีวิตกลางคืน"),
    "nightMarket": MessageLookupByLibrary.simpleMessage("ตลาดกลางคืน"),
    "nightOutDescription": MessageLookupByLibrary.simpleMessage(
      "กัวลาลัมเปอร์เป็นเมืองที่เต็มไปด้วยชีวิตชีวาด้วยฉากยามค่ำคืนที่น่าประทับใจ ไปที่บางซาร์หรือชางกัตบูกิตบินตังเพื่อสัมผัสกับฉากยามค่ำคืนของ KL ที่นี่มีบาร์มากมายพร้อมด้วยบาร์ค็อกเทลและดีเจที่เปิดเพลงตลอดทั้งคืน ด้วยร้านอาหารสุดเก๋ บาร์ทันสมัย ไนต์คลับ และคาราโอเกะที่สนุกสนาน มีสิ่งสำหรับทุกคน",
    ),
    "noEventsFound": MessageLookupByLibrary.simpleMessage("ไม่พบกิจกรรม"),
    "noEventsThisMonth": MessageLookupByLibrary.simpleMessage(
      "ไม่มีกิจกรรมในเดือนนี้",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("????????????"),
    "november": MessageLookupByLibrary.simpleMessage("พฤศจิกายน"),
    "october": MessageLookupByLibrary.simpleMessage("ตุลาคม"),
    "onboardingGetStarted": MessageLookupByLibrary.simpleMessage("เริ่มต้น"),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("ถัดไป"),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("ข้าม"),
    "onboardingSlide1Body": m24,
    "onboardingSlide1Title": m25,
    "onboardingSlide2Body": MessageLookupByLibrary.simpleMessage(
      "ค้นหาสถานที่ใน Explore ดูรายละเอียด แล้วเพิ่มลงในทริปของฉัน ทีละวัน พร้อมเวลาและการแจ้งเตือน",
    ),
    "onboardingSlide2Title": m26,
    "onboardingSlide3Body": m27,
    "onboardingSlide3Title": MessageLookupByLibrary.simpleMessage(
      "อ่านคู่มือ ถาม Travel Buddy",
    ),
    "onboardingSlideOf": m28,
    "open24Hours": MessageLookupByLibrary.simpleMessage(
      "เปิด 24 ชั่วโมง (ทุกวัน)",
    ),
    "operatingHours": MessageLookupByLibrary.simpleMessage("เวลาทำการ"),
    "ophthalmologist": MessageLookupByLibrary.simpleMessage("จักษุแพทย์"),
    "others": MessageLookupByLibrary.simpleMessage("อื่นๆ"),
    "ourArtProjects": MessageLookupByLibrary.simpleMessage(
      "OUR ArtProjects (อาคารจงซาน)",
    ),
    "ourArtProjectsHours": MessageLookupByLibrary.simpleMessage(
      "11:00 น. - 19:00 น. (อังคาร - เสาร์), ปิดวันอาทิตย์และวันจันทร์",
    ),
    "ourArtProjectsLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 80A, Jalan Rotan, Kampung Attap, 50460 กัวลาลัมเปอร์",
    ),
    "ourCompany": MessageLookupByLibrary.simpleMessage("บริษัทของเรา"),
    "ourCompanyDescription": MessageLookupByLibrary.simpleMessage(
      "คู่มือกรุงเทพคือหนังสือแนะนำที่ออกรายไตรมาส เปิดตัวครั้งแรกในเดือนสิงหาคม พ.ศ. 2550...",
    ),
    "ozmosisSpa": MessageLookupByLibrary.simpleMessage(
      "Ozmosis Health & Day Spa",
    ),
    "ozmosisSpaHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 21:00 น. (จันทร์-อาทิตย์)",
    ),
    "ozmosisSpaLocation": MessageLookupByLibrary.simpleMessage(
      "16-1, Jalan Telawi 2, บางซาร์, 59100 กัวลาลัมเปอร์",
    ),
    "ozmosisSpaWebsite": MessageLookupByLibrary.simpleMessage(""),
    "pangkorIsland": MessageLookupByLibrary.simpleMessage("เกาะปังกอร์"),
    "pangkorIslandContent": MessageLookupByLibrary.simpleMessage(
      "สำรวจเกาะปังกอร์หากคุณกำลังมองหาสถานที่ที่ไม่มีนักท่องเที่ยว ตั้งอยู่ใกล้ชายฝั่งเปรัค เกาะนี้มีชายหาดว่างเปล่า น้ำใสสะอาด และป่าทึบที่ปกคลุมอยู่ตรงกลาง นักท่องเที่ยวเพลิดเพลินกับโอกาสในการนอนอาบแดดใต้ต้นปาล์มโดยไม่มีคนอื่น นอกจากนี้ เยี่ยมชมป้อมปราการดัตช์สมัยอาณานิคมและถ่ายรูปที่ท่าเรือไม้แบบดั้งเดิม",
    ),
    "panoramaHill": MessageLookupByLibrary.simpleMessage(
      "เขาพาโนรามา, ซุงไก เล็มบิง",
    ),
    "panoramaHillContent": MessageLookupByLibrary.simpleMessage(
      "เขาพาโนรามาเป็นภูเขาที่ตั้งอยู่ในซุงไก เล็มบิง ห่างจากกวนตันไปทางตะวันตกเฉียงเหนือประมาณ 45 กิโลเมตร ด้วยความสูง 271 เมตร มีเพียงเส้นทางเดียวในการขึ้นเขา เริ่มต้นที่บันไดและปีนขึ้นไป จุดเด่นของเส้นทางนี้คือบันไดที่มีราวจับ มีเพียงไม่กี่ส่วนเท่านั้นที่ไม่มีบันได เมื่อถึงยอดเขาคุณจะได้ชมวิวของเมืองรอบๆ การเดินขึ้นเขาพาโนรามามักใช้เวลาประมาณ 30 ถึง 45 นาที",
    ),
    "parks": MessageLookupByLibrary.simpleMessage("สวนสาธารณะ"),
    "penangNationalPark": MessageLookupByLibrary.simpleMessage(
      "อุทยานแห่งชาติปีนัง, ปีนัง",
    ),
    "penangNationalParkContent": MessageLookupByLibrary.simpleMessage(
      "ที่นี่เป็นอุทยานแห่งชาติที่เล็กที่สุดในมาเลเซีย มีพื้นที่ 23 ตารางกิโลเมตร แต่ป่าชายหาดนี้เป็นที่อยู่อาศัยของลิงใบเงิน ลีเมอร์บิน แมวลายจุด และสัตว์เลื้อยคลาน สัตว์ครึ่งบกครึ่งน้ำ และสัตว์เลื้อยคลานหลากหลายชนิด กิจกรรมต่างๆ เช่น การเดินป่าและการล่องเรือไปยังชายหาดที่เงียบสงบจะเติมเต็มวันของคุณได้อย่างสบาย มีเส้นทางเดินป่าสองสายหลักในอุทยาน: หนึ่งที่นำคุณไปตามชายฝั่งถึงหาดลิง และอีกเส้นทางที่พาคุณผ่านภูเขาและป่าไปยังชายหาดที่ห่างไกลซึ่งมีเขตรักษาพันธุ์เต่าตั้งอยู่",
    ),
    "petalingStreet": MessageLookupByLibrary.simpleMessage("ถนนเปตาลิง"),
    "petalingStreetDescription": MessageLookupByLibrary.simpleMessage(
      "ถนนเปตาลิงเปลี่ยนเป็นตลาดกลางคืนที่คึกคักหลังจากพระอาทิตย์ตก...",
    ),
    "petalingStreetHours": MessageLookupByLibrary.simpleMessage(
      "เปิด 24 ชั่วโมง (ทุกวัน)",
    ),
    "petalingStreetLocation": MessageLookupByLibrary.simpleMessage(
      "ถนนเปตาลิง, ใจกลางเมือง, 50000 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "petrosainsKlcc": MessageLookupByLibrary.simpleMessage(
      "เปโตรไซน์ กัวลาลัมเปอร์ซิตี้เซ็นเตอร์ (KLCC)",
    ),
    "petrosainsKlccHours": MessageLookupByLibrary.simpleMessage(
      "9:30 น. - 17:30 น. (อังคาร-อาทิตย์)",
    ),
    "petrosainsKlccLocation": MessageLookupByLibrary.simpleMessage(
      "ชั้น 4, Suria KLCC, อาคารคู่เปโตรนาส, ใจกลางเมืองกัวลาลัมเปอร์, 50088 กัวลาลัมเปอร์",
    ),
    "phone": MessageLookupByLibrary.simpleMessage("โทรศัพท์"),
    "pickALanguage": MessageLookupByLibrary.simpleMessage("เลือกภาษา"),
    "placeAddToTrip": MessageLookupByLibrary.simpleMessage("เพิ่มในทริปของฉัน"),
    "placeAddedToDay": m29,
    "placeAlreadyAdded": MessageLookupByLibrary.simpleMessage("เพิ่มแล้ว"),
    "placeAlreadyInDay": m30,
    "placeBack": MessageLookupByLibrary.simpleMessage("กลับ"),
    "placeChooseDay": MessageLookupByLibrary.simpleMessage("เพิ่มในวันไหน?"),
    "placeClosed": MessageLookupByLibrary.simpleMessage("ปิดแล้ว"),
    "placeDayCount": m31,
    "placeNewDay": MessageLookupByLibrary.simpleMessage("วันใหม่"),
    "placeOpenInMaps": MessageLookupByLibrary.simpleMessage("เปิดในแผนที่"),
    "placeOpenNow": MessageLookupByLibrary.simpleMessage("เปิดอยู่"),
    "placePhotoOf": m32,
    "placeRemovedToast": MessageLookupByLibrary.simpleMessage(
      "นำออกจากที่บันทึกไว้แล้ว",
    ),
    "placeSave": MessageLookupByLibrary.simpleMessage("บันทึกสถานที่"),
    "placeSavedToast": MessageLookupByLibrary.simpleMessage("บันทึกแล้ว"),
    "placeUnsave": MessageLookupByLibrary.simpleMessage("นำออกจากที่บันทึกไว้"),
    "placeViewTrip": MessageLookupByLibrary.simpleMessage("ดูทริป"),
    "placesOfWorship": MessageLookupByLibrary.simpleMessage(
      "สถานที่สักการะบูชา",
    ),
    "placesToShop": MessageLookupByLibrary.simpleMessage("สถานที่ช้อปปิ้ง"),
    "placesToStay": MessageLookupByLibrary.simpleMessage("ที่พัก"),
    "plasticSurgery": MessageLookupByLibrary.simpleMessage("ศัลยกรรมตกแต่ง"),
    "pods_contact": MessageLookupByLibrary.simpleMessage("+603-2276 0858"),
    "pods_description": MessageLookupByLibrary.simpleMessage(""),
    "pods_hostel": MessageLookupByLibrary.simpleMessage(
      "PODs บ้านและคาเฟ่แบ็คแพ็คเกอร์, กัวลาลัมเปอร์",
    ),
    "pods_location": MessageLookupByLibrary.simpleMessage(
      "G-6, 30, Jalan Thambipillay, Brickfields, 50470 กัวลาลัมเปอร์",
    ),
    "pods_website": MessageLookupByLibrary.simpleMessage(""),
    "pressBackAgainToExit": MessageLookupByLibrary.simpleMessage(
      "กดกลับอีกครั้งเพื่อออก",
    ),
    "previous": MessageLookupByLibrary.simpleMessage("ก่อนหน้า"),
    "profileAccount": MessageLookupByLibrary.simpleMessage("บัญชี"),
    "profileAgeBelow18": MessageLookupByLibrary.simpleMessage("ต่ำกว่า 18"),
    "profileAgeGroup": MessageLookupByLibrary.simpleMessage("ช่วงอายุ"),
    "profileAgeRequired": MessageLookupByLibrary.simpleMessage(
      "โปรดเลือกช่วงอายุ",
    ),
    "profileComingSoon": MessageLookupByLibrary.simpleMessage("เร็วๆ นี้"),
    "profileCompleteHint": MessageLookupByLibrary.simpleMessage(
      "เพิ่มช่วงอายุ ประเทศ และความสนใจของคุณ",
    ),
    "profileCountry": MessageLookupByLibrary.simpleMessage("ประเทศ"),
    "profileCountryRequired": MessageLookupByLibrary.simpleMessage(
      "โปรดเลือกประเทศ",
    ),
    "profileDarkMode": MessageLookupByLibrary.simpleMessage("โหมดมืด"),
    "profileDeleteAccount": MessageLookupByLibrary.simpleMessage("ลบบัญชี"),
    "profileDisplayName": MessageLookupByLibrary.simpleMessage("ชื่อที่แสดง"),
    "profileDisplayNameRequired": MessageLookupByLibrary.simpleMessage(
      "โปรดใส่ชื่อที่แสดง",
    ),
    "profileEdit": MessageLookupByLibrary.simpleMessage("แก้ไขโปรไฟล์"),
    "profileInterestAttractions": MessageLookupByLibrary.simpleMessage(
      "สถานที่ท่องเที่ยว",
    ),
    "profileInterestCulture": MessageLookupByLibrary.simpleMessage("วัฒนธรรม"),
    "profileInterestEvents": MessageLookupByLibrary.simpleMessage("อีเวนต์"),
    "profileInterestFood": MessageLookupByLibrary.simpleMessage("อาหาร"),
    "profileInterestNature": MessageLookupByLibrary.simpleMessage("ธรรมชาติ"),
    "profileInterestNightlife": MessageLookupByLibrary.simpleMessage(
      "ไนท์ไลฟ์",
    ),
    "profileInterestShopping": MessageLookupByLibrary.simpleMessage("ช้อปปิ้ง"),
    "profileInterests": MessageLookupByLibrary.simpleMessage("ความสนใจ"),
    "profileInterestsHint": MessageLookupByLibrary.simpleMessage(
      "เลือกได้หลายข้อ",
    ),
    "profileLogout": MessageLookupByLibrary.simpleMessage("ออกจากระบบ"),
    "profileLogoutBody": MessageLookupByLibrary.simpleMessage(
      "สถานที่ที่บันทึกไว้และทริปของคุณยังอยู่ในอุปกรณ์นี้",
    ),
    "profileLogoutTitle": MessageLookupByLibrary.simpleMessage("ออกจากระบบไหม"),
    "profileMemberFallback": MessageLookupByLibrary.simpleMessage(
      "สมาชิก KL Buddy",
    ),
    "profileMyTrip": MessageLookupByLibrary.simpleMessage(
      "แผนการเดินทางของฉัน",
    ),
    "profileNewsletter": MessageLookupByLibrary.simpleMessage(
      "ส่งข่าวสาร KL รายเดือนให้ฉัน",
    ),
    "profileNoCountry": MessageLookupByLibrary.simpleMessage("ไม่พบประเทศ"),
    "profilePointsStamps": m33,
    "profilePrivacy": MessageLookupByLibrary.simpleMessage(
      "การตั้งค่าความเป็นส่วนตัว",
    ),
    "profilePrivacyHint": MessageLookupByLibrary.simpleMessage(
      "จัดการวิธีที่โฆษณาใช้ข้อมูลของคุณ",
    ),
    "profilePrivacyNotNeeded": MessageLookupByLibrary.simpleMessage(
      "ภูมิภาคของคุณไม่ต้องเลือกตัวเลือกความเป็นส่วนตัว",
    ),
    "profileSaved": m34,
    "profileSavedPlaces": m35,
    "profileSearchCountry": MessageLookupByLibrary.simpleMessage("ค้นหาประเทศ"),
    "profileSignedInWith": m36,
    "profileState": MessageLookupByLibrary.simpleMessage("รัฐ (ไม่บังคับ)"),
    "profileStateNone": MessageLookupByLibrary.simpleMessage("ไม่ระบุ"),
    "profileSystem": MessageLookupByLibrary.simpleMessage("ตามระบบ"),
    "profileTitle": MessageLookupByLibrary.simpleMessage("โปรไฟล์"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage("อัปเดตโปรไฟล์แล้ว"),
    "promotionalPopups": MessageLookupByLibrary.simpleMessage(
      "???????????????",
    ),
    "pulauLangkawi": MessageLookupByLibrary.simpleMessage("เกาะลังกาวี"),
    "pulauLangkawiContent": MessageLookupByLibrary.simpleMessage(
      "เกาะลังกาวีเป็นที่ตั้งของชายหาดที่สวยที่สุดในมาเลเซีย โดยรวมพื้นที่ภูเขาและป่าชายเลนกับชายฝั่งที่ส่องประกาย เดินทางไปเที่ยวเกาะปูเลา ดายัง บุนติงที่จดทะเบียนกับยูเนสโก ให้อาหารนกอินทรี และดูฝูงลิงที่ว่ายน้ำเพื่อหาอาหาร หรือพกผ้าเช็ดตัวของคุณไปที่ปันไต เซนัง และอาบแดดก่อนจะแวะบาร์ริมชายหาด ข้อดีอีกอย่างคือเกาะนี้ปลอดภาษี ไม่ต้องลังเลที่จะช้อปปิ้งอย่างเต็มที่!",
    ),
    "pulauRedang": MessageLookupByLibrary.simpleMessage("เกาะปูเลา เรดัง"),
    "pulauRedangContent": MessageLookupByLibrary.simpleMessage(
      "หนึ่งในเกาะที่ใหญ่ที่สุดของชายฝั่งตะวันออกของมาเลเซีย ปูเลา เรดังมีชื่อเสียงเรื่องน้ำทะเลใสและชายหาดทรายขาว หนึ่งในเก้าเกาะที่รวมกันเป็นอุทยานเขตอนุรักษ์ทางทะเล ที่นี่เปิดโอกาสให้นักท่องเที่ยวได้ดำน้ำตื้นและดำน้ำลึก ชายหาดเต็มไปด้วยทรายขาวนุ่ม คุณสามารถเห็นปะการังและปลาห่างจากชายหาดเพียงไม่กี่เมตร",
    ),
    "pushNotification": MessageLookupByLibrary.simpleMessage(
      "??????????????????",
    ),
    "rapidKLBusDescription": MessageLookupByLibrary.simpleMessage(
      "รถบัส RapidKL เป็นบริการรถบัสที่สามารถพบได้ตามสถานีรถไฟหลักส่วนใหญ่ และใช้ในการเชื่อมต่อผู้โดยสารไปยังจุดหมายปลายทาง...",
    ),
    "rapidKLBusTitle": MessageLookupByLibrary.simpleMessage("รถบัส RapidKL"),
    "readMore": MessageLookupByLibrary.simpleMessage("อ่านเพิ่มเติม"),
    "recommendations": MessageLookupByLibrary.simpleMessage("คำแนะนำ"),
    "restaurants": MessageLookupByLibrary.simpleMessage("ร้านอาหาร"),
    "ritz_carlton": MessageLookupByLibrary.simpleMessage(
      "โรงแรมริทซ์-คาร์ลตัน",
    ),
    "ritz_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ritz_description": MessageLookupByLibrary.simpleMessage(""),
    "ritz_location": MessageLookupByLibrary.simpleMessage(
      "168, Jalan Imbi, Bukit Bintang, 55100 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "ritz_website": MessageLookupByLibrary.simpleMessage(""),
    "royalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "พิพิธภัณฑ์หลวงเปิดให้เห็นวิถีชีวิตของราชวงศ์...",
    ),
    "royale_chulan": MessageLookupByLibrary.simpleMessage(
      "โรงแรมรอยัลชูลัน, กัวลาลัมเปอร์",
    ),
    "sampleLocalFlavour": MessageLookupByLibrary.simpleMessage(
      "ลิ้มลองรสชาติท้องถิ่นกับนาซิเลอมัก",
    ),
    "sanctuaryMall": MessageLookupByLibrary.simpleMessage("Sanctuary Mall"),
    "sanctuaryMallHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "sanctuaryMallLocation": MessageLookupByLibrary.simpleMessage(
      "Persiaran Eco Sanctuary, 8/3, Eco Santuari, 42500, เซลังงอร์",
    ),
    "sanctuaryMallWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.facebook.com/SanctuaryMall",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("การตั้งค่า"),
    "sevenWellsContent": MessageLookupByLibrary.simpleMessage(
      "น้ำตกเจ็ดบ่อ หรือที่รู้จักกันในชื่อ Jalan Telaga Tujuh ตั้งอยู่ประมาณ 20 นาทีจากสะพานลอยฟ้า Langkawi Sky Bridge อันโด่งดัง และเป็นหนึ่งในสถานที่ท่องเที่ยวธรรมชาติที่สวยงามที่สุดบนเกาะ น้ำตกนี้ไหลลงจากภูเขา Mat Cincang ซึ่งเป็นยอดเขาที่สูงเป็นอันดับสองของเกาะลังกาวี และเป็นสถานที่ยอดนิยมสำหรับนักท่องเที่ยวและคนในพื้นที่ ความสูงของน้ำตกทั้งแนวตั้งคือ 91 เมตร แต่สามารถมองเห็นได้เพียงส่วนหนึ่งจากด้านล่าง ตามตำนาน น้ำตกนี้เป็นที่อยู่ของนางฟ้าและแม่น้ำมีคุณสมบัติในการผ่อนคลาย น้ำตกนี้ดูมีมนต์ขลังเพราะล้อมรอบด้วยธรรมชาติที่อุดมไปด้วยพืชพรรณและสัตว์ป่า",
    ),
    "sevenWellsWaterfall": MessageLookupByLibrary.simpleMessage(
      "น้ำตกเจ็ดบ่อ, เกดะห์",
    ),
    "shopLikeLocals": MessageLookupByLibrary.simpleMessage(
      "ช้อปปิ้งแบบคนท้องถิ่น",
    ),
    "shopUntilDrop": MessageLookupByLibrary.simpleMessage(
      "ช้อปปิ้งที่ถนนเปอตาลิงจนกว่าจะหมดแรง",
    ),
    "showAdsAndVoucher": MessageLookupByLibrary.simpleMessage(
      "????????????????????????????????????",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("แสดงน้อยลง"),
    "sightseeing": MessageLookupByLibrary.simpleMessage("สถานที่ท่องเที่ยว"),
    "sinSzeSiYaTemple": MessageLookupByLibrary.simpleMessage(
      "วัดซินซื่อซี่ย่า",
    ),
    "sinSzeSiYaTempleHours": MessageLookupByLibrary.simpleMessage(
      "7:00 น. - 17:00 น. (ทุกวัน)",
    ),
    "sinSzeSiYaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "113A, Jalan Tun H S Lee, ใจกลางเมือง, 50050 กัวลาลัมเปอร์",
    ),
    "sipadanIsland": MessageLookupByLibrary.simpleMessage("เกาะซิปาดัน"),
    "sipadanIslandContent": MessageLookupByLibrary.simpleMessage(
      "เกาะเล็ก ๆ ใกล้เมืองเซมโปนาในรัฐซาบาห์เป็นหนึ่งในสถานที่ดำน้ำที่ดีที่สุดในโลก ที่นี่ไม่มีที่พักหรือสิ่งอำนวยความสะดวกมากมาย แนะนำให้ท่องเที่ยวแบบทัวร์ระหว่างทริปของคุณ การเดินทางจากโกตาคินาบาลูไปยังเซมโปนาและนั่งเรือประมาณหนึ่งชั่วโมงเพื่อชมเต่าและฝูงบาราคูด้านั้นคุ้มค่า หลังจากได้รับสถานะคุ้มครองในปี 2002 นักท่องเที่ยวน้อยลงจะได้รับอนุญาตให้เยี่ยมชมยอดเขาหินปูน",
    ),
    "somaPlasticSurgery": MessageLookupByLibrary.simpleMessage(
      "โซม่า ศัลยกรรมตกแต่ง",
    ),
    "somaPlasticSurgeryHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 17:00 น. (จันทร์ - ศุกร์), 9:00 น. - 13:00 น. (เสาร์), ปิดวันอาทิตย์",
    ),
    "somaPlasticSurgeryLocation": MessageLookupByLibrary.simpleMessage(
      "45B, ชั้น 2, Jalan SS15/5a, SS15, 47500 ซูบังจายา, เซลังงอร์",
    ),
    "somaPlasticSurgeryPhone": MessageLookupByLibrary.simpleMessage(
      "+603-5887 4429",
    ),
    "songketRestaurant": MessageLookupByLibrary.simpleMessage(
      "ร้านอาหารซองเก็ต",
    ),
    "songketRestaurantHours": MessageLookupByLibrary.simpleMessage(
      "12:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "songketRestaurantLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 31G, Plaza Crystavilla, Jalan 22a/70a, Desa Sri Hartamas, 50480 กัวลาลัมเปอร์",
    ),
    "spaTime": MessageLookupByLibrary.simpleMessage("เวลาเข้าสปา"),
    "spendNightOut": MessageLookupByLibrary.simpleMessage("ใช้เวลายามค่ำคืน"),
    "splashBegin": m37,
    "splashTagline": m38,
    "sriKandaswamyTemple": MessageLookupByLibrary.simpleMessage(
      "วัดศรีกันดาสวามี",
    ),
    "sriKandaswamyTempleLocation": MessageLookupByLibrary.simpleMessage(
      "บริกฟิลด์, 50470 กัวลาลัมเปอร์",
    ),
    "sriMahamariammanTemple": MessageLookupByLibrary.simpleMessage(
      "วัดศรีมหามาเรียมมัน",
    ),
    "sriMahamariammanTempleHours": MessageLookupByLibrary.simpleMessage(
      "6:00 น. - 20:30 น. (อาทิตย์-พฤหัสบดี) / 6:00 น. - 21:30 น. (ศุกร์) / 6:00 น. - 21:00 น. (อาทิตย์)",
    ),
    "sriMahamariammanTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tun H S Lee, ใจกลางเมือง, 50000 กัวลาลัมเปอร์",
    ),
    "stMarysAnglicanCathedral": MessageLookupByLibrary.simpleMessage(
      "โบสถ์แองกลิกันเซนต์แมรี่",
    ),
    "stMarysAnglicanCathedralLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Raja, ใจกลางเมือง, 50050 กัวลาลัมเปอร์",
    ),
    "streetFood": MessageLookupByLibrary.simpleMessage("อาหารริมทาง"),
    "sultanAbdulSamadDescription": MessageLookupByLibrary.simpleMessage(
      "อาคารสุลต่านอับดุลซามัด สร้างขึ้นในปี พ.ศ. 2440...",
    ),
    "sungaiLembing": MessageLookupByLibrary.simpleMessage(
      "ซุงไก เล็มบิง, ปะหัง",
    ),
    "sungaiLembingContent": MessageLookupByLibrary.simpleMessage(
      "มาเลเซียเต็มไปด้วยป่าฝนมากมายที่ให้วิวทิวทัศน์น้ำตกที่งดงาม น้ำตกเรนโบว์ตั้งอยู่ 45 กิโลเมตรทางตะวันตกเฉียงเหนือของกวนตัน ในคาบสมุทรมาเลเซีย ใกล้เมืองซุงไก เล็มบิง ทุกเช้า ระหว่าง 9 ถึง 10 โมง แสงอาทิตย์จะส่องกระทบกับน้ำที่ตกลงมา เกิดเป็นรุ้งที่สวยงาม ผู้คนจากทั่วโลกมาที่นี่เพื่อเดินทางหนึ่งชั่วโมงครึ่งเพื่อชมความงดงามของธรรมชาติ น้ำตกเรนโบว์เป็นน้ำตกขนาดใหญ่ที่ซ่อนอยู่ในป่าฝนของซุงไก เล็มบิง สามารถเข้าถึงได้ด้วยรถยนต์ 4WD และการเดินป่า",
    ),
    "sungaiPisangContent": MessageLookupByLibrary.simpleMessage(
      "น้ำตกปีซังเป็นเส้นทางไปกลับ 3.1 กิโลเมตร โดยมีน้ำตกอยู่ใกล้กอมบัก เซลังงอร์ ประเทศมาเลเซีย เหมาะสำหรับนักเดินป่าทุกระดับความสามารถ เส้นทางนี้เปิดให้เข้าได้ตลอดทั้งปีและมักใช้สำหรับการตั้งแคมป์ ปั่นจักรยาน และดูนก ใกล้ยอดน้ำตกมีจุดปิกนิกและตั้งแคมป์ที่สวยงาม เป็นการเดินป่าสบาย ๆ ที่ต้องข้ามน้ำตก เตรียมรองเท้าที่เปียกไว้ล่วงหน้า",
    ),
    "sungaiPisangWaterfall": MessageLookupByLibrary.simpleMessage(
      "น้ำตกซุงไกปีซัง, ถ้ำบาตู",
    ),
    "tamanConnaught": MessageLookupByLibrary.simpleMessage(
      "ตลาดกลางคืนตามันคอนนอต",
    ),
    "tamanConnaughtHours": MessageLookupByLibrary.simpleMessage(
      "18:00 น. - 01:00 น. (วันพุธ)",
    ),
    "tamanConnaughtLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Jalan Cerdas, ตามันคอนนอต, 56000 กัวลาลัมเปอร์",
    ),
    "tamanEkoRimba": MessageLookupByLibrary.simpleMessage(
      "สวนป่าริมบากัวลาลัมเปอร์",
    ),
    "tamanEkoRimbaLocation": MessageLookupByLibrary.simpleMessage(
      "กัวลาลัมเปอร์, 50250 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "textilesMuseum": MessageLookupByLibrary.simpleMessage(
      "พิพิธภัณฑ์ผ้าแห่งชาติ",
    ),
    "textilesMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9:00 น. - 18:00 น. (ทุกวัน)",
    ),
    "textilesMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "26, Jalan Sultan Hishamuddin, ใจกลางเมือง, 50000 กัวลาลัมเปอร์",
    ),
    "theanHouTemple": MessageLookupByLibrary.simpleMessage("วัดเทียนโฮ่ว"),
    "theanHouTempleHours": MessageLookupByLibrary.simpleMessage(
      "8:00 น. - 14:00 น. / 16:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "theanHouTempleLocation": MessageLookupByLibrary.simpleMessage(
      "65, Persiaran Endah, Taman Persiaran Desa, 50460 กัวลาลัมเปอร์",
    ),
    "timeZoneDescription": MessageLookupByLibrary.simpleMessage(
      "เวลามาตรฐานของมาเลเซียอยู่ล่วงหน้า GMT 8 ชั่วโมง (GMT +8)",
    ),
    "timeZoneTitle": MessageLookupByLibrary.simpleMessage("เขตเวลา"),
    "topPlacesToStay": MessageLookupByLibrary.simpleMessage(
      "สถานที่พักที่แนะนำ",
    ),
    "travelTips": MessageLookupByLibrary.simpleMessage("เคล็ดลับการเดินทาง"),
    "tripAddCost": MessageLookupByLibrary.simpleMessage("เพิ่มค่าใช้จ่าย"),
    "tripAddDay": MessageLookupByLibrary.simpleMessage("เพิ่มวัน"),
    "tripChangeReminder": MessageLookupByLibrary.simpleMessage(
      "เปลี่ยนการแจ้งเตือน",
    ),
    "tripChooseDay": MessageLookupByLibrary.simpleMessage("ย้ายไปวันไหน"),
    "tripCostInvalid": MessageLookupByLibrary.simpleMessage(
      "ใส่จำนวนเงิน เช่น 25 หรือ 25.50",
    ),
    "tripCostTitle": MessageLookupByLibrary.simpleMessage(
      "ค่าใช้จ่ายโดยประมาณ",
    ),
    "tripCostTooLarge": MessageLookupByLibrary.simpleMessage(
      "จำนวนเงินมากเกินไป",
    ),
    "tripDayEmpty": MessageLookupByLibrary.simpleMessage(
      "ยังไม่มีแผนสำหรับวันนี้",
    ),
    "tripDayTotal": m39,
    "tripEmptyBody": MessageLookupByLibrary.simpleMessage(
      "เปิดสถานที่ใดก็ได้แล้วแตะ เพิ่มในทริปของฉัน เพื่อวางแผนแต่ละวันที่นี่",
    ),
    "tripEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "ทริปของคุณยังว่างอยู่",
    ),
    "tripExplorePlaces": MessageLookupByLibrary.simpleMessage("สำรวจสถานที่"),
    "tripMore": MessageLookupByLibrary.simpleMessage("ตัวเลือกเพิ่มเติม"),
    "tripMoveToDay": MessageLookupByLibrary.simpleMessage("ย้ายไปวันอื่น"),
    "tripMovedTo": m40,
    "tripReminderBody": m41,
    "tripReminderChannel": MessageLookupByLibrary.simpleMessage(
      "การแจ้งเตือนทริป",
    ),
    "tripReminderDenied": MessageLookupByLibrary.simpleMessage(
      "การแจ้งเตือนของ KL The Guide ปิดอยู่",
    ),
    "tripReminderOn": m42,
    "tripReminderPast": MessageLookupByLibrary.simpleMessage(
      "เลือกเวลาในอนาคต",
    ),
    "tripReminderRemoved": MessageLookupByLibrary.simpleMessage(
      "ลบการแจ้งเตือนแล้ว",
    ),
    "tripReminderSet": m43,
    "tripRemoveDay": m44,
    "tripRemoveDayBody": m45,
    "tripRemoveItem": MessageLookupByLibrary.simpleMessage("ลบออกจากทริป"),
    "tripRemoveReminder": MessageLookupByLibrary.simpleMessage(
      "ลบการแจ้งเตือน",
    ),
    "tripRemoved": m46,
    "tripReorder": MessageLookupByLibrary.simpleMessage("ลากเพื่อจัดลำดับ"),
    "tripSetReminder": MessageLookupByLibrary.simpleMessage("ตั้งการแจ้งเตือน"),
    "tripShare": MessageLookupByLibrary.simpleMessage("แชร์ทริป"),
    "tripShareHeading": MessageLookupByLibrary.simpleMessage(
      "ทริปของฉัน — KL The Guide",
    ),
    "tripTitle": MessageLookupByLibrary.simpleMessage("ทริป KL ของฉัน"),
    "tripTotal": m47,
    "tuguNegaraDescription": MessageLookupByLibrary.simpleMessage(
      "อนุสาวรีย์แห่งชาติเป็นเกียรติแก่ทหารที่สละชีพ...",
    ),
    "tunkuAbdulRahmanMemorial": MessageLookupByLibrary.simpleMessage(
      "อนุสรณ์สถานตุนกู อับดุลราห์มาน ปุตรา",
    ),
    "tunkuAbdulRahmanMemorialHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 17:30 น. (อังคาร-อาทิตย์), ปิดวันศุกร์ 12:00 น. - 15:00 น.",
    ),
    "tunkuAbdulRahmanMemorialLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Dato Onn, 50480 กัวลาลัมเปอร์",
    ),
    "uluChepor": MessageLookupByLibrary.simpleMessage("อูลู เชอปอร์, เปรัค"),
    "uluCheporContent": MessageLookupByLibrary.simpleMessage(
      "ลาตา อูลู เชอปอร์ตั้งอยู่ห่างจากเมืองอิโปห์เพียง 10 กิโลเมตร และโอบล้อมด้วยป่าฝนเขตร้อนที่เขียวขจี อุทยานสามารถเข้าถึงได้ทางเส้นทาง A1 ไปยังเชมอร์ ใกล้กับจุดเก็บค่าผ่านทางอิโปห์อูตารา ที่นี่เหมาะสำหรับการสูดอากาศบริสุทธิ์ พักผ่อน และปิกนิกในวันหยุดสุดสัปดาห์ สำหรับผู้ที่ต้องการพักนานขึ้นหรือร่วมกิจกรรมเพื่อการเรียนรู้และนันทนาการ มีสิ่งอำนวยความสะดวก เช่น ลานกางเต็นท์ ห้องโถงอเนกประสงค์ ห้องสวดมนต์ และห้องน้ำ อุทยานได้รับการดูแลอย่างดีและมีป้ายบอกทางในเลนหลัก",
    ),
    "upcomingEvents": MessageLookupByLibrary.simpleMessage(
      "กิจกรรมที่กำลังจะมาถึง",
    ),
    "updateAvailable": MessageLookupByLibrary.simpleMessage(
      "มีเวอร์ชันใหม่ของแอปที่พร้อมใช้งาน โปรดอัปเดตเพื่อรับฟีเจอร์ใหม่",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("อัปเดตภายหลัง"),
    "updateNow": MessageLookupByLibrary.simpleMessage("อัปเดตทันที"),
    "updateRequired": MessageLookupByLibrary.simpleMessage("ต้องการการอัปเดต"),
    "urbanMuseum": MessageLookupByLibrary.simpleMessage("พิพิธภัณฑ์เมือง"),
    "urbanMuseumHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 20:30 น. (อังคาร - อาทิตย์), ปิดวันจันทร์",
    ),
    "urbanMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "เลขที่ 3, Jalan Bedara, บูกิตบินตัง, 50200 กัวลาลัมเปอร์, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "urbanRetreatSpaKL": MessageLookupByLibrary.simpleMessage(
      "Urban Retreat Spa KL",
    ),
    "urbanRetreatSpaKLHours": MessageLookupByLibrary.simpleMessage(
      "11:00 น. - 22:00 น. (ทุกวัน)",
    ),
    "urbanRetreatSpaKLLocation": MessageLookupByLibrary.simpleMessage(
      "No 1, Lot 15, ชั้น 2, 1 Mont Kiara, Jalan Mont Kiara, เขตสหพันธ์กัวลาลัมเปอร์",
    ),
    "urbanRetreatSpaKLWebsite": MessageLookupByLibrary.simpleMessage(""),
    "victoriaFountainDescription": MessageLookupByLibrary.simpleMessage(
      "น้ำพุควีนวิกตอเรีย สร้างเสร็จในปี พ.ศ. 2447...",
    ),
    "viewDetails": MessageLookupByLibrary.simpleMessage("ดูรายละเอียด"),
    "visaAndPassportDescription": MessageLookupByLibrary.simpleMessage(
      "หนังสือเดินทางต้องมีอายุอย่างน้อย 6 เดือนในขณะที่เข้าประเทศ ข้อกำหนดเกี่ยวกับวีซ่าอาจเปลี่ยนแปลงได้ตามสถานการณ์...",
    ),
    "visaAndPassportTitle": MessageLookupByLibrary.simpleMessage(
      "วีซ่าและหนังสือเดินทาง",
    ),
    "vistaEyeSpecialist": MessageLookupByLibrary.simpleMessage(
      "วิสต้า อาย สเปเชียลลิสต์",
    ),
    "vistaEyeSpecialistHours": MessageLookupByLibrary.simpleMessage(
      "10:00 น. - 22:00 น. (จันทร์ - อาทิตย์)",
    ),
    "vistaEyeSpecialistLocation": MessageLookupByLibrary.simpleMessage(
      "Lot G217, ชั้นล่าง, เมก้ามอลล์มิดวัลเลย์, 59200 กัวลาลัมเปอร์",
    ),
    "vistaEyeSpecialistPhone": MessageLookupByLibrary.simpleMessage(
      "+603-2242 3937",
    ),
    "vouchers": MessageLookupByLibrary.simpleMessage("บัตรกำนัล"),
    "walkThroughForest": MessageLookupByLibrary.simpleMessage(
      "เดินสำรวจป่าในเมือง",
    ),
    "waterfall": MessageLookupByLibrary.simpleMessage("น้ำตก"),
    "weatherDescription": MessageLookupByLibrary.simpleMessage(
      "สภาพอากาศใน KL ค่อนข้างชื้นตลอดทั้งปี ควรเตรียมพร้อมรับมือกับฝนได้ทุกเมื่อ...",
    ),
    "weatherTitle": MessageLookupByLibrary.simpleMessage("สภาพอากาศ"),
    "website": MessageLookupByLibrary.simpleMessage("เว็บไซต์"),
    "wesleyMethodistChurch": MessageLookupByLibrary.simpleMessage(
      "โบสถ์เวสลีย์เมธอดิสต์ กัวลาลัมเปอร์",
    ),
    "wesleyMethodistChurchHours": MessageLookupByLibrary.simpleMessage(
      "8:30 น. - 16:30 น. (จันทร์-ศุกร์) / 8:30 น. - 12:30 น. (เสาร์) / 8:00 น. - 10:30 น. (อาทิตย์)",
    ),
    "wesleyMethodistChurchLocation": MessageLookupByLibrary.simpleMessage(
      "2, Jalan Wesley, ใจกลางเมือง, 50150 กัวลาลัมเปอร์",
    ),
    "whatToDo": MessageLookupByLibrary.simpleMessage("สิ่งที่ต้องทำ"),
    "whatToEat": MessageLookupByLibrary.simpleMessage("อาหารที่ต้องลอง"),
    "whatsapp": MessageLookupByLibrary.simpleMessage("Whatsapp"),
    "whitewaterRafting": MessageLookupByLibrary.simpleMessage(
      "ล่องแก่งที่กัวลาคูบูบารู",
    ),
    "whitewaterRaftingContent": MessageLookupByLibrary.simpleMessage(
      "การล่องแก่งในแม่น้ำฮูลูสลังงอร์ให้ความตื่นเต้นและความสนุกสนานในระหว่างการล่องไปตามแม่น้ำ พร้อมทั้งวิวธรรมชาติที่สวยงามตามแนวริมฝั่ง",
    ),
    "wildflowersKL": MessageLookupByLibrary.simpleMessage(
      "ไวลด์ฟลาวเวอร์ส กัวลาลัมเปอร์",
    ),
    "wildflowersKLHours": MessageLookupByLibrary.simpleMessage(
      "12:00 น. - 24:00 น. (ศุกร์-เสาร์), 12:00 น. - 22:00 น. (อาทิตย์), 17:00 น. - 22:00 น. (อังคาร-พฤหัสบดี), ปิดวันจันทร์",
    ),
    "wildflowersKLLocation": MessageLookupByLibrary.simpleMessage(
      "ถนนเปตาลิง, 50000 กัวลาลัมเปอร์",
    ),
    "workingHours": MessageLookupByLibrary.simpleMessage(
      "เวลาทำการ: จันทร์-ศุกร์",
    ),
    "ymca_contact": MessageLookupByLibrary.simpleMessage("+603-2274 1439"),
    "ymca_description": MessageLookupByLibrary.simpleMessage(""),
    "ymca_hostel": MessageLookupByLibrary.simpleMessage("YMCA กรุงเทพฯ โฮสเทล"),
    "ymca_location": MessageLookupByLibrary.simpleMessage(
      "95, Jalan Padang Belia, Brickfields, 50470 กัวลาลัมเปอร์, Wilayah Persekutuan กัวลาลัมเปอร์",
    ),
    "ymca_website": MessageLookupByLibrary.simpleMessage(""),
    "zetaBar": MessageLookupByLibrary.simpleMessage("เซต้า บาร์"),
    "zetaBarLocation": MessageLookupByLibrary.simpleMessage(
      "ชั้น 5, 3, Jalan Stesen Sentral, Kuala Lumpur Sentral, 50470 กัวลาลัมเปอร์",
    ),
  };
}
