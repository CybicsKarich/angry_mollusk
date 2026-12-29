import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class GardenPlantDef {
  final String id;
  final String name;
  final int price;
  final int growHours;
  final int satiety;
  final String note;

  const GardenPlantDef({
    required this.id,
    required this.name,
    required this.price,
    required this.growHours,
    required this.satiety,
    required this.note,
  });
}

class PlantedSlotData {
  String plantId;
  bool isWatered;
  int? wateredAtMs;
  int? readyAtMs;

  PlantedSlotData({
    required this.plantId,
    required this.isWatered,
    this.wateredAtMs,
    this.readyAtMs,
  });

    int getRemainingMs(int nowMs) {
    if (!isWatered || readyAtMs == null) return 0;
    return max(0, readyAtMs! - nowMs);
  }

  bool isMatureAt(int nowMs) => isWatered && readyAtMs != null && getRemainingMs(nowMs) == 0;

  double getProgressAt(int nowMs) {
    if (!isWatered || wateredAtMs == null || readyAtMs == null) return 0.0;
    final total = readyAtMs! - wateredAtMs!;
    if (total <= 0) return 1.0;
    final passed = nowMs - wateredAtMs!;
    return (passed / total).clamp(0.0, 1.0);
  }


  Map<String, dynamic> toJson() => {
        'plantId': plantId,
        'isWatered': isWatered,
        'wateredAtMs': wateredAtMs,
        'readyAtMs': readyAtMs,
      };

  factory PlantedSlotData.fromJson(Map<String, dynamic> json) {
    return PlantedSlotData(
      plantId: json['plantId'] as String,
      isWatered: json['isWatered'] as bool? ?? false,
      wateredAtMs: json['wateredAtMs'] as int?,
      readyAtMs: json['readyAtMs'] as int?,
    );
  }
}



class MolluskGardenScreen extends StatefulWidget {
  const MolluskGardenScreen({super.key});

  @override
  State<MolluskGardenScreen> createState() => _MolluskGardenScreenState();
}

