import 'package:material_ui/material_ui.dart';

import '../domain/icon_keys.dart';
import 'phosphor_glyphs.dart';

/// Sistema iconografico unico di FinCouple, basato su Phosphor Icons.
///
/// Convenzioni di stile:
/// - **Regular** per la UI di servizio (app bar, pulsanti, righe di elenco);
/// - **Fill** per gli stati attivi (tab selezionate, indicatori pieni);
/// - **Bold** per i glifi piccoli che devono restare leggibili (spunte, trend);
/// - **Duotone** per i "soggetti" mostrati dentro un `IconBadge` squircle
///   (macroaree, conti, obiettivi, azioni rapide, stati vuoti).
///
/// Tutte le icone sono costanti: il tree shaking dei font resta attivo nelle
/// build release.
abstract final class AppIcons {
  // ----------------------------------------------------------- navigazione
  static const dashboard = PhRegular.squaresFour;
  static const dashboardActive = PhFill.squaresFour;
  static const transactions = PhRegular.receipt;
  static const transactionsActive = PhFill.receipt;
  static const calendar = PhRegular.calendarDots;
  static const calendarActive = PhFill.calendarDots;
  static const goals = PhRegular.piggyBank;
  static const goalsActive = PhFill.piggyBank;
  static const couple = PhRegular.heart;
  static const coupleActive = PhFill.heart;

  // ------------------------------------------------------------------ azioni
  static const add = PhBold.plus;
  static const check = PhBold.check;
  static const close = PhRegular.x;
  static const back = PhRegular.arrowLeft;
  static const forward = PhRegular.arrowRight;
  static const chevronLeft = PhRegular.caretLeft;
  static const chevronRight = PhRegular.caretRight;
  static const expand = PhRegular.caretDown;
  static const edit = PhRegular.pencilSimple;
  static const delete = PhRegular.trash;
  static const copy = PhRegular.copy;
  static const share = PhRegular.export;
  static const download = PhRegular.downloadSimple;
  static const refresh = PhRegular.arrowClockwise;
  static const restart = PhRegular.arrowCounterClockwise;
  static const search = PhRegular.magnifyingGlass;
  static const searchOff = PhRegular.magnifyingGlassMinus;
  static const filters = PhRegular.slidersHorizontal;
  static const swap = PhRegular.arrowsLeftRight;
  static const swapVertical = PhRegular.arrowsDownUp;
  static const sync = PhRegular.arrowsClockwise;
  static const link = PhRegular.link;
  static const pin = PhRegular.pushPin;
  static const archive = PhRegular.archive;
  static const unarchive = PhRegular.trayArrowUp;
  static const print = PhRegular.printer;
  static const play = PhRegular.play;
  static const playCircle = PhRegular.playCircle;
  static const pause = PhRegular.pause;
  static const stopCircle = PhRegular.stopCircle;
  static const logout = PhRegular.signOut;
  static const backspace = PhRegular.backspace;
  static const minus = PhRegular.minus;
  static const arrowUpRight = PhRegular.arrowUpRight;
  static const arrowDownLeft = PhRegular.arrowDownLeft;
  static const arrowDown = PhRegular.arrowDown;

  // -------------------------------------------------------- stato e feedback
  static const help = PhRegular.question;
  static const info = PhRegular.info;
  static const warning = PhRegular.warning;
  static const error = PhRegular.warningCircle;
  static const checkCircle = PhFill.checkCircle;
  static const trendUp = PhBold.trendUp;
  static const trendDown = PhBold.trendDown;
  static const caretUp = PhFill.caretUp;
  static const caretDown = PhFill.caretDown;
  static const lock = PhRegular.lockSimple;
  static const lockFilled = PhFill.lockSimple;
  static const eye = PhRegular.eye;
  static const coins = PhRegular.coins;
  static const eyeSlash = PhRegular.eyeSlash;
  static const bell = PhRegular.bellRinging;
  static const clock = PhRegular.clock;

  // ------------------------------------------------------- persone e coppia
  static const user = PhRegular.user;
  static const users = PhRegular.users;
  static const handshake = PhRegular.handshake;
  static const heart = PhRegular.heart;
  static const heartFilled = PhFill.heart;
  static const gift = PhRegular.gift;
  static const basket = PhRegular.basket;
  static const cartCheckout = PhRegular.shoppingCartSimple;

  // ------------------------------------------------------- calendario e tempo
  static const event = PhRegular.calendarBlank;
  static const eventPlan = PhRegular.calendarPlus;
  static const eventDone = PhRegular.calendarCheck;
  static const eventCancelled = PhRegular.calendarX;
  static const today = PhRegular.calendarDot;
  static const viewMonth = PhRegular.calendar;
  static const viewWeek = PhRegular.columns;
  static const recurring = PhRegular.arrowsClockwise;
  static const repeat = PhRegular.repeat;

