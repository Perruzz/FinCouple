// Glifi Phosphor Icons usati da FinCouple (font MIT in assets/fonts/phosphor).
//
// Flutter 3.50 rende `IconData` una classe `final` con argomenti costanti
// obbligatori: il pacchetto `phosphor_flutter` (che la estende) non compila
// più, quindi i font Phosphor 2.1 sono inclusi nel progetto e qui ci sono le
// costanti tipizzate dei soli glifi usati. Restano tutte `const`, così il tree
// shaking dei font continua a funzionare nelle build release.
//
// Per aggiungere un'icona: cercarne il nome su https://phosphoricons.com,
// ricavare il codepoint dello stile desiderato (es. dal file
// `phosphor_icons_regular.dart` del pacchetto phosphor_flutter 2.1) e
// aggiungere la costante nella classe corrispondente.

import 'package:flutter/widgets.dart';

/// Stile Regular: tratto pieno da 1,5 px, per la UI di servizio.
abstract final class PhRegular {
  static const family = 'PhosphorRegular';

  static const archive = IconData(0xe00c, fontFamily: family);
  static const arrowCircleDown = IconData(0xe028, fontFamily: family);
  static const arrowCircleUp = IconData(0xe030, fontFamily: family);
  static const arrowClockwise = IconData(0xe036, fontFamily: family);
  static const arrowCounterClockwise = IconData(0xe038, fontFamily: family);
  static const arrowDown = IconData(0xe03e, fontFamily: family);
  static const arrowDownLeft = IconData(0xe040, fontFamily: family);
  static const arrowLeft = IconData(0xe058, fontFamily: family);
  static const arrowRight = IconData(0xe06c, fontFamily: family);
  static const arrowUpRight = IconData(0xe092, fontFamily: family);
  static const arrowsClockwise = IconData(0xe094, fontFamily: family);
  static const arrowsDownUp = IconData(0xe098, fontFamily: family);
  static const arrowsLeftRight = IconData(0xe0a0, fontFamily: family);
  static const at = IconData(0xe0ac, fontFamily: family);
  static const backspace = IconData(0xe0ae, fontFamily: family);
  static const basket = IconData(0xe964, fontFamily: family);
  static const bellRinging = IconData(0xe5e8, fontFamily: family);
  static const briefcase = IconData(0xe0ee, fontFamily: family);
  static const broom = IconData(0xec54, fontFamily: family);
  static const buildings = IconData(0xe102, fontFamily: family);
  static const calculator = IconData(0xe538, fontFamily: family);
  static const calendar = IconData(0xe108, fontFamily: family);
  static const calendarBlank = IconData(0xe10a, fontFamily: family);
  static const calendarCheck = IconData(0xe712, fontFamily: family);
  static const calendarDot = IconData(0xe7b2, fontFamily: family);
  static const calendarDots = IconData(0xe7b4, fontFamily: family);
  static const calendarPlus = IconData(0xe714, fontFamily: family);
  static const calendarX = IconData(0xe10c, fontFamily: family);
  static const camera = IconData(0xe10e, fontFamily: family);
  static const caretDown = IconData(0xe136, fontFamily: family);
  static const caretLeft = IconData(0xe138, fontFamily: family);
  static const caretRight = IconData(0xe13a, fontFamily: family);
  static const chartBar = IconData(0xe150, fontFamily: family);
  static const chartLineUp = IconData(0xe156, fontFamily: family);
  static const chartPieSlice = IconData(0xe15a, fontFamily: family);
  static const circleHalf = IconData(0xe18c, fontFamily: family);
  static const clock = IconData(0xe19a, fontFamily: family);
  static const cloud = IconData(0xe1aa, fontFamily: family);
  static const cloudArrowUp = IconData(0xe1ae, fontFamily: family);
  static const cloudCheck = IconData(0xe1b0, fontFamily: family);
  static const cloudSlash = IconData(0xe1b6, fontFamily: family);
  static const coins = IconData(0xe78e, fontFamily: family);
  static const columns = IconData(0xe546, fontFamily: family);
  static const copy = IconData(0xe1ca, fontFamily: family);
  static const currencyBtc = IconData(0xe618, fontFamily: family);
  static const currencyDollar = IconData(0xe550, fontFamily: family);
  static const currencyEur = IconData(0xe554, fontFamily: family);
  static const deviceMobile = IconData(0xe1e0, fontFamily: family);
  static const downloadSimple = IconData(0xe20c, fontFamily: family);
  static const export = IconData(0xeaf0, fontFamily: family);
  static const eye = IconData(0xe220, fontFamily: family);
  static const eyeSlash = IconData(0xe224, fontFamily: family);
  static const filePdf = IconData(0xe702, fontFamily: family);
  static const fingerprint = IconData(0xe23e, fontFamily: family);
  static const flag = IconData(0xe244, fontFamily: family);
  static const flagCheckered = IconData(0xea38, fontFamily: family);
  static const flask = IconData(0xe79e, fontFamily: family);
  static const funnelSimple = IconData(0xe268, fontFamily: family);
  static const gift = IconData(0xe276, fontFamily: family);
  static const globe = IconData(0xe288, fontFamily: family);
  static const handCoins = IconData(0xea8c, fontFamily: family);
  static const handshake = IconData(0xe582, fontFamily: family);
  static const hardDrives = IconData(0xe2a0, fontFamily: family);
  static const heart = IconData(0xe2a8, fontFamily: family);
  static const hourglassMedium = IconData(0xe2b8, fontFamily: family);
  static const houseLine = IconData(0xe2c4, fontFamily: family);
  static const imageBroken = IconData(0xe7a8, fontFamily: family);
  static const images = IconData(0xe836, fontFamily: family);
  static const info = IconData(0xe2ce, fontFamily: family);
  static const key = IconData(0xe2d6, fontFamily: family);
  static const link = IconData(0xe2e2, fontFamily: family);
  static const lockSimple = IconData(0xe308, fontFamily: family);
  static const magnifyingGlass = IconData(0xe30c, fontFamily: family);
  static const magnifyingGlassMinus = IconData(0xe30e, fontFamily: family);
  static const minus = IconData(0xe32a, fontFamily: family);
  static const minusCircle = IconData(0xe32c, fontFamily: family);
  static const money = IconData(0xe588, fontFamily: family);
  static const moon = IconData(0xe330, fontFamily: family);
  static const notepad = IconData(0xe63e, fontFamily: family);
  static const palette = IconData(0xe6c8, fontFamily: family);
  static const pause = IconData(0xe39e, fontFamily: family);
  static const pencilSimple = IconData(0xe3b4, fontFamily: family);
  static const pencilSimpleLine = IconData(0xebc6, fontFamily: family);
  static const percent = IconData(0xe3b6, fontFamily: family);
  static const piggyBank = IconData(0xea04, fontFamily: family);
  static const play = IconData(0xe3d0, fontFamily: family);
  static const playCircle = IconData(0xe3d2, fontFamily: family);
  static const plusCircle = IconData(0xe3d6, fontFamily: family);
  static const printer = IconData(0xe3dc, fontFamily: family);
  static const pulse = IconData(0xe000, fontFamily: family);
  static const pushPin = IconData(0xe3e2, fontFamily: family);
  static const qrCode = IconData(0xe3e6, fontFamily: family);
  static const question = IconData(0xe3e8, fontFamily: family);
  static const receipt = IconData(0xe3ec, fontFamily: family);
  static const repeat = IconData(0xe3f6, fontFamily: family);
  static const rows = IconData(0xe5a2, fontFamily: family);
  static const scales = IconData(0xe750, fontFamily: family);
  static const scan = IconData(0xebb6, fontFamily: family);
  static const scroll = IconData(0xeb7a, fontFamily: family);
  static const sealCheck = IconData(0xe606, fontFamily: family);
  static const shield = IconData(0xe40a, fontFamily: family);
  static const shieldCheck = IconData(0xe40c, fontFamily: family);
  static const shoppingCartSimple = IconData(0xe420, fontFamily: family);
  static const signOut = IconData(0xe42a, fontFamily: family);
  static const slidersHorizontal = IconData(0xe434, fontFamily: family);
  static const squaresFour = IconData(0xe464, fontFamily: family);
  static const stack = IconData(0xe466, fontFamily: family);
  static const stopCircle = IconData(0xe46e, fontFamily: family);
  static const storefront = IconData(0xe470, fontFamily: family);
  static const sun = IconData(0xe472, fontFamily: family);
  static const table = IconData(0xe476, fontFamily: family);
  static const tag = IconData(0xe478, fontFamily: family);
  static const translate = IconData(0xe4a2, fontFamily: family);
  static const trash = IconData(0xe4a6, fontFamily: family);
  static const trayArrowUp = IconData(0xee52, fontFamily: family);
  static const user = IconData(0xe4c2, fontFamily: family);
  static const users = IconData(0xe4d6, fontFamily: family);
  static const vibrate = IconData(0xe4d8, fontFamily: family);
  static const wallet = IconData(0xe68a, fontFamily: family);
  static const warning = IconData(0xe4e0, fontFamily: family);
  static const warningCircle = IconData(0xe4e2, fontFamily: family);
  static const wifiSlash = IconData(0xe4f2, fontFamily: family);
  static const x = IconData(0xe4f6, fontFamily: family);
}

