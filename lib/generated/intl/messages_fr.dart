// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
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
  String get localeName => 'fr';

  static String m0(version, buildNumber) =>
      "Version de l application : ${version}+${buildNumber}";

  static String m1(city) => "Actualités mensuelles de ${city}";

  static String m2(city) => "Testez vos connaissances sur ${city} chaque jour.";

  static String m3(city) => "Quiz quotidien sur ${city}";

  static String m4(city) =>
      "Enregistrez-vous aux sites de ${city} pour remplir votre Passeport.";

  static String m5(company, terms, privacy) =>
      "En continuant, vous acceptez les ${terms} et la ${privacy} de ${company}.";

  static String m6(time) => "Renvoyer l\'e-mail dans ${time}";

  static String m7(time) => "Renvoyer dans ${time}";

  static String m8(email) =>
      "Si un compte existe pour ${email}, nous avons envoyé un lien de réinitialisation. Vérifiez votre boîte de réception et vos spams.";

  static String m9(city) => "Gratuit pour tous les visiteurs de ${city}";

  static String m10(appName) => "Connectez-vous à ${appName}";

  static String m11(city) => "PASSEPORT ${city}";

  static String m12(email) =>
      "Nous avons envoyé un lien à ${email}. Touchez-le pour confirmer votre compte.";

  static String m13(city) =>
      "Votre compte est prêt. Commencez à explorer ${city}.";

  static String m14(greeting, name) => "${greeting}, ${name} !";

  static String m15(greeting) => "${greeting} !";

  static String m16(newsletter) => "Arrêter aussi la ${newsletter}";

  static String m22(greeting, name) => "${greeting}, ${name}";

  static String m23(feature) =>
      "Connectez-vous gratuitement pour débloquer ${feature}.";

  static String m24(city) =>
      "Ruelles historiques, cuisine de rue tardive à Jalan Alor, spas urbains et événements du week-end partout à ${city}.";

  static String m25(city) => "Découvrez ${city} comme un local";

  static String m26(city) => "Planifiez vos journées à ${city}";

  static String m27(appName) =>
      "Lisez les e-books ${appName} dans l\'app et demandez à Travel Buddy, notre assistant IA, des conseils de voyage rapides.";

  static String m28(index, total) => "Diapositive ${index} sur ${total}";

  static String m29(day) => "Ajouté à ${day}";

  static String m30(day) => "Déjà dans ${day}";

  static String m31(count) =>
      "${Intl.plural(count, zero: 'Aucun lieu', one: '1 lieu', other: '${count} lieux')}";

  static String m32(current, total) => "Photo ${current} sur ${total}";

  static String m33(points, stamps) => "${points} pts · ${stamps} tampons";

  static String m34(count) => "Enregistrés (${count})";

  static String m35(count) => "Lieux enregistrés (${count})";

  static String m36(method) =>
      "${Intl.select(method, {'google': 'Connecté avec Google', 'apple': 'Connecté avec Apple', 'other': 'Connecté par e-mail'})}";

  static String m37(city) => "Commencez votre voyage à ${city}";

  static String m38(city) => "Le compagnon idéal pour ${city}";

  static String m39(day) => "Total estimé du ${day}";

  static String m40(day) => "Déplacé vers ${day}";

  static String m41(day) => "Dans votre programme : ${day}";

  static String m42(time) => "Rappel ${time}";

  static String m43(time) => "Rappel prévu le ${time}";

  static String m44(day) => "Supprimer le ${day}";

  static String m45(count) =>
      "${Intl.plural(count, zero: 'Ce jour ne contient aucun lieu.', one: '1 lieu sera retiré de votre voyage.', other: '${count} lieux seront retirés de votre voyage.')}";

  static String m46(title) => "${title} retiré";

  static String m47(amount) => "Total du voyage ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "Contest": MessageLookupByLibrary.simpleMessage("Concours"),
    "EventScreen": MessageLookupByLibrary.simpleMessage("Écran des événements"),
    "aboutUs": MessageLookupByLibrary.simpleMessage("À propos de nous"),
    "accentColor": MessageLookupByLibrary.simpleMessage(
      "Couleur d?accentuation",
    ),
    "actionCancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "actionClear": MessageLookupByLibrary.simpleMessage("Effacer"),
    "actionRemove": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "actionSave": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "actionSettings": MessageLookupByLibrary.simpleMessage("Réglages"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("Annuler"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "aeonFantasy": MessageLookupByLibrary.simpleMessage("Aeon Fantasy"),
    "aeonFantasyHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Dim - Jeu), 10h00 - 23h00 (Ven - Sam)",
    ),
    "aeonFantasyLocation": MessageLookupByLibrary.simpleMessage(
      "F41, Niveau 1, Centre commercial AEON Alpha Angle, Jln R1, Section 1, Bandar Baru Wangsa Maju, 53300 Kuala Lumpur.",
    ),
    "ampang": MessageLookupByLibrary.simpleMessage("Ampang"),
    "ampangDescription": MessageLookupByLibrary.simpleMessage(
      "Ampang offre une vie nocturne diversifiée avec des bars sur les toits, des clubs ouverts tard et des vues imprenables sur la skyline de Kuala Lumpur.",
    ),
    "ansa_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ansa_description": MessageLookupByLibrary.simpleMessage(""),
    "ansa_hotel": MessageLookupByLibrary.simpleMessage("Hôtel ANSA, KL"),
    "ansa_location": MessageLookupByLibrary.simpleMessage(
      "101, Jln Bukit Bintang, Bukit Bintang, 55100 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "ansa_website": MessageLookupByLibrary.simpleMessage(""),
    "appTitle": MessageLookupByLibrary.simpleMessage("KL Le Guide"),
    "appVersion": m0,
    "appearance": MessageLookupByLibrary.simpleMessage("Apparence"),
    "aseanSculptureGarden": MessageLookupByLibrary.simpleMessage(
      "Jardin de sculptures de l ASEAN",
    ),
    "aseanSculptureGardenLocation": MessageLookupByLibrary.simpleMessage(
      "Jardin de sculptures de l ASEAN, Persiaran Sultan Salahuddin, Taman Tasik Perdana, 50480 Kuala Lumpur",
    ),
    "authBack": MessageLookupByLibrary.simpleMessage("Retour"),
    "authBackToSignIn": MessageLookupByLibrary.simpleMessage(
      "Retour à la connexion",
    ),
    "authBenefitNewsBody": MessageLookupByLibrary.simpleMessage(
      "Nouveaux lieux et événements par e-mail, seulement si vous le souhaitez.",
    ),
    "authBenefitNewsTitle": m1,
    "authBenefitQuizBody": m2,
    "authBenefitQuizTitle": m3,
    "authBenefitStampsBody": m4,
    "authBenefitStampsTitle": MessageLookupByLibrary.simpleMessage(
      "Collectionnez des tampons de sites",
    ),
    "authCheckInbox": MessageLookupByLibrary.simpleMessage(
      "Consultez votre boîte de réception",
    ),
    "authChecking": MessageLookupByLibrary.simpleMessage("Vérification…"),
    "authComingForMembers": MessageLookupByLibrary.simpleMessage(
      "Bientôt pour les membres",
    ),
    "authContinueWithEmail": MessageLookupByLibrary.simpleMessage(
      "Continuer avec un e-mail",
    ),
    "authCreateAccount": MessageLookupByLibrary.simpleMessage(
      "Créer un compte",
    ),
    "authCreatePasswordHint": MessageLookupByLibrary.simpleMessage(
      "Créez un mot de passe",
    ),
    "authCreateSubtitle": MessageLookupByLibrary.simpleMessage(
      "Enregistrez votre profil et soyez prêt pour les tampons du Passeport et le quiz quotidien à leur lancement.",
    ),
    "authCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Créez votre compte gratuit",
    ),
    "authCreatingAccount": MessageLookupByLibrary.simpleMessage(
      "Création du compte…",
    ),
    "authDismiss": MessageLookupByLibrary.simpleMessage("Fermer"),
    "authEmail": MessageLookupByLibrary.simpleMessage("E-mail"),
    "authEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse e-mail valide.",
    ),
    "authEmailTaken": MessageLookupByLibrary.simpleMessage(
      "Cet e-mail est déjà enregistré.",
    ),
    "authEmailVerified": MessageLookupByLibrary.simpleMessage(
      "E-mail vérifié ✓",
    ),
    "authExploreAsGuest": MessageLookupByLibrary.simpleMessage(
      "Explorer en invité",
    ),
    "authForgotPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe oublié ?",
    ),
    "authFreeMembership": MessageLookupByLibrary.simpleMessage(
      "Adhésion gratuite",
    ),
    "authFullName": MessageLookupByLibrary.simpleMessage("Nom complet"),
    "authFullNameHint": MessageLookupByLibrary.simpleMessage("Votre nom"),
    "authHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Déjà un compte ? Connectez-vous",
    ),
    "authHidePassword": MessageLookupByLibrary.simpleMessage(
      "Masquer le mot de passe",
    ),
    "authIveVerified": MessageLookupByLibrary.simpleMessage("J\'ai vérifié"),
    "authLegal": m5,
    "authLinkResent": MessageLookupByLibrary.simpleMessage(
      "Nous avons renvoyé le lien.",
    ),
    "authNameRequired": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir votre nom.",
    ),
    "authNewHere": MessageLookupByLibrary.simpleMessage(
      "Nouveau ? Créez un compte",
    ),
    "authNotVerifiedYet": MessageLookupByLibrary.simpleMessage(
      "Pas encore vérifié : consultez votre boîte de réception et vos spams.",
    ),
    "authOffline": MessageLookupByLibrary.simpleMessage(
      "Pas de connexion Internet. Veuillez réessayer.",
    ),
    "authOpenEmailApp": MessageLookupByLibrary.simpleMessage(
      "Ouvrir l\'app e-mail",
    ),
    "authOr": MessageLookupByLibrary.simpleMessage("ou"),
    "authPassword": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "authPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe",
    ),
    "authPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe.",
    ),
    "authPasswordRule": MessageLookupByLibrary.simpleMessage(
      "Au moins 8 caractères",
    ),
    "authPasswordTooLong": MessageLookupByLibrary.simpleMessage(
      "Ce mot de passe est trop long.",
    ),
    "authPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Utilisez au moins 8 caractères.",
    ),
    "authPrivacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Politique de confidentialité",
    ),
    "authResend": MessageLookupByLibrary.simpleMessage("Renvoyer"),
    "authResendEmail": MessageLookupByLibrary.simpleMessage(
      "Renvoyer l\'e-mail",
    ),
    "authResendEmailIn": m6,
    "authResendLink": MessageLookupByLibrary.simpleMessage("Renvoyer le lien"),
    "authResendLinkIn": m7,
    "authResetCreateAccount": MessageLookupByLibrary.simpleMessage(
      "Créer un compte",
    ),
    "authResetSentTo": m8,
    "authResetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'e-mail de votre inscription et nous vous enverrons un lien de réinitialisation.",
    ),
    "authResetTitle": MessageLookupByLibrary.simpleMessage(
      "Réinitialisez votre mot de passe",
    ),
    "authSendResetLink": MessageLookupByLibrary.simpleMessage(
      "Envoyer le lien",
    ),
    "authSending": MessageLookupByLibrary.simpleMessage("Envoi…"),
    "authShowPassword": MessageLookupByLibrary.simpleMessage(
      "Afficher le mot de passe",
    ),
    "authSignIn": MessageLookupByLibrary.simpleMessage("Se connecter"),
    "authSignInOrJoin": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous ou inscrivez-vous gratuitement",
    ),
    "authSignInSubtitle": m9,
    "authSignInTitle": m10,
    "authSignInWithApple": MessageLookupByLibrary.simpleMessage(
      "Se connecter avec Apple",
    ),
    "authSigningIn": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "authSkipForNow": MessageLookupByLibrary.simpleMessage("Plus tard"),
    "authStampMember": MessageLookupByLibrary.simpleMessage("MEMBRE"),
    "authStampPassport": m11,
    "authStampWelcome": MessageLookupByLibrary.simpleMessage("BIENVENUE"),
    "authStartExploring": MessageLookupByLibrary.simpleMessage(
      "Commencer l\'exploration",
    ),
    "authTermsOfUse": MessageLookupByLibrary.simpleMessage(
      "Conditions d\'utilisation",
    ),
    "authUsesGoogle": MessageLookupByLibrary.simpleMessage(
      "Ce compte utilise la connexion Google.",
    ),
    "authVerifyBanner": MessageLookupByLibrary.simpleMessage(
      "Veuillez vérifier votre e-mail : consultez votre boîte de réception.",
    ),
    "authVerifyBody": m12,
    "authVerifySent": MessageLookupByLibrary.simpleMessage(
      "E-mail de vérification envoyé. Consultez votre boîte de réception.",
    ),
    "authVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "Vérifiez votre e-mail",
    ),
    "authWelcomeBackSubtitle": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous avec l\'e-mail et le mot de passe de votre inscription.",
    ),
    "authWelcomeBackTitle": MessageLookupByLibrary.simpleMessage("Bon retour"),
    "authWelcomeBody": m13,
    "authWelcomeGreeting": m14,
    "authWelcomeGreetingNoName": m15,
    "authWrongCredentials": MessageLookupByLibrary.simpleMessage(
      "E-mail ou mot de passe incorrect.",
    ),
    "avenueKShop": MessageLookupByLibrary.simpleMessage("Avenue K Shop"),
    "avenueKShopHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Tous les jours)",
    ),
    "avenueKShopLocation": MessageLookupByLibrary.simpleMessage(
      "156, Jalan Ampang, Centre-ville de Kuala Lumpur, 50450 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "avenueKShopWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.avenuek.com.my/",
    ),
    "backpackersLodge": MessageLookupByLibrary.simpleMessage(
      "Auberges pour routards",
    ),
    "bangsar": MessageLookupByLibrary.simpleMessage("Bangsar"),
    "bangsarDescription": MessageLookupByLibrary.simpleMessage(
      "Bangsar et Mid Valley accueillent des bars branchés, des pubs et des salons de cocktails. La plupart des lieux de vie nocturne sont concentrés autour de Jalan Telawi à Bangsar Baru.",
    ),
    "bangsarSouth": MessageLookupByLibrary.simpleMessage("Bangsar South"),
    "bangsarSouthDescription": MessageLookupByLibrary.simpleMessage(
      "Si vous préférez rester un peu à l extérieur du centre-ville trépidant de KL...",
    ),
    "bangunanSulaimanDescription": MessageLookupByLibrary.simpleMessage(
      "Le Bangunan Sulaiman est un monument colonial britannique construit en 1933, connu pour abriter un tribunal de la charia...",
    ),
    "bars": MessageLookupByLibrary.simpleMessage("Bars"),
    "baskInHistory": MessageLookupByLibrary.simpleMessage(
      "Immergez-vous dans l histoire au Musée National",
    ),
    "batuCavesTemple": MessageLookupByLibrary.simpleMessage(
      "Temple des grottes de Batu",
    ),
    "batuCavesTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Gombak, 68100 Grottes de Batu, Selangor",
    ),
    "beyondKL": MessageLookupByLibrary.simpleMessage("Au-delà de KL"),
    "bijanBar": MessageLookupByLibrary.simpleMessage("Bijan Bar & Restaurant"),
    "bijanBarHours": MessageLookupByLibrary.simpleMessage(
      "12h00 - 23h00 (Tous les jours)",
    ),
    "bijanBarLocation": MessageLookupByLibrary.simpleMessage(
      "N° 3, Jalan Ceylon, Bukit Ceylon, 50200 Kuala Lumpur",
    ),
    "blog": MessageLookupByLibrary.simpleMessage("Blog"),
    "bookmarks": MessageLookupByLibrary.simpleMessage("Favoris"),
    "brogaHill": MessageLookupByLibrary.simpleMessage(
      "Colline de Broga, Semenyih",
    ),
    "brogaHillContent": MessageLookupByLibrary.simpleMessage(
      "La Colline de Broga, également connue sous le nom de \'Bukit Lalang\' par les locaux, est nommée d\'après le \'lalang\', une espèce de graminée locale qui y pousse abondamment. Cette colline de 400 mètres de hauteur se trouve dans une forêt tropicale luxuriante à Semenyih, au bord de la chaîne de Titiwangsa, à 40 minutes de Kuala Lumpur. Ses vues panoramiques spectaculaires, particulièrement à l\'aube, sont bien connues des locaux et des touristes. Elle est également prisée pour son accès facile à pied. Pour les débutants, la montée jusqu\'au premier sommet peut sembler intimidante, mais des cordes attachées aux arbres aident les nouveaux arrivants. La vue au sommet récompensera assurément vos efforts.",
    ),
    "buddhistMahaViharaTemple": MessageLookupByLibrary.simpleMessage(
      "Temple bouddhiste Maha Vihara",
    ),
    "buddhistMahaViharaTempleHours": MessageLookupByLibrary.simpleMessage(
      "8h00 - 14h00 / 17h00 - 21h00 (Tous les jours)",
    ),
    "buddhistMahaViharaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "123 Jalan Berhala, Brickfields, Kuala Lumpur",
    ),
    "buddhistTao": MessageLookupByLibrary.simpleMessage("Bouddhiste/Tao"),
    "budgetHotels": MessageLookupByLibrary.simpleMessage("Hôtels économiques"),
    "bukitBintang": MessageLookupByLibrary.simpleMessage("Bukit Bintang"),
    "bukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "Si vous voulez être au centre de tout ce que Kuala Lumpur a d\'incroyable à offrir en termes de shopping, de restauration et de divertissement, la zone de Bukit Bintang est l\'endroit où séjourner...",
    ),
    "bukitTinggi": MessageLookupByLibrary.simpleMessage("Bukit Tinggi, Pahang"),
    "bukitTinggiContent": MessageLookupByLibrary.simpleMessage(
      "Colmar Tropicale est un village et hôtel à thème français situé à Bukit Tinggi, Pahang, Malaisie. Il est implanté sur 80 hectares de forêt naturelle, à une altitude de 2 600 pieds (790 m). Le design s\'inspire de la ville originale de Colmar en Alsace, France. Quoi de plus relaxant après des expériences exaltantes dans une atmosphère chaude et humide qu\'un séjour paisible dans une station de montagne, où l\'on peut s\'asseoir dans une véranda ouverte en sirotant un thé fraîchement infusé ou en savourant des fraises fraîches à la crème.",
    ),
    "bunk_bilik": MessageLookupByLibrary.simpleMessage(
      "Bunk & Bilik@Sri Petaling",
    ),
    "bunk_contact": MessageLookupByLibrary.simpleMessage("+603-9054 0040"),
    "bunk_description": MessageLookupByLibrary.simpleMessage(""),
    "bunk_location": MessageLookupByLibrary.simpleMessage(
      "No, 9, Jalan Radin Bagus, Bandar Baru Sri Petaling, 57000 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "bunk_website": MessageLookupByLibrary.simpleMessage(""),
    "cachedDataMessage": MessageLookupByLibrary.simpleMessage(
      "Affichage des données en cache",
    ),
    "cafes": MessageLookupByLibrary.simpleMessage("Cafés"),
    "cameronHighland": MessageLookupByLibrary.simpleMessage(
      "Cameron Highland, Pahang",
    ),
    "cameronHighlandContent": MessageLookupByLibrary.simpleMessage(
      "Les Cameron Highlands sont le lieu de villégiature en montagne le plus fréquenté de Malaisie, avec un climat doux, des températures diurnes avoisinant les 25°C et des températures nocturnes autour de 18°C. Les hauts plateaux se divisent en trois localités : Tanah Rata, Brinchang, et Ringlet. Les Britanniques y cultivaient du thé sur les riches pentes de montagnes fertiles durant la période coloniale, une tradition perpétuée par les locaux. Depuis lors, Cameron Highlands est devenu le plus grand exportateur de thé de Malaisie. En dehors du thé, Cameron est également idéal pour la culture d\'arbres continentaux, de fruits et de légumes.",
    ),
    "career_opportunity": MessageLookupByLibrary.simpleMessage(
      "Career Opportunity",
    ),
    "centralMarketDescription": MessageLookupByLibrary.simpleMessage(
      "Le Central Market, construit en 1892, est une attraction touristique populaire connue pour ses objets artisanaux locaux...",
    ),
    "changkatBukitBintang": MessageLookupByLibrary.simpleMessage(
      "Changkat, Bukit Bintang",
    ),
    "changkatBukitBintangDescription": MessageLookupByLibrary.simpleMessage(
      "Organisant des soirées à thème, des DJ et des spectacles de groupes, Changkat Bukit Bintang offre une vie nocturne animée.",
    ),
    "chulan_contact": MessageLookupByLibrary.simpleMessage("+603-2688 9688"),
    "chulan_description": MessageLookupByLibrary.simpleMessage(""),
    "chulan_location": MessageLookupByLibrary.simpleMessage(
      "5, Jalan Conlay, Kuala Lumpur, 50450 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "chulan_website": MessageLookupByLibrary.simpleMessage(""),
    "click": MessageLookupByLibrary.simpleMessage("Cliquez"),
    "clickHereToClaim": MessageLookupByLibrary.simpleMessage(
      "Cliquez ici pour réclamer",
    ),
    "connaughtNightMarket": MessageLookupByLibrary.simpleMessage(
      "Marché nocturne de Connaught",
    ),
    "connaughtNightMarketDescription": MessageLookupByLibrary.simpleMessage(
      "Connu pour sa sélection de plats de rue chinois, le marché nocturne de Connaught propose également des desserts locaux, des collations et bien plus encore.",
    ),
    "connaughtNightMarketLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Jalan Cerdas, Taman Connaught, 56000 Kuala Lumpur",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Contact"),
    "contactUs": MessageLookupByLibrary.simpleMessage("Contactez-nous"),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Continuer avec Google",
    ),
    "currencyDescription": MessageLookupByLibrary.simpleMessage(
      "L\'unité monétaire de la Malaisie est divisée en deux. Le terme Ringgit Malaisien (RM) est utilisé pour désigner l\'argent en papier. Les coupures sont de RM1, RM5, RM10, RM20, RM50 et RM100. Quant aux pièces, elles sont appelées sen (centimes). Les dénominations sont 5 sen, 10 sen, 20 sen et 50 sen.",
    ),
    "currencyTitle": MessageLookupByLibrary.simpleMessage("Monnaie"),
    "dark": MessageLookupByLibrary.simpleMessage("Sombre"),
    "dataranMerdekaDescription": MessageLookupByLibrary.simpleMessage(
      "Dataran Merdeka, également connue sous le nom de Place de l Indépendance, est le monument le plus connu de KL...",
    ),
    "december": MessageLookupByLibrary.simpleMessage("Décembre"),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage(
      "Supprimer mon compte",
    ),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Supprimer",
    ),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Votre compte sera supprimé définitivement. Cette action est irréversible.",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Supprimer votre compte ?",
    ),
    "deleteAccountDeleting": MessageLookupByLibrary.simpleMessage(
      "Suppression de votre compte…",
    ),
    "deleteAccountDone": MessageLookupByLibrary.simpleMessage(
      "Votre compte a été supprimé",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de supprimer votre compte. Veuillez réessayer.",
    ),
    "deleteAccountItemProfile": MessageLookupByLibrary.simpleMessage(
      "Votre compte et votre profil : nom, e-mail, tranche d\'âge, pays et centres d\'intérêt",
    ),
    "deleteAccountItemSignIn": MessageLookupByLibrary.simpleMessage(
      "La connexion à ce compte par e-mail, Google ou Apple",
    ),
    "deleteAccountKept": MessageLookupByLibrary.simpleMessage(
      "Les voyages et favoris enregistrés sur cet appareil restent sur cet appareil.",
    ),
    "deleteAccountNewsletter": m16,
    "deleteAccountPasswordHelper": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe pour confirmer.",
    ),
    "deleteAccountSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Votre session a expiré. Veuillez vous reconnecter.",
    ),
    "deleteAccountWarningBody": MessageLookupByLibrary.simpleMessage(
      "Une fois votre compte supprimé, il ne peut pas être récupéré. Pour utiliser à nouveau les fonctions membres, vous devrez créer un nouveau compte.",
    ),
    "deleteAccountWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Cette action est irréversible",
    ),
    "deleteAccountWebLink": MessageLookupByLibrary.simpleMessage(
      "Vous pouvez aussi supprimer votre compte sur le web",
    ),
    "deleteAccountWhatHeading": MessageLookupByLibrary.simpleMessage(
      "Ce qui est supprimé",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe incorrect. Veuillez réessayer.",
    ),
    "dental": MessageLookupByLibrary.simpleMessage("Dentaire"),
    "dentalPro": MessageLookupByLibrary.simpleMessage(
      "DentalPro (Kuala Lumpur, Malaisie)",
    ),
    "dentalProHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 18h00 (Lun - Sam)",
    ),
    "dentalProLocation": MessageLookupByLibrary.simpleMessage(
      "12, Jalan Sri Semantan 1, Damansara Heights, 50490 Kuala Lumpur",
    ),
    "dentalProPhone": MessageLookupByLibrary.simpleMessage("+603-2147 1111"),
    "dermatologist": MessageLookupByLibrary.simpleMessage("Dermatologue"),
    "dermlaze": MessageLookupByLibrary.simpleMessage(
      "Centre Dermlaze Skin Laser & Aesthetics",
    ),
    "dermlazeHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 18h00 (Lun - Sam)",
    ),
    "dermlazeLocation": MessageLookupByLibrary.simpleMessage(
      "75, Jalan SS 21/60, Damansara Utama, 47400 Petaling Jaya, Selangor",
    ),
    "dermlazePhone": MessageLookupByLibrary.simpleMessage(""),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "details": MessageLookupByLibrary.simpleMessage("Détails"),
    "drJaneClinic": MessageLookupByLibrary.simpleMessage("Clinique Dr Jane"),
    "drJaneClinicHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 19h00 (Lun - Ven), 10h00 - 18h00 (Sam - Dim)",
    ),
    "drJaneClinicLocation": MessageLookupByLibrary.simpleMessage(
      "Tropicana Avenue, P01-09 (Premier étage), Persiaran Tropicana, PJU3, 47410 Petaling Jaya, Selangor",
    ),
    "drJaneClinicPhone": MessageLookupByLibrary.simpleMessage(""),
    "ebook": MessageLookupByLibrary.simpleMessage("E-Livre"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "error": MessageLookupByLibrary.simpleMessage("Une erreur est survenue"),
    "errorLoadingData": MessageLookupByLibrary.simpleMessage(
      "Erreur de chargement des données",
    ),
    "errorLoadingVersion": MessageLookupByLibrary.simpleMessage(
      "Erreur de chargement de la version",
    ),
    "ethnologyMuseum": MessageLookupByLibrary.simpleMessage(
      "Musée d ethnologie du monde malais",
    ),
    "ethnologyMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 17h00 (Mardi - Dimanche), Fermé le lundi",
    ),
    "ethnologyMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Damansara, Tasik Perdana, 50480 Kuala Lumpur",
    ),
    "exploreAll": MessageLookupByLibrary.simpleMessage("Tout"),
    "exploreCategories": MessageLookupByLibrary.simpleMessage(
      "Catégories à explorer",
    ),
    "exploreEmpty": MessageLookupByLibrary.simpleMessage(
      "Rien ici pour l\'instant. Tirez vers le bas pour actualiser.",
    ),
    "exploreKL": MessageLookupByLibrary.simpleMessage("Explorer KL"),
    "exploreLoadError": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les lieux. Vérifiez votre connexion et réessayez.",
    ),
    "exploreMyTrip": MessageLookupByLibrary.simpleMessage("Mon voyage"),
    "exploreOffline": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne. Affichage des lieux enregistrés.",
    ),
    "exploreRetry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "extremeSports": MessageLookupByLibrary.simpleMessage("Sports extrêmes"),
    "federalTerritoryMosque": MessageLookupByLibrary.simpleMessage(
      "Mosquée du Territoire Fédéral de Kuala Lumpur",
    ),
    "federalTerritoryMosqueLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Sultan Mizan Zainal Abidin, Complexe Gouvernemental, Kuala Lumpur",
    ),
    "findUs": MessageLookupByLibrary.simpleMessage("Nous trouver"),
    "forestEcoParkDescription": MessageLookupByLibrary.simpleMessage(
      "Vous avez bien lu ! Le Taman Eko Rimba Kuala Lumpur, également connu sous le nom de KL Forest Eco Park en anglais, est situé dans la Hutan Simpan Bukit Nanas, l\'une des plus anciennes forêts de Malaisie. Que vous soyez local ou visiteur, vous savez que c\'est un incontournable !",
    ),
    "fraserHill": MessageLookupByLibrary.simpleMessage("Fraser Hill, Pahang"),
    "fraserHillContent": MessageLookupByLibrary.simpleMessage(
      "Fraser\'s Hill est situé dans l\'état de Pahang, dans la région centrale de la péninsule malaise. Cette station de vacances rafraîchissante est célèbre pour ses activités en pleine nature et son climat frais, et constitue l\'une des dernières stations de montagne de Malaisie, vestige de l\'ancienne époque coloniale britannique. Bukit Fraser a une altitude moyenne de 1 200 mètres, et son point culminant se situe à 1 500 mètres au-dessus du niveau de la mer, au sommet de la boucle de Telekom. Les températures varient généralement de 22°C à 28°C le jour, et de 16°C à 20°C la nuit.",
    ),
    "gentingHighlands": MessageLookupByLibrary.simpleMessage(
      "Genting Highlands, Pahang",
    ),
    "gentingHighlandsContent": MessageLookupByLibrary.simpleMessage(
      "À seulement 45 minutes de KL, Genting Highlands est une station de montagne rafraîchissante entourée par l\'air frais de la montagne et une magnifique forêt tropicale de 100 millions d\'années. Si vous souhaitez échapper à l\'agitation de la vie urbaine, Genting Highlands propose une multitude d\'hôtels trois et cinq étoiles avec restaurants, installations, service impeccable, et chambres luxueuses offrant des vues imprenables sur la montagne.",
    ),
    "getAlertForNew": MessageLookupByLibrary.simpleMessage(
      "Recevoir des alertes pour les nouveaux coupons, ?v?nements et mises ? jour",
    ),
    "gettingAroundKL": MessageLookupByLibrary.simpleMessage(
      "Se déplacer dans KL",
    ),
    "gleneagles": MessageLookupByLibrary.simpleMessage(
      "Gleneagles, Kuala Lumpur",
    ),
    "gleneaglesHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 17h00 (Lun - Ven), Fermé le week-end",
    ),
    "gleneaglesLocation": MessageLookupByLibrary.simpleMessage(
      "Bloc A & Bloc B, 286 & 288, Jalan Ampang, Kampung Berembang, 50450 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "gleneaglesPhone": MessageLookupByLibrary.simpleMessage("603-2282 6800"),
    "grandCampbellHotel": MessageLookupByLibrary.simpleMessage(
      "The Grand Campbell Hotel KL",
    ),
    "grandCampbellHotelContact": MessageLookupByLibrary.simpleMessage(
      "+6011-1301 1300",
    ),
    "grandCampbellHotelLocation": MessageLookupByLibrary.simpleMessage(
      "Rez-de-chaussée, Campbell Complex, 98, Jalan Dang Wangi, 50100 Kuala Lumpur",
    ),
    "greetingAfternoon": MessageLookupByLibrary.simpleMessage("Bon après-midi"),
    "greetingEvening": MessageLookupByLibrary.simpleMessage("Bonsoir"),
    "greetingGuestName": MessageLookupByLibrary.simpleMessage("voyageur"),
    "greetingMorning": MessageLookupByLibrary.simpleMessage("Bonjour"),
    "greetingNight": MessageLookupByLibrary.simpleMessage("Bonsoir"),
    "greetingWithName": m22,
    "guanDiTemple": MessageLookupByLibrary.simpleMessage("Temple Guan Di"),
    "guanDiTempleHours": MessageLookupByLibrary.simpleMessage(
      "8h30 - 17h30 (En semaine) / Fermé le week-end",
    ),
    "guanDiTempleLocation": MessageLookupByLibrary.simpleMessage(
      "168, Jalan Tun H S Lee, Centre-ville, 50000 Kuala Lumpur",
    ),
    "guestBecomeMember": MessageLookupByLibrary.simpleMessage(
      "Devenez membre, c\'est gratuit",
    ),
    "guestDailyQuiz": MessageLookupByLibrary.simpleMessage("Quiz KL du jour"),
    "guestEbooksFreeTitle": MessageLookupByLibrary.simpleMessage(
      "Lisez tous les e-books gratuitement",
    ),
    "guestEbooksLabel": MessageLookupByLibrary.simpleMessage(
      "E-books KL The Guide",
    ),
    "guestEbooksTitle": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous pour débloquer tous les e-books",
    ),
    "guestExplorerName": MessageLookupByLibrary.simpleMessage("Explorateur"),
    "guestLockedEbooks": MessageLookupByLibrary.simpleMessage(
      "E-books verrouillés",
    ),
    "guestMemberPitch": MessageLookupByLibrary.simpleMessage(
      "L\'inscription est gratuite. Tampons de sites et quiz quotidien bientôt disponibles.",
    ),
    "guestMembersOnly": MessageLookupByLibrary.simpleMessage(
      "Réservé aux membres",
    ),
    "guestMode": MessageLookupByLibrary.simpleMessage("Mode invité"),
    "guestNotNow": MessageLookupByLibrary.simpleMessage("Plus tard"),
    "guestOpenForGuests": MessageLookupByLibrary.simpleMessage(
      "Ouvert aux invités",
    ),
    "guestOtherSignIn": MessageLookupByLibrary.simpleMessage(
      "Autres options de connexion",
    ),
    "guestPassportLabel": MessageLookupByLibrary.simpleMessage("Passeport KL"),
    "guestPreviewHint": MessageLookupByLibrary.simpleMessage(
      "Touchez un élément verrouillé",
    ),
    "guestPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Aperçu gratuit et membres",
    ),
    "guestReadEbooks": MessageLookupByLibrary.simpleMessage("Lire les e-books"),
    "guestSearchHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher lieux, cuisine, événements...",
    ),
    "guestSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Rechercher à Kuala Lumpur",
    ),
    "guestSignInToUnlock": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous pour débloquer",
    ),
    "guestUnlockFeature": m23,
    "healthcare": MessageLookupByLibrary.simpleMessage("Soins de santé"),
    "heliLoungeBar": MessageLookupByLibrary.simpleMessage("Heli Lounge Bar"),
    "heliLoungeBarLocation": MessageLookupByLibrary.simpleMessage(
      "4 Menara KH, Jalan Sultan Ismail, Bukit Bintang, 50450 Kuala Lumpur",
    ),
    "hiking": MessageLookupByLibrary.simpleMessage("Randonnée"),
    "hillStation": MessageLookupByLibrary.simpleMessage("Station de montagne"),
    "hindu": MessageLookupByLibrary.simpleMessage("Hindou"),
    "historicalSites": MessageLookupByLibrary.simpleMessage(
      "Sites historiques",
    ),
    "home": MessageLookupByLibrary.simpleMessage("Accueil"),
    "hotel_contact": MessageLookupByLibrary.simpleMessage("+603-2022 3333"),
    "hotel_description": MessageLookupByLibrary.simpleMessage(""),
    "hotel_location": MessageLookupByLibrary.simpleMessage(
      "17 et 19, Jalan Tun H S Lee, Centre-ville, 50000 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "hotel_website": MessageLookupByLibrary.simpleMessage(""),
    "hotels": MessageLookupByLibrary.simpleMessage("Hôtels"),
    "hours1000to600Daily": MessageLookupByLibrary.simpleMessage(
      "Horaires : 10h00 - 18h00 (Tous les jours)",
    ),
    "hours700to1000": MessageLookupByLibrary.simpleMessage(
      "Horaires : 7h00 - 22h00",
    ),
    "hours700to600": MessageLookupByLibrary.simpleMessage(
      "Horaires : 7h00 - 18h00",
    ),
    "hours700to600Daily": MessageLookupByLibrary.simpleMessage(
      "Horaires : 7h00 - 18h00 (Tous les jours)",
    ),
    "hours830to530Weekdays": MessageLookupByLibrary.simpleMessage(
      "Horaires : 8h30 - 17h30 (Lundi - Vendredi)",
    ),
    "hours900to500Daily": MessageLookupByLibrary.simpleMessage(
      "Horaires : 9h00 - 17h00 (Tous les jours)",
    ),
    "ilhamBaruTowerDescription": MessageLookupByLibrary.simpleMessage(
      "La tour Ilham Baru est un gratte-ciel de 58 étages et le troisième plus haut bâtiment de la région du KLCC...",
    ),
    "isec": MessageLookupByLibrary.simpleMessage(
      "Centre international des spécialistes des yeux",
    ),
    "isecHours": MessageLookupByLibrary.simpleMessage(
      "8h30 - 17h30 (Lun - Ven), 8h30 - 13h00 (Sam), Fermé le dimanche",
    ),
    "isecLocation": MessageLookupByLibrary.simpleMessage(
      "Centrepoint South, Lingkaran Syed Putra, Mid Valley City, 59200 Kuala Lumpur",
    ),
    "isecPhone": MessageLookupByLibrary.simpleMessage("+603-22848989"),
    "islands": MessageLookupByLibrary.simpleMessage("Îles"),
    "istanaNegara": MessageLookupByLibrary.simpleMessage("Istana Negara"),
    "istanaNegaraHours": MessageLookupByLibrary.simpleMessage("24 heures"),
    "istanaNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tuanku Abdul Halim, Bukit Damansara, 50480 Kuala Lumpur",
    ),
    "jalanAlor": MessageLookupByLibrary.simpleMessage("Jalan Alor"),
    "jalanAlorLocation": MessageLookupByLibrary.simpleMessage(
      "Bukit Bintang, Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "jeramToi": MessageLookupByLibrary.simpleMessage(
      "Jeram Toi, Negeri Sembilan",
    ),
    "jeramToiContent": MessageLookupByLibrary.simpleMessage(
      "Les cascades de Jeram Toi sont situées à mi-chemin entre Seremban et Kuala Kelawang. Elles sont rapidement devenues un lieu prisé pour un bain relaxant et un pique-nique familial depuis leur découverte en 1985. Notez que Jeram Toi a une sortie séparée indiquée sur les routes principales. Il y a des tentes, des toilettes, des barbecues et un chemin en ciment avec des marches menant à travers la gorge dans cette section. Ce lieu peut être fréquenté les week-ends mais reste calme en semaine.",
    ),
    "jugraHill": MessageLookupByLibrary.simpleMessage("Colline de Jugra"),
    "jugraHillContent": MessageLookupByLibrary.simpleMessage(
      "Depuis le phare de la Colline de Jugra, vivez le frisson du parapente. Selon les conditions de vent, la période de mars à septembre est généralement le meilleur moment pour le pratiquer.",
    ),
    "kasturiWalk": MessageLookupByLibrary.simpleMessage("Kasturi Walk"),
    "kasturiWalkHours": MessageLookupByLibrary.simpleMessage(
      "Ouvert 24 heures",
    ),
    "kasturiWalkLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Hang Kasturi, Centre-ville, 50050 Kuala Lumpur",
    ),
    "kkbParaglidingPark": MessageLookupByLibrary.simpleMessage(
      "Parc de Parapente KKB",
    ),
    "kkbParaglidingParkContent": MessageLookupByLibrary.simpleMessage(
      "Pour ceux qui ont un cœur aventureux, Kuala Kubu Bharu offre le meilleur des sports extrêmes. En volant dans les airs, vous aurez le privilège d\'apprécier les merveilles de la nature qui entourent Kuala Kubu Bharu depuis un point de vue aérien.",
    ),
    "kl4Kids": MessageLookupByLibrary.simpleMessage("KL pour enfants"),
    "kl4kids": MessageLookupByLibrary.simpleMessage("KL pour les enfants"),
    "klArtScene": MessageLookupByLibrary.simpleMessage(
      "Scène artistique de KL",
    ),
    "klAtAGlance": MessageLookupByLibrary.simpleMessage("KL en un coup d œil"),
    "klDescription1": MessageLookupByLibrary.simpleMessage(
      "Le centre-ville de Kuala Lumpur (KL) est réputé pour ses gratte-ciels futuristes et ses structures modernes. Pourtant, pour découvrir KL, vous devez marcher dans ses rues et chemins pour l\'apprécier pleinement. C\'est ainsi que vous pourrez sentir la nourriture des stands de rue et admirer les fresques sur certains des anciens bâtiments. Plus vous marchez, plus vous réalisez que KL n\'est pas seulement une ville de gratte-ciels en béton, mais une véritable œuvre d\'art architecturale. En flânant dans ses rues, vous découvrirez KL sous un autre jour.",
    ),
    "klDescription2": MessageLookupByLibrary.simpleMessage(
      "La fondation de Kuala Lumpur s\'est faite presque par accident. En 1857, 87 prospecteurs chinois, à la recherche d\'étain, arrivèrent à la confluence des rivières Klang et Gombak et s\'installèrent, nommant l\'endroit Kuala Lumpur, signifiant \'confluence boueuse\'.",
    ),
    "klHighlights": MessageLookupByLibrary.simpleMessage("Points forts de KL"),
    "klMonorailDescription": MessageLookupByLibrary.simpleMessage(
      "Le Monorail de KL est un système de train simple mais bien connecté qui relie le hub de transport de Kuala Lumpur, KL Sentral, à Titiwangsa au cœur de KL. Il fait le lien entre le centre-ville de Kuala Lumpur et les quartiers internes. Le Monorail de KL commence à fonctionner à 6h00 et cesse à minuit. Ligne d assistance : 03-2267 9888",
    ),
    "klMonorailTitle": MessageLookupByLibrary.simpleMessage("Monorail de KL"),
    "klRailwayStationDescription": MessageLookupByLibrary.simpleMessage(
      "La gare de Kuala Lumpur, avec son architecture de style mauresque, a été le principal centre ferroviaire jusqu en 2001...",
    ),
    "klTower": MessageLookupByLibrary.simpleMessage(
      "Tour Kuala Lumpur/ Menara Kuala Lumpur",
    ),
    "klTowerHours": MessageLookupByLibrary.simpleMessage(
      "11h00 - 19h00 (Lundi - Vendredi), 10h00 - 22h00 (Samedi - Dimanche)",
    ),
    "klTowerLocation": MessageLookupByLibrary.simpleMessage(
      "N° 2 Jalan Punchak, Off Jalan P. Ramlee, 50250 Kuala Lumpur",
    ),
    "klTowerMiniZoo": MessageLookupByLibrary.simpleMessage(
      "Mini zoo de la Tour KL",
    ),
    "klTowerMiniZooHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 21h00 (Tous les jours)",
    ),
    "klTowerMiniZooLocation": MessageLookupByLibrary.simpleMessage(
      "Rez-de-chaussée, Menara Kuala Lumpur, WP, Jalan Puncak, 50250 Kuala Lumpur",
    ),
    "klUpsideDownHouse": MessageLookupByLibrary.simpleMessage(
      "Maison à l envers de KL",
    ),
    "klUpsideDownHouseHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Tous les jours)",
    ),
    "klUpsideDownHouseLocation": MessageLookupByLibrary.simpleMessage(
      "Off, Jalan P Ramlee, &, Jalan Puncak, 50250 Kuala Lumpur",
    ),
    "klcc": MessageLookupByLibrary.simpleMessage("KLCC"),
    "klccDescription": MessageLookupByLibrary.simpleMessage(
      "Le quartier le plus populaire pour séjourner à Kuala Lumpur est le Centre-ville de Kuala Lumpur...",
    ),
    "klccHours": MessageLookupByLibrary.simpleMessage("10h00 à 22h00"),
    "klccLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ampang, Triangle d or, Centre-ville de Kuala Lumpur, 50088",
    ),
    "klccPark": MessageLookupByLibrary.simpleMessage("Parc KLCC"),
    "klccParkLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ampang, Centre-ville de Kuala Lumpur, 50088 Kuala Lumpur",
    ),
    "klinikPergigianBangsar": MessageLookupByLibrary.simpleMessage(
      "Klinik Pergigian Bangsar",
    ),
    "klinikPergigianBangsarHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 18h00 (Lun - Ven), 9h00 - 17h00 (Sam), 9h00 - 14h00 (Dim)",
    ),
    "klinikPergigianBangsarLocation": MessageLookupByLibrary.simpleMessage(
      "43-1, Jalan Telawi 3, Bangsar, 59100 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "klinikPergigianBangsarPhone": MessageLookupByLibrary.simpleMessage(
      "603-2282 6800",
    ),
    "kpjTawakkal": MessageLookupByLibrary.simpleMessage(
      "Hôpital spécialisé KPJ Tawakkal",
    ),
    "kpjTawakkalHours": MessageLookupByLibrary.simpleMessage(
      "8h00 - 18h00 (Lun - Ven), 9h00 - 15h00 (Sam)",
    ),
    "kpjTawakkalLocation": MessageLookupByLibrary.simpleMessage(
      "1, Jalan Pahang Barat, Pekeliling, 53000 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "kpjTawakkalPhone": MessageLookupByLibrary.simpleMessage("603-2283 4567"),
    "ktmKomuterDescription": MessageLookupByLibrary.simpleMessage(
      "Le plus ancien système ferroviaire de Malaisie, le KTM est principalement utilisé par les locaux plutôt que les touristes. Il sert d\'alternative économique pour des trajets plus longs. Les lignes sont divisées en deux : Rawang - Pelabuhan Klang et Batu Caves - Seremban. Ligne d\'assistance : 03-2267 1200",
    ),
    "ktmKomuterTitle": MessageLookupByLibrary.simpleMessage("KTM Komuter"),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "leoBackpackers": MessageLookupByLibrary.simpleMessage(
      "Leo Backpackers @ Central Market",
    ),
    "leoBackpackersContact": MessageLookupByLibrary.simpleMessage(
      "+603-2031 1733",
    ),
    "leoBackpackersLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Hang Kasturi, Centre-ville, 50000 Kuala Lumpur",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Clair"),
    "lincKL": MessageLookupByLibrary.simpleMessage("The LINC KL"),
    "lincKLHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Tous les jours)",
    ),
    "lincKLLocation": MessageLookupByLibrary.simpleMessage(
      "Lingkaran Syed Putra, 59200 Kuala Lumpur",
    ),
    "lincKLWebsite": MessageLookupByLibrary.simpleMessage(
      "https://thelinckl.com.my/",
    ),
    "lisettesCafe": MessageLookupByLibrary.simpleMessage(
      "Café & Boulangerie Lisette",
    ),
    "lisettesCafeHours": MessageLookupByLibrary.simpleMessage(
      "8h00 - 22h00 (Tous les jours)",
    ),
    "lisettesCafeLocation": MessageLookupByLibrary.simpleMessage(
      "N° 8, Jalan Kemuja, Bangsar, 59000 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement..."),
    "loadingData": MessageLookupByLibrary.simpleMessage(
      "Chargement des données...",
    ),
    "location": MessageLookupByLibrary.simpleMessage("Emplacement"),
    "locationCityCentre": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Centre-ville, 50050 Kuala Lumpur",
    ),
    "locationIlhamTower": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Tour Ilham, 8, Jalan Binjai, 50450 Kuala Lumpur",
    ),
    "locationIstanaNegara": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Jalan Istana, 50460 Kuala Lumpur",
    ),
    "locationJalanHangKasturi": MessageLookupByLibrary.simpleMessage(
      "Emplacement : N° 10, 1er-3e étage, Jalan Hang Kasturi",
    ),
    "locationJalanRaja": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Jalan Raja, Centre-ville, 50050 Kuala Lumpur",
    ),
    "locationKampungAttap": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Kampung Attap, 50000 Kuala Lumpur",
    ),
    "locationParliamentRoad": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Jardin botanique de Perdana, Jalan Parlimen, 50480 Kuala Lumpur",
    ),
    "locationSultanHishamuddin": MessageLookupByLibrary.simpleMessage(
      "Emplacement : Jalan Sultan Hishamuddin, Kampung Attap, 50000 Kuala Lumpur",
    ),
    "lrtDescription": MessageLookupByLibrary.simpleMessage(
      "Le Système léger sur rail (LRT) est l\'un des moyens de transport en commun les plus utilisés. Le LRT est divisé en deux lignes : Ampang/Sri Petaling et Kelana Jaya. C\'est le moyen de transport idéal si vous prévoyez de visiter des endroits qui ne sont pas à proximité du centre-ville de Kuala Lumpur. Ligne d assistance : 03-7885 2585",
    ),
    "lrtTitle": MessageLookupByLibrary.simpleMessage(
      "Système léger sur rail (LRT)",
    ),
    "manjaOldMalaya": MessageLookupByLibrary.simpleMessage("Manja Old Malaya"),
    "manjaOldMalayaHours": MessageLookupByLibrary.simpleMessage(
      "12h00 - 00h00 (Tous les jours)",
    ),
    "manjaOldMalayaLocation": MessageLookupByLibrary.simpleMessage(
      "6, Lorong Raja Chulan, Kuala Lumpur, 50250 Kuala Lumpur",
    ),
    "manjakaki": MessageLookupByLibrary.simpleMessage("Manjakaki"),
    "manjakakiHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Tous les jours)",
    ),
    "manjakakiLocation": MessageLookupByLibrary.simpleMessage(
      "Mid Valley Megamall, Lot N°2, LG, 59, Lingkaran Syed Putra, Mid Valley City, 59200 Kuala Lumpur",
    ),
    "manjakakiWebsite": MessageLookupByLibrary.simpleMessage(""),
    "mantananiIsland": MessageLookupByLibrary.simpleMessage("Île de Mantanani"),
    "mantananiIslandContent": MessageLookupByLibrary.simpleMessage(
      "Près de Kota Belud, à Sabah, l\'île de Mantanani offre certains des meilleurs sites de plongée de Bornéo. Les snorkelers et plongeurs affluent pour nager avec des hippocampes et des raies lors d\'excursions d\'une journée depuis la capitale. Les plongeurs certifiés peuvent plonger dans plus de 20 lieux, y compris trois épaves de navires. Après quelques heures dans la mer de Chine méridionale, détendez-vous et profitez du célèbre coucher de soleil de Bornéo sur les plages de sable blanc immaculé.",
    ),
    "marinisOn57": MessageLookupByLibrary.simpleMessage("Marinis On 57"),
    "marinisOn57Location": MessageLookupByLibrary.simpleMessage(
      "57 Menara 3 Petronas Persiaran, Centre-ville de Kuala Lumpur, 50088 Kuala Lumpur",
    ),
    "masjidAbdullahHukum": MessageLookupByLibrary.simpleMessage(
      "Mosquée Jamek Abdullah Hukum - KL Eco City",
    ),
    "masjidAbdullahHukumLocation": MessageLookupByLibrary.simpleMessage(
      "59200 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "masjidAlBukhari": MessageLookupByLibrary.simpleMessage(
      "Mosquée Al Bukhari",
    ),
    "masjidAlBukhariLocation": MessageLookupByLibrary.simpleMessage(
      "1, Jalan Hang Tuah, Bukit Bintang, 55200 Kuala Lumpur",
    ),
    "masjidAlFirdaus": MessageLookupByLibrary.simpleMessage(
      "Mosquée Al-Firdaus",
    ),
    "masjidAlFirdausLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Masjid Firdaus, Jalan 1/42, Segambut Luar, 51200 Kuala Lumpur",
    ),
    "masjidAsySyakirin": MessageLookupByLibrary.simpleMessage(
      "Mosquée Asy-Syakirin KLCC",
    ),
    "masjidAsySyakirinLocation": MessageLookupByLibrary.simpleMessage(
      "Lot 41, Section, 58, Jalan Pinang, 50450 Kuala Lumpur",
    ),
    "masjidJamek": MessageLookupByLibrary.simpleMessage("Masjid Jamek"),
    "masjidJamekHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 12h30 ; 14h30 - 16h00 (Samedi-Jeudi) / Fermé les vendredis",
    ),
    "masjidJamekLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tun Perak, Centre-ville, 50050 Kuala Lumpur",
    ),
    "masjidJamiulEhsan": MessageLookupByLibrary.simpleMessage(
      "Mosquée Jamiul Ehsan",
    ),
    "masjidJamiulEhsanLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Pahang, Taman Setapak Indah Jaya, 53000 Kuala Lumpur",
    ),
    "masjidNegara": MessageLookupByLibrary.simpleMessage("Masjid Negara"),
    "masjidNegaraHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 23h00 (Samedi-Jeudi) / 14h45 - 18h00 (Vendredi)",
    ),
    "masjidNegaraLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Perdana, Tasik Perdana, 50480 Kuala Lumpur",
    ),
    "maxwellHill": MessageLookupByLibrary.simpleMessage("Maxwell Hill, Perak"),
    "maxwellHillContent": MessageLookupByLibrary.simpleMessage(
      "Les Cameron Highlands sont le lieu de villégiature en montagne le plus fréquenté de Malaisie, avec un climat doux, des températures diurnes avoisinant les 25°C et des températures nocturnes autour de 18°C. Les hauts plateaux se divisent en trois localités : Tanah Rata, Brinchang, et Ringlet. Les Britanniques y cultivaient du thé sur les riches pentes de montagnes fertiles durant la période coloniale, une tradition perpétuée par les locaux. Depuis lors, Cameron Highlands est devenu le plus grand exportateur de thé de Malaisie. En dehors du thé, Cameron est également idéal pour la culture d\'arbres continentaux, de fruits et de légumes.",
    ),
    "medicalTourism": MessageLookupByLibrary.simpleMessage("Tourisme médical"),
    "merchantsLane": MessageLookupByLibrary.simpleMessage("Merchants Lane"),
    "merchantsLaneHours": MessageLookupByLibrary.simpleMessage(
      "8h00 - 22h00 (Tous les jours)",
    ),
    "merchantsLaneLocation": MessageLookupByLibrary.simpleMessage(
      "150, Jalan Petaling, Centre-ville, 50000 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "mercureKL": MessageLookupByLibrary.simpleMessage(
      "Mercure Kuala Lumpur Glenmarie",
    ),
    "mercureKLContact": MessageLookupByLibrary.simpleMessage("+603-5030 2888"),
    "mercureKLLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Kontraktor U1/14, Section U1, 40150 Shah Alam, Selangor",
    ),
    "miles_hotel": MessageLookupByLibrary.simpleMessage("Hôtel 1000 Miles"),
    "mossyForest": MessageLookupByLibrary.simpleMessage(
      "Forêt Moussue, Cameron Highlands",
    ),
    "mossyForestContent": MessageLookupByLibrary.simpleMessage(
      "La Forêt Moussue est un écosystème naturel qui ne se développe qu\'aux altitudes élevées des Cameron Highlands et d\'autres chaînes montagneuses de Malaisie. Des nuages bas, poussés par le vent, enveloppent les arbres dans une brume et une humidité persistantes, offrant un biotope parfait pour les mousses, les fougères, les lichens et les orchidées. Cette forêt tropicale humide sert également de refuge à une grande diversité d\'espèces montagnardes, comme les papillons, les rongeurs, les grenouilles, les oiseaux et les mammifères qui ne se trouvent que dans ce climat froid.",
    ),
    "mountPulai": MessageLookupByLibrary.simpleMessage("Mont Pulai, Johor"),
    "mountPulaiContent": MessageLookupByLibrary.simpleMessage(
      "Le Mont Pulai est une montagne de 654 mètres dans l\'état de Johor, en Malaisie péninsulaire. En raison de sa proximité et de son accès facile, c\'est une destination populaire de randonnée pour les Singapouriens et les locaux. Le sommet du Mont Pulai n\'est pas ouvert au public car il est sécurisé par l\'armée et abrite deux tours de communication. Le Mont Pulai est un sentier de boucle modérément fréquenté de 14,3 kilomètres près de Kulai, Johor, avec une cascade et un niveau de difficulté. Le sentier est également utilisé pour le camping, le cyclisme, la course et les promenades en pleine nature.",
    ),
    "mrtDescription": MessageLookupByLibrary.simpleMessage(
      "Le Système de transport rapide (MRT) est divisé en deux lignes ; la première est la ligne Sungai Buloh-Kajang de 51 km de long avec 31 stations le long de son parcours. Toutes les stations commencent à fonctionner à 6h00 chaque jour. Les heures de fermeture varient selon les stations. Un trajet unique coûte à partir de RM1.20. Ligne d assistance : 1800-82-6868",
    ),
    "mrtTitle": MessageLookupByLibrary.simpleMessage(
      "Système de transport rapide (MRT)",
    ),
    "museumOfAsianArts": MessageLookupByLibrary.simpleMessage(
      "Musée des arts asiatiques",
    ),
    "museumOfAsianArtsHours": MessageLookupByLibrary.simpleMessage(
      "8h30 - 17h00 (Lundi - Jeudi), 8h30 - 17h00 (Vendredi)",
    ),
    "museumOfAsianArtsLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Ilmu, 50603 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "museums": MessageLookupByLibrary.simpleMessage("Musées"),
    "muslim": MessageLookupByLibrary.simpleMessage("Musulman"),
    "mustVisit": MessageLookupByLibrary.simpleMessage("À voir absolument"),
    "nasiLemakDescription": MessageLookupByLibrary.simpleMessage(
      "Le Nasi Lemak est un riz parfumé traditionnellement cuit dans du lait de coco et des feuilles de pandan, servi avec du sambal épicé, des concombres, des anchois frits, un œuf et des cacahuètes grillées. Il est préférable de l\'accompagner d un verre de teh tarik bien chaud. La plupart des magasins ou stands offrent également des options supplémentaires telles que du rendang de poulet ou de bœuf, du poulet frit, du sambal aux crevettes et bien d\'autres.",
    ),
    "nationalArtGallery": MessageLookupByLibrary.simpleMessage(
      "Galerie nationale d art",
    ),
    "nationalArtGalleryHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 16h00 (Mardi - Dimanche), Fermé le lundi",
    ),
    "nationalArtGalleryLocation": MessageLookupByLibrary.simpleMessage(
      "N° 2, Jalan Temerloh, Titiwangsa, 53200 Kuala Lumpur",
    ),
    "nationalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "Pour en savoir plus sur l histoire et la culture de la Malaisie et voir des répliques de maisons malaises, de scènes de mariage et d\'expositions de chasse. Des instruments locaux et des costumes nationaux seront également exposés. En plus des expositions permanentes du musée, il y a aussi des expositions temporaires qui tournent pendant l\'année et sont situées dans le Hall Central.",
    ),
    "next": MessageLookupByLibrary.simpleMessage("Suivant"),
    "nightLife": MessageLookupByLibrary.simpleMessage("Vie nocturne"),
    "nightMarket": MessageLookupByLibrary.simpleMessage("Marché nocturne"),
    "nightOutDescription": MessageLookupByLibrary.simpleMessage(
      "Kuala Lumpur est une ville dynamique avec une scène nocturne incroyable. Rendez-vous à Bangsar ou Changkat Bukit Bintang pour vivre la vie nocturne de KL. Ces lieux offrent une variété de bars, avec leurs propres bars à cocktails et des DJs jouant de la musique toute la nuit. Avec ses restaurants uniques, ses bars branchés, ses boîtes de nuit tendance et ses spots de karaoké, il y en a pour tous les goûts.",
    ),
    "noEventsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun événement trouvé",
    ),
    "noEventsThisMonth": MessageLookupByLibrary.simpleMessage(
      "Aucun événement ce mois-ci",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "november": MessageLookupByLibrary.simpleMessage("Novembre"),
    "october": MessageLookupByLibrary.simpleMessage("Octobre"),
    "onboardingGetStarted": MessageLookupByLibrary.simpleMessage("Commencer"),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("Suivant"),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("Passer"),
    "onboardingSlide1Body": m24,
    "onboardingSlide1Title": m25,
    "onboardingSlide2Body": MessageLookupByLibrary.simpleMessage(
      "Trouvez des lieux dans Explore, consultez les détails et ajoutez-les à Mon voyage, jour par jour, avec horaires et rappels.",
    ),
    "onboardingSlide2Title": m26,
    "onboardingSlide3Body": m27,
    "onboardingSlide3Title": MessageLookupByLibrary.simpleMessage(
      "Lisez le guide, demandez à Travel Buddy",
    ),
    "onboardingSlideOf": m28,
    "open24Hours": MessageLookupByLibrary.simpleMessage(
      "Ouvert 24 heures (Tous les jours)",
    ),
    "operatingHours": MessageLookupByLibrary.simpleMessage(
      "Horaires d ouverture",
    ),
    "ophthalmologist": MessageLookupByLibrary.simpleMessage("Ophtalmologue"),
    "others": MessageLookupByLibrary.simpleMessage("Autres"),
    "ourArtProjects": MessageLookupByLibrary.simpleMessage(
      "NOS projets d art (Le bâtiment Zhongshan)",
    ),
    "ourArtProjectsHours": MessageLookupByLibrary.simpleMessage(
      "11h00 - 19h00 (Mardi - Samedi), Fermé le dimanche et le lundi",
    ),
    "ourArtProjectsLocation": MessageLookupByLibrary.simpleMessage(
      "80A, Jalan Rotan, Kampung Attap, 50460 Kuala Lumpur",
    ),
    "ourCompany": MessageLookupByLibrary.simpleMessage("Notre entreprise"),
    "ourCompanyDescription": MessageLookupByLibrary.simpleMessage(
      "KL Le Guide est un guide trimestriel, publié pour la première fois en août 2007. Nous sommes un guide de voyage gratuit qui aide les voyageurs à organiser leur séjour dans la capitale de la Malaisie, Kuala Lumpur. KL Le Guide comprend des conseils de voyage, des lieux à explorer, des sites adaptés aux enfants, des hôtels, et plus encore. Avec KL Le Guide, naviguer dans la ville devient plus facile.",
    ),
    "ozmosisSpa": MessageLookupByLibrary.simpleMessage(
      "Ozmosis Health & Day Spa",
    ),
    "ozmosisSpaHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 21h00 (Lundi-Dimanche)",
    ),
    "ozmosisSpaLocation": MessageLookupByLibrary.simpleMessage(
      "16-1, Jalan Telawi 2, Bangsar, 59100 Kuala Lumpur",
    ),
    "ozmosisSpaWebsite": MessageLookupByLibrary.simpleMessage(""),
    "pangkorIsland": MessageLookupByLibrary.simpleMessage("Île de Pangkor"),
    "pangkorIslandContent": MessageLookupByLibrary.simpleMessage(
      "Découvrez l\'île de Pangkor si vous recherchez un endroit sans touristes. Située près de la côte de Perak, l\'île offre des plages désertes, une eau propre et une jungle dense surplombant le centre. Les visiteurs apprécient l\'opportunité de bronzer sous les palmiers sans âme qui vive à proximité. Visitez également le fort colonial hollandais et prenez des photos d\'un quai en bois traditionnel.",
    ),
    "panoramaHill": MessageLookupByLibrary.simpleMessage(
      "Colline Panorama, Sungai Lembing",
    ),
    "panoramaHillContent": MessageLookupByLibrary.simpleMessage(
      "La Colline Panorama est située à Sungai Lembing, à 45 kilomètres au nord-ouest de Kuantan. D\'une hauteur de 271 mètres, il n\'y a qu\'un seul chemin jusqu\'au sommet. Commencez en bas de l\'escalier et montez progressivement. La principale caractéristique du sentier est un escalier avec des rampes ; quelques sections courtes seulement sont sans escalier. Une fois au sommet de la colline, vous pourrez voir une vue panoramique de la ville environnante. Il faut généralement entre 30 et 45 minutes pour atteindre le sommet de la Colline Panorama.",
    ),
    "parks": MessageLookupByLibrary.simpleMessage("Parcs"),
    "penangNationalPark": MessageLookupByLibrary.simpleMessage(
      "Parc National de Penang, Penang",
    ),
    "penangNationalParkContent": MessageLookupByLibrary.simpleMessage(
      "Il s\'agit du plus petit parc national de Malaisie, avec une superficie de 23 kilomètres carrés, mais ses forêts bordées de plages abritent des singes à feuilles argentées, des lémuriens volants, des chats-léopards, ainsi qu\'une multitude de lézards, d\'amphibiens et de reptiles. Des activités comme les balades en forêt et les excursions en bateau vers des plages de sable doré complètent agréablement une journée. Le parc propose deux sentiers principaux : l\'un longe la côte jusqu\'à Monkey Beach, et l\'autre traverse les collines, passant par la jungle jusqu\'aux plages plus isolées, où se trouve le sanctuaire des tortues.",
    ),
    "petalingStreet": MessageLookupByLibrary.simpleMessage("Rue Petaling"),
    "petalingStreetDescription": MessageLookupByLibrary.simpleMessage(
      "La Rue Petaling se transforme en un marché nocturne animé après la tombée de la nuit, offrant une variété de lieux de vie nocturne et de divertissement.",
    ),
    "petalingStreetHours": MessageLookupByLibrary.simpleMessage(
      "Ouvert 24 heures (Tous les jours)",
    ),
    "petalingStreetLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Petaling, Centre-ville, 50000 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "petrosainsKlcc": MessageLookupByLibrary.simpleMessage("Petrosains KLCC"),
    "petrosainsKlccHours": MessageLookupByLibrary.simpleMessage(
      "9h30 - 17h30 (Mar - Dim)",
    ),
    "petrosainsKlccLocation": MessageLookupByLibrary.simpleMessage(
      "Niveau 4, Suria KLCC, Tours jumelles PETRONAS, Centre-ville de Kuala Lumpur, 50088 Kuala Lumpur",
    ),
    "phone": MessageLookupByLibrary.simpleMessage("Téléphone"),
    "pickALanguage": MessageLookupByLibrary.simpleMessage(
      "Choisissez une langue",
    ),
    "placeAddToTrip": MessageLookupByLibrary.simpleMessage(
      "Ajouter à Mon voyage",
    ),
    "placeAddedToDay": m29,
    "placeAlreadyAdded": MessageLookupByLibrary.simpleMessage("Déjà ajouté"),
    "placeAlreadyInDay": m30,
    "placeBack": MessageLookupByLibrary.simpleMessage("Retour"),
    "placeChooseDay": MessageLookupByLibrary.simpleMessage(
      "Ajouter à quel jour ?",
    ),
    "placeClosed": MessageLookupByLibrary.simpleMessage("Fermé"),
    "placeDayCount": m31,
    "placeNewDay": MessageLookupByLibrary.simpleMessage("Nouveau jour"),
    "placeOpenInMaps": MessageLookupByLibrary.simpleMessage("Ouvrir dans Maps"),
    "placeOpenNow": MessageLookupByLibrary.simpleMessage("Ouvert"),
    "placePhotoOf": m32,
    "placeRemovedToast": MessageLookupByLibrary.simpleMessage(
      "Retiré des favoris",
    ),
    "placeSave": MessageLookupByLibrary.simpleMessage("Enregistrer le lieu"),
    "placeSavedToast": MessageLookupByLibrary.simpleMessage("Enregistré"),
    "placeUnsave": MessageLookupByLibrary.simpleMessage("Retirer des favoris"),
    "placeViewTrip": MessageLookupByLibrary.simpleMessage("Voir le voyage"),
    "placesOfWorship": MessageLookupByLibrary.simpleMessage("Lieux de culte"),
    "placesToShop": MessageLookupByLibrary.simpleMessage("Lieux de shopping"),
    "placesToStay": MessageLookupByLibrary.simpleMessage("Lieux où séjourner"),
    "plasticSurgery": MessageLookupByLibrary.simpleMessage(
      "Chirurgie Plastique",
    ),
    "pods_contact": MessageLookupByLibrary.simpleMessage("+603-2276 0858"),
    "pods_description": MessageLookupByLibrary.simpleMessage(""),
    "pods_hostel": MessageLookupByLibrary.simpleMessage(
      "PODs L\'auberge et Café des Routards, Kuala Lumpur",
    ),
    "pods_location": MessageLookupByLibrary.simpleMessage(
      "G-6, 30, Jalan Thambipillay, Brickfields, 50470 Kuala Lumpur",
    ),
    "pods_website": MessageLookupByLibrary.simpleMessage(""),
    "pressBackAgainToExit": MessageLookupByLibrary.simpleMessage(
      "Appuyez de nouveau pour quitter",
    ),
    "previous": MessageLookupByLibrary.simpleMessage("Précédent"),
    "profileAccount": MessageLookupByLibrary.simpleMessage("Compte"),
    "profileAgeBelow18": MessageLookupByLibrary.simpleMessage(
      "Moins de 18 ans",
    ),
    "profileAgeGroup": MessageLookupByLibrary.simpleMessage("Tranche d’âge"),
    "profileAgeRequired": MessageLookupByLibrary.simpleMessage(
      "Choisissez votre tranche d’âge",
    ),
    "profileComingSoon": MessageLookupByLibrary.simpleMessage("Bientôt"),
    "profileCompleteHint": MessageLookupByLibrary.simpleMessage(
      "Ajoutez votre tranche d’âge, votre pays et vos centres d’intérêt",
    ),
    "profileCountry": MessageLookupByLibrary.simpleMessage("Pays"),
    "profileCountryRequired": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez votre pays",
    ),
    "profileDarkMode": MessageLookupByLibrary.simpleMessage("Mode sombre"),
    "profileDeleteAccount": MessageLookupByLibrary.simpleMessage(
      "Supprimer le compte",
    ),
    "profileDisplayName": MessageLookupByLibrary.simpleMessage("Nom affiché"),
    "profileDisplayNameRequired": MessageLookupByLibrary.simpleMessage(
      "Saisissez un nom affiché",
    ),
    "profileEdit": MessageLookupByLibrary.simpleMessage("Modifier le profil"),
    "profileInterestAttractions": MessageLookupByLibrary.simpleMessage(
      "Attractions",
    ),
    "profileInterestCulture": MessageLookupByLibrary.simpleMessage("Culture"),
    "profileInterestEvents": MessageLookupByLibrary.simpleMessage("Événements"),
    "profileInterestFood": MessageLookupByLibrary.simpleMessage("Cuisine"),
    "profileInterestNature": MessageLookupByLibrary.simpleMessage("Nature"),
    "profileInterestNightlife": MessageLookupByLibrary.simpleMessage(
      "Vie nocturne",
    ),
    "profileInterestShopping": MessageLookupByLibrary.simpleMessage("Shopping"),
    "profileInterests": MessageLookupByLibrary.simpleMessage(
      "Centres d’intérêt",
    ),
    "profileInterestsHint": MessageLookupByLibrary.simpleMessage(
      "Choisissez-en autant que vous voulez",
    ),
    "profileLogout": MessageLookupByLibrary.simpleMessage("Se déconnecter"),
    "profileLogoutBody": MessageLookupByLibrary.simpleMessage(
      "Vos lieux enregistrés et votre voyage restent sur cet appareil.",
    ),
    "profileLogoutTitle": MessageLookupByLibrary.simpleMessage(
      "Se déconnecter ?",
    ),
    "profileMemberFallback": MessageLookupByLibrary.simpleMessage(
      "Membre KL Buddy",
    ),
    "profileMyTrip": MessageLookupByLibrary.simpleMessage(
      "Itinéraire de mon voyage",
    ),
    "profileNewsletter": MessageLookupByLibrary.simpleMessage(
      "Recevoir les nouveautés mensuelles de KL",
    ),
    "profileNoCountry": MessageLookupByLibrary.simpleMessage(
      "Aucun pays trouvé",
    ),
    "profilePointsStamps": m33,
    "profilePrivacy": MessageLookupByLibrary.simpleMessage(
      "Paramètres de confidentialité",
    ),
    "profilePrivacyHint": MessageLookupByLibrary.simpleMessage(
      "Gérez l’utilisation de vos données par les annonces",
    ),
    "profilePrivacyNotNeeded": MessageLookupByLibrary.simpleMessage(
      "Aucun choix de confidentialité n’est requis dans votre région.",
    ),
    "profileSaved": m34,
    "profileSavedPlaces": m35,
    "profileSearchCountry": MessageLookupByLibrary.simpleMessage(
      "Rechercher un pays",
    ),
    "profileSignedInWith": m36,
    "profileState": MessageLookupByLibrary.simpleMessage("État (facultatif)"),
    "profileStateNone": MessageLookupByLibrary.simpleMessage("Non précisé"),
    "profileSystem": MessageLookupByLibrary.simpleMessage("Système"),
    "profileTitle": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage("Profil mis à jour"),
    "promotionalPopups": MessageLookupByLibrary.simpleMessage(
      "Fen?tres promotionnelles",
    ),
    "pulauLangkawi": MessageLookupByLibrary.simpleMessage(
      "Île de Pulau Langkawi",
    ),
    "pulauLangkawiContent": MessageLookupByLibrary.simpleMessage(
      "L\'île de Langkawi abrite certaines des plus belles plages de la Malaisie péninsulaire. L\'île combine des montagnes et des mangroves avec des côtes scintillantes. Faites une excursion d\'une journée à Pulau Dayang Bunting, inscrite par l\'UNESCO, nourrissez les aigles et regardez les singes nager pour se nourrir. Ou prenez votre serviette et bronzez sur Pantai Cenang avant de boire dans un bar de plage. Un autre avantage est que cette île est hors taxes, n\'hésitez pas à libérer votre passion pour le shopping !",
    ),
    "pulauRedang": MessageLookupByLibrary.simpleMessage("Île de Pulau Redang"),
    "pulauRedangContent": MessageLookupByLibrary.simpleMessage(
      "L\'une des plus grandes îles de la côte est de la Malaisie, Pulau Redang est renommée pour ses eaux cristallines et ses plages de sable blanc. C\'est l\'une des neuf îles qui forment un parc marin sanctuaire, offrant aux touristes la possibilité de faire du snorkeling et de la plongée. La plage est composée d\'un sable blanc et doux. Vous pouvez voir des coraux et des poissons à quelques mètres de la plage.",
    ),
    "pushNotification": MessageLookupByLibrary.simpleMessage(
      "Notifications push",
    ),
    "rapidKLBusDescription": MessageLookupByLibrary.simpleMessage(
      "Le Bus RapidKL est couramment vu à la plupart des stations de train et sert généralement de mode de transport en transit pour permettre aux passagers de rejoindre directement leur destination préférée. Chaque trajet en bus coûte jusqu\'à RM5.00 par trajet, payable en espèces exactes ou en utilisant la carte Touch n’ Go. Ligne d\'assistance : 03-7885 2585",
    ),
    "rapidKLBusTitle": MessageLookupByLibrary.simpleMessage("Bus RapidKL"),
    "readMore": MessageLookupByLibrary.simpleMessage("Lire la suite"),
    "recommendations": MessageLookupByLibrary.simpleMessage("Recommandations"),
    "restaurants": MessageLookupByLibrary.simpleMessage("Restaurants"),
    "ritz_carlton": MessageLookupByLibrary.simpleMessage("Le Ritz-Carlton"),
    "ritz_contact": MessageLookupByLibrary.simpleMessage("+603-2142 8000"),
    "ritz_description": MessageLookupByLibrary.simpleMessage(""),
    "ritz_location": MessageLookupByLibrary.simpleMessage(
      "168, Jln Imbi, Bukit Bintang, 55100 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "ritz_website": MessageLookupByLibrary.simpleMessage(""),
    "royalMuseumDescription": MessageLookupByLibrary.simpleMessage(
      "Le Musée Royal offre un aperçu du mode de vie royal, situé dans l ancien Palais National...",
    ),
    "royale_chulan": MessageLookupByLibrary.simpleMessage("Royale Chulan, KL"),
    "sampleLocalFlavour": MessageLookupByLibrary.simpleMessage(
      "Goûtez une saveur locale avec le Nasi Lemak",
    ),
    "sanctuaryMall": MessageLookupByLibrary.simpleMessage("Sanctuary Mall"),
    "sanctuaryMallHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Tous les jours)",
    ),
    "sanctuaryMallLocation": MessageLookupByLibrary.simpleMessage(
      "Persiaran Eco Sanctuary, 8/3, Eco Santuari, 42500, Selangor",
    ),
    "sanctuaryMallWebsite": MessageLookupByLibrary.simpleMessage(
      "https://www.facebook.com/SanctuaryMall",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "sevenWellsContent": MessageLookupByLibrary.simpleMessage(
      "La Cascade des Sept Puits, également connue sous le nom de Jalan Telaga Tujuh, est située à environ 20 minutes à pied du célèbre pont Langkawi Sky Bridge et est l\'une des attractions naturelles les plus époustouflantes de l\'île. La cascade dévale le mont Mat Cincang, le deuxième plus haut sommet de Langkawi, et est un lieu prisé des touristes et des habitants. La chute verticale complète fait 91 mètres de haut, mais seule une petite section est visible depuis le bas. Selon la légende, cette cascade est habitée par des fées et l\'eau a des propriétés apaisantes. La cascade a un aspect magique car elle est entourée par la nature, avec une riche flore et faune.",
    ),
    "sevenWellsWaterfall": MessageLookupByLibrary.simpleMessage(
      "Cascade des Sept Puits, Kedah",
    ),
    "shopLikeLocals": MessageLookupByLibrary.simpleMessage(
      "Faire du shopping comme les locaux",
    ),
    "shopUntilDrop": MessageLookupByLibrary.simpleMessage(
      "Faites du shopping jusqu à épuisement à Petaling Street",
    ),
    "showAdsAndVoucher": MessageLookupByLibrary.simpleMessage(
      "Afficher les publicit?s et les coupons au lancement",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Afficher moins"),
    "sightseeing": MessageLookupByLibrary.simpleMessage("Visites touristiques"),
    "sinSzeSiYaTemple": MessageLookupByLibrary.simpleMessage(
      "Temple Sin Sze Si Ya",
    ),
    "sinSzeSiYaTempleHours": MessageLookupByLibrary.simpleMessage(
      "7h00 - 17h00 (Tous les jours)",
    ),
    "sinSzeSiYaTempleLocation": MessageLookupByLibrary.simpleMessage(
      "113A, Jalan Tun H S Lee, Centre-ville, 50050 Kuala Lumpur",
    ),
    "sipadanIsland": MessageLookupByLibrary.simpleMessage("Île de Sipadan"),
    "sipadanIslandContent": MessageLookupByLibrary.simpleMessage(
      "Une petite île près de Semporna, à Sabah, est classée parmi les meilleures régions de plongée au monde. Vous ne trouverez ni hébergement ni de nombreuses installations sur l\'île. Il est recommandé de faire une excursion durant votre voyage. Le vol de Kota Kinabalu à Semporna et une heure de bateau jusqu\'aux tortues et bancs de barracudas en valent la peine. Depuis son statut de zone protégée en 2002, moins de touristes obtiennent un permis pour visiter le sommet de calcaire.",
    ),
    "somaPlasticSurgery": MessageLookupByLibrary.simpleMessage(
      "Chirurgie plastique Soma",
    ),
    "somaPlasticSurgeryHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 17h00 (Lun - Ven), 9h00 - 13h00 (Sam), Fermé le dimanche",
    ),
    "somaPlasticSurgeryLocation": MessageLookupByLibrary.simpleMessage(
      "45B, 2e étage, Jalan SS15/5a, SS15, 47500 Subang Jaya, Selangor",
    ),
    "somaPlasticSurgeryPhone": MessageLookupByLibrary.simpleMessage(
      "+603-5887 44229",
    ),
    "songketRestaurant": MessageLookupByLibrary.simpleMessage(
      "Restaurant Songket",
    ),
    "songketRestaurantHours": MessageLookupByLibrary.simpleMessage(
      "12h00 - 22h00 (Tous les jours)",
    ),
    "songketRestaurantLocation": MessageLookupByLibrary.simpleMessage(
      "31G, Plaza Crystavilla, 1, Jalan 22a/70a, Desa Sri Hartamas, 50480 Kuala Lumpur",
    ),
    "spaTime": MessageLookupByLibrary.simpleMessage("Temps pour le spa"),
    "spendNightOut": MessageLookupByLibrary.simpleMessage(
      "Passez une nuit dehors",
    ),
    "splashBegin": m37,
    "splashTagline": m38,
    "sriKandaswamyTemple": MessageLookupByLibrary.simpleMessage(
      "Temple Sri Kandaswamy",
    ),
    "sriKandaswamyTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Brickfields, 50470 Kuala Lumpur",
    ),
    "sriMahamariammanTemple": MessageLookupByLibrary.simpleMessage(
      "Temple Sri Mahamariamman",
    ),
    "sriMahamariammanTempleHours": MessageLookupByLibrary.simpleMessage(
      "6h00 - 20h30 (Dim-Jeu) / 6h00 - 21h30 (Vendredi) / 6h00 - 21h00 (Dimanche)",
    ),
    "sriMahamariammanTempleLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Tun H S Lee, Centre-ville, 50000 Kuala Lumpur",
    ),
    "stMarysAnglicanCathedral": MessageLookupByLibrary.simpleMessage(
      "Cathédrale anglicane Saint Mary",
    ),
    "stMarysAnglicanCathedralLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Raja, Centre-ville, 50050 Kuala Lumpur",
    ),
    "streetFood": MessageLookupByLibrary.simpleMessage("Nourriture de rue"),
    "sultanAbdulSamadDescription": MessageLookupByLibrary.simpleMessage(
      "Le bâtiment Sultan Abdul Samad, construit en 1897, présente une architecture gothique, occidentale et mauresque...",
    ),
    "sungaiLembing": MessageLookupByLibrary.simpleMessage(
      "Sungai Lembing, Pahang",
    ),
    "sungaiLembingContent": MessageLookupByLibrary.simpleMessage(
      "La Malaisie est dotée de nombreuses forêts tropicales qui abritent des cascades à couper le souffle. La Cascade de l\'Arc-en-Ciel se trouve à 45 kilomètres au nord-ouest de Kuantan, en Malaisie péninsulaire, dans la ville de Sungai Lembing. Chaque matin, entre 9h et 10h, le soleil frappe l\'eau au pied de la cascade, créant un magnifique arc-en-ciel. Les gens viennent de partout pour faire le trajet d\'une heure et demie jusqu\'à la cascade uniquement pour voir la beauté de la nature. La Cascade de l\'Arc-en-Ciel est une grande chute d\'eau cachée dans la forêt de Sungai Lembing, accessible en véhicule tout-terrain et randonnée.",
    ),
    "sungaiPisangContent": MessageLookupByLibrary.simpleMessage(
      "La cascade de Pisang est un sentier aller-retour de 3,1 kilomètres avec une cascade près de Gombak, Selangor, Malaisie. Il convient aux randonneurs de tous niveaux. Le sentier est ouvert toute l\'année et est souvent utilisé pour le camping, le vélo et l\'observation des oiseaux. Près du sommet de la cascade, il y a des endroits idéaux pour des pique-niques et des campements. Une randonnée de loisir qui vous oblige à traverser une cascade, préparez-vous à avoir les chaussures mouillées.",
    ),
    "sungaiPisangWaterfall": MessageLookupByLibrary.simpleMessage(
      "Cascade de Sungai Pisang, Grottes de Batu",
    ),
    "tamanConnaught": MessageLookupByLibrary.simpleMessage(
      "Marché nocturne de Taman Connaught",
    ),
    "tamanConnaughtHours": MessageLookupByLibrary.simpleMessage(
      "18h00 - 01h00 (Mercredi)",
    ),
    "tamanConnaughtLocation": MessageLookupByLibrary.simpleMessage(
      "130, 108, Jalan Cerdas, Taman Connaught, 56000 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "tamanEkoRimba": MessageLookupByLibrary.simpleMessage(
      "Taman Eko Rimba, Kuala Lumpur",
    ),
    "tamanEkoRimbaLocation": MessageLookupByLibrary.simpleMessage(
      "Kuala Lumpur, 50250 Kuala Lumpur, Territoire Fédéral de Kuala Lumpur",
    ),
    "textilesMuseum": MessageLookupByLibrary.simpleMessage(
      "Musée national des textiles",
    ),
    "textilesMuseumHours": MessageLookupByLibrary.simpleMessage(
      "9h00 - 18h00 (Tous les jours)",
    ),
    "textilesMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "26, Jalan Sultan Hishamuddin, Centre-ville, 50000 Kuala Lumpur",
    ),
    "theanHouTemple": MessageLookupByLibrary.simpleMessage("Temple Thean Hou"),
    "theanHouTempleHours": MessageLookupByLibrary.simpleMessage(
      "8h00 - 14h00 / 16h00 - 22h00 (Tous les jours)",
    ),
    "theanHouTempleLocation": MessageLookupByLibrary.simpleMessage(
      "65, Persiaran Endah, Taman Persiaran Desa, 50460 Kuala Lumpur",
    ),
    "timeZoneDescription": MessageLookupByLibrary.simpleMessage(
      "L heure standard en Malaisie est 8 heures en avance sur le GMT (GMT +8).",
    ),
    "timeZoneTitle": MessageLookupByLibrary.simpleMessage("Fuseau horaire"),
    "topPlacesToStay": MessageLookupByLibrary.simpleMessage(
      "Meilleurs endroits où séjourner",
    ),
    "travelTips": MessageLookupByLibrary.simpleMessage("Conseils de voyage"),
    "tripAddCost": MessageLookupByLibrary.simpleMessage("Ajouter un coût"),
    "tripAddDay": MessageLookupByLibrary.simpleMessage("Ajouter un jour"),
    "tripChangeReminder": MessageLookupByLibrary.simpleMessage(
      "Modifier le rappel",
    ),
    "tripChooseDay": MessageLookupByLibrary.simpleMessage("Vers quel jour ?"),
    "tripCostInvalid": MessageLookupByLibrary.simpleMessage(
      "Saisissez un montant comme 25 ou 25.50",
    ),
    "tripCostTitle": MessageLookupByLibrary.simpleMessage("Coût estimé"),
    "tripCostTooLarge": MessageLookupByLibrary.simpleMessage(
      "Ce montant est trop élevé",
    ),
    "tripDayEmpty": MessageLookupByLibrary.simpleMessage(
      "Rien de prévu pour ce jour.",
    ),
    "tripDayTotal": m39,
    "tripEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Ouvrez un lieu et touchez Ajouter à mon voyage pour planifier vos journées ici.",
    ),
    "tripEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Votre voyage est vide",
    ),
    "tripExplorePlaces": MessageLookupByLibrary.simpleMessage(
      "Explorer des lieux",
    ),
    "tripMore": MessageLookupByLibrary.simpleMessage("Plus d\'options"),
    "tripMoveToDay": MessageLookupByLibrary.simpleMessage(
      "Déplacer vers un autre jour",
    ),
    "tripMovedTo": m40,
    "tripReminderBody": m41,
    "tripReminderChannel": MessageLookupByLibrary.simpleMessage(
      "Rappels de voyage",
    ),
    "tripReminderDenied": MessageLookupByLibrary.simpleMessage(
      "Les notifications de KL The Guide sont désactivées",
    ),
    "tripReminderOn": m42,
    "tripReminderPast": MessageLookupByLibrary.simpleMessage(
      "Choisissez une heure à venir",
    ),
    "tripReminderRemoved": MessageLookupByLibrary.simpleMessage(
      "Rappel supprimé",
    ),
    "tripReminderSet": m43,
    "tripRemoveDay": m44,
    "tripRemoveDayBody": m45,
    "tripRemoveItem": MessageLookupByLibrary.simpleMessage("Retirer du voyage"),
    "tripRemoveReminder": MessageLookupByLibrary.simpleMessage(
      "Supprimer le rappel",
    ),
    "tripRemoved": m46,
    "tripReorder": MessageLookupByLibrary.simpleMessage(
      "Faites glisser pour réorganiser",
    ),
    "tripSetReminder": MessageLookupByLibrary.simpleMessage(
      "Ajouter un rappel",
    ),
    "tripShare": MessageLookupByLibrary.simpleMessage("Partager le voyage"),
    "tripShareHeading": MessageLookupByLibrary.simpleMessage(
      "Mon voyage — KL The Guide",
    ),
    "tripTitle": MessageLookupByLibrary.simpleMessage("Mon voyage à KL"),
    "tripTotal": m47,
    "tuguNegaraDescription": MessageLookupByLibrary.simpleMessage(
      "Le Monument National commémore les soldats tombés pour l indépendance de la Malaisie...",
    ),
    "tunkuAbdulRahmanMemorial": MessageLookupByLibrary.simpleMessage(
      "Mémorial Tunku Abdul Rahman Putra",
    ),
    "tunkuAbdulRahmanMemorialHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 17h30 (Mardi à Dimanche), Fermé le Vendredi (12h00 - 15h00)",
    ),
    "tunkuAbdulRahmanMemorialLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Dato Onn, 50480 Kuala Lumpur",
    ),
    "uluChepor": MessageLookupByLibrary.simpleMessage("Ulu Chepor, Perak"),
    "uluCheporContent": MessageLookupByLibrary.simpleMessage(
      "La cascade Lata Ulu Chepor se situe à seulement 10 kilomètres de la ville d\'Ipoh et est entourée de collines de forêt tropicale luxuriante. Le parc est accessible par la Route A1 vers Chemor, près du péage d\'Ipoh Utara. Cet endroit est idéal pour respirer de l\'air frais, se détendre et faire un pique-nique le week-end. Pour les visiteurs souhaitant rester plus longtemps ou participer à des événements éducatifs et récréatifs, des installations telles qu\'un camping, une salle polyvalente, une salle de prière et des toilettes sont disponibles. Le parc est bien entretenu et signalé sur la voie principale. Pour les plus audacieux, il y a même un sentier de descente.",
    ),
    "upcomingEvents": MessageLookupByLibrary.simpleMessage(
      "Événements à venir",
    ),
    "updateAvailable": MessageLookupByLibrary.simpleMessage(
      "Une nouvelle version de l application est disponible. Veuillez mettre à jour pour profiter des nouvelles fonctionnalités.",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour plus tard",
    ),
    "updateNow": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour maintenant",
    ),
    "updateRequired": MessageLookupByLibrary.simpleMessage(
      "Mise à jour requise",
    ),
    "urbanMuseum": MessageLookupByLibrary.simpleMessage("Musée urbain"),
    "urbanMuseumHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 20h30 (Mardi - Dimanche), Fermé le lundi",
    ),
    "urbanMuseumLocation": MessageLookupByLibrary.simpleMessage(
      "3, Jalan Bedara, Bukit Bintang, 50200 Kuala Lumpur, Wilayah Persekutuan Kuala Lumpur",
    ),
    "urbanRetreatSpaKL": MessageLookupByLibrary.simpleMessage(
      "Urban Retreat Spa KL",
    ),
    "urbanRetreatSpaKLHours": MessageLookupByLibrary.simpleMessage(
      "11h00 - 22h00 (Tous les jours)",
    ),
    "urbanRetreatSpaKLLocation": MessageLookupByLibrary.simpleMessage(
      "N° 1, Lot 15, 2e étage, 1 Mont Kiara, Jalan Mont Kiara, Territoire Fédéral, Kuala Lumpur",
    ),
    "urbanRetreatSpaKLWebsite": MessageLookupByLibrary.simpleMessage(""),
    "victoriaFountainDescription": MessageLookupByLibrary.simpleMessage(
      "La fontaine de la reine Victoria, achevée en 1904, présente deux niveaux et des gargouilles sur ses fondations...",
    ),
    "viewDetails": MessageLookupByLibrary.simpleMessage("Voir les détails"),
    "visaAndPassportDescription": MessageLookupByLibrary.simpleMessage(
      "Les passeports doivent être valides pendant au moins 6 mois à la date d entrée. Les exigences en matière de visa varient de temps en temps, il est donc recommandé de vérifier auprès de l\'ambassade ou du consulat de Malaisie, ou sur le site Web du Département de l\'immigration.",
    ),
    "visaAndPassportTitle": MessageLookupByLibrary.simpleMessage(
      "Visa et Passeport",
    ),
    "vistaEyeSpecialist": MessageLookupByLibrary.simpleMessage(
      "Vista Eye Specialist",
    ),
    "vistaEyeSpecialistHours": MessageLookupByLibrary.simpleMessage(
      "10h00 - 22h00 (Lun - Dim)",
    ),
    "vistaEyeSpecialistLocation": MessageLookupByLibrary.simpleMessage(
      "Lot G217, Rez-de-chaussée, Mid Valley Megamall, 59200 Kuala Lumpur",
    ),
    "vistaEyeSpecialistPhone": MessageLookupByLibrary.simpleMessage(
      "+603-22423937",
    ),
    "vouchers": MessageLookupByLibrary.simpleMessage("Bons"),
    "walkThroughForest": MessageLookupByLibrary.simpleMessage(
      "Promenez-vous dans une forêt au cœur de la ville",
    ),
    "waterfall": MessageLookupByLibrary.simpleMessage("Cascade"),
    "weatherDescription": MessageLookupByLibrary.simpleMessage(
      "Le climat à Kuala Lumpur est assez humide tout au long de l\'année. Toute personne voyageant à KL doit toujours être prête pour des pluies à tout moment de l\'année. Néanmoins, la meilleure période pour visiter KL est de mai à juillet ou de décembre à février. La météo peut être très chaude entre mars et avril. En raison des feux de forêt à Sumatera qui surviennent généralement entre juin et août, les particules de poussière peuvent créer une brume sur KL, ce qui en fait une période moins idéale pour visiter la ville.",
    ),
    "weatherTitle": MessageLookupByLibrary.simpleMessage("Météo"),
    "website": MessageLookupByLibrary.simpleMessage("Site web"),
    "wesleyMethodistChurch": MessageLookupByLibrary.simpleMessage(
      "Église méthodiste Wesley de Kuala Lumpur",
    ),
    "wesleyMethodistChurchHours": MessageLookupByLibrary.simpleMessage(
      "8h30 - 16h30 (Lun-Ven) / 8h30 - 12h30 (Sam) / 8h00 - 10h30 (Dim)",
    ),
    "wesleyMethodistChurchLocation": MessageLookupByLibrary.simpleMessage(
      "2, Jalan Wesley, Centre-ville, 50150 Kuala Lumpur",
    ),
    "whatToDo": MessageLookupByLibrary.simpleMessage("Que faire"),
    "whatToEat": MessageLookupByLibrary.simpleMessage("Que manger"),
    "whatsapp": MessageLookupByLibrary.simpleMessage("Whatsapp"),
    "whitewaterRafting": MessageLookupByLibrary.simpleMessage(
      "Rafting en Eau Vive à Kuala Kubu Bharu",
    ),
    "whitewaterRaftingContent": MessageLookupByLibrary.simpleMessage(
      "Les excursions de rafting en eau vive se déroulent le long de la rivière Hulu Selangor. Le rafting en eau vive apporte une sensation d\'excitation grâce à une dérive exaltante en fin de parcours, avec une belle vue sur la nature le long des berges de la rivière.",
    ),
    "wildflowersKL": MessageLookupByLibrary.simpleMessage("Wildflowers KL"),
    "wildflowersKLHours": MessageLookupByLibrary.simpleMessage(
      "12h00 - 00h00 (Ven-Sam) 12h00 - 22h00 (Dim) 17h00 - 22h00 (Mar, Mer, Jeu) Lundi (Fermé)",
    ),
    "wildflowersKLLocation": MessageLookupByLibrary.simpleMessage(
      "Jalan Petaling, 50000 Kuala Lumpur",
    ),
    "workingHours": MessageLookupByLibrary.simpleMessage("Lundi-Vendredi "),
    "ymca_contact": MessageLookupByLibrary.simpleMessage("+603-2274 1439"),
    "ymca_description": MessageLookupByLibrary.simpleMessage(""),
    "ymca_hostel": MessageLookupByLibrary.simpleMessage(
      "YMCA de Kuala Lumpur Hostel",
    ),
    "ymca_location": MessageLookupByLibrary.simpleMessage(
      "95, Jalan Padang Belia, Brickfields, 50470 Kuala Lumpur, Territoire fédéral de Kuala Lumpur",
    ),
    "ymca_website": MessageLookupByLibrary.simpleMessage(""),
    "zetaBar": MessageLookupByLibrary.simpleMessage("Zeta Bar"),
    "zetaBarLocation": MessageLookupByLibrary.simpleMessage(
      "Niveau 5, 3, Jalan Stesen Sentral, Kuala Lumpur Sentral, 50470 Kuala Lumpur",
    ),
  };
}