  // --------------------------------------------------------- denaro e report
  static const euro = PhRegular.currencyEur;
  static const percent = PhRegular.percent;
  static const calculator = PhRegular.calculator;
  static const scales = PhRegular.scales;
  static const money = PhRegular.money;
  static const savings = PhRegular.piggyBank;
  static const chartUp = PhRegular.chartLineUp;
  static const pie = PhRegular.chartPieSlice;
  static const receipt = PhRegular.receipt;
  static const store = PhRegular.storefront;
  static const category = PhRegular.tag;
  static const notes = PhRegular.notepad;
  static const work = PhRegular.briefcase;
  static const warranty = PhRegular.sealCheck;
  static const flag = PhRegular.flag;

  // ------------------------------------------------ investimenti e mercato
  static const portfolio = PhRegular.wallet;
  static const buy = PhRegular.plusCircle;
  static const sell = PhRegular.minusCircle;
  static const marketPulse = PhRegular.pulse;
  static const pending = PhRegular.hourglassMedium;
  static const funnel = PhRegular.funnelSimple;
  static const editLine = PhRegular.pencilSimpleLine;
  static const stack = PhRegular.stack;
  static const dollar = PhRegular.currencyDollar;
  static const bitcoin = PhRegular.currencyBtc;
  static const bond = PhRegular.scroll;
  static const stock = PhRegular.buildings;
  static const monthClose = PhRegular.flagCheckered;
  static const chartBar = PhRegular.chartBar;
  static const handCoins = PhRegular.handCoins;
  static const arrowCircleUp = PhRegular.arrowCircleUp;
  static const arrowCircleDown = PhRegular.arrowCircleDown;

  // ------------------------------------------------- dispositivo e sicurezza
  static const fingerprint = PhRegular.fingerprint;
  static const shield = PhRegular.shield;
  static const shieldCheck = PhRegular.shieldCheck;
  static const vibrate = PhRegular.vibrate;
  static const phone = PhRegular.deviceMobile;
  static const language = PhRegular.globe;
  static const translate = PhRegular.translate;
  static const camera = PhRegular.camera;
  static const gallery = PhRegular.images;
  static const imageBroken = PhRegular.imageBroken;
  static const scan = PhRegular.scan;
  static const qrCode = PhRegular.qrCode;
  static const key = PhRegular.key;
  static const email = PhRegular.at;
  static const server = PhRegular.hardDrives;
  static const broom = PhRegular.broom;
  static const flask = PhRegular.flask;
  static const homeAdd = PhRegular.houseLine;

  // ------------------------------------------------------------ cloud e dati
  static const cloud = PhRegular.cloud;
  static const cloudCheck = PhRegular.cloudCheck;
  static const cloudOff = PhRegular.cloudSlash;
  static const cloudUpload = PhRegular.cloudArrowUp;
  static const wifiOff = PhRegular.wifiSlash;
  static const exportPdf = PhRegular.filePdf;
  static const exportExcel = PhRegular.table;
  static const exportCsv = PhRegular.rows;

  // ------------------------------------------------------------ aspetto (tema)
  static const palette = PhRegular.palette;
  static const lightMode = PhRegular.sun;
  static const darkMode = PhRegular.moon;
  static const autoMode = PhRegular.circleHalf;

