// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a hi locale. All the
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
  String get localeName => 'hi';

  static String m0(version, buildNumber) =>
      "ऐप संस्करण: ${version}+${buildNumber}";

  static String m1(city) => "मासिक ${city} अपडेट";

  static String m2(city) => "हर दिन ${city} के बारे में अपना ज्ञान परखें।";

  static String m3(city) => "दैनिक ${city} क्विज़";

  static String m4(city) =>
      "अपना पासपोर्ट भरने के लिए ${city} के लैंडमार्क पर चेक इन करें।";

  static String m5(company, terms, privacy) =>
      "जारी रखकर, आप ${company} की ${terms} और ${privacy} से सहमत होते हैं।";

  static String m6(time) => "${time} में फिर से भेजें";

  static String m7(time) => "${time} में फिर से भेजें";

  static String m8(email) =>
      "अगर ${email} के लिए खाता मौजूद है, तो हमने रीसेट लिंक भेज दिया है। अपना इनबॉक्स और स्पैम फ़ोल्डर देखें।";

  static String m9(city) => "${city} आने वाले सभी लोगों के लिए मुफ़्त";

  static String m10(appName) => "${appName} में साइन इन करें";

  static String m11(city) => "${city} पासपोर्ट";

  static String m12(email) =>
      "हमने ${email} पर एक लिंक भेजा है। अपना खाता पुष्टि करने के लिए उस पर टैप करें।";

  static String m13(city) => "आपका खाता तैयार है। ${city} घूमना शुरू करें।";

  static String m14(greeting, name) => "${greeting}, ${name}!";

  static String m15(greeting) => "${greeting}!";

  static String m16(newsletter) => "${newsletter} भी बंद करें";

  static String m22(greeting, name) => "${greeting}, ${name}";

  static String m23(feature) =>
      "${feature} अनलॉक करने के लिए मुफ़्त में साइन इन करें।";

  static String m24(city) =>
      "ऐतिहासिक गलियाँ, जालान अलोर का देर रात का खाना, शहरी स्पा और पूरे ${city} में वीकेंड इवेंट।";

  static String m25(city) => "${city} को स्थानीय लोगों की तरह खोजें";

  static String m26(city) => "${city} में अपने दिनों की योजना बनाएँ";

  static String m27(appName) =>
      "ऐप में ${appName} की ई-बुक पढ़ें, और जल्दी यात्रा सुझावों के लिए हमारे AI सहायक Travel Buddy से पूछें।";

  static String m28(index, total) => "स्लाइड ${index} / ${total}";

  static String m29(day) => "${day} में जोड़ा गया";

  static String m30(day) => "पहले से ${day} में है";

  static String m31(count) =>
      "${Intl.plural(count, zero: 'अभी कोई जगह नहीं', one: '1 जगह', other: '${count} जगहें')}";

  static String m32(current, total) => "फ़ोटो ${current} / ${total}";

  static String m33(points, stamps) => "${points} अंक · ${stamps} स्टैम्प";

  static String m34(count) => "सेव किए गए (${count})";

  static String m35(count) => "सेव की गई जगहें (${count})";

  static String m36(method) =>
      "${Intl.select(method, {'google': 'Google से साइन इन', 'apple': 'Apple से साइन इन', 'other': 'ईमेल से साइन इन'})}";

  static String m37(city) => "अपनी ${city} यात्रा शुरू करें";

  static String m38(city) => "${city} का सबसे अच्छा साथी";

  static String m39(day) => "${day} का अनुमानित कुल";

  static String m40(day) => "${day} में ले जाया गया";

  static String m41(day) => "आपकी यात्रा योजना में: ${day}";

  static String m42(time) => "रिमाइंडर ${time}";

  static String m43(time) => "${time} के लिए रिमाइंडर सेट";

  static String m44(day) => "${day} हटाएँ";

  static String m45(count) =>
      "${Intl.plural(count, zero: 'इस दिन में कोई जगह नहीं है।', one: 'इससे आपकी यात्रा से 1 जगह हट जाएगी।', other: 'इससे आपकी यात्रा से ${count} जगहें हट जाएँगी।')}";

  static String m46(title) => "${title} हटाया गया";

  static String m47(amount) => "यात्रा कुल ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "Contest": MessageLookupByLibrary.simpleMessage("प्रतियोगिता"),
    "EventScreen": MessageLookupByLibrary.simpleMessage("इवेंट स्क्रीन"),
    "aboutUs": MessageLookupByLibrary.simpleMessage("हमारे बारे में"),
    "accentColor": MessageLookupByLibrary.simpleMessage("??????? ???"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("रद्द करें"),
    "actionClear": MessageLookupByLibrary.simpleMessage("साफ़ करें"),
    "actionRemove": MessageLookupByLibrary.simpleMessage("हटाएँ"),
    "actionSave": MessageLookupByLibrary.simpleMessage("सेव करें"),
    "actionSettings": MessageLookupByLibrary.simpleMessage("सेटिंग्स"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("पूर्ववत करें"),
    "address": MessageLookupByLibrary.simpleMessage("पता"),
    "aeonFantasy": MessageLookupByLibrary.simpleMessage("एओन फैंटेसी"),
    "aeonFantasyHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रविवार - गुरुवार), सुबह 10:00 बजे - रात 11:00 बजे (शुक्रवार - शनिवार)",
    ),
    "aeonFantasyLocation": MessageLookupByLibrary.simpleMessage(
      "F41, पहला तल, AEON अल्फा एंगल शॉपिंग सेंटर, Jalan R1, सेक्शन 1, बांडार बारु वांगसा माजू, 53300 कुआलालंपुर",
    ),
    "ampang": MessageLookupByLibrary.simpleMessage("अमपंग"),
    "ampangDescription": MessageLookupByLibrary.simpleMessage(
      "अमपंग में विविध नाइटलाइफ है, जिसमें रूफटॉप बार्स, लेट-नाइट क्लब्स, और कुआलालंपुर के स्काईलाइन के अद्भुत दृश्य हैं।",
    ),
    "ansa_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ansa_description": MessageLookupByLibrary.simpleMessage(""),
    "ansa_hotel": MessageLookupByLibrary.simpleMessage("ANSA होटल, KL"),
    "ansa_location": MessageLookupByLibrary.simpleMessage(
      "101, Jalan Bukit Bintang, Bukit Bintang, 55100 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "ansa_website": MessageLookupByLibrary.simpleMessage(""),
    "appTitle": MessageLookupByLibrary.simpleMessage("KL द गाइड"),
    "appVersion": m0,
    "appearance": MessageLookupByLibrary.simpleMessage("??????"),
    "aseanSculptureGarden": MessageLookupByLibrary.simpleMessage(
      "आसियान स्कल्पचर गार्डन",
    ),
    "aseanSculptureGardenLocation": MessageLookupByLibrary.simpleMessage(
      "आसियान स्कल्पचर गार्डन, पर्सिआरन सुल्तान सलाहुद्दीन, तमन तासिक पर्दाना, 50480 कुआलालंपुर",
    ),
    "authBack": MessageLookupByLibrary.simpleMessage("वापस"),
    "authBackToSignIn": MessageLookupByLibrary.simpleMessage(
      "साइन इन पर वापस जाएँ",
    ),
    "authBenefitNewsBody": MessageLookupByLibrary.simpleMessage(
      "नई जगहें और इवेंट ईमेल से, केवल आपकी सहमति पर।",
    ),
    "authBenefitNewsTitle": m1,
    "authBenefitQuizBody": m2,
    "authBenefitQuizTitle": m3,
    "authBenefitStampsBody": m4,
    "authBenefitStampsTitle": MessageLookupByLibrary.simpleMessage(
      "लैंडमार्क स्टैम्प इकट्ठा करें",
    ),
    "authCheckInbox": MessageLookupByLibrary.simpleMessage(
      "अपना इनबॉक्स देखें",
    ),
    "authChecking": MessageLookupByLibrary.simpleMessage("जाँच हो रही है…"),
    "authComingForMembers": MessageLookupByLibrary.simpleMessage(
      "सदस्यों के लिए जल्द आ रहा है",
    ),
    "authContinueWithEmail": MessageLookupByLibrary.simpleMessage(
      "ईमेल के साथ जारी रखें",
    ),
    "authCreateAccount": MessageLookupByLibrary.simpleMessage("खाता बनाएँ"),
    "authCreatePasswordHint": MessageLookupByLibrary.simpleMessage(
      "पासवर्ड बनाएँ",
    ),
    "authCreateSubtitle": MessageLookupByLibrary.simpleMessage(
      "अपनी प्रोफ़ाइल सेव करें और पासपोर्ट स्टैम्प व दैनिक क्विज़ शुरू होने पर तैयार रहें।",
    ),
    "authCreateTitle": MessageLookupByLibrary.simpleMessage(
      "अपना मुफ़्त खाता बनाएँ",
    ),
    "authCreatingAccount": MessageLookupByLibrary.simpleMessage(
      "खाता बन रहा है…",
    ),
    "authDismiss": MessageLookupByLibrary.simpleMessage("हटाएँ"),
    "authEmail": MessageLookupByLibrary.simpleMessage("ईमेल"),
    "authEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "मान्य ईमेल पता डालें।",
    ),
    "authEmailTaken": MessageLookupByLibrary.simpleMessage(
      "यह ईमेल पहले से पंजीकृत है।",
    ),
    "authEmailVerified": MessageLookupByLibrary.simpleMessage(
      "ईमेल सत्यापित ✓",
    ),
    "authExploreAsGuest": MessageLookupByLibrary.simpleMessage(
      "मेहमान के रूप में देखें",
    ),
    "authForgotPassword": MessageLookupByLibrary.simpleMessage(
      "पासवर्ड भूल गए?",
    ),
    "authFreeMembership": MessageLookupByLibrary.simpleMessage(
      "मुफ़्त सदस्यता",
    ),
    "authFullName": MessageLookupByLibrary.simpleMessage("पूरा नाम"),
    "authFullNameHint": MessageLookupByLibrary.simpleMessage("आपका नाम"),
    "authHaveAccount": MessageLookupByLibrary.simpleMessage(
      "पहले से खाता है? साइन इन करें",
    ),
    "authHidePassword": MessageLookupByLibrary.simpleMessage("पासवर्ड छिपाएँ"),
    "authIveVerified": MessageLookupByLibrary.simpleMessage(
      "मैंने सत्यापित कर लिया",
    ),
    "authLegal": m5,
    "authLinkResent": MessageLookupByLibrary.simpleMessage(
      "हमने लिंक फिर से भेज दिया है।",
    ),
    "authNameRequired": MessageLookupByLibrary.simpleMessage(
      "कृपया अपना नाम डालें।",
    ),
    "authNewHere": MessageLookupByLibrary.simpleMessage("नए हैं? खाता बनाएँ"),
    "authNotVerifiedYet": MessageLookupByLibrary.simpleMessage(
      "अभी सत्यापित नहीं हुआ — अपना इनबॉक्स और स्पैम फ़ोल्डर देखें।",
    ),
    "authOffline": MessageLookupByLibrary.simpleMessage(
      "इंटरनेट कनेक्शन नहीं है। कृपया फिर से कोशिश करें।",
    ),
    "authOpenEmailApp": MessageLookupByLibrary.simpleMessage("ईमेल ऐप खोलें"),
    "authOr": MessageLookupByLibrary.simpleMessage("या"),
    "authPassword": MessageLookupByLibrary.simpleMessage("पासवर्ड"),
    "authPasswordHint": MessageLookupByLibrary.simpleMessage(
      "अपना पासवर्ड डालें",
    ),
    "authPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "अपना पासवर्ड डालें।",
    ),
    "authPasswordRule": MessageLookupByLibrary.simpleMessage(
      "कम से कम 8 अक्षर",
    ),
    "authPasswordTooLong": MessageLookupByLibrary.simpleMessage(
      "यह पासवर्ड बहुत लंबा है।",
    ),
    "authPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "कम से कम 8 अक्षर रखें।",
    ),
    "authPrivacyPolicy": MessageLookupByLibrary.simpleMessage("गोपनीयता नीति"),
    "authResend": MessageLookupByLibrary.simpleMessage("फिर भेजें"),
    "authResendEmail": MessageLookupByLibrary.simpleMessage(
      "ईमेल फिर से भेजें",
    ),
    "authResendEmailIn": m6,
    "authResendLink": MessageLookupByLibrary.simpleMessage("लिंक फिर से भेजें"),
    "authResendLinkIn": m7,
    "authResetCreateAccount": MessageLookupByLibrary.simpleMessage(
      "खाता बनाएँ",
    ),
    "authResetSentTo": m8,
    "authResetSubtitle": MessageLookupByLibrary.simpleMessage(
      "साइन अप वाला ईमेल डालें, हम आपको रीसेट लिंक भेजेंगे।",
    ),
    "authResetTitle": MessageLookupByLibrary.simpleMessage(
      "अपना पासवर्ड रीसेट करें",
    ),
    "authSendResetLink": MessageLookupByLibrary.simpleMessage(
      "रीसेट लिंक भेजें",
    ),
    "authSending": MessageLookupByLibrary.simpleMessage("भेजा जा रहा है…"),
    "authShowPassword": MessageLookupByLibrary.simpleMessage("पासवर्ड दिखाएँ"),
    "authSignIn": MessageLookupByLibrary.simpleMessage("साइन इन करें"),
    "authSignInOrJoin": MessageLookupByLibrary.simpleMessage(
      "साइन इन करें या मुफ़्त जुड़ें",
    ),
    "authSignInSubtitle": m9,
    "authSignInTitle": m10,
    "authSignInWithApple": MessageLookupByLibrary.simpleMessage(
      "Apple से साइन इन करें",
    ),
    "authSigningIn": MessageLookupByLibrary.simpleMessage("साइन इन हो रहा है…"),
    "authSkipForNow": MessageLookupByLibrary.simpleMessage("अभी छोड़ें"),
    "authStampMember": MessageLookupByLibrary.simpleMessage("सदस्य"),
    "authStampPassport": m11,
    "authStampWelcome": MessageLookupByLibrary.simpleMessage("स्वागत है"),
    "authStartExploring": MessageLookupByLibrary.simpleMessage(
      "घूमना शुरू करें",
    ),
    "authTermsOfUse": MessageLookupByLibrary.simpleMessage("उपयोग की शर्तें"),
    "authUsesGoogle": MessageLookupByLibrary.simpleMessage(
      "यह खाता Google साइन-इन का उपयोग करता है।",
    ),
    "authVerifyBanner": MessageLookupByLibrary.simpleMessage(
      "कृपया अपना ईमेल सत्यापित करें — अपना इनबॉक्स देखें।",
    ),
    "authVerifyBody": m12,
    "authVerifySent": MessageLookupByLibrary.simpleMessage(
      "सत्यापन ईमेल भेज दिया गया। अपना इनबॉक्स देखें।",
    ),
    "authVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "अपना ईमेल सत्यापित करें",
    ),
    "authWelcomeBackSubtitle": MessageLookupByLibrary.simpleMessage(
      "उसी ईमेल और पासवर्ड से साइन इन करें जिससे आपने साइन अप किया था।",
    ),
    "authWelcomeBackTitle": MessageLookupByLibrary.simpleMessage(
      "फिर से स्वागत है",
    ),
    "authWelcomeBody": m13,
    "authWelcomeGreeting": m14,
    "authWelcomeGreetingNoName": m15,
    "authWrongCredentials": MessageLookupByLibrary.simpleMessage(
      "ईमेल या पासवर्ड गलत है।",
    ),
    "avenueKShop": MessageLookupByLibrary.simpleMessage("एवेन्यू K शॉप"),
    "avenueKShopHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "avenueKShopLocation": MessageLookupByLibrary.simpleMessage(
      "156, जालान अंपांग, कुआलालंपुर सिटी सेंटर, 50450 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "avenueKShopWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.avenuek.com.my/",
    ),
    "backpackersLodge": MessageLookupByLibrary.simpleMessage("बैकपैकर लॉज"),
    "bangsar": MessageLookupByLibrary.simpleMessage("बांगसर"),
    "bangsarDescription": MessageLookupByLibrary.simpleMessage(
      "बांगसर और मिड वैली में फैशनेबल बार्स, पब्स, और कॉकटेल लाउंज होते हैं। ज्यादातर नाइटलाइफ स्पॉट्स बांगसर बारू के जालान तेलावी के आसपास केंद्रित हैं।",
    ),
    "bangsarSouth": MessageLookupByLibrary.simpleMessage("बांगसर साउथ"),
    "bangsarSouthDescription": MessageLookupByLibrary.simpleMessage(
      "यदि आप KL के व्यस्त और हलचल वाले शहर के केंद्र से थोड़ा बाहर रहना पसंद करते हैं...",
    ),
    "bangunanSulaimanDescription": MessageLookupByLibrary.simpleMessage(
      "बंगुनन सुलैमान एक ब्रिटिश औपनिवेशिक स्मारक है जिसे 1933 में बनाया गया था, जो अपनी शरिया अदालत की मेजबानी के लिए प्रसिद्ध है...",
    ),
    "bars": MessageLookupByLibrary.simpleMessage("बार्स"),
    "baskInHistory": MessageLookupByLibrary.simpleMessage(
      "राष्ट्रीय संग्रहालय में इतिहास का आनंद लें",
    ),
    "batuCavesTemple": MessageLookupByLibrary.simpleMessage("बातू केव्स मंदिर"),
    "batuCavesTempleLocation": MessageLookupByLibrary.simpleMessage(
      "गोम्बाक, 68100 बातू केव्स, सेलांगोर",
    ),
    "beyondKL": MessageLookupByLibrary.simpleMessage("KL के परे"),
    "bijanBar": MessageLookupByLibrary.simpleMessage("बिजान बार और रेस्तरां"),
    "bijanBarHours": MessageLookupByLibrary.simpleMessage(
      "दोपहर 12:00 बजे - रात 11:00 बजे (रोजाना)",
    ),
    "bijanBarLocation": MessageLookupByLibrary.simpleMessage(
      "नं. 3, जालान सीलोन, बुकिट सीलोन, 50200 कुआलालंपुर",
    ),
    "blog": MessageLookupByLibrary.simpleMessage("ब्लॉग"),
    "bookmarks": MessageLookupByLibrary.simpleMessage("बुकमार्क्स"),
    "brogaHill": MessageLookupByLibrary.simpleMessage("ब्रोगा हिल, सेमेनीह"),
    "brogaHillContent": MessageLookupByLibrary.simpleMessage(
      "ब्रोगा हिल, जिसे स्थानीय लोग \'बुकिट लालंग\' के नाम से जानते हैं, का नाम यहाँ उगने वाली \'लालंग\' घास के नाम पर रखा गया है। यह 400 मीटर ऊँची पहाड़ी सेमेनीह में टिटिवांगसा रेंज के किनारे पर स्थित है, जो कुआलालंपुर से 40 मिनट की दूरी पर है। इसके शानदार दृश्य, खासकर सुबह के समय, स्थानीय लोगों और पर्यटकों में प्रसिद्ध हैं। यह अपनी आसान पैदल पहुँच के कारण भी लोकप्रिय है। नए लोगों के लिए, पहली चोटी पर चढ़ना चुनौतीपूर्ण हो सकता है, लेकिन मदद के लिए पेड़ों से रस्सियाँ बंधी हुई हैं। शिखर पर मिलने वाला दृश्य आपके प्रयासों का शानदार इनाम होगा।",
    ),
    "buddhistMahaViharaTemple": MessageLookupByLibrary.simpleMessage(
      "बौद्ध महा विहार मंदिर",
    ),
    "buddhistMahaViharaTempleHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:00 बजे - दोपहर 2:00 बजे / शाम 5:00 बजे - रात 9:00 बजे (रोजाना)",
    ),
    "buddhistMahaViharaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "123 जालान बर्हाला, ब्रिकफील्ड्स, कुआलालंपुर",
    ),
    "buddhistTao": MessageLookupByLibrary.simpleMessage("बौद्ध/ताओ"),
    "budgetHotels": MessageLookupByLibrary.simpleMessage("बजट होटल"),
    "bukitBintang": MessageLookupByLibrary.simpleMessage("बुकिट बिंटांग"),
    "bukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "यदि आप कुआलालंपुर के अद्भुत शॉपिंग, डाइनिंग और मनोरंजन के केंद्र में रहना चाहते हैं, तो बुकिट बिंटांग क्षेत्र एक बढ़िया स्थान है...",
    ),
    "bukitTinggi": MessageLookupByLibrary.simpleMessage("बुकित टिंग्गी, पहांग"),
    "bukitTinggiContent": MessageLookupByLibrary.simpleMessage(
      "कोलमार ट्रॉपिकल एक \'फ्रेंच-थीम\' वाला गाँव और होटल है, जो मलेशिया के बुकित टिंग्गी, पहांग में स्थित है। यह 80 एकड़ प्राकृतिक जंगल में 2,600 फीट (790 मीटर) की ऊंचाई पर स्थित है। इसका डिज़ाइन फ्रांस के अलसास क्षेत्र के कोलमार शहर से प्रेरित है। गर्म और उमस भरे वातावरण में रोमांचक अनुभवों के बाद खुली बालकनी में बैठकर ताज़ा चाय पीते हुए या ताज़ी क्रीम लगी स्ट्रॉबेरी का आनंद लेते हुए पहाड़ी रिसॉर्ट में एक शांतिपूर्ण प्रवास से अधिक आरामदायक कुछ नहीं हो सकता।",
    ),
    "bunk_bilik": MessageLookupByLibrary.simpleMessage(
      "बंक और बिलिक@स्री पेतालिंग",
    ),
    "bunk_contact": MessageLookupByLibrary.simpleMessage("+603-9054 0040"),
    "bunk_description": MessageLookupByLibrary.simpleMessage(""),
    "bunk_location": MessageLookupByLibrary.simpleMessage(
      "No, 9, Jalan Radin Bagus, Bandar Baru Sri Petaling, 57000 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "bunk_website": MessageLookupByLibrary.simpleMessage(""),
    "cachedDataMessage": MessageLookupByLibrary.simpleMessage(
      "कैश्ड डेटा दिखाया जा रहा है",
    ),
    "cafes": MessageLookupByLibrary.simpleMessage("कैफे"),
    "cameronHighland": MessageLookupByLibrary.simpleMessage(
      "कैमरन हाइलैंड, पहांग",
    ),
    "cameronHighlandContent": MessageLookupByLibrary.simpleMessage(
      "कैमरन हाइलैंड्स मलेशिया का सबसे लोकप्रिय पहाड़ी रिसॉर्ट है, जहां हल्की जलवायु होती है, दिन में तापमान लगभग 25°C और रात में औसतन 18°C होता है। यह तीन शहरों में विभाजित है: तानाह राटा, ब्रिंचांग और रिंगलेट। औपनिवेशिक काल में ब्रिटिशों ने यहां की उपजाऊ पहाड़ियों पर चाय उगाई, जो आज भी स्थानीय लोग करते हैं। तब से यह मलेशिया का सबसे बड़ा चाय निर्यातक बन गया है। चाय के अलावा, कैमरन महाद्वीपीय पेड़, फल और सब्जियों की खेती के लिए भी आदर्श है।",
    ),
    "career_opportunity": MessageLookupByLibrary.simpleMessage(
      "Career Opportunity",
    ),
    "centralMarketDescription": MessageLookupByLibrary.simpleMessage(
      "सेंट्रल मार्केट, 1892 में बनाया गया था, यह स्थानीय हस्तशिल्प के लिए प्रसिद्ध एक लोकप्रिय पर्यटन स्थल है...",
    ),
    "changkatBukitBintang": MessageLookupByLibrary.simpleMessage(
      "चांगकाट, बुकिट बिंटांग",
    ),
    "changkatBukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "चांगकाट बुकिट बिंटांग थीम नाइट्स, डीजे, और लाइव बैंड शो के साथ एक रोमांचक नाइटलाइफ प्रदान करता है।",
    ),
    "chulan_contact": MessageLookupByLibrary.simpleMessage("+603-2688 9688"),
    "chulan_description": MessageLookupByLibrary.simpleMessage(""),
    "chulan_location": MessageLookupByLibrary.simpleMessage(
      "5, Jalan Conlay, Kuala Lumpur, 50450 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "chulan_website": MessageLookupByLibrary.simpleMessage(""),
    "click": MessageLookupByLibrary.simpleMessage("क्लिक"),
    "clickHereToClaim": MessageLookupByLibrary.simpleMessage(
      "दावा करने के लिए यहाँ क्लिक करें",
    ),
    "connaughtNightMarket": MessageLookupByLibrary.simpleMessage(
      "कोनौट नाइट मार्केट",
    ),
    "connaughtNightMarketDescription": MessageLookupByLibrary.simpleMessage(
      "चीनी स्ट्रीट फूड के लिए प्रसिद्ध, कोनौट नाइट मार्केट स्थानीय मिठाईयों, स्नैक्स और बहुत कुछ प्रदान करता है।",
    ),
    "connaughtNightMarketLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, जालान सेर्दास, तमन कोनौट, 56000 कुआलालंपुर",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("संपर्क करें"),
    "contactUs": MessageLookupByLibrary.simpleMessage("संपर्क करें"),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Google के साथ जारी रखें",
    ),
    "currencyDescription": MessageLookupByLibrary.simpleMessage(
      "मलेशिया की मुद्रा इकाई दो भागों में विभाजित है। कागजी मुद्रा के लिए रिंगिट मलेशिया (RM) का उपयोग किया जाता है। इसके विभिन्न मूल्यवर्ग हैं: RM1, RM5, RM10, RM20, RM50, और RM100। जबकि सिक्कों को सेन (सेंट्स) कहा जाता है। इसके मूल्यवर्ग हैं: 5 सेन, 10 सेन, 20 सेन, और 50 सेन।",
    ),
    "currencyTitle": MessageLookupByLibrary.simpleMessage("मुद्रा"),
    "dark": MessageLookupByLibrary.simpleMessage("????"),
    "dataranMerdekaDescription": MessageLookupByLibrary.simpleMessage(
      "दातारन मर्डेका, जिसे मर्डेका स्क्वायर के नाम से भी जाना जाता है, KL का सबसे प्रसिद्ध स्थल है...",
    ),
    "december": MessageLookupByLibrary.simpleMessage("दिसंबर"),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage(
      "मेरा खाता हटाएँ",
    ),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage("हटाएँ"),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "आपका खाता हमेशा के लिए हटा दिया जाएगा। इसे पूर्ववत नहीं किया जा सकता।",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "अपना खाता हटाएँ?",
    ),
    "deleteAccountDeleting": MessageLookupByLibrary.simpleMessage(
      "आपका खाता हटाया जा रहा है…",
    ),
    "deleteAccountDone": MessageLookupByLibrary.simpleMessage(
      "आपका खाता हटा दिया गया है",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "आपका खाता हटाया नहीं जा सका। कृपया फिर से कोशिश करें।",
    ),
    "deleteAccountItemProfile": MessageLookupByLibrary.simpleMessage(
      "आपका खाता और प्रोफ़ाइल: नाम, ईमेल, आयु वर्ग, देश और रुचियाँ",
    ),
    "deleteAccountItemSignIn": MessageLookupByLibrary.simpleMessage(
      "ईमेल, Google या Apple से इस खाते में साइन इन",
    ),
    "deleteAccountKept": MessageLookupByLibrary.simpleMessage(
      "इस डिवाइस पर सहेजी गई यात्राएँ और बुकमार्क इसी डिवाइस पर रहेंगे।",
    ),
    "deleteAccountNewsletter": m16,
    "deleteAccountPasswordHelper": MessageLookupByLibrary.simpleMessage(
      "पुष्टि के लिए अपना पासवर्ड डालें।",
    ),
    "deleteAccountSessionExpired": MessageLookupByLibrary.simpleMessage(
      "आपका सत्र समाप्त हो गया है। कृपया फिर से साइन इन करें।",
    ),
    "deleteAccountWarningBody": MessageLookupByLibrary.simpleMessage(
      "खाता हटाने के बाद उसे वापस नहीं लाया जा सकता। सदस्य सुविधाएँ फिर से उपयोग करने के लिए आपको नया खाता बनाना होगा।",
    ),
    "deleteAccountWarningTitle": MessageLookupByLibrary.simpleMessage(
      "इसे पूर्ववत नहीं किया जा सकता",
    ),
    "deleteAccountWebLink": MessageLookupByLibrary.simpleMessage(
      "आप वेब पर भी अपना खाता हटा सकते हैं",
    ),
    "deleteAccountWhatHeading": MessageLookupByLibrary.simpleMessage(
      "क्या हटाया जाएगा",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "गलत पासवर्ड। कृपया फिर से कोशिश करें।",
    ),
    "dental": MessageLookupByLibrary.simpleMessage("दंत चिकित्सा"),
    "dentalPro": MessageLookupByLibrary.simpleMessage(
      "डेंटलप्रो (कुआलालंपुर, मलेशिया)",
    ),
    "dentalProHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 6:00 बजे (सोमवार - शनिवार)",
    ),
    "dentalProLocation": MessageLookupByLibrary.simpleMessage(
      "12, जालान श्री सेमांटन 1, दामनसारा हाइट्स, 50490 कुआलालंपुर",
    ),
    "dentalProPhone": MessageLookupByLibrary.simpleMessage("+603-2147 1111"),
    "dermatologist": MessageLookupByLibrary.simpleMessage("त्वचा रोग विशेषज्ञ"),
    "dermlaze": MessageLookupByLibrary.simpleMessage(
      "डर्मलेज़ स्किन लेज़र और एस्थेटिक्स सेंटर",
    ),
    "dermlazeHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - शाम 6:00 बजे (सोमवार - शनिवार)",
    ),
    "dermlazeLocation": MessageLookupByLibrary.simpleMessage(
      "75, जालान SS 21/60, दामनसारा उत्तमा, 47400 पेटलिंग जया, सेलांगोर",
    ),
    "description": MessageLookupByLibrary.simpleMessage("विवरण"),
    "details": MessageLookupByLibrary.simpleMessage("विवरण"),
    "drJaneClinic": MessageLookupByLibrary.simpleMessage("डॉ जेन क्लिनिक"),
    "drJaneClinicHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - शाम 7:00 बजे (सोमवार - शुक्रवार), सुबह 10:00 बजे - शाम 6:00 बजे (शनिवार - रविवार)",
    ),
    "drJaneClinicLocation": MessageLookupByLibrary.simpleMessage(
      "ट्रोपिकाना एवेन्यू, P01-09 (पहली मंजिल), पर्सियारन ट्रोपिकाना, PJU3, 47410 पेटलिंग जया, सेलांगोर",
    ),
    "ebook": MessageLookupByLibrary.simpleMessage("ई-बुक"),
    "email": MessageLookupByLibrary.simpleMessage("ईमेल"),
    "error": MessageLookupByLibrary.simpleMessage("एक त्रुटि हुई"),
    "errorLoadingData": MessageLookupByLibrary.simpleMessage(
      "डेटा लोड करने में त्रुटि",
    ),
    "errorLoadingVersion": MessageLookupByLibrary.simpleMessage(
      "संस्करण लोड करने में त्रुटि",
    ),
    "ethnologyMuseum": MessageLookupByLibrary.simpleMessage(
      "मलय विश्व की नृविज्ञान संग्रहालय",
    ),
    "ethnologyMuseumHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 5:00 बजे (मंगलवार - रविवार), सोमवार को बंद",
    ),
    "ethnologyMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "जालान दामनसारा, तासिक पर्दाना, 50480 कुआलालंपुर",
    ),
    "exploreAll": MessageLookupByLibrary.simpleMessage("सभी"),
    "exploreCategories": MessageLookupByLibrary.simpleMessage(
      "एक्सप्लोर श्रेणियाँ",
    ),
    "exploreEmpty": MessageLookupByLibrary.simpleMessage(
      "अभी यहाँ कुछ नहीं है। रीफ़्रेश करने के लिए नीचे खींचें।",
    ),
    "exploreKL": MessageLookupByLibrary.simpleMessage("KL का अन्वेषण करें"),
    "exploreLoadError": MessageLookupByLibrary.simpleMessage(
      "जगहें लोड नहीं हो सकीं। अपना कनेक्शन जाँचें और फिर से कोशिश करें।",
    ),
    "exploreMyTrip": MessageLookupByLibrary.simpleMessage("मेरी यात्रा"),
    "exploreOffline": MessageLookupByLibrary.simpleMessage(
      "आप ऑफ़लाइन हैं। सहेजी गई जगहें दिखाई जा रही हैं।",
    ),
    "exploreRetry": MessageLookupByLibrary.simpleMessage("फिर से कोशिश करें"),
    "extremeSports": MessageLookupByLibrary.simpleMessage("चरम खेल"),
    "federalTerritoryMosque": MessageLookupByLibrary.simpleMessage(
      "फेडरल टेरिटरी मस्जिद कुआलालंपुर",
    ),
    "federalTerritoryMosqueLocation": MessageLookupByLibrary.simpleMessage(
      "जालान सुल्तान मिज़ान ज़ैनल अबीदिन, सरकारी परिसर, कुआलालंपुर",
    ),
    "findUs": MessageLookupByLibrary.simpleMessage("हमें खोजें"),
    "forestEcoParkDescription": MessageLookupByLibrary.simpleMessage(
      "आपने बिल्कुल सही पढ़ा! तमन इको रिंबा कुआलालंपुर, जिसे अंग्रेजी में केएल फॉरेस्ट इको पार्क के नाम से भी जाना जाता है, मलेशिया के सबसे पुराने जंगलों में से एक, हुतन सिम्पन बुकित नानास में स्थित है। चाहे आप स्थानीय हों या बाहरी, आप जानते हैं कि यह एक अनिवार्य रूप से देखने लायक स्थान है!",
    ),
    "fraserHill": MessageLookupByLibrary.simpleMessage("फ्रेजर हिल, पहांग"),
    "fraserHillContent": MessageLookupByLibrary.simpleMessage(
      "फ्रेजर हिल, पेनिनसुला मलेशिया के मध्य क्षेत्र में स्थित पहांग राज्य में स्थित है। यह ठंडी छुट्टियों का रिसॉर्ट अपनी प्राकृतिक गतिविधियों और ठंडी जलवायु के लिए प्रसिद्ध है और मलेशिया के अंतिम पहाड़ी स्टेशनों में से एक है, जो ब्रिटिश औपनिवेशिक काल का प्रतीक है। बुकित फ्रेजर की औसत ऊंचाई 1,200 मीटर है, और इसका उच्चतम बिंदु टेलीकॉम के लूप पर समुद्र तल से 1,500 मीटर की ऊंचाई पर है। दिन में तापमान आमतौर पर 22°C से 28°C और रात में 16°C से 20°C के बीच रहता है।",
    ),
    "gentingHighlands": MessageLookupByLibrary.simpleMessage(
      "जेंटिंग हाइलैंड्स, पहांग",
    ),
    "gentingHighlandsContent": MessageLookupByLibrary.simpleMessage(
      "केएल से सिर्फ 45 मिनट की दूरी पर, जेंटिंग हाइलैंड्स एक ठंडी पहाड़ी स्टेशन है, जो ठंडी पहाड़ी हवा और 100 मिलियन साल पुराने शानदार वर्षावन से घिरा है। यदि आप शहरी जीवन की हलचल से दूर जाना चाहते हैं, तो जेंटिंग हाइलैंड्स में तीन और पांच सितारा होटलों की भरमार है, जिनमें रेस्तरां, सुविधाएँ, उत्कृष्ट सेवा और पहाड़ के सुंदर दृश्य वाले लक्जरी कमरे हैं।",
    ),
    "getAlertForNew": MessageLookupByLibrary.simpleMessage(
      "?? ?????, ????? ?? ????? ?? ??? ????? ????",
    ),
    "gettingAroundKL": MessageLookupByLibrary.simpleMessage(
      "KL के आसपास यात्रा",
    ),
    "gleneagles": MessageLookupByLibrary.simpleMessage(
      "ग्लेनईगल्स, कुआलालंपुर",
    ),
    "gleneaglesHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 5:00 बजे (सोमवार - शुक्रवार), सप्ताहांत में बंद",
    ),
    "gleneaglesLocation": MessageLookupByLibrary.simpleMessage(
      "ब्लॉक A और ब्लॉक B, 286 और 288, जालान अंपांग, काम्पुंग बेरंबंग, 50450 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "gleneaglesPhone": MessageLookupByLibrary.simpleMessage("603-2282 6800"),
    "grandCampbellHotel": MessageLookupByLibrary.simpleMessage(
      "द ग्रैंड कैंपबेल होटल KL",
    ),
    "grandCampbellHotelContact": MessageLookupByLibrary.simpleMessage(
      "+6011-1301 1300",
    ),
    "grandCampbellHotelLocation": MessageLookupByLibrary.simpleMessage(
      "ग्राउंड कैंपबेल कॉम्प्लेक्स, 98, जालान डैंग वांगी, 50100 कुआलालंपुर",
    ),
    "greetingAfternoon": MessageLookupByLibrary.simpleMessage("शुभ दोपहर"),
    "greetingEvening": MessageLookupByLibrary.simpleMessage("शुभ संध्या"),
    "greetingGuestName": MessageLookupByLibrary.simpleMessage("यात्री"),
    "greetingMorning": MessageLookupByLibrary.simpleMessage("सुप्रभात"),
    "greetingNight": MessageLookupByLibrary.simpleMessage("शुभ रात्रि"),
    "greetingWithName": m22,
    "guanDiTemple": MessageLookupByLibrary.simpleMessage("गुआन दी मंदिर"),
    "guanDiTempleHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:30 बजे - शाम 5:30 बजे (सप्ताह के दिन) / सप्ताहांत में बंद",
    ),
    "guanDiTempleLocation": MessageLookupByLibrary.simpleMessage(
      "168, जालान टुन एच एस ली, सिटी सेंटर, 50000 कुआलालंपुर",
    ),
    "guestBecomeMember": MessageLookupByLibrary.simpleMessage(
      "सदस्य बनें, यह मुफ़्त है",
    ),
    "guestDailyQuiz": MessageLookupByLibrary.simpleMessage("दैनिक KL क्विज़"),
    "guestEbooksFreeTitle": MessageLookupByLibrary.simpleMessage(
      "सभी ई-बुक मुफ़्त पढ़ें",
    ),
    "guestEbooksLabel": MessageLookupByLibrary.simpleMessage(
      "KL The Guide ई-बुक्स",
    ),
    "guestEbooksTitle": MessageLookupByLibrary.simpleMessage(
      "सभी ई-बुक्स अनलॉक करने के लिए साइन इन करें",
    ),
    "guestExplorerName": MessageLookupByLibrary.simpleMessage("एक्सप्लोरर"),
    "guestLockedEbooks": MessageLookupByLibrary.simpleMessage("लॉक ई-बुक्स"),
    "guestMemberPitch": MessageLookupByLibrary.simpleMessage(
      "जुड़ना मुफ़्त है। लैंडमार्क स्टैम्प और दैनिक क्विज़ जल्द आ रहे हैं।",
    ),
    "guestMembersOnly": MessageLookupByLibrary.simpleMessage("केवल सदस्य"),
    "guestMode": MessageLookupByLibrary.simpleMessage("अतिथि मोड"),
    "guestNotNow": MessageLookupByLibrary.simpleMessage("अभी नहीं"),
    "guestOpenForGuests": MessageLookupByLibrary.simpleMessage(
      "मेहमानों के लिए खुला",
    ),
    "guestOtherSignIn": MessageLookupByLibrary.simpleMessage(
      "साइन इन के अन्य विकल्प",
    ),
    "guestPassportLabel": MessageLookupByLibrary.simpleMessage("KL पासपोर्ट"),
    "guestPreviewHint": MessageLookupByLibrary.simpleMessage(
      "लॉक आइटम पर टैप करें",
    ),
    "guestPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "मुफ़्त और सदस्य पूर्वावलोकन",
    ),
    "guestReadEbooks": MessageLookupByLibrary.simpleMessage("ई-बुक पढ़ें"),
    "guestSearchHint": MessageLookupByLibrary.simpleMessage(
      "जगहें, खाना, इवेंट खोजें...",
    ),
    "guestSearchLabel": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर में खोजें",
    ),
    "guestSignInToUnlock": MessageLookupByLibrary.simpleMessage(
      "अनलॉक करने के लिए साइन इन करें",
    ),
    "guestUnlockFeature": m23,
    "healthcare": MessageLookupByLibrary.simpleMessage("स्वास्थ्य सेवा"),
    "heliLoungeBar": MessageLookupByLibrary.simpleMessage("हेली लाउंज बार"),
    "heliLoungeBarLocation": MessageLookupByLibrary.simpleMessage(
      "4 मेनारा KH, जालान सुल्तान इस्माइल, बुकिट बिंटांग, 50450 कुआलालंपुर",
    ),
    "hiking": MessageLookupByLibrary.simpleMessage("पैदल यात्रा"),
    "hillStation": MessageLookupByLibrary.simpleMessage("हिल स्टेशन"),
    "hindu": MessageLookupByLibrary.simpleMessage("हिंदू"),
    "historicalSites": MessageLookupByLibrary.simpleMessage("ऐतिहासिक स्थल"),
    "home": MessageLookupByLibrary.simpleMessage("होम"),
    "hotel_contact": MessageLookupByLibrary.simpleMessage("+603-2022 3333"),
    "hotel_description": MessageLookupByLibrary.simpleMessage(""),
    "hotel_location": MessageLookupByLibrary.simpleMessage(
      "17 और 19, Jalan Tun H S Lee, City Centre, 50000 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "hotel_website": MessageLookupByLibrary.simpleMessage(""),
    "hotels": MessageLookupByLibrary.simpleMessage("होटल"),
    "hours1000to600Daily": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 10:00 बजे - शाम 6:00 बजे (रोजाना)",
    ),
    "hours700to1000": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 7:00 बजे - रात 10:00 बजे",
    ),
    "hours700to600": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 7:00 बजे - शाम 6:00 बजे",
    ),
    "hours700to600Daily": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 7:00 बजे - शाम 6:00 बजे (रोजाना)",
    ),
    "hours830to530Weekdays": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 8:30 बजे - शाम 5:30 बजे (सोमवार - शुक्रवार)",
    ),
    "hours900to500Daily": MessageLookupByLibrary.simpleMessage(
      "समय: सुबह 9:00 बजे - शाम 5:00 बजे (रोजाना)",
    ),
    "ilhamBaruTowerDescription": MessageLookupByLibrary.simpleMessage(
      "इल्हाम बारू टॉवर एक 58-मंजिला गगनचुंबी इमारत है और KLCC क्षेत्र की तीसरी सबसे ऊँची इमारत है...",
    ),
    "isec": MessageLookupByLibrary.simpleMessage(
      "इंटरनेशनल स्पेशलिस्ट आई सेंटर",
    ),
    "isecHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:30 बजे - शाम 5:30 बजे (सोमवार - शुक्रवार), सुबह 8:30 बजे - दोपहर 1:00 बजे (शनिवार), रविवार को बंद",
    ),
    "isecLocation": MessageLookupByLibrary.simpleMessage(
      "सेंट्रेपॉइंट साउथ, लिंगकारन सैयद पुतरा, मिड वैली सिटी, 59200 कुआलालंपुर",
    ),
    "isecPhone": MessageLookupByLibrary.simpleMessage("+603-22848989"),
    "islands": MessageLookupByLibrary.simpleMessage("द्वीप"),
    "istanaNegara": MessageLookupByLibrary.simpleMessage("इस्ताना नेगारा"),
    "istanaNegaraHours": MessageLookupByLibrary.simpleMessage("24 घंटे"),
    "istanaNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "जालान तुआनकु अब्दुल हलीम, बुकिट दामनसारा, 50480 कुआलालंपुर",
    ),
    "jalanAlor": MessageLookupByLibrary.simpleMessage("जालान अलोर"),
    "jalanAlorLocation": MessageLookupByLibrary.simpleMessage(
      "बुकिट बिंटांग, कुआलालंपुर, संघीय क्षेत्र कुआलालंपुर",
    ),
    "jeramToi": MessageLookupByLibrary.simpleMessage(
      "जेराम तोई, नेगरी सेम्बिलन",
    ),
    "jeramToiContent": MessageLookupByLibrary.simpleMessage(
      "जेराम तोई जलप्रपात सेरेम्बान और कुआला केलावांग के बीच स्थित है। 1985 में स्थापित होने के बाद यह स्थान आरामदायक स्नान और पारिवारिक पिकनिक के लिए लोकप्रिय बन गया। ध्यान दें कि जेराम तोई का एक अलग निकास है जो हाईवे के माध्यम से संकेतित है। यहाँ टेंट, शौचालय, बारबेक्यू पिट्स और सीढ़ियों के साथ एक पक्का रास्ता है। सप्ताहांत में यह स्थान व्यस्त हो सकता है लेकिन सप्ताह के बाकी दिनों में शांत रहता है।",
    ),
    "jugraHill": MessageLookupByLibrary.simpleMessage("जुगरा हिल"),
    "jugraHillContent": MessageLookupByLibrary.simpleMessage(
      "जुगरा हिल के लाइटहाउस से पैराग्लाइडिंग का रोमांच महसूस करें। हवा की स्थिति के अनुसार, मार्च से सितंबर का समय इसे करने के लिए सबसे अच्छा माना जाता है।",
    ),
    "kasturiWalk": MessageLookupByLibrary.simpleMessage("कस्तूरी वॉक"),
    "kasturiWalkHours": MessageLookupByLibrary.simpleMessage("24 घंटे खुला"),
    "kasturiWalkLocation": MessageLookupByLibrary.simpleMessage(
      "जालान हांग कस्तुरी, सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "kkbParaglidingPark": MessageLookupByLibrary.simpleMessage(
      "केकेबी पैराग्लाइडिंग पार्क",
    ),
    "kkbParaglidingParkContent": MessageLookupByLibrary.simpleMessage(
      "जिनके दिल में रोमांच के लिए जगह है, उनके लिए कुआला कुबु बहारू सर्वश्रेष्ठ एडवेंचर स्पोर्ट्स का केंद्र है। हवा में उड़ते समय, आपको कुआला कुबु बहारू की खूबसूरत प्रकृति का हवाई दृश्य से आनंद लेने का सौभाग्य प्राप्त होगा।",
    ),
    "kl4Kids": MessageLookupByLibrary.simpleMessage("KL 4 बच्चों के लिए"),
    "kl4kids": MessageLookupByLibrary.simpleMessage("KL 4 किड्स"),
    "klArtScene": MessageLookupByLibrary.simpleMessage("KL आर्ट सीन"),
    "klAtAGlance": MessageLookupByLibrary.simpleMessage("KL @ एक नजर में"),
    "klDescription1": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर सिटी सेंटर (KL) अपनी ऊँची, भविष्यवादी गगनचुंबी इमारतों और आधुनिक संरचनाओं के लिए प्रसिद्ध है। फिर भी, KL का सबसे अच्छा अनुभव करने के लिए आपको इसकी सड़कों और गलियों से होकर गुजरना पड़ेगा। तभी आप हॉकर्स स्टॉल्स से उठती खाने की खुशबू और कुछ पुराने भवनों पर बने भित्तिचित्रों की सराहना कर पाएंगे। जितना अधिक आप चलेंगे, उतना ही आपको महसूस होगा कि KL सिर्फ कंक्रीट की गगनचुंबी इमारतें नहीं है, बल्कि यह एक वास्तुकला का अद्वितीय कार्य है। सड़कों पर धीरे-धीरे चलते हुए, आप KL के नज़ारों को बेहतर तरीके से देख सकेंगे।",
    ),
    "klDescription2": MessageLookupByLibrary.simpleMessage(
      "KL की स्थापना लगभग एक दुर्घटना थी। 1857 में, 87 चीनी खोजकर्ताओं का एक समूह टिन की तलाश में आया और क्लांग और गोम्बाक नदियों के मिलन बिंदु पर डेरा डाला। उन्होंने इस स्थान का नाम कुआलालंपुर रखा, जिसका अर्थ है \'कीचड़ वाला संगम\'।",
    ),
    "klHighlights": MessageLookupByLibrary.simpleMessage("KL मुख्य विशेषताएं"),
    "klMonorailDescription": MessageLookupByLibrary.simpleMessage(
      "KL मोनोरेल एक सरल और अच्छी तरह से जुड़ा हुआ ट्रेन सिस्टम है, जो कुआलालंपुर के परिवहन हब KL सेंट्रल और तितिवांगसा के बीच चलता है। यह कुआलालंपुर सिटी सेंटर और आंतरिक क्षेत्रों के बीच एक पुल के रूप में कार्य करता है। KL मोनोरेल सुबह 6:00 बजे से चालू होता है और रात 12:00 बजे बंद होता है। हेल्पलाइन: 03-2267 9888",
    ),
    "klMonorailTitle": MessageLookupByLibrary.simpleMessage("KL मोनोरेल"),
    "klRailwayStationDescription": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर रेलवे स्टेशन, इसकी मूरिश-शैली की डिज़ाइन के साथ, 2001 तक मुख्य रेलवे केंद्र था...",
    ),
    "klTower": MessageLookupByLibrary.simpleMessage(
      "मेनारा कुआलालंपुर/ KL टॉवर",
    ),
    "klTowerHours": MessageLookupByLibrary.simpleMessage(
      "सोमवार से शुक्रवार: सुबह 11:00 बजे - शाम 7:00 बजे, शनिवार और रविवार: सुबह 10:00 बजे - रात 10:00 बजे",
    ),
    "klTowerLocation": MessageLookupByLibrary.simpleMessage(
      "नं. 2 जालान पन्चक ऑफ जालान पी.रामली 50250 कुआलालंपुर",
    ),
    "klTowerMiniZoo": MessageLookupByLibrary.simpleMessage("KL टॉवर मिनी ज़ू"),
    "klTowerMiniZooHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 9:00 बजे (रोजाना)",
    ),
    "klTowerMiniZooLocation": MessageLookupByLibrary.simpleMessage(
      "ग्राउंड फ्लोर, मेनारा कुआलालंपुर, Jalan Puncak, 50250 कुआलालंपुर",
    ),
    "klUpsideDownHouse": MessageLookupByLibrary.simpleMessage(
      "KL अपसाइड डाउन हाउस",
    ),
    "klUpsideDownHouseHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "klUpsideDownHouseLocation": MessageLookupByLibrary.simpleMessage(
      "ऑफ, Jalan P Ramlee, &, Jalan Puncak, 50250 कुआलालंपुर",
    ),
    "klcc": MessageLookupByLibrary.simpleMessage("KLCC"),
    "klccDescription": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर में रहने के लिए सबसे लोकप्रिय क्षेत्र कुआलालंपुर सिटी सेंटर (KLCC) है...",
    ),
    "klccHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे से रात 10:00 बजे तक",
    ),
    "klccLocation": MessageLookupByLibrary.simpleMessage(
      "जालान अंपंग, गोल्डन ट्रायंगल, कुआलालंपुर सिटी सेंटर, 50088",
    ),
    "klccPark": MessageLookupByLibrary.simpleMessage("KLCC पार्क"),
    "klccParkLocation": MessageLookupByLibrary.simpleMessage(
      "जालान अंपंग, कुआलालंपुर सिटी सेंटर, 50088 कुआलालंपुर",
    ),
    "klinikPergigianBangsar": MessageLookupByLibrary.simpleMessage(
      "क्लिनिक पेर्गिगियन बांगसर डेंटल",
    ),
    "klinikPergigianBangsarHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 6:00 बजे (सोमवार - शुक्रवार), सुबह 9:00 बजे - शाम 5:00 बजे (शनिवार), सुबह 9:00 बजे - दोपहर 2:00 बजे (रविवार)",
    ),
    "klinikPergigianBangsarLocation": MessageLookupByLibrary.simpleMessage(
      "43-1, जालान तेलावी 3, बांगसर, 59100 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "klinikPergigianBangsarPhone": MessageLookupByLibrary.simpleMessage(
      "603-2282 6800",
    ),
    "kpjTawakkal": MessageLookupByLibrary.simpleMessage(
      "KPJ तवक्कल स्पेशलिस्ट हॉस्पिटल",
    ),
    "kpjTawakkalHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:00 बजे - शाम 6:00 बजे (सोमवार - शुक्रवार), सुबह 9:00 बजे - दोपहर 3:00 बजे (शनिवार)",
    ),
    "kpjTawakkalLocation": MessageLookupByLibrary.simpleMessage(
      "1, जालान पहांग बाराट, पेकलिलिंग, 53000 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "kpjTawakkalPhone": MessageLookupByLibrary.simpleMessage("603-2283 4567"),
    "ktmKomuterDescription": MessageLookupByLibrary.simpleMessage(
      "मलेशिया की सबसे पुरानी रेल प्रणाली, KTM को अधिकतर स्थानीय यात्रियों के लिए तैयार किया गया है बजाय पर्यटकों के। यह लंबी दूरी की यात्रा का एक सस्ता विकल्प प्रदान करता है। लाइनें दो भागों में विभाजित हैं: रावांग - पेलाबुहान क्लांग और बातू गुफाएं - सेरंबन। हेल्पलाइन: 03-2267 1200",
    ),
    "ktmKomuterTitle": MessageLookupByLibrary.simpleMessage("KTM कोम्यूटर"),
    "language": MessageLookupByLibrary.simpleMessage("भाषा"),
    "leoBackpackers": MessageLookupByLibrary.simpleMessage(
      "लेओ बैकपैकर @ सेंट्रल मार्केट",
    ),
    "leoBackpackersContact": MessageLookupByLibrary.simpleMessage(
      "+603-2031 1733",
    ),
    "leoBackpackersLocation": MessageLookupByLibrary.simpleMessage(
      "जालान हैंग कस्तूरी, सिटी सेंटर, 50000 कुआलालंपुर",
    ),
    "light": MessageLookupByLibrary.simpleMessage("?????"),
    "lincKL": MessageLookupByLibrary.simpleMessage("द लिंक KL"),
    "lincKLHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "lincKLLocation": MessageLookupByLibrary.simpleMessage(
      "लिंगकारन सैयद पुतरा, 59200 कुआलालंपुर",
    ),
    "lincKLWebsite": MessageLookupByLibrary.simpleMessage(
      "https://thelinckl.com.my/",
    ),
    "lisettesCafe": MessageLookupByLibrary.simpleMessage(
      "लिसेट्स कैफे और बेकरी",
    ),
    "lisettesCafeHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "lisettesCafeLocation": MessageLookupByLibrary.simpleMessage(
      "नं. 8, जालान केमुजा, बांगसर, 59000 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("लोड हो रहा है..."),
    "loadingData": MessageLookupByLibrary.simpleMessage(
      "डेटा लोड हो रहा है...",
    ),
    "location": MessageLookupByLibrary.simpleMessage("स्थान"),
    "locationCityCentre": MessageLookupByLibrary.simpleMessage(
      "स्थान: सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "locationIlhamTower": MessageLookupByLibrary.simpleMessage(
      "स्थान: इल्हाम टॉवर, 8, Jalan Binjai, 50450 कुआलालंपुर",
    ),
    "locationIstanaNegara": MessageLookupByLibrary.simpleMessage(
      "स्थान: Jalan Istana, 50460 कुआलालंपुर",
    ),
    "locationJalanHangKasturi": MessageLookupByLibrary.simpleMessage(
      "स्थान: No. 10, 1st-3rd फ्लोर, Jalan Hang Kasturi",
    ),
    "locationJalanRaja": MessageLookupByLibrary.simpleMessage(
      "स्थान: Jalan Raja, सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "locationKampungAttap": MessageLookupByLibrary.simpleMessage(
      "स्थान: Kampung Attap, 50000 कुआलालंपुर",
    ),
    "locationParliamentRoad": MessageLookupByLibrary.simpleMessage(
      "स्थान: Perdana Botanical Garden, Jalan Parlimen, 50480 कुआलालंपुर",
    ),
    "locationSultanHishamuddin": MessageLookupByLibrary.simpleMessage(
      "स्थान: Jalan Sultan Hishamuddin, Kampung Attap, 50000 कुआलालंपुर",
    ),
    "lrtDescription": MessageLookupByLibrary.simpleMessage(
      "लाइट रेल ट्रांज़िट (LRT) सार्वजनिक रेल परिवहन के सबसे सामान्य साधनों में से एक है। LRT को दो लाइनों में विभाजित किया गया है: अंपांग/श्री पेटलिंग और केलाना जया। यदि आप कुआलालंपुर सिटी सेंटर से दूर किसी स्थान की यात्रा करने की सोच रहे हैं, तो यह सबसे अच्छा साधन है। हेल्पलाइन: 03-7885 2585",
    ),
    "lrtTitle": MessageLookupByLibrary.simpleMessage(
      "लाइट रेल ट्रांज़िट (LRT)",
    ),
    "manjaOldMalaya": MessageLookupByLibrary.simpleMessage("मंजा ओल्ड मलाया"),
    "manjaOldMalayaHours": MessageLookupByLibrary.simpleMessage(
      "दोपहर 12:00 बजे - रात 12:00 बजे (रोजाना)",
    ),
    "manjaOldMalayaLocation": MessageLookupByLibrary.simpleMessage(
      "6, लोरोन राजा चुलान, कुआलालंपुर, 50250 कुआलालंपुर",
    ),
    "manjakaki": MessageLookupByLibrary.simpleMessage("मंजाकाकी"),
    "manjakakiHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "manjakakiLocation": MessageLookupByLibrary.simpleMessage(
      "मिड वैली मेगामॉल, लॉट नं.2, LG, 59, लिंगकारन सैयद पुतरा, मिड वैली सिटी, 59200 कुआलालंपुर",
    ),
    "mantananiIsland": MessageLookupByLibrary.simpleMessage("मंतानानी द्वीप"),
    "mantananiIslandContent": MessageLookupByLibrary.simpleMessage(
      "सबा में कोटा बेलुद के पास, मंतानानी द्वीप बोर्नियो के कुछ बेहतरीन डाइविंग स्थलों की पेशकश करता है। स्नॉर्कलर्स और डाइवर्स समुद्र घोड़ों और स्टिंगरे के साथ तैरने के लिए राजधानी से डे ट्रिप पर आते हैं। स्कूबा-प्रमाणित व्यक्ति 20 से अधिक स्थानों पर गोता लगा सकते हैं, जिसमें तीन जहाज़ मलबे शामिल हैं। दक्षिण चीन सागर में कुछ घंटे बिताने के बाद, बोर्नियो के प्रसिद्ध सूर्यास्त का आनंद लें और सफेद रेत के प्राचीन समुद्र तटों पर आराम करें।",
    ),
    "marinisOn57": MessageLookupByLibrary.simpleMessage("मारिनिस ऑन 57"),
    "marinisOn57Location": MessageLookupByLibrary.simpleMessage(
      "57 मेनारा 3 पेट्रोनास पर्सियारन, कुआलालंपुर सिटी सेंटर, 50088 कुआलालंपुर",
    ),
    "masjidAbdullahHukum": MessageLookupByLibrary.simpleMessage(
      "मस्जिद जमेक अब्दुल्लाह हुकुम - KL इको सिटी",
    ),
    "masjidAbdullahHukumLocation": MessageLookupByLibrary.simpleMessage(
      "59200 कुआलालंपुर, संघीय क्षेत्र कुआलालंपुर",
    ),
    "masjidAlBukhari": MessageLookupByLibrary.simpleMessage("मस्जिद अल बुखारी"),
    "masjidAlBukhariLocation": MessageLookupByLibrary.simpleMessage(
      "1, जालान हांग तुआह, बुकिट बिंटांग, 55200 कुआलालंपुर",
    ),
    "masjidAlFirdaus": MessageLookupByLibrary.simpleMessage("मस्जिद अल-फिरदौस"),
    "masjidAlFirdausLocation": MessageLookupByLibrary.simpleMessage(
      "जालान मस्जिद फिरदौस, जालान 1/42, सेगामबुट लुआर, 51200 कुआलालंपुर",
    ),
    "masjidAsySyakirin": MessageLookupByLibrary.simpleMessage(
      "मस्जिद अस्य-स्यकीरिन KLCC",
    ),
    "masjidAsySyakirinLocation": MessageLookupByLibrary.simpleMessage(
      "लॉट 41, सेक्शन, 58, जालान पिनांग, 50450 कुआलालंपुर",
    ),
    "masjidJamek": MessageLookupByLibrary.simpleMessage("मस्जिद जमेक"),
    "masjidJamekHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - दोपहर 12:30 बजे; दोपहर 2:30 बजे - शाम 4:00 बजे (शनिवार-गुरुवार) / शुक्रवार को बंद",
    ),
    "masjidJamekLocation": MessageLookupByLibrary.simpleMessage(
      "जालान टुन पराक, सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "masjidJamiulEhsan": MessageLookupByLibrary.simpleMessage(
      "मस्जिद जमीउल एहसान",
    ),
    "masjidJamiulEhsanLocation": MessageLookupByLibrary.simpleMessage(
      "जालान पहांग, तमन सेतपाक इंदाह जाया, 53000 कुआलालंपुर",
    ),
    "masjidNegara": MessageLookupByLibrary.simpleMessage("मस्जिद नेगारा"),
    "masjidNegaraHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - रात 11:00 बजे (शनिवार-गुरुवार) / दोपहर 2:45 बजे - शाम 6:00 बजे (शुक्रवार)",
    ),
    "masjidNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "जालान पर्दाना, तासिक पर्दाना, 50480 कुआलालंपुर",
    ),
    "maxwellHill": MessageLookupByLibrary.simpleMessage("मैक्सवेल हिल, पेराक"),
    "maxwellHillContent": MessageLookupByLibrary.simpleMessage(
      "कैमरन हाइलैंड्स मलेशिया का सबसे लोकप्रिय पहाड़ी रिसॉर्ट है, जहां हल्की जलवायु होती है, दिन में तापमान लगभग 25°C और रात में औसतन 18°C होता है। यह तीन शहरों में विभाजित है: तानाह राटा, ब्रिंचांग और रिंगलेट। औपनिवेशिक काल में ब्रिटिशों ने यहां की उपजाऊ पहाड़ियों पर चाय उगाई, जो आज भी स्थानीय लोग करते हैं। तब से यह मलेशिया का सबसे बड़ा चाय निर्यातक बन गया है। चाय के अलावा, कैमरन महाद्वीपीय पेड़, फल और सब्जियों की खेती के लिए भी आदर्श है।",
    ),
    "medicalTourism": MessageLookupByLibrary.simpleMessage("मेडिकल टूरिज़्म"),
    "merchantsLane": MessageLookupByLibrary.simpleMessage("मर्चेंट्स लेन"),
    "merchantsLaneHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "merchantsLaneLocation": MessageLookupByLibrary.simpleMessage(
      "150, जालान पेटालिंग, सिटी सेंटर, 50000 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "mercureKL": MessageLookupByLibrary.simpleMessage(
      "मर्क्योर कुआलालंपुर ग्लेनमारी",
    ),
    "mercureKLContact": MessageLookupByLibrary.simpleMessage("+603-5030 2888"),
    "mercureKLLocation": MessageLookupByLibrary.simpleMessage(
      "जालान कॉन्ट्रेक्टर U1/14, सेक्शन U1, 40150 शाह आलम, सेलांगोर",
    ),
    "miles_hotel": MessageLookupByLibrary.simpleMessage("1000 माइल्स होटल"),
    "mossyForest": MessageLookupByLibrary.simpleMessage(
      "मॉसी फॉरेस्ट, कैमरन हाइलैंड्स",
    ),
    "mossyForestContent": MessageLookupByLibrary.simpleMessage(
      "मॉसी फॉरेस्ट एक प्राकृतिक पारिस्थितिकी तंत्र है जो केवल कैमरन हाइलैंड्स और मलेशिया के अन्य पर्वत श्रृंखलाओं की ऊँचाई पर ही उगता है। हवा द्वारा प्रेरित बादल पेड़ों को निरंतर कोहरे और नमी में ढकते हैं, जो काई, फर्न, लिचेन और ऑर्किड के लिए एक आदर्श वातावरण प्रदान करते हैं। यह आर्द्र उष्णकटिबंधीय सदाबहार वन तितलियों, कृन्तकों, मेंढ़कों, पक्षियों और स्तनधारियों सहित विविध प्रकार की पहाड़ी प्रजातियों के लिए भी एक शरणस्थल का काम करता है।",
    ),
    "mountPulai": MessageLookupByLibrary.simpleMessage("माउंट पुलाई, जोहोर"),
    "mountPulaiContent": MessageLookupByLibrary.simpleMessage(
      "गुनुंग पुलाई जोहोर, मलेशिया की प्रायद्वीपीय भूमि में स्थित 654 मीटर ऊँचा पर्वत है। इसकी निकटता और आसान पहुँच के कारण यह सिंगापुरी और स्थानीय लोगों के बीच एक लोकप्रिय पर्वतारोहण स्थल है। गुनुंग पुलाई का शिखर सार्वजनिक नहीं है, क्योंकि इसे सेना द्वारा संरक्षित किया गया है और यहाँ दो संचार टावर हैं। माउंट पुलाई में 14.3 किलोमीटर का लूप ट्रेल है, जिसमें एक झरना और चुनौतीपूर्ण ट्रेकिंग है। इस ट्रेल का उपयोग कैंपिंग, साइक्लिंग, दौड़ने और प्रकृति की सैर के लिए भी किया जाता है।",
    ),
    "mrtDescription": MessageLookupByLibrary.simpleMessage(
      "मास रैपिड ट्रांज़िट (MRT) को दो लाइनों में विभाजित किया गया है; पहला सुंगाई बुलोह-काजंग लाइन है, जो 51 किलोमीटर लंबी है और इसके रास्ते में 31 स्टेशन हैं। सभी स्टेशन सुबह 6:00 बजे से चालू होते हैं। बंद होने का समय स्टेशन के आधार पर अलग-अलग हो सकता है। एकल यात्रा का शुल्क RM1.20 और उससे अधिक है। हेल्पलाइन: 1800-82-6868",
    ),
    "mrtTitle": MessageLookupByLibrary.simpleMessage(
      "मास रैपिड ट्रांज़िट (MRT)",
    ),
    "museumOfAsianArts": MessageLookupByLibrary.simpleMessage(
      "एशियाई कला संग्रहालय",
    ),
    "museumOfAsianArtsHours": MessageLookupByLibrary.simpleMessage(
      "सोमवार - गुरुवार: सुबह 8:30 बजे - शाम 5:00 बजे, शुक्रवार: सुबह 8:30 बजे - शाम 5:00 बजे",
    ),
    "museumOfAsianArtsLocation": MessageLookupByLibrary.simpleMessage(
      "जालान इल्मु, 50603 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "museums": MessageLookupByLibrary.simpleMessage("संग्रहालय"),
    "muslim": MessageLookupByLibrary.simpleMessage("मुस्लिम"),
    "mustVisit": MessageLookupByLibrary.simpleMessage("आवश्यक यात्रा"),
    "nasiLemakDescription": MessageLookupByLibrary.simpleMessage(
      "नसी लेमक एक सुगंधित चावल है जिसे पारंपरिक रूप से नारियल के दूध और पांदान पत्तियों में पकाया जाता है और इसे मसालेदार सांबल, खीरे, तली हुई एंकोवी, अंडे और तले हुए मूंगफली के साथ परोसा जाता है। यह गर्म-गर्म तेह तारिक के गिलास के साथ सबसे अच्छा लगता है। अधिकांश दुकानों या स्टॉल में अन्य विकल्प भी होते हैं, जैसे चिकन या बीफ रेंडंग, तला हुआ चिकन, प्रॉन सांबल और बहुत कुछ।",
    ),
    "nationalArtGallery": MessageLookupByLibrary.simpleMessage(
      "राष्ट्रीय कला दीर्घा",
    ),
    "nationalArtGalleryHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - शाम 4:00 बजे (मंगलवार - रविवार), सोमवार को बंद",
    ),
    "nationalArtGalleryLocation": MessageLookupByLibrary.simpleMessage(
      "नं. 2, जालान टेमेरलोह, तितिवांगसा, 53200 कुआलालंपुर",
    ),
    "nationalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "मलेशिया के इतिहास और संस्कृति के बारे में अधिक जानने और मलय घरों, शादी के दृश्यों और शिकार प्रदर्शनों की प्रतिकृतियों को देखने के लिए। स्थानीय वाद्ययंत्र और राष्ट्रीय परिधान भी प्रदर्शित किए जाएंगे। संग्रहालय में स्थायी प्रदर्शनों के साथ-साथ, अस्थायी प्रदर्शनियां भी होंगी, जो साल भर घूमेंगी और केंद्रीय हॉल में स्थित होंगी।",
    ),
    "next": MessageLookupByLibrary.simpleMessage("अगला"),
    "nightLife": MessageLookupByLibrary.simpleMessage("नाइट लाइफ"),
    "nightMarket": MessageLookupByLibrary.simpleMessage("नाइट मार्केट"),
    "nightOutDescription": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर एक जीवंत शहर है जहाँ अद्भुत रात्रि जीवन है। KL के रात्रि जीवन का अनुभव करने के लिए बंसार या चांगकट बुकित बिन्तांग पर जाएँ। इन स्थानों पर चुनने के लिए कई बार हैं, और उनके अपने कॉकटेल बार और डीजे हैं जो पूरी रात संगीत बजाते रहते हैं। अद्वितीय रेस्तरां, आधुनिक बार, ट्रेंडी नाइटक्लब और शानदार कराओके स्थानों के साथ, हर किसी के लिए कुछ न कुछ है।",
    ),
    "noEventsFound": MessageLookupByLibrary.simpleMessage("कोई घटना नहीं मिली"),
    "noEventsThisMonth": MessageLookupByLibrary.simpleMessage(
      "इस महीने कोई घटना नहीं है",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("???????"),
    "november": MessageLookupByLibrary.simpleMessage("नवंबर"),
    "october": MessageLookupByLibrary.simpleMessage("अक्टूबर"),
    "onboardingGetStarted": MessageLookupByLibrary.simpleMessage("शुरू करें"),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("आगे"),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("छोड़ें"),
    "onboardingSlide1Body": m24,
    "onboardingSlide1Title": m25,
    "onboardingSlide2Body": MessageLookupByLibrary.simpleMessage(
      "Explore में जगहें खोजें, विवरण देखें और उन्हें मेरी यात्रा में जोड़ें, दिन-ब-दिन, समय और रिमाइंडर के साथ।",
    ),
    "onboardingSlide2Title": m26,
    "onboardingSlide3Body": m27,
    "onboardingSlide3Title": MessageLookupByLibrary.simpleMessage(
      "गाइड पढ़ें, Travel Buddy से पूछें",
    ),
    "onboardingSlideOf": m28,
    "open24Hours": MessageLookupByLibrary.simpleMessage(
      "24 घंटे खुला (रोजाना)",
    ),
    "operatingHours": MessageLookupByLibrary.simpleMessage("खुलने का समय"),
    "ophthalmologist": MessageLookupByLibrary.simpleMessage("नेत्र विशेषज्ञ"),
    "others": MessageLookupByLibrary.simpleMessage("अन्य"),
    "ourArtProjects": MessageLookupByLibrary.simpleMessage(
      "OUR आर्टप्रोजेक्ट्स (द झोंगशान बिल्डिंग)",
    ),
    "ourArtProjectsHours": MessageLookupByLibrary.simpleMessage(
      "मंगलवार - शनिवार: सुबह 11:00 बजे - शाम 7:00 बजे, रविवार और सोमवार को बंद",
    ),
    "ourArtProjectsLocation": MessageLookupByLibrary.simpleMessage(
      "80A, जालान रोटान, काम्पुंग अट्टाप, 50460 कुआलालंपुर",
    ),
    "ourCompany": MessageLookupByLibrary.simpleMessage("हमारी कंपनी"),
    "ourCompanyDescription": MessageLookupByLibrary.simpleMessage(
      "KL द गाइड एक त्रैमासिक गाइडबुक है, जो पहली बार अगस्त 2007 में प्रकाशित हुई थी। हम एक मुफ्त यात्रा गाइडबुक हैं जो यात्रियों को मलेशिया की राजधानी, कुआलालंपुर के आसपास की यात्रा योजनाएं बनाने में मदद करती है। KL द गाइड में यात्रा युक्तियाँ, अन्वेषण के स्थान, बच्चों के अनुकूल स्थान, होटल, और भी बहुत कुछ शामिल है। KL द गाइड के साथ, शहर को नेविगेट करना आसान हो जाता है।",
    ),
    "ozmosisSpa": MessageLookupByLibrary.simpleMessage(
      "ओज़मोसिस हेल्थ और डे स्पा",
    ),
    "ozmosisSpaHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 9:00 बजे (सोमवार-सुबह)",
    ),
    "ozmosisSpaLocation": MessageLookupByLibrary.simpleMessage(
      "16-1, जालान तेलावी 2, बांगसर, 59100 कुआलालंपुर",
    ),
    "pangkorIsland": MessageLookupByLibrary.simpleMessage("पंगकोर द्वीप"),
    "pangkorIslandContent": MessageLookupByLibrary.simpleMessage(
      "यदि आप बिना पर्यटकों वाली जगह की तलाश में हैं, तो पंगकोर द्वीप का दौरा करें। पेराक के तट के पास स्थित, इस द्वीप में खाली समुद्र तट, साफ पानी और एक घना जंगल है जो केंद्र को देखता है। आगंतुकों को ताड़ के पेड़ों के नीचे किसी अन्य व्यक्ति के बिना धूप सेंकने का अवसर मिलता है। साथ ही, औपनिवेशिक डच किले का दौरा करें और एक पारंपरिक लकड़ी के घाट की तस्वीरें लें।",
    ),
    "panoramaHill": MessageLookupByLibrary.simpleMessage(
      "पैनोरमा हिल, सुंगाई लेम्बिंग",
    ),
    "panoramaHillContent": MessageLookupByLibrary.simpleMessage(
      "पैनोरमा हिल सुंगाई लेम्बिंग में स्थित है, जो कुआंटान से 45 किलोमीटर उत्तर-पश्चिम में है। 271 मीटर की ऊँचाई के साथ, इसमें केवल एक ही चढ़ाई का मार्ग है। सीढ़ियों से शुरुआत करें और ऊपर की ओर बढ़ें। इस मार्ग की विशेषता सीढ़ियाँ हैं, जिनमें रेलिंग लगी हुई है। केवल कुछ छोटे खंडों में सीढ़ियाँ नहीं हैं। पहाड़ी के शिखर पर पहुँचने के बाद, आसपास के शहर का एक सुंदर दृश्य दिखाई देता है। आमतौर पर पैनोरमा हिल पर चढ़ने में 30 से 45 मिनट का समय लगता है।",
    ),
    "parks": MessageLookupByLibrary.simpleMessage("पार्क्स"),
    "penangNationalPark": MessageLookupByLibrary.simpleMessage(
      "पेनांग राष्ट्रीय उद्यान, पेनांग",
    ),
    "penangNationalParkContent": MessageLookupByLibrary.simpleMessage(
      "यह मलेशिया का सबसे छोटा राष्ट्रीय उद्यान है, जिसका क्षेत्रफल 23 वर्ग किलोमीटर है, लेकिन इसके समुद्र तटीय जंगलों में चाँदी के रंग वाले पत्तों वाले बंदर, उड़ने वाले लंगूर, तेंदुआ बिल्ली और कई प्रकार के छिपकली, उभयचर और सरीसृप जीव हैं। जंगल की सैर और सुनहरे रेत वाले शांत समुद्र तटों की नाव यात्रा जैसी गतिविधियाँ एक दिन भर का कार्यक्रम बना सकती हैं। उद्यान में दो मुख्य ट्रेकिंग मार्ग हैं: एक जो आपको तट के साथ मंकी बीच तक ले जाता है, और दूसरा जो आपको पहाड़ों और जंगल के माध्यम से अधिक अलग-थलग समुद्र तटों तक ले जाता है, जहाँ कछुआ संरक्षण केंद्र स्थित है।",
    ),
    "petalingStreet": MessageLookupByLibrary.simpleMessage("पेटालिंग स्ट्रीट"),
    "petalingStreetDescription": MessageLookupByLibrary.simpleMessage(
      "पेटालिंग स्ट्रीट रात के बाद एक जीवंत नाइट मार्केट में बदल जाता है, जहाँ कई नाइटलाइफ हॉटस्पॉट्स और मनोरंजन की पेशकश होती है।",
    ),
    "petalingStreetHours": MessageLookupByLibrary.simpleMessage(
      "24 घंटे खुला (रोजाना)",
    ),
    "petalingStreetLocation": MessageLookupByLibrary.simpleMessage(
      "जालान पेटालिंग, सिटी सेंटर, 50000 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "petrosainsKlcc": MessageLookupByLibrary.simpleMessage("पेट्रोसाइन्स KLCC"),
    "petrosainsKlccHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:30 बजे - शाम 5:30 बजे (मंगलवार - रविवार)",
    ),
    "petrosainsKlccLocation": MessageLookupByLibrary.simpleMessage(
      "लेवल 4, सुरिया KLCC, PETRONAS ट्विन टावर्स, कुआलालंपुर सिटी सेंटर, 50088, कुआलालंपुर",
    ),
    "phone": MessageLookupByLibrary.simpleMessage("फोन"),
    "pickALanguage": MessageLookupByLibrary.simpleMessage("एक भाषा चुनें"),
    "placeAddToTrip": MessageLookupByLibrary.simpleMessage(
      "मेरी यात्रा में जोड़ें",
    ),
    "placeAddedToDay": m29,
    "placeAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "पहले से जुड़ा है",
    ),
    "placeAlreadyInDay": m30,
    "placeBack": MessageLookupByLibrary.simpleMessage("वापस"),
    "placeChooseDay": MessageLookupByLibrary.simpleMessage(
      "किस दिन में जोड़ें?",
    ),
    "placeClosed": MessageLookupByLibrary.simpleMessage("बंद है"),
    "placeDayCount": m31,
    "placeNewDay": MessageLookupByLibrary.simpleMessage("नया दिन"),
    "placeOpenInMaps": MessageLookupByLibrary.simpleMessage("मैप्स में खोलें"),
    "placeOpenNow": MessageLookupByLibrary.simpleMessage("अभी खुला है"),
    "placePhotoOf": m32,
    "placeRemovedToast": MessageLookupByLibrary.simpleMessage(
      "सहेजे गए से हटाया गया",
    ),
    "placeSave": MessageLookupByLibrary.simpleMessage("जगह सहेजें"),
    "placeSavedToast": MessageLookupByLibrary.simpleMessage("सहेजा गया"),
    "placeUnsave": MessageLookupByLibrary.simpleMessage("सहेजे गए से हटाएँ"),
    "placeViewTrip": MessageLookupByLibrary.simpleMessage("यात्रा देखें"),
    "placesOfWorship": MessageLookupByLibrary.simpleMessage("उपासना स्थल"),
    "placesToShop": MessageLookupByLibrary.simpleMessage("खरीदारी के स्थान"),
    "placesToStay": MessageLookupByLibrary.simpleMessage("रहने के स्थान"),
    "plasticSurgery": MessageLookupByLibrary.simpleMessage("प्लास्टिक सर्जरी"),
    "pods_contact": MessageLookupByLibrary.simpleMessage("+603-2276 0858"),
    "pods_description": MessageLookupByLibrary.simpleMessage(""),
    "pods_hostel": MessageLookupByLibrary.simpleMessage(
      "पॉड्स द बैकपैकर्स होम और कैफे, कुआलालंपुर",
    ),
    "pods_location": MessageLookupByLibrary.simpleMessage(
      "G-6, 30, Jalan Thambipillay, Brickfields, 50470 Kuala Lumpur",
    ),
    "pods_website": MessageLookupByLibrary.simpleMessage(""),
    "pressBackAgainToExit": MessageLookupByLibrary.simpleMessage(
      "बाहर निकलने के लिए पुनः बैक दबाएं",
    ),
    "previous": MessageLookupByLibrary.simpleMessage("पिछला"),
    "profileAccount": MessageLookupByLibrary.simpleMessage("खाता"),
    "profileAgeBelow18": MessageLookupByLibrary.simpleMessage("18 से कम"),
    "profileAgeGroup": MessageLookupByLibrary.simpleMessage("आयु वर्ग"),
    "profileAgeRequired": MessageLookupByLibrary.simpleMessage(
      "कृपया अपना आयु वर्ग चुनें",
    ),
    "profileComingSoon": MessageLookupByLibrary.simpleMessage("जल्द आ रहा है"),
    "profileCompleteHint": MessageLookupByLibrary.simpleMessage(
      "अपना आयु वर्ग, देश और रुचियाँ जोड़ें",
    ),
    "profileCountry": MessageLookupByLibrary.simpleMessage("देश"),
    "profileCountryRequired": MessageLookupByLibrary.simpleMessage(
      "कृपया अपना देश चुनें",
    ),
    "profileDarkMode": MessageLookupByLibrary.simpleMessage("डार्क मोड"),
    "profileDeleteAccount": MessageLookupByLibrary.simpleMessage("खाता हटाएँ"),
    "profileDisplayName": MessageLookupByLibrary.simpleMessage("डिस्प्ले नाम"),
    "profileDisplayNameRequired": MessageLookupByLibrary.simpleMessage(
      "कृपया डिस्प्ले नाम दर्ज करें",
    ),
    "profileEdit": MessageLookupByLibrary.simpleMessage(
      "प्रोफ़ाइल संपादित करें",
    ),
    "profileInterestAttractions": MessageLookupByLibrary.simpleMessage(
      "आकर्षण",
    ),
    "profileInterestCulture": MessageLookupByLibrary.simpleMessage("संस्कृति"),
    "profileInterestEvents": MessageLookupByLibrary.simpleMessage("इवेंट"),
    "profileInterestFood": MessageLookupByLibrary.simpleMessage("खाना"),
    "profileInterestNature": MessageLookupByLibrary.simpleMessage("प्रकृति"),
    "profileInterestNightlife": MessageLookupByLibrary.simpleMessage(
      "नाइटलाइफ़",
    ),
    "profileInterestShopping": MessageLookupByLibrary.simpleMessage("शॉपिंग"),
    "profileInterests": MessageLookupByLibrary.simpleMessage("रुचियाँ"),
    "profileInterestsHint": MessageLookupByLibrary.simpleMessage(
      "जितनी चाहें उतनी चुनें",
    ),
    "profileLogout": MessageLookupByLibrary.simpleMessage("लॉग आउट"),
    "profileLogoutBody": MessageLookupByLibrary.simpleMessage(
      "आपकी सेव की गई जगहें और यात्रा इसी डिवाइस पर रहेंगी।",
    ),
    "profileLogoutTitle": MessageLookupByLibrary.simpleMessage("लॉग आउट करें?"),
    "profileMemberFallback": MessageLookupByLibrary.simpleMessage(
      "KL Buddy सदस्य",
    ),
    "profileMyTrip": MessageLookupByLibrary.simpleMessage(
      "मेरी यात्रा का कार्यक्रम",
    ),
    "profileNewsletter": MessageLookupByLibrary.simpleMessage(
      "मुझे KL के मासिक अपडेट भेजें",
    ),
    "profileNoCountry": MessageLookupByLibrary.simpleMessage(
      "कोई देश नहीं मिला",
    ),
    "profilePointsStamps": m33,
    "profilePrivacy": MessageLookupByLibrary.simpleMessage(
      "प्राइवेसी सेटिंग्स",
    ),
    "profilePrivacyHint": MessageLookupByLibrary.simpleMessage(
      "विज्ञापन आपके डेटा का उपयोग कैसे करें, यह प्रबंधित करें",
    ),
    "profilePrivacyNotNeeded": MessageLookupByLibrary.simpleMessage(
      "आपके क्षेत्र के लिए कोई प्राइवेसी विकल्प ज़रूरी नहीं है।",
    ),
    "profileSaved": m34,
    "profileSavedPlaces": m35,
    "profileSearchCountry": MessageLookupByLibrary.simpleMessage("देश खोजें"),
    "profileSignedInWith": m36,
    "profileState": MessageLookupByLibrary.simpleMessage("राज्य (वैकल्पिक)"),
    "profileStateNone": MessageLookupByLibrary.simpleMessage("निर्दिष्ट नहीं"),
    "profileSystem": MessageLookupByLibrary.simpleMessage("सिस्टम"),
    "profileTitle": MessageLookupByLibrary.simpleMessage("प्रोफ़ाइल"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage(
      "प्रोफ़ाइल अपडेट हो गई",
    ),
    "promotionalPopups": MessageLookupByLibrary.simpleMessage("?????? ???-??"),
    "pulauLangkawi": MessageLookupByLibrary.simpleMessage(
      "पुलाऊ लंगकावी द्वीप",
    ),
    "pulauLangkawiContent": MessageLookupByLibrary.simpleMessage(
      "लंगकावी द्वीप मलेशिया के कुछ सबसे अच्छे समुद्र तटों का घर है। द्वीप में पहाड़ों और मैंग्रोव्स के साथ चमकते तट का मेल है। यूनेस्को द्वारा सूचीबद्ध पुलाऊ दयांग बंटिंग की यात्रा करें, ईगल को खिलाएं और बंदरों को खाने के लिए तैरते हुए देखें। या अपना तौलिया लें और पंताई सेनांग में धूप में आराम करें और समुद्र तट के बार में पेय का आनंद लें। एक और फायदा यह है कि यह द्वीप कर मुक्त है, वहां होने पर अपने शॉपिंग का आनंद लें!",
    ),
    "pulauRedang": MessageLookupByLibrary.simpleMessage("पुलाऊ रेडांग द्वीप"),
    "pulauRedangContent": MessageLookupByLibrary.simpleMessage(
      "मलेशिया के पूर्वी तट के सबसे बड़े द्वीपों में से एक, पुलाऊ रेडांग अपने क्रिस्टल साफ पानी और सफेद रेत के समुद्र तटों के लिए प्रसिद्ध है। यह नौ द्वीपों में से एक है, जो एक समुद्री अभयारण्य पार्क का हिस्सा है, जो पर्यटकों को स्नॉर्कलिंग और डाइविंग का अवसर प्रदान करता है। समुद्र तट सफेद और नरम रेत से भरा हुआ है। आप समुद्र तट से कुछ ही मीटर की दूरी पर मूंगा और मछली देख सकते हैं।",
    ),
    "pushNotification": MessageLookupByLibrary.simpleMessage("??? ???????"),
    "rapidKLBusDescription": MessageLookupByLibrary.simpleMessage(
      "रैपिडKL बस आमतौर पर अधिकांश ट्रेन स्टेशनों पर देखी जाती है और आमतौर पर यात्रियों को उनके गंतव्य तक सीधे पहुंचाने के लिए ट्रांज़िट आधारित परिवहन साधन के रूप में काम करती है। प्रत्येक यात्रा का खर्च RM5.00 प्रति यात्रा हो सकता है, जिसे सटीक राशि से या प्रवेश और निकास के समय अपने \'टच एन गो\' कार्ड को टैप करके भुगतान किया जा सकता है। हेल्पलाइन: 03-7885 2585",
    ),
    "rapidKLBusTitle": MessageLookupByLibrary.simpleMessage("रैपिडKL बस"),
    "readMore": MessageLookupByLibrary.simpleMessage("और पढ़ें"),
    "recommendations": MessageLookupByLibrary.simpleMessage("अनुशंसाएं"),
    "restaurants": MessageLookupByLibrary.simpleMessage("रेस्तरां"),
    "ritz_carlton": MessageLookupByLibrary.simpleMessage("द रिट्ज-कार्लटन"),
    "ritz_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ritz_description": MessageLookupByLibrary.simpleMessage(""),
    "ritz_location": MessageLookupByLibrary.simpleMessage(
      "168, Jalan Imbi, Bukit Bintang, 55100 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "ritz_website": MessageLookupByLibrary.simpleMessage(""),
    "royalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "रॉयल म्यूजियम पूर्व नेशनल पैलेस में स्थित है और शाही जीवनशैली की एक झलक प्रदान करता है...",
    ),
    "royale_chulan": MessageLookupByLibrary.simpleMessage("रॉयल चुलान, KL"),
    "sampleLocalFlavour": MessageLookupByLibrary.simpleMessage(
      "नसी लेमक के साथ कुछ स्थानीय स्वाद का आनंद लें",
    ),
    "sanctuaryMall": MessageLookupByLibrary.simpleMessage("सैंक्चुरी मॉल"),
    "sanctuaryMallHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "sanctuaryMallLocation": MessageLookupByLibrary.simpleMessage(
      "पर्सियारन इको सैंक्चुरी, 8/3, इको सैंक्चुरी, 42500, सेलांगोर",
    ),
    "sanctuaryMallWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.facebook.com/SanctuaryMall",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("सेटिंग्स"),
    "sevenWellsContent": MessageLookupByLibrary.simpleMessage(
      "सात कुएं जलप्रपात, जिसे Jalan Telaga Tujuh के नाम से भी जाना जाता है, प्रसिद्ध लंगकावी स्काई ब्रिज से लगभग 20 मिनट की पैदल दूरी पर स्थित है और यह द्वीप का सबसे सुंदर प्राकृतिक आकर्षणों में से एक है। जलप्रपात माउंट मैट सिंचांग से गिरता है, जो लंगकावी का दूसरा सबसे ऊँचा शिखर है। कुल ऊर्ध्वाधर गिरावट 91 मीटर ऊँची है, लेकिन केवल एक छोटा हिस्सा नीचे से दिखाई देता है। किंवदंती के अनुसार, यह जलप्रपात परियों का घर है और इसकी नदी में शांतिप्रद गुण हैं। जलप्रपात प्राकृतिक वातावरण से घिरा हुआ है और इसका दृश्य जादुई लगता है।",
    ),
    "sevenWellsWaterfall": MessageLookupByLibrary.simpleMessage(
      "सात कुएं जलप्रपात, केदाह",
    ),
    "shopLikeLocals": MessageLookupByLibrary.simpleMessage(
      "स्थानीय लोगों की तरह खरीदारी करें",
    ),
    "shopUntilDrop": MessageLookupByLibrary.simpleMessage(
      "पेटलिंग स्ट्रीट पर खरीदारी करते रहें जब तक थक न जाएं",
    ),
    "showAdsAndVoucher": MessageLookupByLibrary.simpleMessage(
      "????? ?? ???????? ?? ????? ???-?? ??????",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("कम दिखाएँ"),
    "sightseeing": MessageLookupByLibrary.simpleMessage("दर्शनीय स्थल"),
    "sinSzeSiYaTemple": MessageLookupByLibrary.simpleMessage(
      "सिन स्ज़े सि या मंदिर",
    ),
    "sinSzeSiYaTempleHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 7:00 बजे - शाम 5:00 बजे (रोजाना)",
    ),
    "sinSzeSiYaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "113A, जालान टुन एच एस ली, सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "sipadanIsland": MessageLookupByLibrary.simpleMessage("सिपाडान द्वीप"),
    "sipadanIslandContent": MessageLookupByLibrary.simpleMessage(
      "सबा में सेमपोर्ना के पास एक छोटा द्वीप दुनिया के शीर्ष डाइविंग क्षेत्रों में से एक है। आपको द्वीप पर आवास या बहुत सी सुविधाएं नहीं मिलेंगी। यात्रा के दौरान एक टूर करने की सिफारिश की जाती है। कोटा किनाबालू से सेमपोर्ना तक की उड़ान और कछुओं और बर्राकुडा के झुंडों के लिए एक घंटे की बोट यात्रा इसके लायक है। 2002 में संरक्षित दर्जा प्राप्त करने के बाद, चूना पत्थर शिखर की यात्रा के लिए कम पर्यटकों को अनुमति मिलेगी।",
    ),
    "somaPlasticSurgery": MessageLookupByLibrary.simpleMessage(
      "सोमा प्लास्टिक सर्जरी",
    ),
    "somaPlasticSurgeryHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 5:00 बजे (सोमवार - शुक्रवार), सुबह 9:00 बजे - दोपहर 1:00 बजे (शनिवार), रविवार को बंद",
    ),
    "somaPlasticSurgeryLocation": MessageLookupByLibrary.simpleMessage(
      "45B, दूसरी मंजिल, जालान SS15/5a, SS15, 47500 सुबांग जया, सेलांगोर",
    ),
    "somaPlasticSurgeryPhone": MessageLookupByLibrary.simpleMessage(
      "+603-5887 44229",
    ),
    "songketRestaurant": MessageLookupByLibrary.simpleMessage(
      "सोंगकेट रेस्तरां",
    ),
    "songketRestaurantHours": MessageLookupByLibrary.simpleMessage(
      "दोपहर 12:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "songketRestaurantLocation": MessageLookupByLibrary.simpleMessage(
      "31G, प्लाजा क्रिस्टाविला, 1, जालान 22a/70a, देसा श्री हार्तामास, 50480 कुआलालंपुर",
    ),
    "spaTime": MessageLookupByLibrary.simpleMessage("स्पा समय"),
    "spendNightOut": MessageLookupByLibrary.simpleMessage("रात का आनंद लें"),
    "splashBegin": m37,
    "splashTagline": m38,
    "sriKandaswamyTemple": MessageLookupByLibrary.simpleMessage(
      "श्री कंदस्वामी मंदिर",
    ),
    "sriKandaswamyTempleLocation": MessageLookupByLibrary.simpleMessage(
      "ब्रिकफील्ड्स, 50470 कुआलालंपुर",
    ),
    "sriMahamariammanTemple": MessageLookupByLibrary.simpleMessage(
      "श्री महा मरियम्मन मंदिर",
    ),
    "sriMahamariammanTempleHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 6:00 बजे - रात 8:30 बजे (रविवार-गुरुवार) / सुबह 6:00 बजे - रात 9:30 बजे (शुक्रवार) / सुबह 6:00 बजे - रात 9:00 बजे (रविवार)",
    ),
    "sriMahamariammanTempleLocation": MessageLookupByLibrary.simpleMessage(
      "जालान टुन एच एस ली, सिटी सेंटर, 50000 कुआलालंपुर",
    ),
    "stMarysAnglicanCathedral": MessageLookupByLibrary.simpleMessage(
      "सेंट मैरी एंग्लिकन कैथेड्रल",
    ),
    "stMarysAnglicanCathedralLocation": MessageLookupByLibrary.simpleMessage(
      "जालान राजा, सिटी सेंटर, 50050 कुआलालंपुर",
    ),
    "streetFood": MessageLookupByLibrary.simpleMessage("स्ट्रीट फूड"),
    "sultanAbdulSamadDescription": MessageLookupByLibrary.simpleMessage(
      "सुल्तान अब्दुल समद भवन, 1897 में निर्मित, इसमें गोथिक, पश्चिमी और मूरिश स्थापत्य शैली की विशेषताएं हैं...",
    ),
    "sungaiLembing": MessageLookupByLibrary.simpleMessage(
      "सुंगाई लेम्बिंग, पहांग",
    ),
    "sungaiLembingContent": MessageLookupByLibrary.simpleMessage(
      "मलेशिया में कई वर्षावन हैं जो सुंदर जलप्रपातों से युक्त हैं। रेनबो जलप्रपात कुआंटन के उत्तर-पश्चिम में 45 किलोमीटर दूर स्थित है, सुंगाई लेम्बिंग शहर में। प्रत्येक सुबह, 9 से 10 बजे के बीच, सूर्य जलप्रपात के आधार पर गिरते पानी से टकराता है, जिससे एक सुंदर इंद्रधनुष बनता है। लोग दुनिया भर से एक घंटे और आधे का सफर तय कर इस प्राकृतिक सौंदर्य को देखने आते हैं। रेनबो जलप्रपात सुंगाई लेम्बिंग के वर्षावन क्षेत्र में स्थित है, और इसे 4WD वाहन यात्रा और ट्रेकिंग के माध्यम से पहुँचा जा सकता है।",
    ),
    "sungaiPisangContent": MessageLookupByLibrary.simpleMessage(
      "पीसांग जलप्रपात 3.1 किलोमीटर का एक पथ है जिसमें एक जलप्रपात है जो गोंबाक, सेलेनगोर, मलेशिया के पास है। यह सभी स्तरों के पर्वतारोहियों के लिए उपयुक्त है। यह मार्ग पूरे साल खुला रहता है और कैंपिंग, साइकिलिंग और पक्षी देखने के लिए भी इस्तेमाल होता है। जलप्रपात के शीर्ष के पास पिकनिक और कैंपिंग के लिए बेहतरीन जगहें हैं। एक हल्का हाइक जिसमें जलप्रपात के पार चलना शामिल है, तैयार रहें कि आपके जूते गीले होंगे।",
    ),
    "sungaiPisangWaterfall": MessageLookupByLibrary.simpleMessage(
      "सुंगाई पीसांग जलप्रपात, बाटू गुफाएँ",
    ),
    "tamanConnaught": MessageLookupByLibrary.simpleMessage(
      "तमन कोनौट नाइट मार्केट",
    ),
    "tamanConnaughtHours": MessageLookupByLibrary.simpleMessage(
      "रात 6:00 बजे - रात 1:00 बजे (बुधवार)",
    ),
    "tamanConnaughtLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, जालान सेर्दास, तमन कोनौट, 56000 कुआलालंपुर, संघीय क्षेत्र कुआलालंपुर",
    ),
    "tamanEkoRimba": MessageLookupByLibrary.simpleMessage(
      "तमन एको रिम्बा, कुआलालंपुर",
    ),
    "tamanEkoRimbaLocation": MessageLookupByLibrary.simpleMessage(
      "कुआलालंपुर, 50250 कुआलालंपुर, संघीय क्षेत्र कुआलालंपुर",
    ),
    "textilesMuseum": MessageLookupByLibrary.simpleMessage(
      "राष्ट्रीय वस्त्र संग्रहालय",
    ),
    "textilesMuseumHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 9:00 बजे - शाम 6:00 बजे (रोजाना)",
    ),
    "textilesMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "26, जालान सुल्तान हिशामुद्दीन, सिटी सेंटर, 50000 कुआलालंपुर",
    ),
    "theanHouTemple": MessageLookupByLibrary.simpleMessage("थियन हौ मंदिर"),
    "theanHouTempleHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:00 बजे - दोपहर 2:00 बजे / शाम 4:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "theanHouTempleLocation": MessageLookupByLibrary.simpleMessage(
      "65, पर्सियारन एंडाह, तमन पर्सियारन देसा, 50460 कुआलालंपुर",
    ),
    "timeZoneDescription": MessageLookupByLibrary.simpleMessage(
      "मलेशिया का मानक समय GMT से 8 घंटे आगे है (GMT +8)।",
    ),
    "timeZoneTitle": MessageLookupByLibrary.simpleMessage("समय क्षेत्र"),
    "topPlacesToStay": MessageLookupByLibrary.simpleMessage(
      "रहने के लिए शीर्ष स्थान",
    ),
    "travelTips": MessageLookupByLibrary.simpleMessage("यात्रा युक्तियाँ"),
    "tripAddCost": MessageLookupByLibrary.simpleMessage("खर्च जोड़ें"),
    "tripAddDay": MessageLookupByLibrary.simpleMessage("दिन जोड़ें"),
    "tripChangeReminder": MessageLookupByLibrary.simpleMessage(
      "रिमाइंडर बदलें",
    ),
    "tripChooseDay": MessageLookupByLibrary.simpleMessage(
      "किस दिन में ले जाएँ?",
    ),
    "tripCostInvalid": MessageLookupByLibrary.simpleMessage(
      "25 या 25.50 जैसी राशि दर्ज करें",
    ),
    "tripCostTitle": MessageLookupByLibrary.simpleMessage("अनुमानित खर्च"),
    "tripCostTooLarge": MessageLookupByLibrary.simpleMessage(
      "यह राशि बहुत बड़ी है",
    ),
    "tripDayEmpty": MessageLookupByLibrary.simpleMessage(
      "इस दिन के लिए अभी कुछ प्लान नहीं है।",
    ),
    "tripDayTotal": m39,
    "tripEmptyBody": MessageLookupByLibrary.simpleMessage(
      "कोई भी जगह खोलें और यहाँ अपने दिन प्लान करने के लिए मेरी यात्रा में जोड़ें पर टैप करें।",
    ),
    "tripEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "आपकी यात्रा खाली है",
    ),
    "tripExplorePlaces": MessageLookupByLibrary.simpleMessage("जगहें देखें"),
    "tripMore": MessageLookupByLibrary.simpleMessage("और विकल्प"),
    "tripMoveToDay": MessageLookupByLibrary.simpleMessage(
      "दूसरे दिन में ले जाएँ",
    ),
    "tripMovedTo": m40,
    "tripReminderBody": m41,
    "tripReminderChannel": MessageLookupByLibrary.simpleMessage(
      "यात्रा रिमाइंडर",
    ),
    "tripReminderDenied": MessageLookupByLibrary.simpleMessage(
      "KL The Guide के लिए नोटिफ़िकेशन बंद हैं",
    ),
    "tripReminderOn": m42,
    "tripReminderPast": MessageLookupByLibrary.simpleMessage(
      "भविष्य का समय चुनें",
    ),
    "tripReminderRemoved": MessageLookupByLibrary.simpleMessage(
      "रिमाइंडर हटाया गया",
    ),
    "tripReminderSet": m43,
    "tripRemoveDay": m44,
    "tripRemoveDayBody": m45,
    "tripRemoveItem": MessageLookupByLibrary.simpleMessage("यात्रा से हटाएँ"),
    "tripRemoveReminder": MessageLookupByLibrary.simpleMessage(
      "रिमाइंडर हटाएँ",
    ),
    "tripRemoved": m46,
    "tripReorder": MessageLookupByLibrary.simpleMessage(
      "क्रम बदलने के लिए खींचें",
    ),
    "tripSetReminder": MessageLookupByLibrary.simpleMessage(
      "रिमाइंडर सेट करें",
    ),
    "tripShare": MessageLookupByLibrary.simpleMessage("यात्रा शेयर करें"),
    "tripShareHeading": MessageLookupByLibrary.simpleMessage(
      "मेरी यात्रा — KL The Guide",
    ),
    "tripTitle": MessageLookupByLibrary.simpleMessage("मेरी KL यात्रा"),
    "tripTotal": m47,
    "tuguNegaraDescription": MessageLookupByLibrary.simpleMessage(
      "नेशनल मोन्यूमेंट (तुगु नेगारा) स्वतंत्रता संग्राम के दौरान मलेशिया के शहीद सैनिकों को समर्पित है...",
    ),
    "tunkuAbdulRahmanMemorial": MessageLookupByLibrary.simpleMessage(
      "तुनकु अब्दुल रहमान पुत्रा मेमोरियल",
    ),
    "tunkuAbdulRahmanMemorialHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - शाम 5:30 बजे (मंगलवार से रविवार), शुक्रवार को बंद (दोपहर 12:00 बजे से 3:00 बजे तक)",
    ),
    "tunkuAbdulRahmanMemorialLocation": MessageLookupByLibrary.simpleMessage(
      "जालान दातो ओन्न, 50480 कुआलालंपुर",
    ),
    "uluChepor": MessageLookupByLibrary.simpleMessage("उलू चेपोर, पेराक"),
    "uluCheporContent": MessageLookupByLibrary.simpleMessage(
      "लता उलू चेपोर इपो शहर से केवल 10 किलोमीटर दूर है और हरे-भरे उष्णकटिबंधीय वर्षावनों की पहाड़ियों से घिरा हुआ है। पार्क तक रूट A1 के माध्यम से पहुँचा जा सकता है, जो इपो उत्तर टोल प्लाजा के पास केमोर की ओर जाता है। यह स्थान ताज़ी हवा लेने, आराम करने और सप्ताहांत में पिकनिक मनाने के लिए आदर्श है। उन मेहमानों के लिए जो लंबे समय तक रहना चाहते हैं या शैक्षिक और मनोरंजन कार्यक्रमों में भाग लेना चाहते हैं, यहाँ कैंपिंग ग्राउंड, बहुउद्देशीय हॉल, प्रार्थना हॉल और बाथरूम जैसी सुविधाएँ उपलब्ध हैं। पार्क को अच्छी तरह से बनाए रखा गया है और मुख्य मार्ग पर संकेतित है।",
    ),
    "upcomingEvents": MessageLookupByLibrary.simpleMessage("आगामी घटनाएँ"),
    "updateAvailable": MessageLookupByLibrary.simpleMessage(
      "ऐप का नया संस्करण उपलब्ध है। नए फीचर्स का आनंद लेने के लिए कृपया अपडेट करें।",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("बाद में अपडेट करें"),
    "updateNow": MessageLookupByLibrary.simpleMessage("अभी अपडेट करें"),
    "updateRequired": MessageLookupByLibrary.simpleMessage("अपडेट आवश्यक"),
    "urbanMuseum": MessageLookupByLibrary.simpleMessage("अर्बन म्यूज़ियम"),
    "urbanMuseumHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 8:30 बजे (मंगलवार - रविवार), सोमवार को बंद",
    ),
    "urbanMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "3, जालान बेदारा, बुकिट बिंटांग, 50200 कुआलालंपुर, विलायाह पर्सेकुटुआन कुआलालंपुर",
    ),
    "urbanRetreatSpaKL": MessageLookupByLibrary.simpleMessage(
      "अर्बन रिट्रीट स्पा KL",
    ),
    "urbanRetreatSpaKLHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 11:00 बजे - रात 10:00 बजे (रोजाना)",
    ),
    "urbanRetreatSpaKLLocation": MessageLookupByLibrary.simpleMessage(
      "नं. 1, लॉट 15, दूसरी मंजिल, 1 मोंट कियारा, जालान मोंट कियारा, विलायाह पर्सेकुटुआन, कुआलालंपुर",
    ),
    "victoriaFountainDescription": MessageLookupByLibrary.simpleMessage(
      "क्वीन विक्टोरिया फाउंटेन, 1904 में पूर्ण हुई, इसमें इसके आधार पर गर्गॉयल की सजावट है...",
    ),
    "viewDetails": MessageLookupByLibrary.simpleMessage("विवरण देखें"),
    "visaAndPassportDescription": MessageLookupByLibrary.simpleMessage(
      "प्रवेश के समय पासपोर्ट की वैधता कम से कम 6 महीने होनी चाहिए। वीज़ा आवश्यकताएं समय-समय पर बदल सकती हैं, इसलिए मलेशिया के दूतावास या कांसुलेट या इमिग्रेशन विभाग की वेबसाइट से जांच करना सबसे अच्छा है।",
    ),
    "visaAndPassportTitle": MessageLookupByLibrary.simpleMessage(
      "वीज़ा और पासपोर्ट",
    ),
    "vistaEyeSpecialist": MessageLookupByLibrary.simpleMessage(
      "विस्टा आई स्पेशलिस्ट",
    ),
    "vistaEyeSpecialistHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 10:00 बजे - रात 10:00 बजे (सोमवार - रविवार)",
    ),
    "vistaEyeSpecialistLocation": MessageLookupByLibrary.simpleMessage(
      "लॉट G217, ग्राउंड फ्लोर, मिड वैली मेगामॉल, 59200 कुआलालंपुर",
    ),
    "vistaEyeSpecialistPhone": MessageLookupByLibrary.simpleMessage(
      "+603-22423937",
    ),
    "vouchers": MessageLookupByLibrary.simpleMessage("वाउचर"),
    "walkThroughForest": MessageLookupByLibrary.simpleMessage(
      "शहर के बीचों-बीच एक जंगल की सैर करें",
    ),
    "waterfall": MessageLookupByLibrary.simpleMessage("झरना"),
    "weatherDescription": MessageLookupByLibrary.simpleMessage(
      "KL का मौसम साल भर काफी आर्द्र होता है। KL की यात्रा करने वालों को साल के किसी भी समय बारिश के लिए तैयार रहना चाहिए। फिर भी, KL आने का सबसे अच्छा समय मई-जुलाई या दिसंबर-फरवरी के बीच होता है। मार्च-अप्रैल के बीच मौसम काफी गर्म हो सकता है। जून-अगस्त के दौरान सुमात्रा के जंगल की आग से उत्पन्न धूल के कणों के कारण शहर पर धुंध छा सकती है, जिससे KL की यात्रा का यह समय आदर्श नहीं होता।",
    ),
    "weatherTitle": MessageLookupByLibrary.simpleMessage("मौसम"),
    "website": MessageLookupByLibrary.simpleMessage("वेबसाइट"),
    "wesleyMethodistChurch": MessageLookupByLibrary.simpleMessage(
      "वेस्ली मेथोडिस्ट चर्च कुआलालंपुर",
    ),
    "wesleyMethodistChurchHours": MessageLookupByLibrary.simpleMessage(
      "सुबह 8:30 बजे - शाम 4:30 बजे (सोमवार - शुक्रवार) / सुबह 8:30 बजे - दोपहर 12:30 बजे (शनिवार) / सुबह 8:00 बजे - सुबह 10:30 बजे (रविवार)",
    ),
    "wesleyMethodistChurchLocation": MessageLookupByLibrary.simpleMessage(
      "2, जालान वेस्ली, सिटी सेंटर, 50150 कुआलालंपुर",
    ),
    "whatToDo": MessageLookupByLibrary.simpleMessage("क्या करें"),
    "whatToEat": MessageLookupByLibrary.simpleMessage("क्या खाएं"),
    "whatsapp": MessageLookupByLibrary.simpleMessage("व्हाट्सएप"),
    "whitewaterRafting": MessageLookupByLibrary.simpleMessage(
      "व्हाइटवाटर राफ्टिंग कुआला कुबु बहारू",
    ),
    "whitewaterRaftingContent": MessageLookupByLibrary.simpleMessage(
      "व्हाइटवाटर राफ्टिंग यात्रा हूलू सेलंगोर नदी के किनारे होती है। यह खेल रोमांच के साथ-साथ नदी के किनारों की सुंदर प्राकृतिक दृश्यों का अनुभव कराता है, जो राफ्टिंग के अंत में एक अद्भुत अनुभव प्रदान करता है।",
    ),
    "wildflowersKL": MessageLookupByLibrary.simpleMessage("वाइल्डफ्लावर्स KL"),
    "wildflowersKLHours": MessageLookupByLibrary.simpleMessage(
      "दोपहर 12:00 बजे - रात 12:00 बजे (शुक्रवार-शनिवार) / दोपहर 12:00 बजे - रात 10:00 बजे (रविवार) / शाम 5:00 बजे - रात 10:00 बजे (मंगलवार,बुधवार,गुरुवार) सोमवार को बंद",
    ),
    "wildflowersKLLocation": MessageLookupByLibrary.simpleMessage(
      "जालान पेटालिंग, 50000 कुआलालंपुर",
    ),
    "workingHours": MessageLookupByLibrary.simpleMessage("सोमवार-शुक्रवार"),
    "ymca_contact": MessageLookupByLibrary.simpleMessage("+603-2274 1439"),
    "ymca_description": MessageLookupByLibrary.simpleMessage(""),
    "ymca_hostel": MessageLookupByLibrary.simpleMessage(
      "YMCA ऑफ़ कुआलालंपुर हॉस्टल",
    ),
    "ymca_location": MessageLookupByLibrary.simpleMessage(
      "95, Jalan Padang Belia, Brickfields, 50470 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "ymca_website": MessageLookupByLibrary.simpleMessage(""),
    "zetaBar": MessageLookupByLibrary.simpleMessage("ज़ेटा बार"),
    "zetaBarLocation": MessageLookupByLibrary.simpleMessage(
      "लेवल 5, 3, जालान स्टेशन सेंट्रल, कुआलालंपुर सेंट्रल, 50470 कुआलालंपुर",
    ),
  };
}