class _MolluskGardenScreenState extends State<MolluskGardenScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // false = Экран Огорода, true = Экран Тронного зала
  bool _isThroneRoom = false;
  bool _isShopOpen = false;
  bool _isWateringSelected = false;
  bool _isShovelSelected = false;
  bool _isBackpackOpen = false;
  List<String> _backpack = [];
  int _satiety = 0; // Текущая сытость Дона Моллюска (от 0 до 8)
  int? _selectedFeedSlot; // Выбранный слот рюкзака для кормления по тапу
  bool _isDraggingFoodOverMouth = false; // Навели ли растение пальцем на рот Моллюска
    int _currentDay = 1; // Текущий день сюжета (от 1 до 7)
  String _lastFedDateStr = ''; // Календарная дата (YYYY-MM-DD), когда Моллюск последний раз наелся (8/8)
  List<int> _unlockedLoreDays = []; // Дни, для которых история уже открыта и записана в Дневник
  bool _isLoreBubbleVisible = false; // Показано ли сейчас облако слов рядом с Доном Моллюском
  int _loreBubblePage = 0; // Индекс текущего облака (0, 1, ...)
  bool _isDiaryOpen = false; // Открыто ли окно Дневника
  bool _isPhotoFullscreen = false; // Открыто ли фото открытия завода IvanDrop на весь экран
  String _playerMolluskAlias = ''; // Имя, которое игрок дал Дону Моллюску на 4-й день (до 10 символов)
  bool _isNameInputOpen = false; // Показано ли окно ввода имени на 4-й день
  final TextEditingController _molluskNameController = TextEditingController();
  String _day7Choice = ''; // '' = не выбрано, 'yes' = Да (уйду), 'no' = Нет (останусь)
  bool _isDay7ChoiceOpen = false; // Показан ли выбор ДА / НЕТ на 7-й день
  bool _isCastleCollapsed = false; // Обрушился ли замок (навсегда скрывает кнопку «В ТРОННЫЙ ЗАЛ»)
  bool _isNewspaperVisible = false; // Показана ли сейчас газета на весь экран
  late AnimationController _newspaperAnimController;
  late Animation<double> _newspaperScaleAnim;
  late Animation<double> _newspaperRotateAnim;
  int _networkOffsetMs = 0; // Разница между реальным серверным временем и часами телефона
  bool _hasServerTimeSync = false; // Удалось ли получить точное время с сервера
  bool _isOfflineBlocked = false; // Нет подключения к интернету
  bool _isTutorialSeen = true; // Видел ли игрок обучение (по умолчанию true до загрузки из SharedPreferences)
  int _tutorialStep = 0; // 0 = выключено, 1 = приветствие, 2 = стрелка на магазин, 3 = полив/лопата/тронный зал
  bool _isThroneHelpOpen = false; // Открыта ли подсказка «?» под рюкзаком в Тронном зале
  int _lastKnownRealMs = 0; // Последнее подтверждённое реальное время (анти-откат)
  int get _trustedNowMs => DateTime.now().millisecondsSinceEpoch + _networkOffsetMs;
  final Stopwatch _sessionStopwatch = Stopwatch();
  int _sessionStartDeviceMs = 0;


    List<String>? _getLorePagesForDay(int day) {
    final alias = _playerMolluskAlias.trim().isEmpty ? 'Дон Моллюск' : _playerMolluskAlias.trim();
    switch (day) {
      case 1:
        return const [
          'Спасибо за то, что накормил. А знаешь, я никогда не хотел быть доном...',
          'Я родился в обычной семье зелёных свиней, но с особенностями в виде этих клешней и щупалец. Меня буллили в школе. У меня почти не было друзей. И тогда у меня появилась мысль всем доказать! Тогда я начал изучать всякие умные книги, как противостоять кому-то и т.д. В это время , стоп... Я это всё вслух говорил? Ты же ничего не слышал? Проваливай отсюда!',
        ];
      case 2:
        return const [
          'Эх, недавно пересматривал старые фото, такой момент нашёл! Открытие завода ivandrop. Я тогда все деньги туда вложил... Думал компанию большую открою...',
          'А в итоге, эх. Стоп, опять я разговорился, пока.',
        ];
      case 3:
        return const [
          'Что я там тебе наговорил? Про моё юношество вроде. Я начал всякие книжки читать и по телевизору смотрел про начало похождений уже легендарного генерала Свиноматкина. И решил вместе с ним куда-то пойти. Пробиться, так сказать.',
          'Он, увидев мои особенности, даже смеяться не стал. Единственный мой друг... Что-то я опять заболтался, пока.',
        ];
            case 4:
        return [
          'Эх, болтливое я существо. А кстати, кто я ? Как ты думаешь?',
          'Зачем я, точнее $alias, пошёл тогда со Свиноматкиным. Свергнуть престол! И что, сверг! Стал новым боссом свиней. Я тогда всё думал, почему не Свиноматкин? Потом понял, теперь я за всё отвечаю, все идут ко мне и на меня. Конечно при мне свиньи поднялись. Ведь я превосходно умею вра... Опять заболтался, давай, пока.',
        ];
       case 5:
        return [
          'Спасибо, что накормил, $alias. Хрю-ха-ха. Видишь, я не забыл. Эх, конечно самый важный момент в моём правлении был, когда Свиноматкин победил Шерифа-старшего! Сколько тогда почестей и Свиноматкину и мне оказали. Я был вне себя от счастья.',
          'Свиньи получили тотем гнева. Или не свиньи, а я?! Что это свиньям дало, ничего? Я конечно стал более уважаем, с ним я мог стать бессмертным. Но... Ладно, давай, пока.',
        ];
      case 6:
        return [
          'Я каждый день думаю о тотеме. После его завоевания он стал для меня частью души. Я, конечно, беспределил, но я не думал, что какая-то жалкая птица может убить свиней, а затем и Свиноматкина! Заслуженную свинью, лучшего воина и моего друга...',
          'Я понимаю его мотивацию — стать самым лучшим. Он до сих пор думает, что убил меня! Но он даже не подозревает, что... что... Ладно, я пошёл, до завтра.',
        ];
        case 7:
        if (_day7Choice == 'yes') {
          return const [
            'После того, как Баннихоп улетел, я понял, что все эти трофеи, тотемы и кубки не нужны. Меня ненавидят свиньи. Большая половина из них сбежала! От великого правителя. И ты от меня уйдёшь? Это правда?',
            'Я так и думал, так что ж, прощай. Иди своей дорогой, пока я буду загнивать в этом замке.',
          ];
        } else if (_day7Choice == 'no') {
          return const [
            'После того, как Баннихоп улетел, я понял, что все эти трофеи, тотемы и кубки не нужны. Меня ненавидят свиньи. Большая половина из них сбежала! От великого правителя. И ты от меня уйдёшь? Это правда?',
            'Не уйдёшь? Я так рад! Может тогда будешь жить в моём замке. Я найду тебе что-нибудь. Пока иди, собери вещи.',
          ];
        }
        return const [
          'После того, как Баннихоп улетел, я понял, что все эти трофеи, тотемы и кубки не нужны. Меня ненавидят свиньи. Большая половина из них сбежала! От великого правителя. И ты от меня уйдёшь? Это правда?',
        ];
      default:
        return null;
    }
  }


  double _ivanBalance = 10.0;
  // 6 лунок грядки: 0,1,2 — верхний ряд (слева направо); 3,4,5 — нижний ряд (слева направо)
  final List<PlantedSlotData?> _holes = List<PlantedSlotData?>.filled(6, null);
  Timer? _tickTimer;

  static const List<GardenPlantDef> _shopPlants = [
    GardenPlantDef(
      id: 'borshchevik',
      name: 'Борщевик Сракоцеп',
      price: 50,
      growHours: 5,
      satiety: 1,
      note: 'Зелёный стебель с белыми зонтиками',
    ),
    GardenPlantDef(
      id: 'mukhomor',
      name: 'Мухомор Пантерный',
      price: 300,
      growHours: 4,
      satiety: 2,
      note: 'Коричневая шляпка с крапинками',
    ),
    GardenPlantDef(
      id: 'zaedub',
      name: 'Заедуб Красный',
      price: 590,
      growHours: 10,
      satiety: 3,
      note: 'Небольшой дуб с багровой кроной',
    ),
    GardenPlantDef(
      id: 'chili',
      name: 'Огненный чили',
      price: 1500,
      growHours: 3,
      satiety: 3,
      note: 'Жгучий красный перец чили',
    ),
    GardenPlantDef(
      id: 'luk',
      name: 'Лук-бздун',
      price: 3300,
      growHours: 5,
      satiety: 4,
      note: 'Сочный лук с жёлто-бурой аурой',
    ),
    GardenPlantDef(
      id: 'blevanda',
      name: 'Блеванда обыкновенная',
      price: 6000,
      growHours: 2,
      satiety: 2,
      note: 'Фиолетовая лаванда (оранжевая лунка)',
    ),
    GardenPlantDef(
      id: 'kartofel',
      name: 'Картофель Капсульный',
      price: 7500,
      growHours: 1,
      satiety: 2,
      note: 'Синяя капсула в форме картошки',
    ),
    GardenPlantDef(
      id: 'cactus',
      name: 'Кактус Синий',
      price: 10000,
      growHours: 2,
      satiety: 3,
      note: 'Колючий синий пустынный кактус',
    ),
    GardenPlantDef(
      id: 'liliya',
      name: 'Лилия Императорская',
      price: 100000,
      growHours: 1,
      satiety: 8,
      note: 'Оранжевые колокольцы с короной листьев',
    ),
  ];

  GardenPlantDef? _getPlantDef(String id) {
    for (final p in _shopPlants) {
      if (p.id == id) return p;
    }
    return null;
  }
   GardenPlantDef? _findPlantDef(String id) => _getPlantDef(id);

    @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sessionStartDeviceMs = DateTime.now().millisecondsSinceEpoch;
    _sessionStopwatch.start();
    _loadGardenState();

    _newspaperAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _newspaperScaleAnim = Tween<double>(begin: 0.08, end: 1.0).animate(
      CurvedAnimation(parent: _newspaperAnimController, curve: Curves.easeOutBack),
    );
    _newspaperRotateAnim = Tween<double>(begin: -2.2, end: 0.0).animate(
      CurvedAnimation(parent: _newspaperAnimController, curve: Curves.easeOutCubic),
    );

    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isOfflineBlocked && _holes.any((h) => h != null && h.isWatered)) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recheckTimeOnResume();
    }
  }

      Future<void> _recheckTimeOnResume() async {
    final prefs = await SharedPreferences.getInstance();
    await _syncTrustedTime(prefs);
    if (!mounted) return;
    setState(() {
      _isShovelSelected = false;
      _isWateringSelected = false;
    });
  }



  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tickTimer?.cancel();
    _sessionStopwatch.stop();
    _molluskNameController.dispose();
    _newspaperAnimController.dispose();
    super.dispose();
  }



    Future<void> _loadGardenState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final savedBal = prefs.getDouble('ivandrop_shared_balance') ?? 10.0;
    final savedAlias = prefs.getString('mollusk_garden_player_alias') ?? '';
    final rawHoles = prefs.getString('mollusk_garden_holes_v1');
    final savedTutorialSeen = prefs.getBool('mollusk_garden_tutorial_seen') ?? false;
    final savedSatiety = prefs.getInt('mollusk_garden_satiety') ?? 0;
    final savedDay7Choice = prefs.getString('mollusk_garden_day7_choice') ?? '';
    final savedCollapsed = prefs.getBool('mollusk_garden_castle_collapsed') ?? false;
    final savedDay = prefs.getInt('mollusk_garden_day') ?? 1;
    final savedLastFedDate = prefs.getString('mollusk_garden_last_fed_date') ?? '';
    final savedUnlockedDays = prefs.getStringList('mollusk_garden_unlocked_days') ?? [];

    await _syncTrustedTime(prefs);
    if (!mounted) return;
    final todayKey = _todayDateKey();

    int loadedDay = savedDay.clamp(1, 7);
    int loadedSatiety = savedSatiety.clamp(0, 8);

    // Переход на новый календарный день разрешаем только после подтверждения времени сервером
    if (_hasServerTimeSync &&
        savedLastFedDate.isNotEmpty &&
        savedLastFedDate != todayKey &&
        loadedSatiety >= 8) {
      loadedSatiety = 0;
      if (loadedDay < 7) {
        loadedDay += 1;
      }
    }

    final savedBag = prefs.getStringList('mollusk_garden_backpack');
    if (savedBag != null) {
      _backpack = savedBag.take(5).toList();
    }

    setState(() {
      _ivanBalance = savedBal;
      _playerMolluskAlias = savedAlias;
      _day7Choice = savedDay7Choice;
      _isCastleCollapsed = savedCollapsed;
      _currentDay = loadedDay;
      _lastFedDateStr = savedLastFedDate;
      _satiety = loadedSatiety;
      _isTutorialSeen = savedTutorialSeen;
      if (!savedTutorialSeen) {
        _tutorialStep = 1;
      }
      _unlockedLoreDays = savedUnlockedDays
          .map((e) => int.tryParse(e) ?? 0)
          .where((e) => e > 0)
          .toList();
      if (rawHoles != null) {
        try {
          final List<dynamic> decoded = jsonDecode(rawHoles);
          for (int i = 0; i < 6 && i < decoded.length; i++) {
            if (decoded[i] != null) {
              _holes[i] = PlantedSlotData.fromJson(decoded[i] as Map<String, dynamic>);
            } else {
              _holes[i] = null;
            }
          }
        } catch (_) {}
      }
    });
    await _saveGardenState();
  }


  Future<void> _saveGardenState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('ivandrop_shared_balance', _ivanBalance);
    final encoded = jsonEncode(_holes.map((e) => e?.toJson()).toList());
    await prefs.setString('mollusk_garden_holes_v1', encoded);
    await prefs.setString('mollusk_garden_player_alias', _playerMolluskAlias);
    await prefs.setInt('mollusk_garden_satiety', _satiety);
    await prefs.setString('mollusk_garden_day7_choice', _day7Choice);
    await prefs.setBool('mollusk_garden_castle_collapsed', _isCastleCollapsed);
    await prefs.setBool('mollusk_garden_tutorial_seen', _isTutorialSeen);
    await prefs.setInt('mollusk_garden_day', _currentDay);
    await prefs.setString('mollusk_garden_last_fed_date', _lastFedDateStr);
    if (!_isOfflineBlocked) {
      _lastKnownRealMs = max(_lastKnownRealMs, _trustedNowMs);
      await prefs.setInt('mollusk_garden_last_real_ms', _lastKnownRealMs);
    }
    await prefs.setStringList(
      'mollusk_garden_unlocked_days',
      _unlockedLoreDays.map((e) => e.toString()).toList(),
    );
    await prefs.setStringList('mollusk_garden_backpack', _backpack);
  }

      void _showGardenToast(String text, [Color? bgColor]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        backgroundColor: bgColor ?? const Color(0xFF2E7D32),
        duration: const Duration(seconds: 2),
      ),
    );
  }


   Future<void> _finishTutorial() async {
    setState(() {
      _isTutorialSeen = true;
      _tutorialStep = 0;
    });
    await _saveGardenState();
  }

  // Получаем реальное мировое время из HTTP-заголовка Date (без сторонних библиотек)
  Future<int?> _fetchServerTimeMs() async {
    const urls = [
      'https://google.com',
      'https://cloudflare.com',
    ];
    for (final rawUrl in urls) {
      HttpClient? client;
      try {
        client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
        final request = await client.headUrl(Uri.parse(rawUrl));
        final response = await request.close().timeout(const Duration(seconds: 3));
        await response.drain();
        final dateHeader = response.headers.value(HttpHeaders.dateHeader);
        if (dateHeader != null) {
          final parsedUtc = HttpDate.parse(dateHeader);
          return parsedUtc.millisecondsSinceEpoch;
        }
      } catch (_) {
        // Пробуем следующий сервер
      } finally {
        client?.close(force: true);
      }
    }
    return null;
  }

      Future<void> _syncTrustedTime(SharedPreferences prefs) async {
    final deviceNow = DateTime.now().millisecondsSinceEpoch;
    final serverNow = await _fetchServerTimeMs();

    if (serverNow != null) {
      _networkOffsetMs = serverNow - deviceNow;
      _hasServerTimeSync = true;
      _isOfflineBlocked = false;
      return;
    }

    // Интернета нет — блокируем действия в Огороде до подключения к сети
    _hasServerTimeSync = false;
    _isOfflineBlocked = true;
  }




  // Календарная дата по защищённому времени (UTC+3 / Москва)
  String _todayDateKey() {
    final trustedUtc = DateTime.fromMillisecondsSinceEpoch(_trustedNowMs, isUtc: true);
    final msk = trustedUtc.add(const Duration(hours: 3));
    final y = msk.year.toString().padLeft(4, '0');
    final m = msk.month.toString().padLeft(2, '0');
    final d = msk.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _buyAndPlant(GardenPlantDef plant) async {
    // Ищем первую свободную лунку по порядку (сверху вниз, слева направо: 0 -> 5)
    final freeIndex = _holes.indexWhere((slot) => slot == null);
     if (freeIndex == -1) {
      _showGardenToast('🌱 На грядке нет свободных лунок (6/6)!', const Color(0xFFD32F2F));
      return;
    }

    if (_ivanBalance < plant.price) {
      _showGardenToast('Недостаточно \$ в IvanDrop! Нужно ${plant.price}\$', const Color(0xFFD32F2F));
      return;
    }


    setState(() {
      _ivanBalance = double.parse((_ivanBalance - plant.price).toStringAsFixed(2));
      _holes[freeIndex] = PlantedSlotData(
        plantId: plant.id,
        isWatered: false,
        readyAtMs: null,
      );
      _isShopOpen = false;
      _isWateringSelected = false;
    });

    await _saveGardenState();
    _showGardenToast('🌱 «${plant.name}» посажен в лунку №${freeIndex + 1}! Полейте растение.');
  }

    Future<void> _onHoleTap(int holeIndex) async {
    final slot = _holes[holeIndex];

    // 1. Режим ЛОПАТЫ: сбор созревшего растения в рюкзак или удаление несозревшего
    if (_isShovelSelected) {
      if (slot == null) {
        _showGardenToast('Эта лунка пустая!', const Color(0xFF455A64));
        return;
      }

      final def = _findPlantDef(slot.plantId);
      final plantName = def?.name ?? 'Растение';

         if (slot.isMatureAt(_trustedNowMs)) {
        if (_backpack.length >= 5) {
          _showGardenToast('🎒 Рюкзак переполнен (5/5)! Освободите место.', const Color(0xFFD32F2F));
          return;
        }
        setState(() {
          _backpack.add(slot.plantId);
          _holes[holeIndex] = null;
          _isShovelSelected = false;
        });
        await _saveGardenState();
        await _rescheduleNextPlantNotification();
        _showGardenToast('🎒 «$plantName» собрано в рюкзак (${_backpack.length}/5)!', const Color(0xFF2E7D32));
      } else {
        setState(() {
          _holes[holeIndex] = null;
          _isShovelSelected = false;
        });
        await _saveGardenState();
        await _rescheduleNextPlantNotification();
        _showGardenToast('🗑️ Вы выкопали и удалили «$plantName».', const Color(0xFF455A64));
      }
      return;
    }

    if (slot == null) {
      _showGardenToast('Лунка пустая. Купите растение в Магазине!', const Color(0xFF455A64));
      return;
    }

        // 2. Режим ЛЕЙКИ: полив посаженного растения
    if (_isWateringSelected) {
      if (slot.isWatered) {
        _showGardenToast('Это растение уже полито и растёт!', const Color(0xFF0288D1));
        setState(() => _isWateringSelected = false);
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await _syncTrustedTime(prefs);
      if (_isOfflineBlocked) {
        setState(() => _isWateringSelected = false);
        return;
      }
      final def = _findPlantDef(slot.plantId);
      if (def == null) return;
      final nowMs = _trustedNowMs;
      final durationMs = def.growHours * 3600 * 1000;
      setState(() {
        slot.isWatered = true;
        slot.wateredAtMs = nowMs;
        slot.readyAtMs = nowMs + durationMs;
        _isWateringSelected = false;
      });
      await _saveGardenState();
      final earliestReadyMs = _holes
    .where((h) => h != null && h.isWatered && h.readyAtMs != null && h.readyAtMs! > _trustedNowMs)
    .map((h) => h!.readyAtMs!)
    .fold<int?>(null, (prev, el) => prev == null || el < prev ? el : prev);
if (earliestReadyMs != null) {
  // Пересчитываем в системное время телефона и ставим уведомление
  final remainMs = earliestReadyMs - _trustedNowMs;
  await NotificationService.schedulePlantMatureAt(DateTime.now().millisecondsSinceEpoch + remainMs);
}
      _showGardenToast('💧 Растение «${def.name}» полито! Рост начался.', const Color(0xFF0288D1));
      return;
    }


    // 3. Обычный тап по лунке (подсказка статуса)
    if (!slot.isWatered) {
      _showGardenToast('💧 Возьмите лейку справа и полейте растение!', const Color(0xFFE65100));
    } else if (slot.isMatureAt(_trustedNowMs)) {
      _showGardenToast('✨ Растение созрело! Возьмите лопату, чтобы собрать в рюкзак.', const Color(0xFF2E7D32));
    } else {
      _showGardenToast('⏳ Осталось расти: ${_formatRemaining(slot.getRemainingMs(_trustedNowMs))}', const Color(0xFF1565C0));
    }
  }

      Future<void> _feedDonMollusk(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= _backpack.length) return;

    final prefs = await SharedPreferences.getInstance();
    await _syncTrustedTime(prefs);
    if (_isOfflineBlocked) {
      setState(() => _selectedFeedSlot = null);
      return;
    }

    if (_satiety >= 8) {
      setState(() => _selectedFeedSlot = null);
      _showGardenToast('😋 Дон Моллюск уже наелся (8/8)!', const Color(0xFFFF8F00));
      return;
    }

     final plantId = _backpack[slotIndex];
    final def = _findPlantDef(plantId);
    final int addSat = def?.satiety ?? 1;
    final String plantName = def?.name ?? 'Растение';

    setState(() {
      _backpack.removeAt(slotIndex);
      _satiety = min(8, _satiety + addSat);
      _selectedFeedSlot = null;
      _isDraggingFoodOverMouth = false;
    });

    final bool justReachedFull = (_satiety >= 8);
    if (justReachedFull) {
      setState(() {
        _lastFedDateStr = _todayDateKey();
        if (!_unlockedLoreDays.contains(_currentDay)) {
          _unlockedLoreDays.add(_currentDay);
        }
        _loreBubblePage = 0;
        _isLoreBubbleVisible = true;
      });
      if (_currentDay < 7) {
        await NotificationService.scheduleMolluskHungryNextDay();
      }
    }

    await _saveGardenState();


    if (justReachedFull) {
      _showGardenToast('Дон Моллюск наелся!', const Color(0xFFFF8F00));
    } else {
      _showGardenToast('Дон съел «$plantName» (+$addSat к сытости)!', const Color(0xFF2E7D32));
    }

  }

  String _formatDuration(int totalSeconds) {
    final clamped = max(0, totalSeconds);
    final h = (clamped ~/ 3600).toString().padLeft(2, '0');
    final m = ((clamped % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (clamped % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

    String _formatRemaining(int remainingMs) {
    return _formatDuration((remainingMs / 1000).ceil());
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      body: Stack(
      children: [
          _isThroneRoom ? _buildThroneRoomView() : _buildGardenView(),
          if (_isShopOpen) _buildShopOverlay(),
          if (_isBackpackOpen) _buildBackpackOverlay(),
          if (_isDiaryOpen) _buildDiaryOverlay(),
          if (_isDay7ChoiceOpen) _buildDay7ChoiceOverlay(),
          if (_isNewspaperVisible) _buildNewspaperOverlay(),
          if (_isPhotoFullscreen) _buildFullscreenPhotoOverlay(),
          if (_isNameInputOpen) _buildMolluskNameInputOverlay(),
          if (_isThroneHelpOpen) _buildThroneHelpOverlay(),
          if (!_isThroneRoom && !_isShopOpen && !_isOfflineBlocked && _tutorialStep > 0)
            _buildGardenTutorialOverlay(),
          if (_isOfflineBlocked) _buildOfflineRequiredOverlay(),
        ],
      ),
    );
  }

    Future<void> _rescheduleNextPlantNotification() async {
    final earliestReadyMs = _holes
        .where((h) => h != null && h.isWatered && h.readyAtMs != null && h.readyAtMs! > _trustedNowMs)
        .map((h) => h!.readyAtMs!)
        .fold<int?>(null, (prev, el) => prev == null || el < prev ? el : prev);

    if (earliestReadyMs != null) {
      final remainMs = earliestReadyMs - _trustedNowMs;
      await NotificationService.schedulePlantMatureAt(
        DateTime.now().millisecondsSinceEpoch + remainMs,
      );
    } else {
      await NotificationService.cancelPlantMature();
    }
  }


  // =========================================================================
  // ОКНО ТРЕБОВАНИЯ ИНТЕРНЕТА ДЛЯ ОГОРОДА МОЛЛЮСКА
  // =========================================================================
  Widget _buildOfflineRequiredOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.90),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: Container(
            width: 390,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1F242E), Color(0xFF101318)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFB300), width: 2.5),
              boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 24)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, color: Color(0xFFFFD54F), size: 42),
                const SizedBox(height: 8),
                const Text(
                  'НУЖЕН ИНТЕРНЕТ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Для игры в Огород Моллюска требуется подключение к интернету.\nВключите сеть и нажмите «ПРОВЕРИТЬ».',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 12, height: 1.35),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                          child: const Text(
                            'ВЫЙТИ',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () async {
                            await _recheckTimeOnResume();
                            if (!_isOfflineBlocked && mounted) {
                              _showGardenToast('✅ Соединение восстановлено!', const Color(0xFF2E7D32));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                          child: const Text(
                            'ПРОВЕРИТЬ',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    // =========================================================================
  // ОБУЧЕНИЕ ПРИ ПЕРВОМ ВХОДЕ В ОГОРОД МОЛЛЮСКА (3 ШАГА + СТРЕЛКА НА МАГАЗИН)
  // =========================================================================
  Widget _buildGardenTutorialOverlay() {
    final size = MediaQuery.of(context).size;

    // Шаг 1: Приветствие + «Понятно» / «Пропустить обучение»
    if (_tutorialStep == 1) {
      return Positioned.fill(
        child: Container(
          color: Colors.black.withValues(alpha: 0.78),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Container(
              width: 410,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.black, width: 3),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '🌱 ОБУЧЕНИЕ • ШАГ 1 / 3',
                    style: TextStyle(
                      color: Color(0xFF4A148C),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Приветствуем вас в огороде Моллюска.\nЦель игры — кормить Моллюска растениями, выращенными на грядке.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: _finishTutorial,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF455A64),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: Colors.black, width: 1.5),
                              ),
                            ),
                            child: const Text(
                              'ПРОПУСТИТЬ ОБУЧЕНИЕ',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _tutorialStep = 2),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: Colors.black, width: 1.5),
                              ),
                            ),
                            child: const Text(
                              'ПОНЯТНО',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Шаг 2: Облако про Магазин + стрелочка на кнопку «МАГАЗИН» слева (кнопка Магазина остаётся кликабельной!)
    if (_tutorialStep == 2) {
      return Positioned.fill(
        child: Stack(
          children: [
            // Полупрозрачный фон (не блокирует нажатие на кнопку Магазина слева)
            IgnorePointer(
              child: Container(color: Colors.black.withValues(alpha: 0.55)),
            ),

            // Яркая стрелочка, указывающая прямо на кнопку «МАГАЗИН» слева
            Positioned(
              left: 86,
              top: size.height * 0.28 + 10,
              child: IgnorePointer(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back_rounded, color: Color(0xFFFFD54F), size: 38),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8F00),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 1.5),
                      ),
                      child: const Text(
                        'НАЖМИТЕ',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Облако с текстом и кнопкой «ПОНЯТНО»
            Center(
              child: Container(
                width: 360,
                margin: const EdgeInsets.only(left: 70),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black, width: 3),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '🛒 ОБУЧЕНИЕ • ШАГ 2 / 3',
                      style: TextStyle(
                        color: Color(0xFFE65100),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Чтобы посадить растения, купите их в магазине.\nКупить растения можно за доллары IvanDrop.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 150,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _tutorialStep = 3),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        child: const Text(
                          'ПОНЯТНО',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Шаг 3: Инструкция про полив лейкой, выкапывание лопатой и переход в Тронный зал
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: Container(
            width: 450,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '💧 ОБУЧЕНИЕ • ШАГ 3 / 3',
                  style: TextStyle(
                    color: Color(0xFF0277BD),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Чтобы вырастить растение, купите его — оно автоматически посадится, затем нажмите на лейку и полейте его.\n'
                  'Запустится таймер: во время таймера при нажатии на лопату и на лунку можно выкопать растение. '
                  'По истечении таймера нажмите на лопату и на лунку, чтобы собрать урожай.\n'
                  'Затем можно кормить Моллюска, который находится в тронном зале.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 170,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: _finishTutorial,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Colors.black, width: 1.5),
                      ),
                    ),
                    child: const Text(
                      'ПОНЯТНО',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // ПОДСКАЗКА ПО КНОПКЕ «?» ПОД РЮКЗАКОМ В ТРОННОМ ЗАЛЕ
  // =========================================================================
  Widget _buildThroneHelpOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _isThroneHelpOpen = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.80),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: 390,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black, width: 3),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '🍖 КАК КОРМИТЬ МОЛЛЮСКА',
                      style: TextStyle(
                        color: Color(0xFF4A148C),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Чтобы покормить Моллюска, нажмите на растение из инвентаря и нажмите на рот Моллюска — или просто поднесите еду пальцем ко рту Моллюска.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 150,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _isThroneHelpOpen = false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        child: const Text(
                          'ПОНЯТНО',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // ЛОКАЦИЯ 1: ОГОРОД МОЛЛЮСКА (СОЧНАЯ ТРАВА + ГРЯДКА С 6 ЛУНКАМИ + КНОПКИ)
  // =========================================================================
  Widget _buildGardenView() {
    final size = MediaQuery.of(context).size;

    return SizedBox.expand(
      child: Stack(
        children: [
          // 1. Эстетичный фон сочной травы на весь экран
          Positioned.fill(
            child: CustomPaint(
              painter: _GardenLawnPainter(),
            ),
          ),

          // 2. ЦЕНТРАЛЬНАЯ ВСКОПАННАЯ ГРЯДКА В ДЕРЕВЯННОЙ ОКАНТОВКЕ С 6 ЛУНКАМИ (2x3)
          Center(
            child: Container(
              width: size.width * 0.58,
              height: size.height * 0.62,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF8D6E63), Color(0xFF5D4037), Color(0xFF4E342E)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF261612), width: 3.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 8)),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    center: Alignment.center,
                    radius: 0.95,
                    colors: [
                      Color(0xFF6D4C41),
                      Color(0xFF4E342E),
                      Color(0xFF3E2723),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF2B1914), width: 2.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Верхний ряд: лунки 0, 1, 2 (слева направо)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(3, (i) => _buildSoilHole(i)),
                    ),
                    // Нижний ряд: лунки 3, 4, 5 (слева направо)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(3, (i) => _buildSoilHole(i + 3)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. ВЕРХНЯЯ ПАНЕЛЬ: Кнопка НАЗАД, заголовок и баланс из IvanDrop
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    label: const Text(
                      'НАЗАД',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD32F2F),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1E26).withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB300), width: 2),
                      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
                    ),
                    child: const Text(
                      '🌱 ОГОРОД МОЛЛЮСКА',
                      style: TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF2ECC71), width: 2),
                      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
                    ),
                    child: Text(
                      '${_ivanBalance.toStringAsFixed(2)}\$',
                      style: const TextStyle(
                        color: Color(0xFF2ECC71),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. СЛЕВА ПО ЭКРАНУ: МАГАЗИН И ИНВЕНТАРЬ
          Positioned(
            left: 18,
            top: size.height * 0.28,
            child: Column(
              children: [
              _buildSideToolButton(
                  icon: Icons.storefront_rounded,
                  label: 'МАГАЗИН',
                  bgColor: const Color(0xFFFF8F00),
                  isHighlighted: _tutorialStep == 2,
                  onTap: () => setState(() {
                    _isWateringSelected = false;
                    _isShopOpen = true;
                    if (_tutorialStep == 2) {
                      _tutorialStep = 3;
                    }
                  }),
                ),
                const SizedBox(height: 16),
                   _buildSideToolButton(
                  icon: Icons.backpack_rounded,
                  label: 'РЮКЗАК (${_backpack.length}/5)',
                  bgColor: const Color(0xFF0288D1),
                  onTap: () => setState(() {
                    _isWateringSelected = false;
                    _isShovelSelected = false;
                    _isBackpackOpen = true;
                  }),
                ),
              ],
            ),
          ),

                    // 5. СПРАВА ПО ЭКРАНУ: ЛОПАТА И ЛЕЙКА
          Positioned(
            right: 18,
            top: size.height * 0.28,
            child: Column(
              children: [
                _buildSideToolButton(
                  customPainter: _ShovelIconPainter(),
                  label: _isShovelSelected ? 'ЛОПАТА (АКТИВНА)' : 'ЛОПАТА',
                  bgColor: _isShovelSelected ? const Color(0xFFFF8F00) : const Color(0xFF455A64),
                  isHighlighted: _isShovelSelected,
                  onTap: () {
                    setState(() {
                      _isShovelSelected = !_isShovelSelected;
                      if (_isShovelSelected) _isWateringSelected = false;
                    });
                    if (_isShovelSelected) {
                      _showGardenToast('⛏️ Нажмите на лунку, чтобы собрать созревшее или выкопать растущее растение!', const Color(0xFFE65100));
                    }
                  },
                ),
                const SizedBox(height: 16),
                _buildSideToolButton(
                  customPainter: _WateringCanIconPainter(),
                  label: _isWateringSelected ? 'ЛЕЙКА (АКТИВНА)' : 'ЛЕЙКА',
                  bgColor: _isWateringSelected ? const Color(0xFF00ACC1) : const Color(0xFF00897B),
                  isHighlighted: _isWateringSelected,
                  onTap: () {
                    setState(() {
                      _isWateringSelected = !_isWateringSelected;
                      if (_isWateringSelected) _isShovelSelected = false;
                    });
                    if (_isWateringSelected) {
                      _showGardenToast('💧 Нажмите на посаженную лунку, чтобы полить растение!', const Color(0xFF0277BD));
                    }
                  },
                ),
              ],
            ),
          ),


                    // 6. ВНИЗУ ПО ЦЕНТРУ: КНОПКА ПЕРЕХОДА В ТРОННЫЙ ЗАЛ (ИСЧЕЗАЕТ НАВСЕГДА ПОСЛЕ ОБРУШЕНИЯ ЗАМКА)
          if (!_isCastleCollapsed)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isWateringSelected = false;
                      _isShovelSelected = false;
                      _isThroneRoom = true;
                    });
                  },
                  icon: const Icon(Icons.castle_rounded, color: Colors.white, size: 22),
                  label: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'В ТРОННЫЙ ЗАЛ',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 1.0,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 22),
                    ],
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A148C),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFFFD54F), width: 2.2),
                    ),
                    elevation: 8,
                  ),
                ),
              ),
            )
          else
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _isDiaryOpen = true),
                  icon: const Icon(Icons.menu_book_rounded, color: Colors.black, size: 20),
                  label: const Text(
                    'ДНЕВНИК',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD54F),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

    // =========================================================================
  // ОКНО ВЫБОРА НА 7-Й ДЕНЬ: «УЙДЁШЬ ОТ МЕНЯ?» (ДА / НЕТ)
  // =========================================================================
  Widget _buildDay7ChoiceOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.86),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: Container(
            width: 340,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1F242E), Color(0xFF101318)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFD54F), width: 2.5),
              boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'И ТЫ ОТ МЕНЯ УЙДЁШЬ?',
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Выберите ваш ответ Дону Моллюску:',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              _day7Choice = 'yes';
                              _isDay7ChoiceOpen = false;
                              _loreBubblePage = 1;
                            });
                            await _saveGardenState();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                          child: const Text(
                            'ДА',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              _day7Choice = 'no';
                              _isDay7ChoiceOpen = false;
                              _loreBubblePage = 1;
                            });
                            await _saveGardenState();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                          child: const Text(
                            'НЕТ',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    // =========================================================================
  // ВЛЕТАЮЩАЯ ГАЗЕТА НА ВЕСЬ ЭКРАН (ЧИСТОЕ ИЗОБРАЖЕНИЕ БЕЗ ТЕКСТА ПОВЕРХ)
  // =========================================================================
  Widget _buildNewspaperOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.88),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: _newspaperAnimController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _newspaperScaleAnim.value,
                    child: Transform.rotate(
                      angle: _newspaperRotateAnim.value,
                      child: child,
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 44),
                  child: Image.asset(
                    'assets/images/castle_collapse_news.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Единственная кнопка закрытия — «УБРАТЬ ГАЗЕТУ»
            Positioned(
              bottom: 4,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isNewspaperVisible = false;
                    });
                  },
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                  label: const Text(
                    'УБРАТЬ ГАЗЕТУ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.8,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Colors.white, width: 2),
                    ),
                    elevation: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSoilHole(int holeIndex) {
    final slot = _holes[holeIndex];

    // Пустая лунка
    if (slot == null) {
      return GestureDetector(
        onTap: () => _onHoleTap(holeIndex),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(38),
                border: Border.all(color: const Color(0xFF261612), width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: Center(
                child: Container(
                  width: 48,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B1914),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    }

    // Определяем цвет земли в лунке:
    // - Блеванда обыкновенная всегда имеет оранжевую окантовку лунки
    // - Неполитая земля: светло-коричневая, взрыхлённая с бороздками
    // - Политая земля: тёмная, влажная, насыщенная
    final bool isBlevanda = slot.plantId == 'blevanda';
    final Color soilOuterColor = slot.isWatered
        ? const Color(0xFF1D110E)
        : const Color(0xFF795548);
    final Color soilInnerColor = slot.isWatered
        ? const Color(0xFF120A08)
        : const Color(0xFF5D4037);
    final Color holeBorderColor = isBlevanda
        ? const Color(0xFFFF6D00)
        : (slot.isWatered
            ? const Color(0xFF0288D1)
            : (_isWateringSelected ? const Color(0xFF4DD0E1) : const Color(0xFFA1887F)));

    // Визуал самого растения внутри лунки:
    // - До полива или до 50% таймера: свежевскопанные бугорки земли / семена
    // - От 50% до 99% таймера: маленький росток
    // - На 100% (созрело): полноценное растение как в магазине
    Widget plantVisual;
        if (!slot.isWatered || slot.getProgressAt(_trustedNowMs) < 0.5) {
      plantVisual = CustomPaint(
        size: const Size(52, 26),
        painter: _PlowedSoilOverlayPainter(isWet: slot.isWatered),
      );
    } else if (!slot.isMatureAt(_trustedNowMs)) {
      plantVisual = Transform.translate(
        offset: const Offset(0, -10),
        child: CustomPaint(
          size: const Size(42, 48),
          painter: _PlantArtworkPainter(plantId: slot.plantId, isSprout: true),
        ),
      );
    } else {
      plantVisual = Transform.translate(
        offset: const Offset(0, -14),
        child: CustomPaint(
          size: const Size(50, 56),
          painter: _PlantArtworkPainter(plantId: slot.plantId, isSprout: false),
        ),
      );
    }

    // Плашка под лункой: «Полейте растение» / «04:59:12» / «Растение созрело!»
    Widget statusBadge;
    if (!slot.isWatered) {
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFE65100).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: const Text(
          'Полейте растение',
          style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900),
        ),
      );
    } else if (slot.isMatureAt(_trustedNowMs)) {
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF2E7D32).withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
        ),
        child: const Text(
          'Растение созрело!',
          style: TextStyle(color: Color(0xFFFFF59D), fontSize: 8.5, fontWeight: FontWeight.w900),
        ),
      );
    } else {
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF4FC3F7), width: 1),
        ),
        child: Text(
          _formatRemaining(slot.getRemainingMs(_trustedNowMs)),
          style: const TextStyle(color: Color(0xFF81D4FA), fontSize: 9, fontWeight: FontWeight.w900),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _onHoleTap(holeIndex),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 84,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 82,
                  height: 54,
                  decoration: BoxDecoration(
                    color: soilOuterColor,
                    borderRadius: BorderRadius.circular(38),
                    border: Border.all(color: holeBorderColor, width: isBlevanda ? 3.0 : 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _isWateringSelected && !slot.isWatered
                            ? const Color(0x884DD0E1)
                            : Colors.black45,
                        blurRadius: _isWateringSelected && !slot.isWatered ? 10 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 30,
                      decoration: BoxDecoration(
                        color: soilInnerColor,
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
                plantVisual,
              ],
            ),
          ),
          const SizedBox(height: 3),
          statusBadge,
        ],
      ),
    );
  }

  // =========================================================================
  // МОДАЛЬНОЕ ОКНО МАГАЗИНА РАСТЕНИЙ (9 КУЛЬТУР С РАБОЧЕЙ ПОКУПКОЙ)
  // =========================================================================
  Widget _buildShopOverlay() {
    final size = MediaQuery.of(context).size;

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _isShopOpen = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.84),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: size.width * 0.88,
                height: size.height * 0.88,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1F242E), Color(0xFF101318)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFB300), width: 3),
                  boxShadow: const [
                    BoxShadow(color: Colors.black87, blurRadius: 24, spreadRadius: 4),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF2ECC71), width: 1.5),
                          ),
                          child: Text(
                            'БАЛАНС: ${_ivanBalance.toStringAsFixed(2)}\$',
                            style: const TextStyle(color: Color(0xFF2ECC71), fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          '🌿 МАГАЗИН РАСТЕНИЙ',
                          style: TextStyle(color: Color(0xFFFFD54F), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () => setState(() => _isShopOpen = false),
                          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                          label: const Text('ЗАКРЫТЬ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Colors.black, width: 1.5)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.38,
                        ),
                        itemCount: _shopPlants.length,
                        itemBuilder: (context, idx) => _buildShopPlantCard(_shopPlants[idx]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

    // =========================================================================
  // ОКНО РЮКЗАКА В ОГОРОДЕ (МОДЕЛЬКА РАСТЕНИЯ И ЕГО НАЗВАНИЕ)
  // =========================================================================
  Widget _buildBackpackOverlay() {
    final size = MediaQuery.of(context).size;

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _isBackpackOpen = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.84),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: size.width * 0.78,
                constraints: const BoxConstraints(maxWidth: 640, maxHeight: 300),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1F242E), Color(0xFF101318)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF0288D1), width: 3),
                  boxShadow: const [
                    BoxShadow(color: Colors.black87, blurRadius: 24, spreadRadius: 4),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          '🎒 РЮКЗАК (${_backpack.length} / 5)',
                          style: const TextStyle(
                            color: Color(0xFF4FC3F7),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () => setState(() => _isBackpackOpen = false),
                          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                          label: const Text(
                            'ЗАКРЫТЬ',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (idx) {
                        final bool hasItem = idx < _backpack.length;
                        final GardenPlantDef? def = hasItem ? _findPlantDef(_backpack[idx]) : null;

                        return Container(
                          width: 102,
                          height: 132,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1017),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasItem ? const Color(0xFF29B6F6) : const Color(0xFF2E3644),
                              width: hasItem ? 2 : 1.5,
                            ),
                          ),
                          child: hasItem && def != null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomPaint(
                                      size: const Size(58, 66),
                                      painter: _PlantArtworkPainter(plantId: def.id, isSprout: false),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      def.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                      ),
                                    ),
                                  ],
                                )
                              : const Center(
                                  child: Icon(Icons.eco_outlined, color: Colors.white12, size: 28),
                                ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

     // =========================================================================
  // ОКНО ВВОДА ИМЕНИ ДЛЯ МОЛЛЮСКА (ДЕНЬ 4, МАКСИМУМ 10 СИМВОЛОВ, БЕЗ OVERFLOW)
  // =========================================================================
  Widget _buildMolluskNameInputOverlay() {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.86),
        padding: EdgeInsets.fromLTRB(24, 10, 24, 10 + bottomInset),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              width: 340,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1F242E), Color(0xFF101318)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFFFD54F), width: 2.5),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'КТО ОН ДЛЯ ТЕБЯ?',
                    style: TextStyle(
                      color: Color(0xFFFFD54F),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Назови Моллюска (максимум 10 символов):',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _molluskNameController,
                    autofocus: true,
                    maxLength: 10,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      counterStyle: const TextStyle(color: Colors.white54, fontSize: 9.5),
                      hintText: 'Например: Босс',
                      hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                      filled: true,
                      fillColor: const Color(0xFF0A0C10),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFFF8F00), width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFFFD54F), width: 2.2),
                      ),
                    ),
                    onSubmitted: (_) => _confirmMolluskAlias(),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: ElevatedButton(
                      onPressed: _confirmMolluskAlias,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Colors.black, width: 1.5),
                        ),
                      ),
                      child: const Text(
                        'ОТВЕТИТЬ',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Future<void> _confirmMolluskAlias() async {
    final raw = _molluskNameController.text.trim();
    final chosen = raw.isEmpty ? 'Дон' : (raw.length > 10 ? raw.substring(0, 10) : raw);
    setState(() {
      _playerMolluskAlias = chosen;
      _isNameInputOpen = false;
      _loreBubblePage = 1;
    });
    await _saveGardenState();
  }

  Widget _buildShopPlantCard(GardenPlantDef plant) {
    final bool isLegendary = plant.price >= 100000;
    final bool isRare = plant.price >= 6000 && plant.price < 100000;
    final Color borderColor = isLegendary ? const Color(0xFFFFD54F) : (isRare ? const Color(0xFF7E57C2) : const Color(0xFF3E4756));
    final bool hasFreeHole = _holes.any((h) => h == null);
    final bool canBuy = hasFreeHole && _ivanBalance >= plant.price;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLegendary ? [const Color(0xFF33270E), const Color(0xFF19140A)] : [const Color(0xFF1A1F28), const Color(0xFF11141B)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isLegendary ? 2.2 : 1.5),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 72,
            decoration: BoxDecoration(color: const Color(0xFF0B0E14), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12, width: 1)),
            child: Center(child: CustomPaint(size: const Size(48, 56), painter: _PlantArtworkPainter(plantId: plant.id))),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  plant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: isLegendary ? const Color(0xFFFFD54F) : Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900),
                ),
                Text(
                  plant.note,
                  maxLines: 2,
                  softWrap: true,
                  style: const TextStyle(color: Colors.white60, fontSize: 9.0, height: 1.15),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFF263238), borderRadius: BorderRadius.circular(5)),
                      child: Text('⏱ ${plant.growHours} ч', style: const TextStyle(color: Color(0xFF81D4FA), fontSize: 9.5, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFF3E2723), borderRadius: BorderRadius.circular(5)),
                      child: Text('🍗 +${plant.satiety}', style: const TextStyle(color: Color(0xFFFFCC80), fontSize: 9.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  height: 25,
                  child: ElevatedButton(
                    onPressed: () => _buyAndPlant(plant),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canBuy ? const Color(0xFF2E7D32) : const Color(0xFF2C323D),
                      foregroundColor: canBuy ? Colors.white : const Color(0xFF90A4AE),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                        side: BorderSide(color: canBuy ? const Color(0xFF66BB6A) : Colors.white12, width: 1),
                      ),
                    ),
                    child: Text(
                      hasFreeHole ? '${plant.price}\$' : 'НЕТ МЕСТ',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

      Widget _buildSideToolButton({
    IconData? icon,
    CustomPainter? customPainter,
    required String label,
    required Color bgColor,
    bool isHighlighted = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isHighlighted ? const Color(0xFF81D4FA) : Colors.black,
                width: isHighlighted ? 3.5 : 2.5,
              ),
              boxShadow: [
                if (isHighlighted)
                  const BoxShadow(color: Color(0xAA4DD0E1), blurRadius: 14, spreadRadius: 2),
                const BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 4)),
              ],
            ),
            child: Center(
              child: customPainter != null
                  ? CustomPaint(size: const Size(32, 32), painter: customPainter)
                  : Icon(icon, color: Colors.white, size: 30),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isHighlighted ? const Color(0xFF01579B) : Colors.black.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }



      // =========================================================================
  // ЛОКАЦИЯ 2: ТРОННЫЙ ЗАЛ ДОНА МОЛЛЮСКА (КОРМЛЕНИЕ ТАПОМ И ПЕРЕТАСКИВАНИЕМ)
  // =========================================================================
  Widget _buildThroneRoomView() {
    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF14141E), Color(0xFF06060A)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 44,
            child: CustomPaint(painter: _GardenThroneCeilingPainter()),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 34,
            child: CustomPaint(painter: _GardenThroneFloorPainter()),
          ),

          // БОЛЬШОЙ ТРОН И ДОН МОЛЛЮСК (ПРИЁМНАЯ ЗОНА ДЛЯ КОРМЛЕНИЯ)
          Positioned(
            bottom: 22,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 175,
                height: 200,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    _buildLargeRoyalThrone(),
                    Positioned(
                      bottom: 24,
                      child: DragTarget<int>(
                        onWillAcceptWithDetails: (details) {
                          setState(() => _isDraggingFoodOverMouth = true);
                          return true;
                        },
                        onLeave: (_) {
                          setState(() => _isDraggingFoodOverMouth = false);
                        },
                        onAcceptWithDetails: (details) {
                          _feedDonMollusk(details.data);
                        },
                        builder: (context, candidateData, rejectedData) {
                          final bool isHighlight =
                              _isDraggingFoodOverMouth || _selectedFeedSlot != null;
                          return GestureDetector(
                            onTap: () {
                              if (_selectedFeedSlot != null) {
                                _feedDonMollusk(_selectedFeedSlot!);
                              } else if (_satiety >= 8) {
                                setState(() {
                                  _loreBubblePage = 0;
                                  _isLoreBubbleVisible = true;
                                });
                              } else if (_backpack.isNotEmpty) {
                                _showGardenToast('Выберите растение в рюкзаке слева или перетащите его ко рту Дона!', const Color(0xFF5C6BC0));
                              } else {
                                _showGardenToast('🌱 Вырастите растения на грядке и соберите их в рюкзак!', const Color(0xFF455A64));
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: isHighlight
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFFFFD54F).withValues(alpha: 0.55),
                                          blurRadius: 24,
                                          spreadRadius: 4,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: _buildSittingDonMollusk(
                                115,
                                mouthOpen: _isDraggingFoodOverMouth || _selectedFeedSlot != null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

                        // СТАРОЕ ФОТО ОТКРЫТИЯ ЗАВОДА IVANDROP НА ПОЛУ (ПОЯВЛЯЕТСЯ ПОСЛЕ КОРМЁЖКИ НА 2-Й ДЕНЬ И ПРОПАДАЕТ НА 3-Й ДЕНЬ)
          if (_currentDay == 2 && _unlockedLoreDays.contains(2))
            Positioned(
              bottom: 14,
              right: MediaQuery.of(context).size.width * 0.25,
              child: GestureDetector(
                onTap: () => setState(() => _isPhotoFullscreen = true),
                child: Transform.rotate(
                  angle: -0.18,
                  child: Container(
                    width: 68,
                    height: 46,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F0E1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.black, width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Image.asset(
                        'assets/images/ivandrop_opening.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF263238),
                          child: const Center(
                            child: Icon(Icons.photo_camera_back_rounded, color: Color(0xFFFFD54F), size: 20),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // ШКАЛА СЫТОСТИ НАД ДОНОМ МОЛЛЮСКОМ (0..8 / 8)
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 248,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF12151C).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _satiety >= 8 ? const Color(0xFF2ECC71) : const Color(0xFFFFB300),
                    width: 2,
                  ),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 8)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _satiety >= 8 ? 'ДОН МОЛЛЮСК НАЕЛСЯ! (8 / 8)' : 'СЫТОСТЬ ДОНА: $_satiety / 8',
                      style: TextStyle(
                        color: _satiety >= 8 ? const Color(0xFF2ECC71) : const Color(0xFFFFD54F),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: List.generate(8, (idx) {
                        final bool filled = idx < _satiety;
                        return Expanded(
                          child: Container(
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            decoration: BoxDecoration(
                              gradient: filled
                                  ? const LinearGradient(
                                      colors: [Color(0xFFFFB300), Color(0xFF2ECC71)],
                                    )
                                  : null,
                              color: filled ? null : const Color(0xFF262B36),
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: Colors.black, width: 1),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ВЕРХНЯЯ ПАНЕЛЬ: Кнопка «В ОГОРОД» слева и «ДНЕВНИК» справа
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                    ElevatedButton.icon(
                    onPressed: () async {
                      final bool triggerCollapse =
                          _unlockedLoreDays.contains(7) && _day7Choice.isNotEmpty && !_isCastleCollapsed;
                      setState(() {
                        _selectedFeedSlot = null;
                        _isLoreBubbleVisible = false;
                        _isThroneRoom = false;
                        if (triggerCollapse) {
                          _isCastleCollapsed = true;
                          _isNewspaperVisible = true;
                        }
                      });
                      if (triggerCollapse) {
                        await _saveGardenState();
                        _newspaperAnimController.forward(from: 0.0);
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    label: const Text('В ОГОРОД', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.black, width: 2)),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _isDiaryOpen = true),
                    icon: const Icon(Icons.menu_book_rounded, color: Colors.black, size: 20),
                    label: const Text('ДНЕВНИК', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD54F),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.black, width: 2)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // СЛЕВА ПО ВЕРТИКАЛИ: ИНВЕНТАРЬ (РЮКЗАК) — ТАП ИЛИ ПЕРЕТАСКИВАНИЕ МОДЕЛЬКИ КО РТУ МОЛЛЮСКА
          Positioned(
            left: 16,
            top: 64,
            bottom: 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF141821).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF5C6BC0), width: 2.2),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 10)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('РЮКЗАК', style: TextStyle(color: Color(0xFF9FA8DA), fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
                    const SizedBox(height: 5),
                    ...List.generate(5, (slotIdx) {
                      final bool hasItem = slotIdx < _backpack.length;
                      final String? pId = hasItem ? _backpack[slotIdx] : null;
                      final bool isSelected = _selectedFeedSlot == slotIdx;

                      if (!hasItem || pId == null) {
                        return Container(
                          width: 42,
                          height: 42,
                          margin: const EdgeInsets.symmetric(vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0D12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF394252), width: 1.5),
                          ),
                          child: const Center(
                            child: Icon(Icons.eco_outlined, color: Colors.white12, size: 18),
                          ),
                        );
                      }

                      final slotBox = Container(
                        width: 42,
                        height: 42,
                        margin: const EdgeInsets.symmetric(vertical: 2.5),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF0B0D12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFFD54F) : const Color(0xFF4FC3F7),
                            width: isSelected ? 2.4 : 1.5,
                          ),
                          boxShadow: isSelected
                              ? [const BoxShadow(color: Color(0x88FFD54F), blurRadius: 8)]
                              : null,
                        ),
                        child: Center(
                          child: CustomPaint(
                            size: const Size(30, 34),
                            painter: _PlantArtworkPainter(plantId: pId, isSprout: false),
                          ),
                        ),
                      );

                      return Draggable<int>(
                        data: slotIdx,
                        onDragStarted: () {
                          setState(() => _selectedFeedSlot = slotIdx);
                        },
                        onDragEnd: (_) {
                          if (mounted) {
                            setState(() => _isDraggingFoodOverMouth = false);
                          }
                        },
                        feedback: Material(
                          color: Colors.transparent,
                          child: SizedBox(
                            width: 56,
                            height: 62,
                            child: CustomPaint(
                              painter: _PlantArtworkPainter(plantId: pId, isSprout: false),
                            ),
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: slotBox,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFeedSlot = (_selectedFeedSlot == slotIdx) ? null : slotIdx;
                            });
                            if (_selectedFeedSlot != null) {
                              final def = _findPlantDef(pId);
                              _showGardenToast('Выбрано «${def?.name ?? 'растение'}». Нажмите на рот Дона Моллюска!', const Color(0xFF1565C0));
                            }
                          },
                          child: slotBox,
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => setState(() => _isThroneHelpOpen = true),
                      child: Container(
                        width: 42,
                        height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 1.6),
                          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
                        ),
                        child: const Center(
                          child: Text(
                            '?',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // КОМИКСНОЕ ОБЛАКО СЛОВ ДОНА МОЛЛЮСКА
          if (_isLoreBubbleVisible) _buildDonSpeechBubble(),
        ],
      ),
    );
  }


    // =========================================================================
  // КОМИКСНОЕ ОБЛАКО СЛОВ ДОНА МОЛЛЮСКА (ЕДИНЫЙ РАЗМЕР И ШРИФТ + СТРЕЛОЧКА)
  // =========================================================================
  Widget _buildDonSpeechBubble() {
    final pages = _getLorePagesForDay(_currentDay) ??
        ['Дон Моллюск задумчиво молчит, переваривая обед...'];
    final safeIdx = _loreBubblePage.clamp(0, pages.length - 1);
    final bool hasNext = safeIdx < pages.length - 1;

    return Positioned(
      right: 18,
      top: 66,
      child: SizedBox(
        width: 275,
        height: 168,
        child: CustomPaint(
          painter: _ThroneSpeechBubblePainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 24, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Заголовок дня и индикатор страниц облака
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ДЕНЬ $_currentDay • ДОН МОЛЛЮСК',
                      style: const TextStyle(
                        color: Color(0xFF4A148C),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      '${safeIdx + 1}/${pages.length}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),

                // Единый размер текста для всех облаков (с прокруткой, если фраза длинная)
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Text(
                      pages[safeIdx],
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),

                // Стрелочка переключения облака внизу
                Align(
                  alignment: Alignment.bottomRight,
                  child: GestureDetector(
                                      onTap: () async {
                      // На 4-й день после первого облака открываем клавиатуру для ввода имени Моллюска
                      if (_currentDay == 4 && safeIdx == 0 && _playerMolluskAlias.isEmpty) {
                        _molluskNameController.clear();
                        setState(() => _isNameInputOpen = true);
                        return;
                      }
                      // На 7-й день после первого облака открываем выбор ДА / НЕТ
                      if (_currentDay == 7 && safeIdx == 0 && _day7Choice.isEmpty) {
                        setState(() => _isDay7ChoiceOpen = true);
                        return;
                      }
                      if (hasNext) {
                        setState(() => _loreBubblePage = safeIdx + 1);
                      } else {
                        final bool isDay7End = (_currentDay == 7 && _day7Choice.isNotEmpty && !_isCastleCollapsed);
                        setState(() {
                          _isLoreBubbleVisible = false;
                          _loreBubblePage = 0;
                          if (isDay7End) {
                            _isThroneRoom = false;
                            _isCastleCollapsed = true;
                            _isNewspaperVisible = true;
                          }
                        });
                        if (isDay7End) {
                          await _saveGardenState();
                          _newspaperAnimController.forward(from: 0.0);
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(
                        color: hasNext ? const Color(0xFFFF8F00) : const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hasNext ? 'ДАЛЕЕ' : 'ПОНЯТНО',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            hasNext ? Icons.arrow_forward_rounded : Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // МОДАЛЬНОЕ ОКНО ДНЕВНИКА ЛОРА (7 ДНЕЙ ИСТОРИЙ ДОНА МОЛЛЮСКА)
  // =========================================================================
  Widget _buildDiaryOverlay() {
    final size = MediaQuery.of(context).size;

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _isDiaryOpen = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.86),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: size.width * 0.84,
                height: size.height * 0.86,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF241E18), Color(0xFF120F0C)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFD54F), width: 3),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 24)],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, color: Color(0xFFFFD54F), size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'ДНЕВНИК (ДЕНЬ $_currentDay / 7)',
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () => setState(() => _isDiaryOpen = false),
                          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                          label: const Text('ЗАКРЫТЬ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Colors.black, width: 1.5)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: 7,
                        itemBuilder: (context, idx) {
                          final dayNum = idx + 1;
                          final bool isUnlocked = _unlockedLoreDays.contains(dayNum);
                          final dayTexts = _getLorePagesForDay(dayNum);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isUnlocked ? const Color(0xFF1B1712) : const Color(0xFF101216),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isUnlocked ? const Color(0xFFFFB300) : const Color(0xFF2C323D),
                                width: isUnlocked ? 2 : 1.5,
                              ),
                            ),
                            child: isUnlocked && dayTexts != null
                                ? Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '📜 ДЕНЬ $dayNum — СЛОВА ДОНА МОЛЛЮСКА',
                                              style: const TextStyle(
                                                color: Color(0xFFFFD54F),
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              dayTexts.join('\n\n'),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (dayNum == 2) ...[
                                        const SizedBox(width: 12),
                                        GestureDetector(
                                          onTap: () => setState(() => _isPhotoFullscreen = true),
                                          child: Container(
                                            width: 112,
                                            height: 76,
                                            padding: const EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F0E1),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
                                              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(3),
                                              child: Image.asset(
                                                'assets/images/ivandrop_opening.png',
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) => Container(
                                                  color: const Color(0xFF263238),
                                                  child: const Center(
                                                    child: Icon(Icons.photo_rounded, color: Color(0xFFFFD54F), size: 26),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  )
                                : Row(
                                    children: [
                                      const Icon(Icons.lock_rounded, color: Colors.white38, size: 20),
                                      const SizedBox(width: 10),
                                      Text(
                                        'ДЕНЬ $dayNum — Накормите Дона Моллюска до 8/8, чтобы открыть запись',
                                        style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

    // =========================================================================
  // ПОЛНОЭКРАННЫЙ ПРОСМОТР ФОТО ОТКРЫТИЯ ЗАВОДА IVANDROP (ПОВТОРНЫЙ ТАП — ВЕРНУТЬ)
  // =========================================================================
  Widget _buildFullscreenPhotoOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _isPhotoFullscreen = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.94),
          padding: const EdgeInsets.all(18),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 760, maxHeight: 420),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0E1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD54F), width: 3),
                boxShadow: const [
                  BoxShadow(color: Colors.black, blurRadius: 30, spreadRadius: 6),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/ivandrop_opening.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 420,
                    height: 240,
                    color: const Color(0xFF1F242E),
                    child: const Center(
                      child: Text(
                        'Фото открытия завода IvanDrop\n(assets/images/ivandrop_opening.png)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLargeRoyalThrone() {
    return SizedBox(
      width: 145,
      height: 195,
      child: Stack(
        children: [
          Positioned(
            bottom: 10,
            left: 14,
            right: 14,
            child: Container(
              height: 185,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(26), topRight: Radius.circular(26)),
                border: Border.all(color: const Color(0xFF1A0C00), width: 3.5),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 12)],
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            child: Container(
              width: 18,
              height: 82,
              decoration: BoxDecoration(color: const Color(0xFF4E342E), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.black, width: 2.0)),
            ),
          ),
          Positioned(
            bottom: 10,
            right: 0,
            child: Container(
              width: 18,
              height: 82,
              decoration: BoxDecoration(color: const Color(0xFF4E342E), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.black, width: 2.0)),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 10,
            right: 10,
            child: Container(height: 42, decoration: BoxDecoration(color: const Color(0xFF4E342E), border: Border.all(color: Colors.black, width: 1.5))),
          ),
          Positioned(
            bottom: 42,
            left: 14,
            right: 14,
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFD32F2F), Color(0xFFFF5252), Color(0xFFB71C1C)]),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.black, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

    Widget _buildSittingDonMollusk(double size, {bool mouthOpen = false}) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(bottom: size * 0.16, left: size * 0.02, child: Transform.rotate(angle: -0.35, child: CustomPaint(size: Size(size * 0.28, size * 0.56), painter: _GardenTentaclePainter(isLeft: true)))),
          Positioned(top: size * 0.08, left: size * 0.10, child: Transform.rotate(angle: -1.25, child: CustomPaint(size: Size(size * 0.24, size * 0.50), painter: _GardenTentaclePainter(isLeft: true)))),
          Positioned(top: size * 0.08, right: size * 0.10, child: Transform.rotate(angle: 1.25, child: CustomPaint(size: Size(size * 0.24, size * 0.50), painter: _GardenTentaclePainter(isLeft: false)))),
          Positioned(bottom: size * 0.16, right: size * 0.02, child: Transform.rotate(angle: 0.35, child: CustomPaint(size: Size(size * 0.28, size * 0.56), painter: _GardenTentaclePainter(isLeft: false)))),
          Positioned(
            top: size * 0.10,
            left: size * 0.08,
            child: Transform.rotate(
              angle: -0.2,
              child: Container(
                width: size * 0.18,
                height: size * 0.26,
                decoration: BoxDecoration(color: const Color(0xFF689F38), borderRadius: BorderRadius.circular(size * 0.09), border: Border.all(color: Colors.black, width: 2.0)),
                child: Center(child: Container(width: size * 0.08, height: size * 0.14, decoration: BoxDecoration(color: const Color(0xFF558B2F), borderRadius: BorderRadius.circular(size * 0.05)))),
              ),
            ),
          ),
          Positioned(
            top: size * 0.10,
            right: size * 0.08,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: size * 0.18,
                height: size * 0.26,
                decoration: BoxDecoration(color: const Color(0xFF689F38), borderRadius: BorderRadius.circular(size * 0.09), border: Border.all(color: Colors.black, width: 2.0)),
                child: Center(child: Container(width: size * 0.08, height: size * 0.14, decoration: BoxDecoration(color: const Color(0xFF558B2F), borderRadius: BorderRadius.circular(size * 0.05)))),
              ),
            ),
          ),
          Positioned(bottom: size * 0.14, left: -size * 0.02, child: Transform.rotate(angle: -0.1, child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _GardenClawPainter(isOpen: mouthOpen)))),
          Positioned(bottom: size * 0.14, right: -size * 0.02, child: Transform.rotate(angle: 0.1, child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _GardenClawPainter(isOpen: mouthOpen)))),
          Positioned(top: -size * 0.12, left: size * 0.33, child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _GardenClawPainter(isOpen: true))),
          Container(
            width: size * 0.70,
            height: size * 0.70,
            decoration: BoxDecoration(
              color: const Color(0xFF558B2F),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1B5E20), width: 2.5),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: ClipOval(
              child: Image.asset(
                mouthOpen
                    ? 'assets/images/maksim_boss_open.png'
                    : 'assets/images/maksim_boss.png',
                fit: BoxFit.cover,
                width: size * 0.70,
                height: size * 0.70,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/maksim_boss.png',
                  fit: BoxFit.cover,
                  width: size * 0.70,
                  height: size * 0.70,
                  errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF558B2F)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// ВЕКТОРНЫЕ РИСОВАЛЬЩИКИ РАСПАХАННОЙ ЗЕМЛИ, ИНСТРУМЕНТОВ И РАСТЕНИЙ
// =========================================================================

class _PlowedSoilOverlayPainter extends CustomPainter {
  final bool isWet;
  _PlowedSoilOverlayPainter({required this.isWet});

  @override
  void paint(Canvas canvas, Size size) {
    final furrowPaint = Paint()
      ..color = isWet
          ? Colors.black.withValues(alpha: 0.55)
          : const Color(0xFFD7CCC8).withValues(alpha: 0.35)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Несколько распаханных борозд и комочков земли внутри лунки
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.35 + i * 0.22);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width * 0.5, y), width: size.width * (0.68 - i * 0.1), height: 8),
        0.15,
        pi - 0.3,
        false,
        furrowPaint,
      );
    }

    final clodPaint = Paint()
      ..color = isWet ? const Color(0xFF120806) : const Color(0xFFA1887F);
    canvas.drawCircle(Offset(size.width * 0.28, size.height * 0.45), 2.3, clodPaint);
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.50), 2.5, clodPaint);
    canvas.drawCircle(Offset(size.width * 0.48, size.height * 0.72), 2.0, clodPaint);
  }

  @override
  bool shouldRepaint(covariant _PlowedSoilOverlayPainter oldDelegate) => oldDelegate.isWet != isWet;
}

class _ShovelIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final handlePaint = Paint()..color = const Color(0xFFD7CCC8)..style = PaintingStyle.fill;
    final metalPaint = Paint()..color = const Color(0xFFCFD8DC)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(pi / 4);

    final grip = RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -14, 10, 3.5), const Radius.circular(1.5));
    canvas.drawRRect(grip, handlePaint);
    canvas.drawRRect(grip, strokePaint);

    const shaft = Rect.fromLTWH(-1.8, -11, 3.6, 13);
    canvas.drawRect(shaft, handlePaint);
    canvas.drawRect(shaft, strokePaint);

    final blade = Path()..moveTo(-6, 2)..lineTo(6, 2)..lineTo(5, 10)..lineTo(0, 15)..lineTo(-5, 10)..close();
    canvas.drawPath(blade, metalPaint);
    canvas.drawPath(blade, strokePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WateringCanIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final canPaint = Paint()..color = const Color(0xFF4DD0E1)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;

    final body = RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.28, size.height * 0.38, size.width * 0.44, size.height * 0.44), const Radius.circular(4));
    canvas.drawRRect(body, canPaint);
    canvas.drawRRect(body, strokePaint);

    final handle = Path()..moveTo(size.width * 0.34, size.height * 0.38)..cubicTo(size.width * 0.12, size.height * 0.16, size.width * 0.72, size.height * 0.16, size.width * 0.66, size.height * 0.38);
    canvas.drawPath(handle, strokePaint..strokeWidth = 2.4);

    final spout = Path()..moveTo(size.width * 0.70, size.height * 0.68)..lineTo(size.width * 0.90, size.height * 0.42)..lineTo(size.width * 0.84, size.height * 0.38)..lineTo(size.width * 0.68, size.height * 0.56)..close();
    canvas.drawPath(spout, canPaint);
    canvas.drawPath(spout, strokePaint..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GardenThroneCeilingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ceilPaint = Paint()..color = const Color(0xFF15151D)..style = PaintingStyle.fill;
    final beamPaint = Paint()..color = const Color(0xFF09090D)..style = PaintingStyle.stroke..strokeWidth = 2.2;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), ceilPaint);

    for (int i = 0; i <= 8; i++) {
      double endX = size.width * (i / 8);
      canvas.drawLine(Offset(size.width * 0.5, 0), Offset(endX, size.height), beamPaint);
    }
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), beamPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GardenThroneFloorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tilePaint = Paint()..color = const Color(0xFF1E1E24)..style = PaintingStyle.fill;
    final linePaint = Paint()..color = const Color(0xFF111114)..style = PaintingStyle.stroke..strokeWidth = 1.6;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), tilePaint);

    for (int i = 0; i < 5; i++) {
      double hY = size.height * (0.8 - (i * i * 0.8 / 16));
      canvas.drawLine(Offset(0, hY), Offset(size.width, hY), linePaint);
    }
    for (int i = 0; i <= 14; i++) {
      double topX = size.width * (i / 14);
      double bottomX = size.width * (0.3 + (i * 0.4 / 14));
      canvas.drawLine(Offset(topX, 0), Offset(bottomX, size.height), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GardenTentaclePainter extends CustomPainter {
  final bool isLeft;
  _GardenTentaclePainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final tentaclePaint = Paint()..color = const Color(0xFF0288D1)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;
    final suctionPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final suctionHolePaint = Paint()..color = const Color(0xFF01579B)..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, h);
    path.cubicTo(isLeft ? -w * 0.7 : w * 1.7, h * 0.7, isLeft ? w * 0.1 : w * 0.9, h * 0.2, w * 0.5, 0);
    path.lineTo(w * 0.7, 0);
    path.cubicTo(isLeft ? w * 0.3 : w * 0.7, h * 0.2, isLeft ? -w * 0.4 : w * 1.4, h * 0.7, w * 0.8, h);
    path.close();

    canvas.drawPath(path, tentaclePaint);
    canvas.drawPath(path, strokePaint);

    for (int i = 1; i <= 6; i++) {
      double factor = i * 0.14;
      double cx = isLeft ? w * (0.32 - factor * 0.15) : w * (0.68 + factor * 0.15);
      double cy = h * factor;
      double radius = 2.2 - (i * 0.15);
      if (radius > 0.6) {
        canvas.drawCircle(Offset(cx, cy), radius, suctionPaint);
        canvas.drawCircle(Offset(cx, cy), radius, strokePaint..strokeWidth = 0.4);
        canvas.drawCircle(Offset(cx, cy), radius * 0.4, suctionHolePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GardenClawPainter extends CustomPainter {
  final bool isOpen;
  _GardenClawPainter({required this.isOpen});

  @override
  void paint(Canvas canvas, Size size) {
    final clawPaint = Paint()..color = const Color(0xFF2E6F22)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;
    final w = size.width;
    final h = size.height;

    final jointPath = Path()
      ..moveTo(w * 0.4, h)
      ..lineTo(w * 0.3, h * 0.6)
      ..lineTo(w * 0.7, h * 0.6)
      ..lineTo(w * 0.6, h)
      ..close();
    canvas.drawPath(jointPath, clawPaint);
    canvas.drawPath(jointPath, strokePaint);

    final mainClawPath = Path()
      ..moveTo(w * 0.3, h * 0.6)
      ..cubicTo(w * 0.05, h * 0.4, w * 0.1, 0, w * 0.5, 0)
      ..lineTo(w * 0.45, h * 0.2)
      ..cubicTo(w * 0.3, h * 0.3, w * 0.35, h * 0.5, w * 0.7, h * 0.6)
      ..close();
    canvas.drawPath(mainClawPath, clawPaint);
    canvas.drawPath(mainClawPath, strokePaint);

    final movingFingerPath = Path();
    if (isOpen) {
      movingFingerPath.moveTo(w * 0.45, h * 0.25);
      movingFingerPath.cubicTo(w * 0.75, h * 0.1, w * 0.95, h * 0.2, w * 0.85, h * 0.5);
      movingFingerPath.lineTo(w * 0.6, h * 0.45);
    } else {
      movingFingerPath.moveTo(w * 0.42, h * 0.15);
      movingFingerPath.cubicTo(w * 0.65, h * 0.2, w * 0.75, h * 0.35, w * 0.65, h * 0.55);
      movingFingerPath.lineTo(w * 0.52, h * 0.42);
    }
    movingFingerPath.close();
    canvas.drawPath(movingFingerPath, clawPaint);
    canvas.drawPath(movingFingerPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GardenLawnPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final lawnPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment.center,
        radius: 0.9,
        colors: [
          Color(0xFF558B2F),
          Color(0xFF33691E),
          Color(0xFF1B5E20),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, lawnPaint);

    final rnd = Random(42);
    for (int i = 0; i < 28; i++) {
      final cx = rnd.nextDouble() * size.width;
      final cy = rnd.nextDouble() * size.height;
      final r = 24.0 + rnd.nextDouble() * 48.0;
      final patchPaint = Paint()
        ..color = (i % 2 == 0
                ? const Color(0xFF7CB342).withValues(alpha: 0.16)
                : const Color(0xFF144217).withValues(alpha: 0.22))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      canvas.drawCircle(Offset(cx, cy), r, patchPaint);
    }

    final bladeDark = Paint()
      ..color = const Color(0xFF1B4D1E)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final bladeLight = Paint()
      ..color = const Color(0xFF8BC34A).withValues(alpha: 0.75)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 95; i++) {
      final gx = 16.0 + rnd.nextDouble() * (size.width - 32.0);
      final gy = 16.0 + rnd.nextDouble() * (size.height - 32.0);
      if (gx > size.width * 0.22 &&
          gx < size.width * 0.78 &&
          gy > size.height * 0.22 &&
          gy < size.height * 0.80) {
        continue;
      }

      final paint = (i % 3 == 0) ? bladeLight : bladeDark;
      final path = Path()
        ..moveTo(gx, gy)
        ..quadraticBezierTo(gx - 4, gy - 7, gx - 6, gy - 11)
        ..moveTo(gx, gy)
        ..quadraticBezierTo(gx + 1, gy - 8, gx + 1, gy - 13)
        ..moveTo(gx, gy)
        ..quadraticBezierTo(gx + 4, gy - 7, gx + 6, gy - 10);
      canvas.drawPath(path, paint);
    }

    final stoneFill = Paint()..color = const Color(0xFF78909C);
    final stoneStroke = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (int i = 0; i < 14; i++) {
      final sx = 24.0 + rnd.nextDouble() * (size.width - 48.0);
      final sy = 24.0 + rnd.nextDouble() * (size.height - 48.0);
      if (sx > size.width * 0.20 &&
          sx < size.width * 0.80 &&
          sy > size.height * 0.20 &&
          sy < size.height * 0.82) {
        continue;
      }
      final stoneRect = Rect.fromCenter(center: Offset(sx, sy), width: 13, height: 9);
      canvas.drawOval(stoneRect, stoneFill);
      canvas.drawOval(stoneRect, stoneStroke);
    }

    final flowerColors = [
      const Color(0xFFFFF176),
      const Color(0xFFFFFFFF),
      const Color(0xFFFF8A65),
    ];
    for (int i = 0; i < 22; i++) {
      final fx = 20.0 + rnd.nextDouble() * (size.width - 40.0);
      final fy = 20.0 + rnd.nextDouble() * (size.height - 40.0);
      if (fx > size.width * 0.21 &&
          fx < size.width * 0.79 &&
          fy > size.height * 0.21 &&
          fy < size.height * 0.81) {
        continue;
      }
      final petalColor = flowerColors[i % flowerColors.length];
      canvas.drawCircle(Offset(fx, fy), 3.4, Paint()..color = petalColor);
      canvas.drawCircle(Offset(fx, fy), 1.5, Paint()..color = const Color(0xFFFF8F00));
    }

    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.95,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.35),
        ],
        stops: const [0.65, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlantArtworkPainter extends CustomPainter {
  final String plantId;
  final bool isSprout;
  _PlantArtworkPainter({required this.plantId, this.isSprout = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Стадия маленького ростка (когда прошла половина таймера роста)
    if (isSprout) {
      final sproutStem = Paint()
        ..color = const Color(0xFF66BB6A)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * 0.5, h * 0.88), Offset(w * 0.5, h * 0.48), sproutStem);

      final leafLeft = Path()
        ..moveTo(w * 0.5, h * 0.54)
        ..quadraticBezierTo(w * 0.24, h * 0.36, w * 0.22, h * 0.56)
        ..quadraticBezierTo(w * 0.36, h * 0.64, w * 0.5, h * 0.54)
        ..close();
      final leafRight = Path()
        ..moveTo(w * 0.5, h * 0.50)
        ..quadraticBezierTo(w * 0.76, h * 0.32, w * 0.78, h * 0.52)
        ..quadraticBezierTo(w * 0.64, h * 0.60, w * 0.5, h * 0.50)
        ..close();

      final leafFill = Paint()..color = const Color(0xFF43A047);
      canvas.drawPath(leafLeft, leafFill);
      canvas.drawPath(leafLeft, stroke..strokeWidth = 1.2);
      canvas.drawPath(leafRight, leafFill);
      canvas.drawPath(leafRight, stroke..strokeWidth = 1.2);
      return;
    }

    switch (plantId) {
      case 'borshchevik':
        final stem = Paint()
          ..color = const Color(0xFF43A047)
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.5, h * 0.90), Offset(w * 0.5, h * 0.32), stem);
        canvas.drawLine(Offset(w * 0.5, h * 0.55), Offset(w * 0.25, h * 0.40), stem..strokeWidth = 2.6);
        canvas.drawLine(Offset(w * 0.5, h * 0.50), Offset(w * 0.75, h * 0.38), stem);
        final leafPaint = Paint()..color = const Color(0xFF2E7D32);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.34, h * 0.72), width: 16, height: 8), leafPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.66, h * 0.68), width: 16, height: 8), leafPaint);
        final whiteFlower = Paint()..color = Colors.white;
        for (final pos in [Offset(w * 0.50, h * 0.24), Offset(w * 0.24, h * 0.36), Offset(w * 0.76, h * 0.34)]) {
          canvas.drawCircle(pos, 7.5, whiteFlower);
          canvas.drawCircle(pos, 7.5, stroke..strokeWidth = 1.1);
        }
        break;
      case 'mukhomor':
        final stalk = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.40, h * 0.48, w * 0.20, h * 0.42), const Radius.circular(5));
        canvas.drawRRect(stalk, Paint()..color = const Color(0xFFECEFF1));
        canvas.drawRRect(stalk, stroke);
        final cap = Path()
          ..moveTo(w * 0.14, h * 0.52)
          ..cubicTo(w * 0.14, h * 0.16, w * 0.86, h * 0.16, w * 0.86, h * 0.52)
          ..close();
        canvas.drawPath(cap, Paint()..color = const Color(0xFF6D4C41));
        canvas.drawPath(cap, stroke);
        final spotPaint = Paint()..color = const Color(0xFFFFF8E1);
        canvas.drawCircle(Offset(w * 0.34, h * 0.38), 2.8, spotPaint);
        canvas.drawCircle(Offset(w * 0.52, h * 0.30), 3.2, spotPaint);
        canvas.drawCircle(Offset(w * 0.68, h * 0.40), 2.6, spotPaint);
        break;
      case 'chili':
        final pepper = Path()
          ..moveTo(w * 0.38, h * 0.26)
          ..cubicTo(w * 0.68, h * 0.24, w * 0.78, h * 0.58, w * 0.32, h * 0.88)
          ..cubicTo(w * 0.46, h * 0.66, w * 0.48, h * 0.44, w * 0.38, h * 0.26)
          ..close();
        canvas.drawPath(pepper, Paint()..color = const Color(0xFFE53935));
        canvas.drawPath(pepper, stroke);
        final stemTop = Path()
          ..moveTo(w * 0.36, h * 0.28)
          ..lineTo(w * 0.28, h * 0.14)
          ..lineTo(w * 0.46, h * 0.24)
          ..close();
        canvas.drawPath(stemTop, Paint()..color = const Color(0xFF43A047));
        canvas.drawPath(stemTop, stroke);
        break;
      case 'luk':
        final gasGlow = Paint()
          ..color = const Color(0xFFB59410).withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
        canvas.drawCircle(Offset(w * 0.5, h * 0.62), 20, gasGlow);
        final shoot = Paint()
          ..color = const Color(0xFF66BB6A)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.46, h * 0.48), Offset(w * 0.34, h * 0.14), shoot);
        canvas.drawLine(Offset(w * 0.50, h * 0.48), Offset(w * 0.50, h * 0.10), shoot);
        canvas.drawLine(Offset(w * 0.54, h * 0.48), Offset(w * 0.66, h * 0.16), shoot);
        final bulb = Rect.fromCenter(center: Offset(w * 0.5, h * 0.66), width: 26, height: 24);
        canvas.drawOval(bulb, Paint()..color = const Color(0xFFD4A017));
        canvas.drawOval(bulb, stroke);
        break;
      case 'blevanda':
        final orangeHole = Rect.fromCenter(center: Offset(w * 0.5, h * 0.84), width: 34, height: 12);
        canvas.drawOval(orangeHole, Paint()..color = const Color(0xFFFF6D00));
        canvas.drawOval(orangeHole, stroke..strokeWidth = 1.2);
        final stalkPaint = Paint()
          ..color = const Color(0xFF43A047)
          ..strokeWidth = 2.0;
        final purpleBud = Paint()..color = const Color(0xFFAB47BC);
        for (final dx in [-9.0, 0.0, 9.0]) {
          final bx = w * 0.5 + dx;
          canvas.drawLine(Offset(w * 0.5, h * 0.82), Offset(bx, h * 0.24), stalkPaint);
          for (int k = 0; k < 4; k++) {
            canvas.drawCircle(Offset(bx, h * 0.22 + k * 6.5), 3.3, purpleBud);
          }
        }
        break;
      case 'cactus':
        final blueCactus = Paint()..color = const Color(0xFF1E88E5);
        final mainTrunk = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.40, h * 0.16, w * 0.20, h * 0.74), const Radius.circular(9));
        final leftArm = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.20, h * 0.36, w * 0.22, w * 0.26), const Radius.circular(6));
        final rightArm = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.58, h * 0.28, w * 0.22, w * 0.26), const Radius.circular(6));
        canvas.drawRRect(leftArm, blueCactus);
        canvas.drawRRect(leftArm, stroke);
        canvas.drawRRect(rightArm, blueCactus);
        canvas.drawRRect(rightArm, stroke);
        canvas.drawRRect(mainTrunk, blueCactus);
        canvas.drawRRect(mainTrunk, stroke);
        break;
      case 'zaedub':
        final trunk = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.42, h * 0.54, w * 0.16, h * 0.36), const Radius.circular(3));
        canvas.drawRRect(trunk, Paint()..color = const Color(0xFF5D4037));
        canvas.drawRRect(trunk, stroke);
        final redLeaves = Paint()..color = const Color(0xFFC62828);
        canvas.drawCircle(Offset(w * 0.34, h * 0.44), 12, redLeaves);
        canvas.drawCircle(Offset(w * 0.66, h * 0.44), 12, redLeaves);
        canvas.drawCircle(Offset(w * 0.50, h * 0.30), 14, redLeaves);
        canvas.drawCircle(Offset(w * 0.50, h * 0.30), 14, stroke..strokeWidth = 1.2);
        break;
      case 'kartofel':
        final potatoPath = Path()
          ..moveTo(w * 0.34, h * 0.20)
          ..cubicTo(w * 0.68, h * 0.14, w * 0.78, h * 0.46, w * 0.66, h * 0.82)
          ..cubicTo(w * 0.44, h * 0.92, w * 0.20, h * 0.74, w * 0.26, h * 0.40)
          ..cubicTo(w * 0.28, h * 0.28, w * 0.30, h * 0.22, w * 0.34, h * 0.20)
          ..close();
        canvas.drawPath(potatoPath, Paint()..color = const Color(0xFF29B6F6));
        canvas.drawPath(potatoPath, stroke);
        canvas.drawLine(
          Offset(w * 0.26, h * 0.52),
          Offset(w * 0.72, h * 0.52),
          Paint()
            ..color = const Color(0xFF01579B)
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(Offset(w * 0.42, h * 0.34), 1.5, Paint()..color = const Color(0xFF01579B));
        canvas.drawCircle(Offset(w * 0.56, h * 0.68), 1.5, Paint()..color = const Color(0xFF01579B));
        break;
      case 'liliya':
        final lStem = Paint()
          ..color = const Color(0xFF388E3C)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.5, h * 0.90), Offset(w * 0.5, h * 0.14), lStem);
        final orangeBell = Paint()..color = const Color(0xFFFF6D00);
        final leftBell = Path()
          ..moveTo(w * 0.48, h * 0.34)
          ..lineTo(w * 0.22, h * 0.54)
          ..lineTo(w * 0.38, h * 0.58)
          ..close();
        final rightBell = Path()
          ..moveTo(w * 0.52, h * 0.34)
          ..lineTo(w * 0.78, h * 0.54)
          ..lineTo(w * 0.62, h * 0.58)
          ..close();
        final centerBell = Path()
          ..moveTo(w * 0.50, h * 0.36)
          ..lineTo(w * 0.41, h * 0.62)
          ..lineTo(w * 0.59, h * 0.62)
          ..close();
        canvas.drawPath(leftBell, orangeBell);
        canvas.drawPath(leftBell, stroke..strokeWidth = 1.1);
        canvas.drawPath(rightBell, orangeBell);
        canvas.drawPath(rightBell, stroke);
        canvas.drawPath(centerBell, orangeBell);
        canvas.drawPath(centerBell, stroke);
        final crownLeaf = Paint()
          ..color = const Color(0xFF66BB6A)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.5, h * 0.24), Offset(w * 0.28, h * 0.12), crownLeaf);
        canvas.drawLine(Offset(w * 0.5, h * 0.22), Offset(w * 0.50, h * 0.08), crownLeaf);
        canvas.drawLine(Offset(w * 0.5, h * 0.24), Offset(w * 0.72, h * 0.12), crownLeaf);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PlantArtworkPainter oldDelegate) =>
      oldDelegate.plantId != plantId || oldDelegate.isSprout != isSprout;
}

class _ThroneSpeechBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width - 12, size.height),
      const Radius.circular(16),
    );

    final path = Path()..addRRect(bodyRect);
    // Хвостик облачка влево-вниз в сторону Дона Моллюска
    path.moveTo(0, size.height * 0.56);
    path.lineTo(-16, size.height * 0.72);
    path.lineTo(0, size.height * 0.72);

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