  // ------------------------------------------- soggetti (duotone, per badge)
  static const duoBank = PhDuotone.bank;
  static const duoWallet = PhDuotone.wallet;
  static const duoCreditCard = PhDuotone.creditCard;
  static const duoCardholder = PhDuotone.cardholder;
  static const duoCash = PhDuotone.money;
  static const duoSavings = PhDuotone.piggyBank;
  static const duoInvestment = PhDuotone.chartLineUp;
  static const duoLoan = PhDuotone.handCoins;
  static const duoVault = PhDuotone.vault;
  static const duoHouse = PhDuotone.house;
  static const duoCart = PhDuotone.shoppingCart;
  static const duoRestaurant = PhDuotone.forkKnife;
  static const duoCar = PhDuotone.car;
  static const duoTravel = PhDuotone.airplaneTilt;
  static const duoHealth = PhDuotone.heartbeat;
  static const duoSubscriptions = PhDuotone.monitorPlay;
  static const duoShopping = PhDuotone.shoppingBag;
  static const duoBasket = PhDuotone.basket;
  static const duoGift = PhDuotone.gift;
  static const duoHeart = PhDuotone.heart;
  static const duoReceipt = PhDuotone.receipt;
  static const duoScan = PhDuotone.scan;
  static const duoCamera = PhDuotone.camera;
  static const duoGallery = PhDuotone.images;
  static const duoHandshake = PhDuotone.handshake;
  static const duoReport = PhDuotone.chartPieSlice;
  static const duoWhatIf = PhDuotone.slidersHorizontal;
  static const duoCalendar = PhDuotone.calendarDots;
  static const duoCalendarCheck = PhDuotone.calendarCheck;
  static const duoRecurring = PhDuotone.arrowsClockwise;
  static const duoWarranty = PhDuotone.sealCheck;
  static const duoTarget = PhDuotone.target;
  static const duoTrophy = PhDuotone.trophy;
  static const duoConfetti = PhDuotone.confetti;
  static const duoLock = PhDuotone.lockSimple;
  static const duoSearch = PhDuotone.magnifyingGlass;
  static const duoArchive = PhDuotone.archive;
  static const duoCalculator = PhDuotone.calculator;
  static const duoSun = PhDuotone.sun;
  static const duoLeaf = PhDuotone.leaf;
  static const duoWarning = PhDuotone.warning;
  static const duoFlask = PhDuotone.flask;
  static const duoPhone = PhDuotone.deviceMobile;
  static const duoCloud = PhDuotone.cloud;
  static const duoUsers = PhDuotone.users;
  static const duoSparkle = PhDuotone.sparkle;
  static const duoRocket = PhDuotone.rocketLaunch;
  static const duoUpdate = PhDuotone.arrowCircleDown;
  static const duoEnvelope = PhDuotone.envelopeSimple;
  static const duoBell = PhDuotone.bellRinging;
  static const duoStock = PhDuotone.buildings;
  static const duoBond = PhDuotone.scroll;
  static const duoCrypto = PhDuotone.currencyBtc;
  static const duoCoins = PhDuotone.coins;
  static const duoTransfer = PhDuotone.arrowsLeftRight;
  static const duoMonthClose = PhDuotone.flagCheckered;
  static const duoChartBar = PhDuotone.chartBar;
  static const duoStack = PhDuotone.stack;
  static const duoBuy = PhDuotone.plusCircle;
  static const duoSell = PhDuotone.minusCircle;
  static const duoTrendUp = PhDuotone.trendUp;

  // ------------------------------------------------ icone scelte dall'utente

  static const Map<String, IconData> _byKey = {
    // Avatar.
    IconKeys.flower: PhDuotone.flowerLotus,
    IconKeys.smiley: PhDuotone.smiley,
    IconKeys.dog: PhDuotone.dog,
    IconKeys.paw: PhDuotone.pawPrint,
    IconKeys.tulip: PhDuotone.flowerTulip,
    IconKeys.cat: PhDuotone.cat,
    IconKeys.crown: PhDuotone.crown,
    IconKeys.moon: PhDuotone.moonStars,
    IconKeys.star: PhDuotone.star,
    IconKeys.clover: PhDuotone.clover,
    IconKeys.rabbit: PhDuotone.rabbit,
    IconKeys.headphones: PhDuotone.headphones,
    // Obiettivi.
    IconKeys.target: PhDuotone.target,
    IconKeys.lifebuoy: PhDuotone.lifebuoy,
    IconKeys.house: PhDuotone.house,
    IconKeys.car: PhDuotone.car,
    IconKeys.airplane: PhDuotone.airplaneTilt,
    IconKeys.laptop: PhDuotone.laptop,
    IconKeys.graduation: PhDuotone.graduationCap,
    IconKeys.champagne: PhDuotone.champagne,
    IconKeys.camera: PhDuotone.camera,
    IconKeys.bicycle: PhDuotone.bicycle,
    IconKeys.gift: PhDuotone.gift,
    IconKeys.piggy: PhDuotone.piggyBank,
    IconKeys.baby: PhDuotone.baby,
    IconKeys.couch: PhDuotone.couch,
    IconKeys.game: PhDuotone.gameController,
    IconKeys.heart: PhDuotone.heart,
  };

  /// Icona dell'avatar di un partner (accetta anche le emoji storiche).
  static IconData avatar(String? key) =>
      _byKey[IconKeys.normalizeAvatar(key)] ?? PhDuotone.smiley;

  /// Icona di un obiettivo; se la chiave non è valida usa [fallbackKey].
  static IconData goal(String? key, {String fallbackKey = IconKeys.target}) =>
      _byKey[IconKeys.normalizeGoal(key, fallback: fallbackKey)] ??
      PhDuotone.target;

  /// Icona del conto cointestato / della coppia (avatar "Nostro").
  static const joint = PhDuotone.house;
}