/// Stile Fill: glifi pieni, per gli stati attivi.
abstract final class PhFill {
  static const family = 'PhosphorFill';

  static const calendarDots = IconData(0xe7b4, fontFamily: family);
  static const caretDown = IconData(0xe136, fontFamily: family);
  static const caretUp = IconData(0xe13c, fontFamily: family);
  static const checkCircle = IconData(0xe184, fontFamily: family);
  static const heart = IconData(0xe2a8, fontFamily: family);
  static const lockSimple = IconData(0xe308, fontFamily: family);
  static const piggyBank = IconData(0xea04, fontFamily: family);
  static const receipt = IconData(0xe3ec, fontFamily: family);
  static const squaresFour = IconData(0xe464, fontFamily: family);
}

/// Stile Bold: tratto spesso, per glifi piccoli che devono restare leggibili.
abstract final class PhBold {
  static const family = 'PhosphorBold';

  static const check = IconData(0xe182, fontFamily: family);
  static const plus = IconData(0xe3d4, fontFamily: family);
  static const trendDown = IconData(0xe4ac, fontFamily: family);
  static const trendUp = IconData(0xe4ae, fontFamily: family);
}

/// Stile Duotone: tratto Regular sopra un riempimento tenue.
///
/// Ogni costante è il tratto principale; il riempimento si ottiene con
/// [secondaryOf] (lo disegna `AppIcon` con opacità ridotta).
abstract final class PhDuotone {
  static const family = 'PhosphorDuotone';

  static const airplaneTilt = IconData(0xe5d7, fontFamily: family);
  static const archive = IconData(0xe00d, fontFamily: family);
  static const arrowCircleDown = IconData(0xe029, fontFamily: family);
  static const arrowsClockwise = IconData(0xe095, fontFamily: family);
  static const arrowsLeftRight = IconData(0xe0a1, fontFamily: family);
  static const baby = IconData(0xe775, fontFamily: family);
  static const bank = IconData(0xe0b5, fontFamily: family);
  static const basket = IconData(0xe965, fontFamily: family);
  static const bellRinging = IconData(0xe5e9, fontFamily: family);
  static const bicycle = IconData(0xe0d7, fontFamily: family);
  static const buildings = IconData(0xe105, fontFamily: family);
  static const calculator = IconData(0xe539, fontFamily: family);
  static const calendarCheck = IconData(0xe713, fontFamily: family);
  static const calendarDots = IconData(0xe7b5, fontFamily: family);
  static const camera = IconData(0xe10f, fontFamily: family);
  static const car = IconData(0xe113, fontFamily: family);
  static const cardholder = IconData(0xe5fb, fontFamily: family);
  static const cat = IconData(0xe749, fontFamily: family);
  static const champagne = IconData(0xeacb, fontFamily: family);
  static const chartBar = IconData(0xe151, fontFamily: family);
  static const chartLineUp = IconData(0xe157, fontFamily: family);
  static const chartPieSlice = IconData(0xe15b, fontFamily: family);
  static const cloud = IconData(0xe1ab, fontFamily: family);
  static const clover = IconData(0xedc9, fontFamily: family);
  static const coins = IconData(0xe78f, fontFamily: family);
  static const confetti = IconData(0xe81b, fontFamily: family);
  static const couch = IconData(0xe7f7, fontFamily: family);
  static const creditCard = IconData(0xe1d3, fontFamily: family);
  static const crown = IconData(0xe615, fontFamily: family);
  static const currencyBtc = IconData(0xe619, fontFamily: family);
  static const deviceMobile = IconData(0xe1e1, fontFamily: family);
  static const dog = IconData(0xe74b, fontFamily: family);
  static const envelopeSimple = IconData(0xe219, fontFamily: family);
  static const flagCheckered = IconData(0xea39, fontFamily: family);
  static const flask = IconData(0xe79f, fontFamily: family);
  static const flowerLotus = IconData(0xe6cd, fontFamily: family);
  static const flowerTulip = IconData(0xeacd, fontFamily: family);
  static const forkKnife = IconData(0xe263, fontFamily: family);
  static const gameController = IconData(0xe26f, fontFamily: family);
  static const gift = IconData(0xe277, fontFamily: family);
  static const graduationCap = IconData(0xe62d, fontFamily: family);
  static const handCoins = IconData(0xea8d, fontFamily: family);
  static const handshake = IconData(0xe583, fontFamily: family);
  static const headphones = IconData(0xe2a7, fontFamily: family);
  static const heart = IconData(0xe2a9, fontFamily: family);
  static const heartbeat = IconData(0xe2ad, fontFamily: family);
  static const house = IconData(0xe2c3, fontFamily: family);
  static const images = IconData(0xe837, fontFamily: family);
  static const laptop = IconData(0xe587, fontFamily: family);
  static const leaf = IconData(0xe2db, fontFamily: family);
  static const lifebuoy = IconData(0xe63b, fontFamily: family);
  static const lockSimple = IconData(0xe309, fontFamily: family);
  static const magnifyingGlass = IconData(0xe30d, fontFamily: family);
  static const minusCircle = IconData(0xe32d, fontFamily: family);
  static const money = IconData(0xe589, fontFamily: family);
  static const monitorPlay = IconData(0xe58d, fontFamily: family);
  static const moonStars = IconData(0xe58f, fontFamily: family);
  static const orangeSlice = IconData(0xed37, fontFamily: family);
  static const pawPrint = IconData(0xe649, fontFamily: family);
  static const piggyBank = IconData(0xea05, fontFamily: family);
  static const plusCircle = IconData(0xe3d7, fontFamily: family);
  static const rabbit = IconData(0xeac3, fontFamily: family);
  static const receipt = IconData(0xe3f1, fontFamily: family);
  static const rocketLaunch = IconData(0xe401, fontFamily: family);
  static const scan = IconData(0xebb7, fontFamily: family);
  static const scroll = IconData(0xeb7b, fontFamily: family);
  static const sealCheck = IconData(0xe607, fontFamily: family);
  static const shoppingBag = IconData(0xe417, fontFamily: family);
  static const shoppingCart = IconData(0xe41f, fontFamily: family);
  static const slidersHorizontal = IconData(0xe435, fontFamily: family);
  static const smiley = IconData(0xe437, fontFamily: family);
  static const sparkle = IconData(0xe6a3, fontFamily: family);
  static const stack = IconData(0xe467, fontFamily: family);
  static const star = IconData(0xe46b, fontFamily: family);
  static const sun = IconData(0xe473, fontFamily: family);
  static const target = IconData(0xe47d, fontFamily: family);
  static const trendUp = IconData(0xe4af, fontFamily: family);
  static const trophy = IconData(0xe67f, fontFamily: family);
  static const users = IconData(0xe4d7, fontFamily: family);
  static const vault = IconData(0xe76f, fontFamily: family);
  static const wallet = IconData(0xe68b, fontFamily: family);
  static const warning = IconData(0xe4e1, fontFamily: family);

  static const Map<int, IconData> _secondary = {
    0xe5d7: IconData(0xe5d6, fontFamily: family),
    0xe00d: IconData(0xe00c, fontFamily: family),
    0xe029: IconData(0xe028, fontFamily: family),
    0xe095: IconData(0xe094, fontFamily: family),
    0xe775: IconData(0xe774, fontFamily: family),
    0xe0b5: IconData(0xe0b4, fontFamily: family),
    0xe965: IconData(0xe964, fontFamily: family),
    0xe5e9: IconData(0xe5e8, fontFamily: family),
    0xe0d7: IconData(0xe0d6, fontFamily: family),
    0xe539: IconData(0xe538, fontFamily: family),
    0xe713: IconData(0xe712, fontFamily: family),
    0xe7b5: IconData(0xe7b4, fontFamily: family),
    0xe10f: IconData(0xe10e, fontFamily: family),
    0xe113: IconData(0xe112, fontFamily: family),
    0xe5fb: IconData(0xe5fa, fontFamily: family),
    0xe749: IconData(0xe748, fontFamily: family),
    0xeacb: IconData(0xeaca, fontFamily: family),
    0xe157: IconData(0xe156, fontFamily: family),
    0xe15b: IconData(0xe15a, fontFamily: family),
    0xe1ab: IconData(0xe1aa, fontFamily: family),
    0xedc9: IconData(0xedc8, fontFamily: family),
    0xe81b: IconData(0xe81a, fontFamily: family),
    0xe7f7: IconData(0xe7f6, fontFamily: family),
    0xe1d3: IconData(0xe1d2, fontFamily: family),
    0xe615: IconData(0xe614, fontFamily: family),
    0xe1e1: IconData(0xe1e0, fontFamily: family),
    0xe74b: IconData(0xe74a, fontFamily: family),
    0xe219: IconData(0xe218, fontFamily: family),
    0xe79f: IconData(0xe79e, fontFamily: family),
    0xe6cd: IconData(0xe6cc, fontFamily: family),
    0xeacd: IconData(0xeacc, fontFamily: family),
    0xe263: IconData(0xe262, fontFamily: family),
    0xe26f: IconData(0xe26e, fontFamily: family),
    0xe277: IconData(0xe276, fontFamily: family),
    0xe62d: IconData(0xe62c, fontFamily: family),
    0xea8d: IconData(0xea8c, fontFamily: family),
    0xe583: IconData(0xe582, fontFamily: family),
    0xe2a7: IconData(0xe2a6, fontFamily: family),
    0xe2a9: IconData(0xe2a8, fontFamily: family),
    0xe2ad: IconData(0xe2ac, fontFamily: family),
    0xe2c3: IconData(0xe2c2, fontFamily: family),
    0xe837: IconData(0xe836, fontFamily: family),
    0xe587: IconData(0xe586, fontFamily: family),
    0xe2db: IconData(0xe2da, fontFamily: family),
    0xe63b: IconData(0xe63a, fontFamily: family),
    0xe309: IconData(0xe308, fontFamily: family),
    0xe30d: IconData(0xe30c, fontFamily: family),
    0xe589: IconData(0xe588, fontFamily: family),
    0xe58d: IconData(0xe58c, fontFamily: family),
    0xe58f: IconData(0xe58e, fontFamily: family),
    0xed37: IconData(0xed36, fontFamily: family),
    0xe649: IconData(0xe648, fontFamily: family),
    0xea05: IconData(0xea04, fontFamily: family),
    0xeac3: IconData(0xeac2, fontFamily: family),
    0xe3f1: IconData(0xe3ec, fontFamily: family),
    0xe401: IconData(0xe3fe, fontFamily: family),
    0xebb7: IconData(0xebb6, fontFamily: family),
    0xe607: IconData(0xe606, fontFamily: family),
    0xe417: IconData(0xe416, fontFamily: family),
    0xe41f: IconData(0xe41e, fontFamily: family),
    0xe435: IconData(0xe434, fontFamily: family),
    0xe437: IconData(0xe436, fontFamily: family),
    0xe6a3: IconData(0xe6a2, fontFamily: family),
    0xe46b: IconData(0xe46a, fontFamily: family),
    0xe473: IconData(0xe472, fontFamily: family),
    0xe47d: IconData(0xe47c, fontFamily: family),
    0xe67f: IconData(0xe67e, fontFamily: family),
    0xe4d7: IconData(0xe4d6, fontFamily: family),
    0xe76f: IconData(0xe76e, fontFamily: family),
    0xe68b: IconData(0xe68a, fontFamily: family),
    0xe4e1: IconData(0xe4e0, fontFamily: family),
  };

  /// Riempimento del glifo duotone [icon], oppure null se [icon] non è duotone.
  static IconData? secondaryOf(IconData icon) =>
      icon.fontFamily == family ? _secondary[icon.codePoint] : null;
}
