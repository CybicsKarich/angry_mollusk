import 'dart:math';
import 'package:webview_flutter/webview_flutter.dart';
import 'game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'audio_manager.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sheriff_comic_screen.dart';
import 'svinomatkin_comic_screen.dart';
import 'level6_comic_screen.dart';
import 'level6_bad_route_screen.dart';
import 'splash_screen.dart';
import 'controls_editor_screen.dart';
import 'app_strings.dart';
import 'mollusk_garden_screen.dart';
import 'dart:convert';
import 'server_service.dart';
import 'notification_service.dart';
import 'legal_docs.dart';

void main() async {
  // Гарантируем инициализацию внутренних сервисов Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Фиксируем экран только в горизонтальном режиме (альбомная ориентация)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // 2. Включаем режим ImmersiveStick. Он прячет панели навигации и уведомлений.
  // Они откроются, только если пользователь проведет пальцем от края экрана, и закроются сами.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await AppStrings.init();
  await NotificationService.init();
  runApp(const MyApp());
}

final RouteObserver<ModalRoute<void>> appRouteObserver = RouteObserver<ModalRoute<void>>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ANGRY MOLLUSK',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [appRouteObserver],
      theme: ThemeData(
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}

// ЗАМЕНИТЬ СТРОГО ТОЧЕЧНО В LIB/MAIN.DART (Район строки 42):
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  // ТОЧЕЧНО ОТРЕДАКТИРОВАТЬ ВНУТРИ КЛАССА MainMenuScreen В LIB/MAIN.DART:
  static const Duration promoCooldown = Duration(hours: 3); // 3 часа на промокоды
  static const Duration dailyCaseCooldown = Duration(hours: 10); // ИСПРАВЛЕНО: строго 10 часов КД на DAILY кейс!

  // 1. Проверка доступности ввода промокода (3 часа)
  static Future<bool> canActivatePromo() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTimeStr = prefs.getString('ivandrop_last_promo_time');
    if (lastTimeStr == null) return true;
    
    final lastTime = DateTime.parse(lastTimeStr);
    final now = DateTime.now();

    // Защита: если текущее время меньше сохраненного, значит часы перевели назад
    if (now.isBefore(lastTime)) {
      print("Обнаружен перевод времени назад! Блокировка.");
      return false;
    }

    return now.difference(lastTime) >= promoCooldown;
  }

  // 2. Расчет времени для тикающего таймера с валидацией аномалий
  static Future<Duration> getRemainingPromoTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTimeStr = prefs.getString('ivandrop_last_promo_time');
    if (lastTimeStr == null) return Duration.zero;
    
    final lastTime = DateTime.parse(lastTimeStr);
    final now = DateTime.now();
    
    if (now.isBefore(lastTime)) return promoCooldown; // Наказываем максимальным КД

    final timePassed = now.difference(lastTime);
    final remaining = promoCooldown - timePassed;
    return remaining.isNegative ? Duration.zero : remaining;
  }
  // 3. Фиксация времени успешной активации промокода на диск телефона
  static Future<void> savePromoActivationTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ivandrop_last_promo_time', DateTime.now().toIso8601String());
  }

  // 4. Проверка кулдауна для бесплатного кейса DAILY (ЗАМЕНЕНА С ЗАЩИТОЙ)
  static Future<Duration> getRemainingDailyCaseTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTimeStr = prefs.getString('ivandrop_last_daily_case_time');
    if (lastTimeStr == null) return Duration.zero;
    
    final lastTime = DateTime.parse(lastTimeStr);
    final now = DateTime.now();

    if (now.isBefore(lastTime)) return dailyCaseCooldown; 

    final timePassed = now.difference(lastTime);
    final remaining = dailyCaseCooldown - timePassed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  // 5. Фиксация времени открытия бесплатного кейса DAILY
  static Future<void> saveDailyCaseOpenTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ivandrop_last_daily_case_time', DateTime.now().toIso8601String());
  }

     static const Duration pass5CaseCooldown = Duration(hours: 24);

  static Future<Duration> getRemainingPass5CaseTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTimeStr = prefs.getString('ivandrop_last_pass5_case_time');
    if (lastTimeStr == null) return Duration.zero;
    
    final lastTime = DateTime.parse(lastTimeStr);
    final now = DateTime.now();

    if (now.isBefore(lastTime)) return pass5CaseCooldown; 

    final timePassed = now.difference(lastTime);
    final remaining = pass5CaseCooldown - timePassed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static Future<void> savePass5CaseOpenTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ivandrop_last_pass5_case_time', DateTime.now().toIso8601String());
  }

  static const Duration pass15CaseCooldown = Duration(hours: 24);

  static Future<Duration> getRemainingPass15CaseTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTimeStr = prefs.getString('ivandrop_last_pass15_case_time');
    if (lastTimeStr == null) return Duration.zero;
    
    final lastTime = DateTime.parse(lastTimeStr);
    final now = DateTime.now();

    if (now.isBefore(lastTime)) return pass15CaseCooldown; 

    final timePassed = now.difference(lastTime);
    final remaining = pass15CaseCooldown - timePassed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static Future<void> savePass15CaseOpenTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ivandrop_last_pass15_case_time', DateTime.now().toIso8601String());
  }
  // =========================================================================
  // 🔥 ЭТАЛОННЫЙ ЧЕСТНЫЙ ВАЛИДАТОР ИДЕАЛЬНОЙ КОНЦОВКИ ДЛЯ РЕЛИЗА
  // =========================================================================
  static Future<bool> checkTrueEndingConditions() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Считываем статус медалей, которые физически пишутся на диск
    final bool a1 = prefs.getBool('achievement_first_blood') ?? false; // Первая кровь
    final bool a2 = prefs.getBool('achievement_sniper') ?? false;      // Снайпер
    final bool a4 = prefs.getBool('achievement_secret_chest') ?? false; // Секретный сундук краба
    final bool a5 = prefs.getBool('achievement_new_experience') ?? false; // Игра IvanDrop в Дополнительно
    
    // 2. Честно и математически считаем звёзды за ВСЕ 5 уровней, как на экране медалей!
    int s1 = prefs.getInt('level_1_stars') ?? 0;
    int s2 = prefs.getInt('level_2_stars') ?? 0;
    int s3 = prefs.getInt('level_3_stars') ?? 0;
    int s4 = prefs.getInt('level_4_stars') ?? 0;
    int s5 = prefs.getInt('level_5_stars') ?? 0; // Включая финальную цитадель!
    
    // Медаль Триумфа активна, только если абсолютно все 5 уровней пройдены на 3 звезды
    bool isTriumphActive = (s1 == 3 && s2 == 3 && s3 == 3 && s4 == 3 && s5 == 3);
    bool otherAchievementsUnlocked = (a1 && a2 && a4 && a5);
    
    print("📊 [LOG] Валидация финала: Медали=(1:$a1, 2:$a2, 4:$a4, 5:$a5), Звёзды=(1:$s1, 2:$s2, 3:$s3, 4:$s4, 5:$s5) -> Триумф:$isTriumphActive");
    
    return otherAchievementsUnlocked && isTriumphActive;
  }



  
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}


class _MainMenuScreenState extends State<MainMenuScreen> with WidgetsBindingObserver {
  // Оставляем плеер nullable, чтобы избежать заиканий при камбэке
  AudioPlayer? _audioPlayer; 
  double _currentVolume = 0.5; // Громкость по умолчанию 50%
    int _tutorialStep = 0; // 0 = нет, 1 = шаг у Настроек, 2 = шаг у Уровней
    bool _isCheckingServer = true;
    bool _needsLegalConsent = false;
    bool _acceptedPrivacy = false;
    bool _acceptedTerms = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AudioManager.stopAllLevelSounds();
    _handleServerPopups();
    AudioManager.init().then((_) {
      if (mounted) {
        setState(() {
          _currentVolume = AudioManager.masterVolume;
        });
      }
      AudioManager.setMasterVolume(_currentVolume);
      AudioManager.playBackgroundMusic();
    });

        SharedPreferences.getInstance().then((prefs) {
      final bool isLegalAccepted = prefs.getBool('karrick_legal_accepted_v1') ?? false;
      final bool isDone = prefs.getBool('angry_mollusk_tutorial_done') ?? false;
      if (!mounted) return;
      if (!isLegalAccepted) {
        setState(() => _needsLegalConsent = true);
      } else if (!isDone) {
        setState(() => _tutorialStep = 1);
      }
    });
  }

    Future<void> _handleServerPopups() async {
    await ServerService.fetchServerConfig();
    if (!mounted) return;
    setState(() {
      _isCheckingServer = false;
    });


    // Если игрок забанен или идут техработы — всплывающие окна не показываем
    if (ServerService.isCurrentPlayerBanned || ServerService.currentConfig.maintenance) {
      return;
    }

    // 1. Проверяем личный подарок по 8-значному ID игрока
    final gift = await ServerService.claimPendingGiftIfAny();
    if (gift != null && mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Dialog(
          backgroundColor: const Color(0xFF141821),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFFFD54F), width: 3),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFFD54F), size: 46),
                const SizedBox(height: 8),
                const Text(
                  '🎁 ВАМ ПОДАРОК!',
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  gift.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.35),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Text(
                    '+${gift.amount.toStringAsFixed(0)}\$ зачислено в IvanDrop!',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8F00),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'ЗАБРАТЬ',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Проверяем общее объявление для всех игроков
    final announcement = await ServerService.checkPendingAnnouncement();
    if (announcement != null && mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: const Color(0xFF141821),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF29B6F6), width: 3),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.campaign_rounded, color: Color(0xFF4FC3F7), size: 42),
                const SizedBox(height: 8),
                const Text(
                  '📢 СООБЩЕНИЕ ОТ РАЗРАБОТЧИКА',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF4FC3F7),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  announcement,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'ПОНЯТНО',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Future<void> _finishTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('angry_mollusk_tutorial_done', true);
    if (mounted) {
      setState(() => _tutorialStep = 0);
    }
  }




    @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Отключаем слежку за телефоном
    super.dispose();
  }


  

    @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      AudioManager.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      AudioManager.resumeAll();
      _handleServerPopups();
    }
  }

    void _openSettings() async {
    final updatedVolume = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          initialVolume: AudioManager.masterVolume,
          audioPlayer: AudioManager.menuPlayer,
        ),
      ),
    );
    if (updatedVolume != null) {
      setState(() {
        _currentVolume = updatedVolume;
      });
      await AudioManager.setMasterVolume(_currentVolume);
    } else {
      setState(() {}); // Перерисовываем меню на случай смены языка
    }
  }

      @override
  Widget build(BuildContext context) {
    final bool isTutActive = (_tutorialStep == 1 || _tutorialStep == 2);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0288D1),
              Color(0xFFB3E5FC),
            ],
          ),
        ),
        child: Stack(
          children: [
            // 1. Затемняющий слой на 100% экрана (включая вырез камеры слева)
            if (isTutActive)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.78),
                ),
              ),

            // 2. Основной интерфейс внутри SafeArea
            SafeArea(
              child: Row(
                children: [
                  // ЛЕВАЯ ПОЛОВИНА: либо логотип, либо карточка обучения
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: !isTutActive
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'ANGRY MOLLUSK',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFD32F2F),
                                    letterSpacing: 2,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(3.0, 3.0),
                                        blurRadius: 3.0,
                                        color: Color(0xFF000000),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  AppStrings.get('menu_epigraph'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.6,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(1.5, 1.5),
                                        blurRadius: 4.0,
                                        color: Colors.black87,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF14171F),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.orange, width: 3),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black87, blurRadius: 16, offset: Offset(0, 6)),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _tutorialStep == 1
                                            ? 'ОБУЧЕНИЕ / TUTORIAL'
                                            : AppStrings.get('tut_title'),
                                        style: const TextStyle(
                                          color: Colors.orange,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      if (_tutorialStep == 1) ...[
                                        const Text(
                                          'Приветствуем тебя в игре Angry Mollusk. Игра создана Karrick Studio. Можно перевести игру на английский язык.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35, fontWeight: FontWeight.bold),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 8),
                                          child: Divider(color: Colors.white24, height: 1),
                                        ),
                                        const Text(
                                          'Welcome to Angry Mollusk. Created by Karrick Studio. You can translate the game into English.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35),
                                        ),
                                      ] else ...[
                                        Text(
                                          AppStrings.get('tut_step2_text'),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.35, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (_tutorialStep == 1) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => setState(() => _tutorialStep = 2),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4CAF50),
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: Text(
                                          AppStrings.get('tut_btn_next'),
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      ElevatedButton(
                                        onPressed: _finishTutorial,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: Text(
                                          AppStrings.get('tut_btn_skip'),
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ),

                                    // ПРАВАЯ ПОЛОВИНА: Реальные кнопки меню (ненужные затемняются, нужная светится и кликабельна)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 1. Кнопка УРОВНИ (активна когда _tutorialStep == 0 или 2)
                            _buildTutTargetWrapper(
                              isHighlighted: _tutorialStep == 2,
                              isDimmed: isTutActive && _tutorialStep != 2,
                              child: _buildMenuButton(
                                AppStrings.get('menu_levels'),
                                Icons.play_arrow_rounded,
                                Colors.orange,
                                () async {
                                  if (_tutorialStep != 0 && _tutorialStep != 2) return;
                                  final bool isTutStep2 = (_tutorialStep == 2);
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LevelsScreen(fromTutorial: isTutStep2),
                                    ),
                                  );
                                  if (isTutStep2) {
                                    await _finishTutorial();
                                  }
                                },
                              ),
                            ),

                            // Стрелка вверх прямо к реальной кнопке УРОВНИ на Шаге 2
                            if (_tutorialStep == 2) ...[
                              const SizedBox(height: 4),
                              const Icon(Icons.north_rounded, color: Colors.amber, size: 42),
                              const SizedBox(height: 4),
                            ] else
                              const SizedBox(height: 16),

                            // 2. Кнопка ДОСТИЖЕНИЯ
                            _buildTutTargetWrapper(
                              isHighlighted: false,
                              isDimmed: isTutActive,
                              child: _buildMenuButton(
                                AppStrings.get('menu_achievements'),
                                Icons.emoji_events_rounded,
                                Colors.amber,
                                () {
                                  if (isTutActive) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const AchievementsScreen()),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 16),

                            // 3. Кнопка ДОПОЛНИТЕЛЬНО
                            _buildTutTargetWrapper(
                              isHighlighted: false,
                              isDimmed: isTutActive,
                              child: _buildMenuButton(
                                AppStrings.get('menu_extra'),
                                Icons.extension_rounded,
                                Colors.purple,
                                () {
                                  if (isTutActive) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const AdditionalScreen()),
                                  );
                                },
                              ),
                            ),

                            // Стрелка вниз прямо к реальной кнопке НАСТРОЙКИ на Шаге 1
                            if (_tutorialStep == 1) ...[
                              const SizedBox(height: 4),
                              const Icon(Icons.south_rounded, color: Colors.amber, size: 42),
                              const SizedBox(height: 4),
                            ] else
                              const SizedBox(height: 16),

                            // 4. Кнопка НАСТРОЙКИ (активна когда _tutorialStep == 0 или 1)
                            _buildTutTargetWrapper(
                              isHighlighted: _tutorialStep == 1,
                              isDimmed: isTutActive && _tutorialStep != 1,
                              child: _buildMenuButton(
                                AppStrings.get('menu_settings'),
                                Icons.settings_rounded,
                                Colors.grey,
                                () {
                                  if (_tutorialStep != 0 && _tutorialStep != 1) return;
                                  _openSettings();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (ServerService.isCurrentPlayerBanned || ServerService.currentConfig.maintenance)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.94),
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Container(
                      width: 400,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A0A0D),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.redAccent, width: 3),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ServerService.isCurrentPlayerBanned ? Icons.block_rounded : Icons.build_rounded,
                            color: Colors.redAccent,
                            size: 44,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ServerService.isCurrentPlayerBanned ? 'ВЫ ЗАБЛОКИРОВАНЫ' : 'ТЕХНИЧЕСКИЕ РАБОТЫ',
                            style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ServerService.isCurrentPlayerBanned
                                ? ServerService.currentBanReason
                                : ServerService.currentConfig.maintenanceText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Ваш ID: #${ServerService.playerId}',
                            style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_isCheckingServer)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.amber),
                  ),
                ),
              ),
                        if (_needsLegalConsent)
              Positioned.fill(
                child: Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 480),
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0F14),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.orange, width: 2.5),
                        boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 24)],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'ПРИВЕТСТВУЕМ В ИГРЕ ANGRY MOLLUSK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'WELCOME TO ANGRY MOLLUSK • KARRICK STUDIO',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Галочка 1: Политика конфиденциальности
                            Row(
                              children: [
                                Checkbox(
                                  value: _acceptedPrivacy,
                                  activeColor: const Color(0xFF4CAF50),
                                  side: const BorderSide(color: Colors.white70, width: 2),
                                  onChanged: (val) => setState(() => _acceptedPrivacy = val ?? false),
                                ),
                                Expanded(
                                  child: Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      const Text(
                                        'Я принимаю ',
                                        style: TextStyle(color: Colors.white, fontSize: 12.5),
                                      ),
                                      GestureDetector(
                                        onTap: () => LegalDocs.showPrivacyPolicy(context),
                                        child: const Text(
                                          'Политику конфиденциальности',
                                          style: TextStyle(
                                            color: Color(0xFF4FC3F7),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w900,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            // Галочка 2: Пользовательское соглашение
                            Row(
                              children: [
                                Checkbox(
                                  value: _acceptedTerms,
                                  activeColor: const Color(0xFF4CAF50),
                                  side: const BorderSide(color: Colors.white70, width: 2),
                                  onChanged: (val) => setState(() => _acceptedTerms = val ?? false),
                                ),
                                Expanded(
                                  child: Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      const Text(
                                        'Я принимаю ',
                                        style: TextStyle(color: Colors.white, fontSize: 12.5),
                                      ),
                                      GestureDetector(
                                        onTap: () => LegalDocs.showTermsOfUse(context),
                                        child: const Text(
                                          'Пользовательское соглашение',
                                          style: TextStyle(
                                            color: Color(0xFF4FC3F7),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w900,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),
                            SizedBox(
                              width: 240,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: (_acceptedPrivacy && _acceptedTerms)
                                    ? () async {
                                        final prefs = await SharedPreferences.getInstance();
                                        await prefs.setBool('karrick_legal_accepted_v1', true);
                                        final bool isTutDone = prefs.getBool('angry_mollusk_tutorial_done') ?? false;
                                        if (!mounted) return;
                                        setState(() {
                                          _needsLegalConsent = false;
                                          if (!isTutDone) {
                                            _tutorialStep = 1;
                                          }
                                        });
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4CAF50),
                                  disabledBackgroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text(
                                  'ПРОДОЛЖИТЬ',
                                  style: TextStyle(
                                    color: (_acceptedPrivacy && _acceptedTerms) ? Colors.white : Colors.white38,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: 1.2,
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
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutTargetWrapper({
    required bool isHighlighted,
    required bool isDimmed,
    required Widget child,
  }) {
    if (isHighlighted) {
      return Container(
        constraints: const BoxConstraints(maxWidth: 286),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.amber, width: 3),
          boxShadow: const [BoxShadow(color: Colors.amber, blurRadius: 16)],
        ),
        child: child,
      );
    }
    if (isDimmed) {
      return IgnorePointer(
        child: Opacity(
          opacity: 0.25,
          child: child,
        ),
      );
    }
    return child;
  }




  Widget _buildMenuButton(String text, IconData icon, Color color, VoidCallback onTap) { // <-- Добавили в конец
  return Container(
    width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 280),
      height: 52, // Чуть уменьшили высоту для лучшей посадки в горизонтальном режиме
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 24, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final double initialVolume;
  final AudioPlayer audioPlayer;

  const SettingsScreen({
    super.key,
    required this.initialVolume,
    required this.audioPlayer,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _volume;
  bool _isKeyboardMode = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _volume = widget.initialVolume;
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() {
          _isKeyboardMode = prefs.getBool('ctrl_keyboard_mode') ?? false;
          _notificationsEnabled = prefs.getBool('karrick_notifications_enabled') ?? true;
        });
      }
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0288D1), Color(0xFFB3E5FC)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                constraints: const BoxConstraints(maxWidth: 420),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.get('settings_volume'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                    Slider(
                      value: _volume,
                      min: 0.0,
                      max: 1.0,
                      activeColor: Colors.orange,
                      onChanged: (newValue) {
                        setState(() => _volume = newValue);
                        AudioManager.setMasterVolume(_volume);
                      },
                    ),
                    Text('${(_volume * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                    
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.get('settings_language'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 8),

                    // ПЕРЕКЛЮЧАТЕЛЬ ЯЗЫКА С ФЛАГАМИ РФ И UK
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLanguageOption(
                          langCode: 'ru',
                          label: 'РУССКИЙ',
                          flagWidget: CustomPaint(size: const Size(48, 30), painter: _RussiaFlagPainter()),
                        ),
                        const SizedBox(width: 24),
                        _buildLanguageOption(
                          langCode: 'en',
                          label: 'ENGLISH',
                          flagWidget: CustomPaint(size: const Size(48, 30), painter: _UkFlagPainter()),
                        ),
                      ],
                    ),

                     const SizedBox(height: 12),
                    Text(
                      AppStrings.get('settings_input_mode'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: Text(AppStrings.get('input_touch'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          selected: !_isKeyboardMode,
                          selectedColor: Colors.orange,
                          onSelected: (_) async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('ctrl_keyboard_mode', false);
                            setState(() => _isKeyboardMode = false);
                          },
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: Text(AppStrings.get('input_keyboard'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          selected: _isKeyboardMode,
                          selectedColor: Colors.orange,
                          onSelected: (_) async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('ctrl_keyboard_mode', true);
                            setState(() => _isKeyboardMode = true);
                          },
                        ),
                      ],
                    ),

                    if (!_isKeyboardMode) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ControlsEditorScreen()),
                            );
                          },
                          icon: const Icon(Icons.gamepad_rounded, color: Colors.white),
                          label: Text(AppStrings.get('settings_controls'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0288D1),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                                         const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.currentLang == 'en'
                              ? 'Notifications: ${_notificationsEnabled ? "ON" : "OFF"}'
                              : 'Уведомления: ${_notificationsEnabled ? "ВКЛ" : "ВЫКЛ"}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                        const SizedBox(width: 8),
                        Switch(
                          value: _notificationsEnabled,
                          activeColor: Colors.orange,
                          onChanged: (val) async {
                            await NotificationService.setEnabled(val);
                            setState(() => _notificationsEnabled = val);
                          },
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        AppStrings.currentLang == 'en'
                            ? 'Make sure notifications are also allowed in your phone settings'
                            : 'Проверьте, включены ли уведомления в настройках телефона',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10.5, color: Colors.black54, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: ServerService.playerId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('ID #${ServerService.playerId} скопирован!'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Text(
                        'ID игрока: #${ServerService.playerId} • ${ServerService.isConnected ? "🟢" : "🔴"}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(const ClipboardData(text: 'karrickstudio@gmail.com'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppStrings.currentLang == 'en'
                                  ? 'Email karrickstudio@gmail.com copied!'
                                  : 'Почта karrickstudio@gmail.com скопирована!',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Text(
                        AppStrings.currentLang == 'en'
                            ? 'Support: karrickstudio@gmail.com'
                            : 'Связь: karrickstudio@gmail.com',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0277BD),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      children: [
                        GestureDetector(
                          onTap: () => LegalDocs.showPrivacyPolicy(context),
                          child: Text(
                            AppStrings.currentLang == 'en'
                                ? 'Privacy Policy'
                                : 'Политика конфиденциальности',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.blueGrey,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => LegalDocs.showTermsOfUse(context),
                          child: Text(
                            AppStrings.currentLang == 'en'
                                ? 'Terms of Use'
                                : 'Пользовательское соглашение',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.blueGrey,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, _volume),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                      child: Text(AppStrings.get('btn_back'), style: const TextStyle(color: Colors.white)),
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

  Widget _buildLanguageOption({
    required String langCode,
    required String label,
    required Widget flagWidget,
  }) {
    final bool isSelected = AppStrings.currentLang == langCode;
    return GestureDetector(
      onTap: () async {
        await AppStrings.setLanguage(langCode);
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.withValues(alpha: 0.15) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade400,
            width: isSelected ? 2.5 : 1.2,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.black26, width: 0.8)),
                child: flagWidget,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: isSelected ? const Color(0xFFE65100) : Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RussiaFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height / 3;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, h), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(0, h, size.width, h), Paint()..color = const Color(0xFF0039A6));
    canvas.drawRect(Rect.fromLTWH(0, h * 2, size.width, h), Paint()..color = const Color(0xFFD52B1E));
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UkFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    // Синий фон
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = const Color(0xFF012169));
    // Белые диагонали
    final whiteDiag = Paint()..color = Colors.white..strokeWidth = 7.0;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), whiteDiag);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), whiteDiag);
    // Красные диагонали
    final redDiag = Paint()..color = const Color(0xFFC8102E)..strokeWidth = 3.0;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), redDiag);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), redDiag);
    // Белый прямой крест
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 4.5, 0, 9, size.height), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(0, size.height / 2 - 4.5, size.width, 9), Paint()..color = Colors.white);
    // Красный прямой крест
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 2.5, 0, 5, size.height), Paint()..color = const Color(0xFFC8102E));
    canvas.drawRect(Rect.fromLTWH(0, size.height / 2 - 2.5, size.width, 5), Paint()..color = const Color(0xFFC8102E));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// =========================================================================
// ПОЛНОСТЬЮ ОБНОВЛЕННЫЙ ЭКРАН УРОВНЕЙ 1-5 С КНОПКАМИ-СТРЕЛКАМИ И ЗВЕЗДАМИ
// =========================================================================
class LevelsScreen extends StatefulWidget {
  final bool fromTutorial;
  const LevelsScreen({super.key, this.fromTutorial = false});

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}


class _LevelsScreenState extends State<LevelsScreen> with RouteAware {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late Future<List<int>> _starsFuture;
  bool _showStep3Overlay = false;

  @override
  void initState() {
    super.initState();
    _loadStars();
    _showStep3Overlay = widget.fromTutorial;
  }

    @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    // Вызывается АВТОМАТИЧЕСКИ при возврате с любого уровня или комикса!
    if (mounted) {
      setState(() {
        _loadStars();
      });
    }
  }

  void _loadStars() {
    _starsFuture = SharedPreferences.getInstance().then((prefs) => [
      prefs.getInt('level_1_stars') ?? 0,
      prefs.getInt('level_2_stars') ?? 0,
      prefs.getInt('level_3_stars') ?? 0,
      prefs.getInt('level_4_stars') ?? 0,
      prefs.getInt('level_5_stars') ?? 0, 
    ]);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

    void _showLevelHelpDialog(String levelNumber) {
    final String titleKey = 'lvl${levelNumber}_help_title';
    final String bodyKey = 'lvl${levelNumber}_help_body';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF14171F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Colors.orange, width: 3),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 320),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.help_outline_rounded, color: Colors.orange, size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppStrings.get(titleKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(color: Colors.white24, height: 1),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    AppStrings.get(bodyKey),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  AppStrings.get('lvl_help_close'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Мультяшный задний фон (Небо)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF4FC3F7), Color(0xFFE1F5FE)],
              ),
            ),
          ),

          // 2. Декорации: Облака
          Positioned(
            top: 20,
            left: 50,
            child: Icon(Icons.cloud_rounded, size: 80, color: Colors.white.withOpacity(0.6)),
          ),
          Positioned(
            top: 40,
            right: 80,
            child: Icon(Icons.cloud_rounded, size: 100, color: Colors.white.withOpacity(0.5)),
          ),

          // 3. Декорации: Зеленые холмы
          Positioned(
            bottom: -30,
            left: -50,
            right: -50,
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFF81C784),
                borderRadius: BorderRadius.all(Radius.elliptical(500, 100)),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -20,
            right: -20,
            child: Container(
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFF4CAF50),
                borderRadius: BorderRadius.all(Radius.elliptical(600, 100)),
              ),
            ),
          ),

          // 4. Основной игровой интерфейс
          SafeArea(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  
                  Text(AppStrings.get('levels_title'),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF57C00),
                      letterSpacing: 2,
                      shadows: [Shadow(offset: Offset(2.0, 2.0), blurRadius: 2.0, color: Colors.black26)],
                    ),
                  ),
                  
                  const Spacer(),

                  // ЗАМЕНИТЬ СТАРЫЙ SizedBox с PageView НА ЭТОТ КЛАССИЧЕСКИЙ БЛОК:
SizedBox(
  height: 185, 
  child: FutureBuilder<List<int>>(
     future: _starsFuture,
    builder: (context, snapshot) {
      final stars = snapshot.data ?? const [0, 0, 0, 0, 0];

      
      // Условия хардкорного открытия уровней (минимум 2 звезды за прошлый)
      final bool isLvl2Open = stars[0] >= 2;
      final bool isLvl3Open = stars[1] >= 2;
      final bool isLvl4Open = stars[2] >= 2;
      final bool isLvl5Open = stars[3] >= 2;
      final bool isLvl6Open = stars[4] >= 2;

      return PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentPage = index),
        children: [
          // СТРАНИЦА 1: УРОВНИ 1, 2, 3
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLevelCard('1', true), // 1 уровень открыт всегда
              const SizedBox(width: 24), 
              _buildLevelCard('2', isLvl2Open),
              const SizedBox(width: 24),
              _buildLevelCard('3', isLvl3Open),
            ],
          ),

                    // СТРАНИЦА 2: УРОВНИ 4, 5 И 6 (ИСПРАВЛЕНО: ТЕПЕРЬ СТРОГО ПО ПОРЯДКУ!)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLevelCard('4', isLvl4Open), 
              const SizedBox(width: 20), 
              
              _buildLevelCard('5', isLvl5Open),
              const SizedBox(width: 20),
              
              // ИКОНКА УРОВНЯ 6: Теперь замыкает ряд справа 
              _buildLevelCard('6', isLvl6Open), 
            ],
          ),
        ],
      );
    },
  ),
),


                  const Spacer(),

                  // ИСПРАВЛЕНО: ПАНЕЛЬ НАВИГАЦИИ С КНОПКАМИ ПО УГЛАМ
                  Padding(
                    padding: const EdgeInsets.only(left: 24, right: 24, bottom: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // СТРЕЛКА НАЗАД В ГЛАВНОЕ МЕНЮ (Всегда в левом углу)
                        Container(
                          decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3))]),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_rounded, size: 32, color: Colors.white),
                            style: IconButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.all(10)),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),

                        // ИСПРАВЛЕНО: УМНАЯ СТРЕЛКА ВПЕРЁД С ПРАВОЙ СТОРОНЫ (Скрывается на 2-й странице!)
                        if (_currentPage == 0)
                          Container(
                            decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3))]),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_forward_rounded, size: 32, color: Colors.white),
                              style: IconButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), padding: const EdgeInsets.all(10)),
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          )
                        else
                          const SizedBox(width: 52), // Заглушка, чтобы кнопка назад не прыгала
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
                  // 5. ФИНАЛЬНЫЙ ШАГ ОБУЧЕНИЯ (3-Й ПРЯМОУГОЛЬНИК С КНОПКОЙ «Я ПОНЯЛ»)
          if (_showStep3Overlay)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.78),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 420),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14171F),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.orange, width: 3),
                            boxShadow: const [
                              BoxShadow(color: Colors.black87, blurRadius: 18, offset: Offset(0, 6)),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppStrings.get('tut_title'),
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppStrings.get('tut_step3_text'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('angry_mollusk_tutorial_done', true);
                          if (mounted) {
                            setState(() => _showStep3Overlay = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 8,
                        ),
                        child: Text(
                          AppStrings.get('tut_btn_got_it'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(String levelNumber, bool isActive) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 85,
        height: 85,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFFCC80) : Colors.grey.shade400, 
          borderRadius: BorderRadius.circular(22), 
          border: Border.all(
            color: isActive ? const Color(0xFFE65100) : Colors.grey.shade600, 
            width: 4,
          ), 
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 5)),
          ],
        ),
        child: ElevatedButton(
          onPressed: () async {
            if (!isActive) return; // Жесткая блокировка клика сразу

            if (levelNumber == '1') {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => SheriffComicScreen()));
            } else if (levelNumber == '4') {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const ComicIntroScreen()));
            } else if (levelNumber == '5') {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => SvinomatkinComicScreen()));
            } else if (levelNumber == '6') {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const Level6ComicScreen()));
            } else {
              GameScreen gameScreenInstance = GameScreen();
              int targetLevel = int.tryParse(levelNumber) ?? 1;
              gameScreenInstance.gameInstance.currentLevel = targetLevel;
              gameScreenInstance.gameInstance.worldScrollX = 0.0;

              await Navigator.push(context, MaterialPageRoute(builder: (context) => gameScreenInstance));
            }

            // Мгновенно перечитываем звёзды из SharedPreferences и перерисовываем карточки уровней!
            if (mounted) {
              setState(() {
                _loadStars();
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.zero, 
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: isActive 
              ? Center(
                  child: Text(
                    levelNumber, 
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFFE65100)),
                  ),
                )
              : const Center(
                  child: Icon(Icons.lock_rounded, size: 38, color: Color(0xFF5D4037)),
                ),
        ),
      ),
      const SizedBox(height: 8),
             
      // ИСПРАВЛЕНО: Убираем звёздочки для 6 уровня, оставляя пустой отступ для выравнивания ряда
      if (levelNumber != '6')
        FutureBuilder<int>(
          future: SharedPreferences.getInstance().then((prefs) => prefs.getInt('level_${levelNumber}_stars') ?? 0),
          builder: (context, snapshot) {
            final int savedStars = snapshot.data ?? 0;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_rounded, size: 22, color: savedStars >= 1 ? const Color(0xFFFFD54F) : Colors.grey),
                const SizedBox(width: 2),
                Icon(Icons.star_rounded, size: 26, color: savedStars >= 2 ? const Color(0xFFFFD54F) : Colors.grey), 
                const SizedBox(width: 2),
                Icon(Icons.star_rounded, size: 22, color: savedStars >= 3 ? const Color(0xFFFFD54F) : Colors.grey),
              ],
            );
          },
        )
      else
        const SizedBox(height: 26),
                const SizedBox(height: 6),
      GestureDetector(
        onTap: () => _showLevelHelpDialog(levelNumber),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFF0288D1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: const Center(
            child: Text(
              '?',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
}

class AdditionalScreen extends StatelessWidget {
  const AdditionalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.70,
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9C4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFBC02D), width: 6),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 15, offset: Offset(0, 8))],
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Кнопка запускает локальный HTML-файл из памяти APK!
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9800),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          onPressed: () {
                            SharedPreferences.getInstance().then((prefs) async {
                              await prefs.setBool('achievement_new_experience', true);
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const HtmlGameScreen()),
                            );
                          },
                          icon: const Icon(Icons.html_rounded, color: Colors.white, size: 24),
                          label: Text(AppStrings.get('btn_play_offline'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "IVANDROP",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic, color: Colors.brown),
                        ),
                       const SizedBox(height: 18),
                        FutureBuilder<bool>(
                          future: SharedPreferences.getInstance().then(
                            (prefs) => prefs.getBool('level_6_ending_completed') ?? false,
                          ),
                          builder: (context, snapshot) {
                            final bool isGardenUnlocked = snapshot.data ?? false;
                            return SizedBox(
                              width: 260,
                              height: 54,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isGardenUnlocked
                                      ? const Color(0xFF2E7D32)
                                      : Colors.grey.shade700,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: isGardenUnlocked
                                          ? const Color(0xFFFFD54F)
                                          : Colors.grey.shade500,
                                      width: 2.5,
                                    ),
                                  ),
                                  elevation: isGardenUnlocked ? 6 : 1,
                                ),
                                onPressed: () {
                                  if (!isGardenUnlocked) {
                                    ScaffoldMessenger.of(context).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          '🔒 Пройдите 6-й уровень, чтобы открыть Огород Моллюска!',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                                        ),
                                        backgroundColor: Color(0xFFD32F2F),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                    return;
                                  }
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const MolluskGardenScreen()),
                                  );
                                },
                                icon: Icon(
                                  isGardenUnlocked ? Icons.eco_rounded : Icons.lock_rounded,
                                  color: isGardenUnlocked ? const Color(0xFFFFD54F) : Colors.white70,
                                  size: 26,
                                ),
                                label: Text(
                                  'ОГОРОД МОЛЛЮСКА',
                                  style: TextStyle(
                                    color: isGardenUnlocked ? Colors.white : Colors.white70,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
                child: RawMaterialButton(
                  shape: const CircleBorder(),
                  onPressed: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 26),
                ),
              ),
            ],
          ),
        ),    
       
      ),
    );
  }
}


// 2. НОВЫЙ ЭКРАН-ПЛЕЕР ДЛЯ ВСТРОЕННОЙ HTML ИГРЫ
class HtmlGameScreen extends StatefulWidget {
  const HtmlGameScreen({super.key});

  @override
  State<HtmlGameScreen> createState() => _HtmlGameScreenState();
}

class _HtmlGameScreenState extends State<HtmlGameScreen> {
  late final WebViewController _controller;
  bool _isTopBarVisible = true; // Состояние: показана ли верхняя оранжевая плашка

  @override
  void initState() {
    super.initState();
    AudioManager.isInSubGameOrLevel = true;
    AudioManager.stopMenuMusic();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0A0A0A))
      ..addJavaScriptChannel(
        'FlutterIvanDrop',
        onMessageReceived: (JavaScriptMessage message) async {
            if (message.message == 'try_open_daily') {
            final prefs = await SharedPreferences.getInstance();
            final lastOpen = prefs.getInt('daily_last_open') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            const cooldown = 36000000; // 10 часов
            if (now - lastOpen >= cooldown) {
              _controller.runJavaScript('onDailyCaseResult(true, 0);');
            } else {
              final rem = ((cooldown - (now - lastOpen)) / 1000).ceil();
              _controller.runJavaScript('onDailyCaseResult(false, $rem);');
            }
                    } else if (message.message == 'save_daily_click') {
            final prefs = await SharedPreferences.getInstance();
            final now = await ServerService.getFastMonotonicNowMs();
            await prefs.setInt('daily_last_open', now);
            await NotificationService.scheduleFreeCaseOpened(
              notifId: NotificationService.idDailyCase,
              delay: const Duration(hours: 10),
              caseName: 'DAILY',
            );
          } else if (message.message == 'try_open_pass5') {
            final prefs = await SharedPreferences.getInstance();
            final lastOpen = prefs.getInt('pass5_last_open') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            const cooldown = 86400000; // 24 часа
            if (now - lastOpen >= cooldown) {
              _controller.runJavaScript('onPass5CaseResult(true, 0);');
            } else {
              final rem = ((cooldown - (now - lastOpen)) / 1000).ceil();
              _controller.runJavaScript('onPass5CaseResult(false, $rem);');
            }
          } else if (message.message == 'save_pass5_click') {
            final prefs = await SharedPreferences.getInstance();
            final now = await ServerService.getFastMonotonicNowMs();
            await prefs.setInt('pass5_last_open', now);
            await NotificationService.scheduleFreeCaseOpened(
              notifId: NotificationService.idPass5Case,
              delay: const Duration(hours: 24),
              caseName: 'PASS LVL 5',
            );
          } else if (message.message == 'try_open_pass15') {
            final prefs = await SharedPreferences.getInstance();
            final lastOpen = prefs.getInt('pass15_last_open') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            const cooldown = 86400000; // 24 часа
            if (now - lastOpen >= cooldown) {
              _controller.runJavaScript('onPass15CaseResult(true, 0);');
            } else {
              final rem = ((cooldown - (now - lastOpen)) / 1000).ceil();
              _controller.runJavaScript('onPass15CaseResult(false, $rem);');
            }
          } else if (message.message == 'save_pass15_click') {
            final prefs = await SharedPreferences.getInstance();
            final now = await ServerService.getFastMonotonicNowMs();
            await prefs.setInt('pass15_last_open', now);
            await NotificationService.scheduleFreeCaseOpened(
              notifId: NotificationService.idPass15Case,
              delay: const Duration(hours: 24),
              caseName: 'PASS LVL 15',
            );
          } else if (message.message == 'try_activate_promo') {
            final prefs = await SharedPreferences.getInstance();
            final lastPromo = prefs.getInt('promo_last_activation') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            const cooldown = 10800000; // 3 часа
            if (now - lastPromo >= cooldown) {
              _controller.runJavaScript('onPromoResult(true, 0);');
            } else {
              final rem = ((cooldown - (now - lastPromo)) / 1000).ceil();
              _controller.runJavaScript('onPromoResult(false, $rem);');
            }
          } else if (message.message == 'save_promo_activation') {
            final prefs = await SharedPreferences.getInstance();
            final now = await ServerService.getFastMonotonicNowMs();
            await prefs.setInt('promo_last_activation', now);
          }   else if (message.message == 'request_time_sync') {
       final trueNow = await ServerService.syncMonotonicTime();
       final offsetMs = trueNow - DateTime.now().millisecondsSinceEpoch;
       _controller.runJavaScript('applyMonotonicTimeOffset($offsetMs);');
     }   else if (message.message.startsWith('verify_and_grant_promo:')) {
            final code = message.message.substring('verify_and_grant_promo:'.length);
            final prefs = await SharedPreferences.getInstance();
            final lastPromo = prefs.getInt('promo_last_activation') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            const cooldown = 10800000; // 3 часа
            if (now - lastPromo >= cooldown) {
              await prefs.setInt('promo_last_activation', now);
              _controller.runJavaScript('executeVerifiedPromo(${jsonEncode(code)});');
            } else {
              final rem = ((cooldown - (now - lastPromo)) / 1000).ceil();
              _controller.runJavaScript('onPromoResult(false, $rem);');
            }
          } else if (message.message == 'sync_clicker_state') {
            final prefs = await SharedPreferences.getInstance();
            final resetMs = prefs.getInt('ivandrop_clicker_reset_ms') ?? 0;
            final earned = prefs.getDouble('ivandrop_clicker_earned') ?? 0.0;
            final now = await ServerService.getFastMonotonicNowMs();
            if (now >= resetMs) {
              await prefs.setDouble('ivandrop_clicker_earned', 0.0);
              _controller.runJavaScript('onClickerNativeState(0.0, 0);');
            } else {
              final remSec = ((resetMs - now) / 1000).ceil();
              _controller.runJavaScript('onClickerNativeState($earned, $remSec);');
            }
          } else if (message.message.startsWith('save_clicker_earned:')) {
            final val = double.tryParse(message.message.split(':')[1]) ?? 0.0;
            final prefs = await SharedPreferences.getInstance();
            final now = await ServerService.getFastMonotonicNowMs();
            int resetMs = prefs.getInt('ivandrop_clicker_reset_ms') ?? 0;
            if (now >= resetMs) {
              resetMs = now + 3600000; // 1 час по аппаратному таймеру Android
              await prefs.setInt('ivandrop_clicker_reset_ms', resetMs);
            }
            await prefs.setDouble('ivandrop_clicker_earned', val);
          } else if (message.message.startsWith('set_pass_stage_timer:')) {
            final stageNum = int.tryParse(message.message.split(':')[1]) ?? 2;
            final prefs = await SharedPreferences.getInstance();
            final key = 'ivandrop_pass_stage_${stageNum}_unlock';
            if ((prefs.getInt(key) ?? 0) == 0) {
              final now = await ServerService.getFastMonotonicNowMs();
              await prefs.setInt(key, now + 3600000); // 1 час по аппаратному таймеру
            }
            final unlockMs = prefs.getInt(key) ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            final remSec = unlockMs > now ? ((unlockMs - now) / 1000).ceil() : 0;
            _controller.runJavaScript('onPassStageTimerNative($stageNum, $remSec);');
                    } else if (message.message.startsWith('check_pass_stage_timer:')) {
            final stageNum = int.tryParse(message.message.split(':')[1]) ?? 2;
            final prefs = await SharedPreferences.getInstance();
            final unlockMs = prefs.getInt('ivandrop_pass_stage_${stageNum}_unlock') ?? 0;
            final now = await ServerService.getFastMonotonicNowMs();
            final remSec = (unlockMs == 0 || unlockMs > now)
                ? (unlockMs == 0 ? 3600 : ((unlockMs - now) / 1000).ceil())
                : 0;
            _controller.runJavaScript('onPassStageTimerNative($stageNum, $remSec);');
          } else if (message.message.startsWith('sync_balance:')) {
            final rawVal = message.message.substring('sync_balance:'.length);
            final parsed = double.tryParse(rawVal);
            if (parsed != null && !parsed.isNaN) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setDouble('ivandrop_shared_balance', double.parse(parsed.toStringAsFixed(2)));
            }
          } else if (message.message == 'request_shared_balance') {
            final prefs = await SharedPreferences.getInstance();
            final sharedBal = prefs.getDouble('ivandrop_shared_balance');
            if (sharedBal != null) {
              _controller.runJavaScript('applyExternalBalance($sharedBal);');
            }
          }
        },
      )
        ..setNavigationDelegate(
        NavigationDelegate(
        onPageFinished: (String url) async {
            await Future.delayed(const Duration(milliseconds: 150));
            final prefs = await SharedPreferences.getInstance();
            final sharedBal = prefs.getDouble('ivandrop_shared_balance');
            if (sharedBal != null) {
              _controller.runJavaScript('applyExternalBalance($sharedBal);');
            }
            final serverPromosJson = jsonEncode(ServerService.currentConfig.toPromoJson());
            _controller.runJavaScript('applyServerPromos($serverPromosJson);');
            final pid = await ServerService.getOrCreatePlayerId();
            _controller.runJavaScript('applyPlayerId("$pid");');
            final trueNow = await ServerService.syncMonotonicTime();
            final offsetMs = trueNow - DateTime.now().millisecondsSinceEpoch;
            _controller.runJavaScript('applyMonotonicTimeOffset($offsetMs);');
        },
        ),
      )
      ..loadFlutterAsset('assets/web/index.html');
  }

    @override
  void dispose() {
    AudioManager.isInSubGameOrLevel = false;
    AudioManager.playBackgroundMusic();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Stack(
          children: [
            // Основной WebView на весь экран
            Positioned.fill(
              child: WebViewWidget(controller: _controller),
            ),

            // Выдвижная оранжевая верхняя плашка
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: _isTopBarVisible ? 0 : -56,
              left: 0,
              right: 0,
              height: 44,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8C00),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                       'Игра: IvanDrop',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Кнопка сворачивания плашки вверх
                    InkWell(
                      onTap: () => setState(() => _isTopBarVisible = false),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Мини-кнопка (язычок) сверху слева для возврата плашки, когда она скрыта
            if (!_isTopBarVisible)
              Positioned(
                top: 0,
                left: 12,
                child: GestureDetector(
                  onTap: () => setState(() => _isTopBarVisible = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8C00).withOpacity(0.9),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// КЛАСС КОСМИЧЕСКОГО ЭКРАНА ДОСТИЖЕНИЙ С БЕСКОНЕЧНЫМИ АНИМАЦИЯМИ ВНУТРИ КРУГОВ
// =========================================================================
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  
  bool isFirstBloodUnlocked = false;
  bool isSniperUnlocked = false;
  bool isTriumphUnlocked = false;
  bool isSecretChestUnlocked = false; // 4 ачивка
  bool isNewExperienceUnlocked = false; // 5 ачивка

  // Генерируем случайные смещения для хаотичного полета монеток в ачивке IvanDrop
  final List<Offset> _coinOffsets = List.generate(6, (i) {
    final r = Random(i * 15);
    return Offset(r.nextDouble() * 60 - 30, r.nextDouble() * 60 - 30);
  });

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(); 

    _loadAchievementsStatus();
  }

  Future<void> _loadAchievementsStatus() async {
    final prefs = await SharedPreferences.getInstance();
    
    final firstBlood = prefs.getBool('achievement_first_blood') ?? false;
    final sniper = prefs.getBool('achievement_sniper') ?? false;
    final secretChest = prefs.getBool('achievement_secret_chest') ?? false;
    final newExp = prefs.getBool('achievement_new_experience') ?? false;
    
    int s1 = prefs.getInt('level_1_stars') ?? 0;
    int s2 = prefs.getInt('level_2_stars') ?? 0;
    int s3 = prefs.getInt('level_3_stars') ?? 0;
    int s4 = prefs.getInt('level_4_stars') ?? 0;
    int s5 = prefs.getInt('level_5_stars') ?? 0;
    bool triumph = (s1 == 3 && s2 == 3 && s3 == 3 && s4 == 3 && s5 == 3);


    setState(() {
      isFirstBloodUnlocked = firstBlood;
      isSniperUnlocked = sniper;
      isTriumphUnlocked = triumph;
      isSecretChestUnlocked = secretChest;
      isNewExperienceUnlocked = newExp;
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF0A0E17), 
        child: Stack(
          children: [
            ...List.generate(40, (index) {
              final random = Random(index);
              return Positioned(
                top: random.nextDouble() * MediaQuery.of(context).size.height,
                left: random.nextDouble() * MediaQuery.of(context).size.width,
                child: Container(
                  width: random.nextDouble() * 3 + 1,
                  height: random.nextDouble() * 3 + 1,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(random.nextDouble() * 0.7 + 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),

            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Text(AppStrings.get('ach_title'),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2.0,
                        shadows: [Shadow(color: Colors.blueAccent, blurRadius: 10)],
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // ПЕРВЫЙ РЯД АЧИВОК (1, 2, 3)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAchievementCircle(
                          title: AppStrings.get('ach_1_title'),
                          desc: AppStrings.get('ach_1_desc'),
                          isUnlocked: isFirstBloodUnlocked,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              double scale = 1.0 + (sin(_animController.value * pi * 4) * 0.12);
                              return Container(
                                color: Colors.blue.shade900,
                                child: Center(
                                  child: Transform.scale(
                                    scale: scale,
                                    child: const Icon(Icons.opacity, color: Colors.greenAccent, size: 55),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 35),
                        _buildAchievementCircle(
                          title: AppStrings.get('ach_2_title'),
                          desc: AppStrings.get('ach_2_desc'),
                          isUnlocked: isSniperUnlocked,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              double targetSize = 85.0 - (sin(_animController.value * pi * 2).abs() * 15.0);
                              return Container(
                                color: const Color(0xFF1B5E20), 
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Transform.translate(
                                          offset: const Offset(-12, -14),
                                          child: Transform.rotate(
                                            angle: -0.2,
                                            child: Container(width: 8, height: 12, decoration: const BoxDecoration(color: Color(0xFF0D3211), shape: BoxShape.circle)),
                                          ),
                                        ),
                                        Transform.translate(
                                          offset: const Offset(12, -14),
                                          child: Transform.rotate(
                                            angle: 0.2,
                                            child: Container(width: 8, height: 12, decoration: const BoxDecoration(color: Color(0xFF0D3211), shape: BoxShape.circle)),
                                          ),
                                        ),
                                        Container(width: 36, height: 36, decoration: const BoxDecoration(color: Color(0xFF0D3211), shape: BoxShape.circle)),
                                      ],
                                    ),
                                    SizedBox(
                                      width: targetSize,
                                      height: targetSize,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.redAccent, width: 1.5))),
                                          Container(width: targetSize * 0.6, height: targetSize * 0.6, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.redAccent, width: 1.5))),
                                          Container(width: 2.0, height: targetSize * 1.1, color: Colors.redAccent),
                                          Container(width: targetSize * 1.1, height: 2.0, color: Colors.redAccent),
                                          Container(width: 16, height: 16, color: const Color(0xFF1B5E20)),
                                          Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 35),
                        _buildAchievementCircle(
                          title: AppStrings.get('ach_3_title'),
                          desc: AppStrings.get('ach_3_desc'),
                          isUnlocked: isTriumphUnlocked,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              return Container(
                                color: Colors.purple.shade900,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Text("💪", style: TextStyle(fontSize: 26)),
                                    Transform.rotate(
                                      angle: _animController.value * pi * 2,
                                      child: Stack(
                                        children: List.generate(8, (i) {
                                          double angle = (i * pi / 4);
                                          return Transform.translate(
                                            offset: Offset(cos(angle) * 32, sin(angle) * 32),
                                            child: const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                                          );
                                        }),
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
                    const SizedBox(height: 30),

                    // ВТОРОЙ РЯД АЧИВОК (4, 5)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                                                // 4 КРУГ: КРОВОЖАДНАЯ МЕСТЬ (Эпичный Ardor-стиль, квадратные зубы с кариесом!)
                        _buildAchievementCircle(
                          title: isSecretChestUnlocked ? AppStrings.get('ach_4_title') : "SECRET",
                          desc: isSecretChestUnlocked ? AppStrings.get('ach_4_desc') : "???",
                          isUnlocked: isSecretChestUnlocked,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              double cycle = (_animController.value * 2) % 1.0; 
                              bool isVisible = cycle < 0.55; 
                              
                              // Клешня работает аккуратно снизу и не лезет на зубы
                              double clawY = isVisible ? (45 - (cycle * 25)) : 55; 
                              double clawOpenFactor = isVisible ? (sin(cycle * pi * 4).abs()) : 0.0;

                              return Container(
                                color: const Color(0xFF050101), // Почти чёрный зловещий фон
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    
                                    // А) ЗЛОВЕЩИЙ ОСКАЛ И ГЛАЗА ARDOR GAMING
                                    if (isVisible)
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // 1. Светящиеся демонические глаза Ardor
                                          Transform.translate(
                                            offset: const Offset(-14, -26),
                                            child: Transform.rotate(
                                              angle: 0.3,
                                              child: Container(
                                                width: 14, height: 5,
                                                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.red.shade900, blurRadius: 6, spreadRadius: 3)]),
                                              ),
                                            ),
                                          ),
                                          Transform.translate(
                                            offset: const Offset(14, -26),
                                            child: Transform.rotate(
                                              angle: -0.3,
                                              child: Container(
                                                width: 14, height: 5,
                                                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.red.shade900, blurRadius: 6, spreadRadius: 3)]),
                                              ),
                                            ),
                                          ),
                                          
                                          // 2. ИСПРАВЛЕНО: Сплошная челюсть с квадратными потрескавшимися зубами!
                                          Transform.translate(
                                            offset: const Offset(0, -6),
                                            child: CustomPaint(
                                              size: const Size(60, 20),
                                              painter: ScaryMouthPainter(),
                                            ),
                                          ),
                                        ],
                                      ),

                                    // Б) НАСТОЯЩАЯ МОНОЛИТНАЯ ЗЕЛЁНАЯ КЛЕШНЯ КРАБА
                                    Transform.translate(
                                      offset: Offset(0, clawY),
                                      child: CustomPaint(
                                        size: const Size(40, 50),
                                        painter: CrabClawPainter(openFactor: clawOpenFactor),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),     
                        const SizedBox(width: 35),

                        // 5 КРУГ: НОВЫЙ ОПЫТ (Клик по IvanDrop во вкладке Дополнительно)
                        _buildAchievementCircle(
                          title: AppStrings.get('ach_5_title'),
                          desc: AppStrings.get('ach_5_desc'),
                          isUnlocked: isNewExperienceUnlocked,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              return Container(
                                color: Colors.black, // Строго чёрный фон по твоему ТЗ
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // По центру красными буквами написано название игры
                                    const Text(
                                      "ivandrop",
                                      style: TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    // Вокруг в хаотичном порядке летают маленькие золотые монетки
                                    ...List.generate(_coinOffsets.length, (i) {
                                      double animFactor = sin((_animController.value * pi * 2) + i);
                                      return Transform.translate(
                                        offset: Offset(_coinOffsets[i].dx * animFactor, _coinOffsets[i].dy * animFactor),
                                        child: const Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 10),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                style: IconButton.styleFrom(backgroundColor: Colors.white12),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Конструктор-сборщик круглого элемента ачивки
  Widget _buildAchievementCircle({
    required String title,
    required String desc,
    required bool isUnlocked,
    required Widget child,
  }) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isUnlocked ? const Color(0xFFFFCC80) : Colors.grey.shade700, 
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: isUnlocked ? Colors.orange.withOpacity(0.3) : Colors.transparent, 
                blurRadius: 12,
              ),
            ],
          ),
          child: ClipOval(
            child: isUnlocked 
                ? child 
                : Container(
                    color: Colors.grey.shade800,
                    child: Icon(Icons.lock_rounded, color: Colors.grey.shade500, size: 40),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 15, 
            fontWeight: FontWeight.bold,
            color: isUnlocked ? const Color(0xFFFFCC80) : Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade400, height: 1.2),
        ),
      ],
    );
  }
}

// КЛАСС ДЛЯ ВЕКТОРНОГО РИСОВАНИЯ НАСТОЯЩЕЙ КРАБЬЕЙ КЛЕШНИ С ФОТОГРАФИИ
class CrabClawPainter extends CustomPainter {
  final double openFactor; // отвечает за сжатие/раскрытие щипцов
  CrabClawPainter({required this.openFactor});

  @override
  void paint(Canvas canvas, Size size) {
    // Краски: тёмно-зелёная для базы и ярко-зелёная для верхних щипцов
    final basePaint = Paint()..color = const Color(0xFF1B4314)..style = PaintingStyle.fill;
    final clawPaint = Paint()..color = const Color(0xFF2E6F22)..style = PaintingStyle.fill;
    final borderPaint = Paint()..color = const Color(0xFF0D240A)..style = PaintingStyle.stroke..strokeWidth = 1.2;

    // 1. Рисуем нижнее массивное основание (сустав краба)
    canvas.drawOval(Rect.fromLTWH(size.width * 0.25, size.height * 0.5, size.width * 0.5, size.height * 0.4), basePaint);
    canvas.drawOval(Rect.fromLTWH(size.width * 0.25, size.height * 0.5, size.width * 0.5, size.height * 0.4), borderPaint);

    // 2. Центральное тело клешни (монолитный кокон)
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.15, size.height * 0.3, size.width * 0.7, size.height * 0.35), const Radius.circular(6)),
      clawPaint
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.15, size.height * 0.3, size.width * 0.7, size.height * 0.35), const Radius.circular(6)),
      borderPaint
    );

    // 3. ЛЕВАЯ СТВОРКА ЩИПЦА (Большой загнутый верхний крюк с фотографии)
    canvas.save();
    // Сдвигаем точку вращения в место соединения створок (левый верхний край базы)
    canvas.translate(size.width * 0.25, size.height * 0.35);
    canvas.rotate(-openFactor * 0.35); // вращаем створку для раскрытия клешни
    
    final leftHookPath = Path()
      ..moveTo(0, 0)
      ..cubicTo(-size.width * 0.3, -size.height * 0.2, -size.width * 0.2, -size.height * 0.5, size.width * 0.25, -size.height * 0.5) // закругление крюка
      ..lineTo(size.width * 0.2, -size.height * 0.35)
      ..cubicTo(size.width * 0.05, -size.height * 0.35, -size.width * 0.05, -size.height * 0.15, size.width * 0.1, 0)
      ..close();
    
    canvas.drawPath(leftHookPath, clawPaint);
    canvas.drawPath(leftHookPath, borderPaint);
    canvas.restore();

    // 4. ПРАВАЯ СТВОРКА ЩИПЦА (Нижний зажимающий палец с фотографии)
    canvas.save();
    // Точка вращения правого щипца (правый верхний край базы)
    canvas.translate(size.width * 0.75, size.height * 0.35);
    canvas.rotate(openFactor * 0.35); // вращаем в противоположную сторону
    
    final rightHookPath = Path()
      ..moveTo(0, 0)
      ..cubicTo(size.width * 0.2, -size.height * 0.15, size.width * 0.1, -size.height * 0.4, -size.width * 0.25, -size.height * 0.45)
      ..lineTo(-size.width * 0.15, -size.height * 0.3)
      ..cubicTo(-size.width * 0.05, -size.height * 0.3, size.width * 0.02, -size.height * 0.15, -size.width * 0.1, 0)
      ..close();
    
    canvas.drawPath(rightHookPath, clawPaint);
    canvas.drawPath(rightHookPath, borderPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// КЛАСС ДЛЯ РИСОВАНИЯ УЛЫБКИ, СФОРМИРОВАННОЙ СТРОГО ИЗ САМИХ КРОШЕЧНЫХ ЗУБИКОВ (БЕЗ ЛИНИИ ГУБ)
class ScaryMouthPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Малозаметный графитовый цвет для маленьких зубиков
    final toothPaint = Paint()
      ..color = const Color(0xFF424242) 
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF212121)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    int teethCount = 7; // Чуть увеличили плотность, чтобы дуга зубов смотрелась цельнее
    double toothW = size.width / (teethCount + 1);
    double toothH = 4.5; // Маленькая высота зубиков

    // ИСПРАВЛЕНО: Линия улыбки полностью удалена! Рисуем только зубы, выстроенные в форме улыбки
    for (int i = 0; i < teethCount; i++) {
      // Центрируем ряд зубов по ширине
      double offsetX = (size.width - (teethCount * toothW)) / 2 + (i * toothW);
      
      // Вычисляем высоту зуба по синусоидальной дуге, чтобы сами зубы образовали оскал
      double progress = i / (teethCount - 1);
      double offsetY = size.height * 0.2 + (sin(progress * pi) * (size.height * 0.45));

      final rect = Rect.fromLTWH(offsetX, offsetY, toothW - 1.5, toothH);
      
      canvas.drawRect(rect, toothPaint);
      canvas.drawRect(rect, borderPaint);

      // Маленькая точка кариеса на одном из центральных зубиков для жути
      if (i == 3) {
        final cariesPaint = Paint()..color = const Color(0xFF1A0A0A)..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(rect.center.dx, rect.bottom - 1.2), 0.6, cariesPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =========================================================================
// ПОЛНЫЙ ЦЕЛЬНЫЙ КЛАСС КОМИКСА: 3 МАКСИМА НА ВСЕХ КАДРАХ, СУМКА И ОБЛАЧКА
// =========================================================================
class ComicIntroScreen extends StatelessWidget {
  const ComicIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F14), // Глубокий темный фон вокруг комикса
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(AppStrings.get('c4_title'),
              style: TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.w900, 
                color: Color(0xFFFF9800), 
                letterSpacing: 2.0,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(2, 2))],
              ),
            ),
            const SizedBox(height: 16),

            // ГЛАВНАЯ СЕТКА КОМИКСА: 3 крупных кадра в один ряд
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    
                   // ПОЛНОСТЬЮ ЗАМЕНИТЬ КОД КАДРА 1 НА ЭТОТ КОРРЕКТНЫЙ ВАРИАНТ:
// КАДР 1: ТРИ МАКСИМА ЗАМЫШЛЯЮТ ПЛАН
Expanded(
  child: _buildComicFrame(
    child: Stack(
      alignment: Alignment.center,
      children: [
        // ТРИ КРУПНЫХ МАКСИМА (Зелёные свиньи с лицом Максима Рыбалкина)
        Positioned(
          bottom: 10, left: 10,
          child: _buildCharacterImage('assets/images/maksim.png', 55, isPig: true),
        ),
        Positioned(
          bottom: -5, left: 45,
          child: _buildCharacterImage('assets/images/maksim.png', 65, isPig: true),
        ),
        Positioned(
          bottom: 12, left: 90,
          child: _buildCharacterImage('assets/images/maksim.png', 50, isPig: true),
        ),
        
        // Большой объём текста над головами персонажей
        Positioned(
          top: 28, left: 6, right: 6,
          child: CustomPaint(
            painter: SpeechBubblePainter(tailXFactor: 0.5, tailGoesUp: false),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Text(AppStrings.get('c4_f1_pigs'),
                style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.black, height: 1.15),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    ),
  ),
),
const SizedBox(width: 12),


                    // КАДР 2: БАННИХОП ПОДФИГЕВАЕТ ОТ НАГЛОСТИ (ИСПРАВЛЕНО: ТЕПЕРЬ ТУТ 3 СВИНЬИ!)
                    Expanded(
                      child: _buildComicFrame(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 1. ВЕРХНИЙ СТЭК ДЛЯ ТЕНИ (Закрывается сразу под ней!)
        Stack(
          children: [
            Positioned(
              top: 21,  // Координаты чётко под левое облако на небе
              left: 14, 
              child: CustomPaint(
                size: const Size(14, 8), 
                painter: _ClawCloudShadowPainter(),
              ),
            ),
          ],
        ),
                            // ВАНЯ БАННИХОП (Птица с перьями и лицом Вани, крупный, слева повернут к нам)
                            Positioned(
                              bottom: 10, left: 12,
                              child: _buildCharacterImage('assets/images/bunnyhop.png', 75, isPig: false),
                            ),
                            
                            // ИСПРАВЛЕНО: Ровно три наглые свиньи Максима стоят справа!
                            Positioned(
                              bottom: 10, right: 8,
                              child: _buildCharacterImage('assets/images/maksim.png', 45, isPig: true),
                            ),
                            Positioned(
                              bottom: -2, right: 38,
                              child: _buildCharacterImage('assets/images/maksim.png', 50, isPig: true),
                            ),
                            Positioned(
                              bottom: 14, right: 68,
                              child: _buildCharacterImage('assets/images/maksim.png', 42, isPig: true),
                            ),

                            // Ругань свиней чуть ниже, строго над их головами справа
                            Positioned(
                              top: 45, right: 10, width: 70,
                              child: CustomPaint(
                                painter: SpeechBubblePainter(tailXFactor: 0.75, tailGoesUp: false),
                                child: const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(r"!$?!%", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.red), textAlign: TextAlign.center),
                                ),
                              ),
                            ),

                            // Ответ Вани Баннихопа пониже, строго над его головой
                            Positioned(
                              top: 35, left: 10, width: 110,
                              child: CustomPaint(
                                painter: SpeechBubblePainter(tailXFactor: 0.25, tailGoesUp: false),
                                  child:  Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(AppStrings.get('c4_f2_vanya'), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black), textAlign: TextAlign.center),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // КАДР 3: ДОСТАЁТ СЕКРЕТНУЮ ПАЧКУ СИНИХ ТАБЛЕТОК
                    Expanded(
                      child: _buildComicFrame(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Крупный Ваня Баннихоп гордо стоит слева
                            Positioned(
                              bottom: 10, left: 10,
                              child: _buildCharacterImage('assets/images/bunnyhop.png', 80, isPig: false),
                            ),
                            
                            // БОЛЬШАЯ ПОДВИГНУТАЯ КОЖАНАЯ СУМКА-ТОРБА ПО ФОТО (С затяжками и ремнями!)
                                                        // 3. БОЛЬШАЯ ОЧЕНЬ ДЕТАЛИЗИРОВАННАЯ КОЖАНАЯ СУМКА-ТОРБА (С КЛАПАНОМ И ПРЯЖКОЙ)
                            Positioned(
                              bottom: -2, left: 52, // Вплотную к Ване
                              child: SizedBox(
                                width: 50,
                                height: 50,
                                child: Stack(
                                  children: [
                                    // Главное расширяющееся к низу тело сумки из матовой коричневой кожи
                                    Positioned(
                                      bottom: 0, left: 4, right: 4,
                                      child: Container(
                                        width: 42, height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF8D4F37), // Основной цвет кожи
                                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                                          border: Border.all(color: const Color(0xFF4A2711), width: 2.0),
                                        ),
                                      ),
                                    ),
                                    // Тёмные боковые складки мешка для придания объёма
                                    Positioned(
                                      bottom: 2, left: 6, child: Container(width: 3, height: 26, color: const Color(0xFF6E331B)),
                                    ),
                                    Positioned(
                                      bottom: 2, right: 6, child: Container(width: 3, height: 26, color: const Color(0xFF6E331B)),
                                    ),
                                    // Мягкие верхние складки у горловины
                                    Positioned(
                                      top: 10, left: 8, right: 8,
                                      child: Container(
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF6E331B), 
                                          borderRadius: BorderRadius.all(Radius.circular(4)),
                                        ),
                                      ),
                                    ),
                                    // НАКЛАДНОЙ КЛАПАН-КРЫШКА СВЕРХУ (По фото кожаных торб)
                                    Positioned(
                                      top: 13, left: 10, right: 10,
                                      child: Container(
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF753A22), // чуть темнее основы
                                          borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                                          border: Border.all(color: const Color(0xFF4A2711), width: 1.5),
                                        ),
                                      ),
                                    ),
                                    // КРУГЛАЯ ЗОЛОТАЯ ПРЯЖКА-ЗАСТЁЖКА НА КЛАПАНЕ
                                    Positioned(
                                      top: 24, left: 22,
                                      child: Container(
                                        width: 6, height: 6,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFD54F), // золото
                                          shape: BoxShape.circle,
                                          border: Border.all(color: const Color(0xFF4A2711), width: 1.2),
                                        ),
                                      ),
                                    ),
                                    // Свисающий завязанный кожаный шнурок-затяжка
                                    Positioned(
                                      top: 29, left: 24,
                                      child: Container(
                                        width: 2, height: 12,
                                        decoration: BoxDecoration(color: const Color(0xFF4A2711), borderRadius: BorderRadius.circular(1)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                                                        // ИСПРАВЛЕНО: СТИЛЬНЫЙ БЛИСТЕР С ТАБЛЕТКАМИ СТРОГО ПО ФОТОГРАФИИ!
                            Positioned(
                              bottom: 30, left: 60, // Оставили размер, сделали чуть пошире и побольше под 4 капсулы
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCFD8DC), // Серебристо-металлический цвет блистера
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF78909C), width: 1.2),
                                  boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 3, offset: Offset(0, 2))],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    
                                    // 1. Металлическая текстура (сетка пупырышек на фоне по фотографии)
                                    Opacity(
                                      opacity: 0.25,
                                      child: GridView.count(
                                        crossAxisCount: 4,
                                        physics: const NeverScrollableScrollPhysics(),
                                        children: List.generate(16, (i) => Container(
                                          margin: const EdgeInsets.all(0.5),
                                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        )),
                                      ),
                                    ),

                                    // 2. ЧЕТЫРЕ ОБЪЁМНЫЕ СИНИЕ ТАБЛЕТКИ (Расположены ровно по углам палетки как на фото)
                                    // Топ-левая капсула
                                    Positioned(
                                      top: 3, left: 4,
                                      child: Container(width: 8, height: 11, decoration: BoxDecoration(color: const Color(0xFF29B6F6), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF0288D1), width: 0.8))),
                                    ),
                                    // Топ-правая капсула
                                    Positioned(
                                      top: 3, right: 4,
                                      child: Container(width: 8, height: 11, decoration: BoxDecoration(color: const Color(0xFF29B6F6), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF0288D1), width: 0.8))),
                                    ),
                                    // Нижняя-левая капсула
                                    Positioned(
                                      bottom: 3, left: 4,
                                      child: Container(width: 8, height: 11, decoration: BoxDecoration(color: const Color(0xFF29B6F6), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF0288D1), width: 0.8))),
                                    ),
                                    // Нижняя-правая капсула
                                    Positioned(
                                      bottom: 3, right: 4,
                                      child: Container(width: 8, height: 11, decoration: BoxDecoration(color: const Color(0xFF29B6F6), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF0288D1), width: 0.8))),
                                    ),

                                    // 3. ПОЛНОЦЕННАЯ НАДПИСЬ "ВИАГРА" СТРОГО ПО ЦЕНТРУ БЛИСТЕРА ПО КРАСАТЕ
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.85),
                                        borderRadius: BorderRadius.circular(2),
                                        border: Border.all(color: const Color(0xFF01579B), width: 0.5),
                                      ),
                                      child: Text(AppStrings.get('c4_pill_label'),
                                        style: TextStyle(fontSize: 5.5, fontWeight: FontWeight.w900, color: Color(0xFF01579B), letterSpacing: 0.2),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),



                            // Опустили слова Вани пониже, строго над его головой
                            Positioned(
                              top: 35, left: 15, width: 115,
                              child: CustomPaint(
                                painter: SpeechBubblePainter(tailXFactor: 0.25, tailGoesUp: false),
                                  child:  Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(AppStrings.get('c4_f3_vanya'), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black), textAlign: TextAlign.center),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // КНОПКА ПОГНАЛИ СНИЗУ КОМИКСА
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                  elevation: 5,
                ),
                               onPressed: () {
                GameScreen gameScreenInstance = GameScreen();
                gameScreenInstance.gameInstance.currentLevel = 4;
                gameScreenInstance.gameInstance.worldScrollX = 0.0;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => gameScreenInstance),
                );
              },
              child: Text(AppStrings.get('btn_lets_go'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Сборщик персонажей: накладывает лица пацанов на круглые мультяшные тела
  Widget _buildCharacterImage(String assetPath, double size, {required bool isPig}) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isPig ? const Color(0xFF7CB342) : const Color(0xFFE53935), 
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3))],
          ),
          child: isPig 
              ? null 
              : const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(Icons.linear_scale_rounded, color: Color(0xFFB71C1C), size: 14), 
                ),
        ),
        ClipOval(
          child: Image.asset(
            assetPath,
            width: size * 0.85,
            height: size * 0.85,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  // Обёртка кадра с ЖЕСТКИМ фоном солнца, облаков и травы (Задний фон уровня)
  Widget _buildComicFrame({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue.shade300, Colors.lightBlue.shade100], 
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF000000), width: 3.5), 
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Рисуем яркое неподвижное солнце на фоне кадра
            Positioned(
              top: -15, right: -15,
              child: Container(width: 50, height: 50, decoration: const BoxDecoration(color: Color(0xFFFFF176), shape: BoxShape.circle)),
            ),
            // Рисуем пушистые белые облака на небе
            Positioned(top: 15, left: 10, child: Icon(Icons.cloud_rounded, size: 28, color: Colors.white.withOpacity(0.5))),
            Positioned(top: 30, right: 35, child: Icon(Icons.cloud_rounded, size: 22, color: Colors.white.withOpacity(0.5))),
            // Рисуем сочную зеленую траву луга в основании кадра
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                height: 35, 
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                ),
              ),
            ),
            child, 
          ],
        ),
      ),
    );
  }
}


                                      


// ПРОДВИНУТЫЙ ВЕКТОРНЫЙ ХУДОЖНИК ОБЛАЧЕК МЫСЛЕЙ (С ХВОСТИКАМИ НАПРАВЛЕННЫМИ ВНИЗ)
class SpeechBubblePainter extends CustomPainter {
  final double tailXFactor; // Смещение хвостика по оси X (от 0.0 до 1.0)
  final bool tailGoesUp;    // Куда смотрит хвост (в нашей схеме false — смотрит строго вниз на героя)
  
  SpeechBubblePainter({required this.tailXFactor, required this.tailGoesUp});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final borderPaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.8;

    final path = Path();
    // Овальное тело пузыря слов
    path.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(12)));

    // Рисуем хвостик облачка, который тянется вниз строго к макушке Вани или Максима
    double startX = size.width * tailXFactor;
    path.moveTo(startX - 6, size.height);
    path.lineTo(startX, size.height + 10); // кончик указывает вниз на персонажа
    path.lineTo(startX + 6, size.height);

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}





// =========================================================================
// ИHТЕРАКТИВНЫЙ 3D-КОМИКС ГЛАВЫ VI: ЛОГОВО ЗЕЛЁHОГО ДОHА МОЛЛЮСКА
// =========================================================================
class Level6ComicScreen extends StatefulWidget {
  const Level6ComicScreen({super.key});

  @override
  State<Level6ComicScreen> createState() => _Level6ComicScreenState();
}

class _Level6ComicScreenState extends State<Level6ComicScreen> {
  int _currentFrame = 1; // 1, 2 или 3 кадр
  int _selectedChoice = 0; // 0 - нет выбора, 1 - жёсткий, 2 - мягкий

  @override
  void initState() {
    super.initState();
    // 1. ИСПРАВЛЕНО: Музыка капель замка стартует строго здесь!
    AudioManager.startCastleDrops(); 
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF040407), // Мрак тронного зала
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(AppStrings.get('c6_title'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF455A64),
                letterSpacing: 2.5,
                shadows: [Shadow(color: Colors.black, blurRadius: 6, offset: Offset(2, 2))],
              ),
            ),
            const SizedBox(height: 12),

            // ГЛАВHАЯ СЕТКА: ВСЕ КАДРЫ ИМЕЮТ ПOЛНОЦЕHHЫЙ 3D ЗАДHИЙ ФOН И ДЕТАЛИЗАЦИЮ
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    if (_currentFrame >= 1) _buildFrame1(),
                    if (_currentFrame >= 2) const SizedBox(width: 12),
                    if (_currentFrame >= 2) _buildFrame2(),
                    if (_currentFrame >= 3) const SizedBox(width: 12),
                    if (_currentFrame >= 3) _buildFrame3(),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: _buildNavigationButton(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // КАДР 1: ВХОД В ЗАМОК, ТЕМHОТА И СКРЫТАЯ УЛЫБКА
  // =========================================================================
  Widget _buildFrame1() {
    return Expanded(
      child: _buildAdvanced3DFrame(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Скрытая мистическая улыбка слежки
            Positioned(
              bottom: 50, right: 30,
              child: Opacity(
                opacity: 0.06, // ЕЩЁ СИЛЬHЕЕ ЗАТЕMНИЛИ (Буквально еле-еле видно!)
                child: CustomPaint(
                  size: const Size(60, 28),
                  painter: _CastleSecretMouthPainter(),
                ),
              ),
            ),
            // ИСПРАВЛЕHО: Трон увеличен за счёт изменения масштаба Positioned
            Positioned(bottom: 22, right: 10, child: Transform.scale(scale: 1.25, child: _buildAdvanced3DThrone())),    
            // ИСПРАВЛЕHО: Отодвинули Тотем Гнева левее к Ване (right: 95 вместо 70)
            Positioned(bottom: 22, right: 95, child: _buildGoldTotemFromPhoto(38)),
            Positioned(bottom: 22, left: 16, child: _buildCharacterBase('assets/images/bunnyhop.png', 56, false)),

            Positioned(
              top: 25, left: 6, right: 6,
              child: CustomPaint(
                painter: SpeechBubblePainter(tailXFactor: 0.25, tailGoesUp: false),
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(AppStrings.get('c6_f1_vanya'),
                    style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.black, height: 1.15),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // КАДР 2: ЭПИЧНЫЙ ВЫХОД ЗЕЛЁHОГО БOССА (ЗАСЛОHЕHИЕ ТРOНА)
  // =========================================================================
  Widget _buildFrame2() {
    return Expanded(
      child: _buildAdvanced3DFrame(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Трон и тотем уходят в глубокую тень позади гигантского осьминога
            Positioned(bottom: 22, right: 15, child: Opacity(opacity: 0.25, child: _buildAdvanced3DThrone())),
            Positioned(bottom: 22, right: 70, child: Opacity(opacity: 0.20, child: _buildGoldTotemFromPhoto(38))),
            
            Positioned(bottom: 22, left: 12, child: _buildCharacterBase('assets/images/bunnyhop.png', 48, false)),
            
            // ВЫХОДИТ УЛЬТРА-ПРОРАБОТАННЫЙ ЗЕЛЁНЫЙ БОСС ДОН МОЛЛЮСК
            Positioned(bottom: 12, right: 8, child: _buildUltraDetailedDonMollusk(72)),

            Positioned(
              top: 15, left: 20, right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(color: Colors.black87, border: Border.all(color: Colors.red.shade900, width: 0.8)),
                child: Text(AppStrings.get('c6_f2_steps'), style: TextStyle(color: Colors.redAccent, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1.1), textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // КАДР 3: ИНТЕРАКТИВНЫЙ ДИАЛОГ С ВЫБОРОМ РЕПЛИК В РАМОЧКАХ
  // =========================================================================
  Widget _buildFrame3() {
    return Expanded(
      child: _buildAdvanced3DFrame(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(bottom: 22, left: 12, child: _buildCharacterBase('assets/images/bunnyhop.png', 48, false)),
            Positioned(bottom: 12, right: 8, child: _buildUltraDetailedDonMollusk(68)),

            // Черные рамочки выбора Вани
            if (_selectedChoice == 0)
              Positioned(
                top: 15, left: 4, right: 4,
                child: Column(
                  children: [
                    _buildChoiceBox(AppStrings.get('c6_choice_1'), 1),
                    const SizedBox(height: 6),
                    _buildChoiceBox(AppStrings.get('c6_choice_2'), 2),
                  ],
                ),
              ),

            // Моментальные лорные ответы Дона Моллюска в зависимости от выбора
            if (_selectedChoice == 1)
              Positioned(
                top: 25, left: 6, right: 6,
                child: CustomPaint(
                  painter: SpeechBubblePainter(tailXFactor: 0.8, tailGoesUp: false),
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(AppStrings.get('c6_don_reply_1'),
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black, height: 1.15),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),

            if (_selectedChoice == 2)
              Positioned(
                top: 14, left: 4, right: 4,
                child: CustomPaint(
                  painter: SpeechBubblePainter(tailXFactor: 0.8, tailGoesUp: false),
                  child: Padding(
                    padding: EdgeInsets.all(7.0),
                    child: Text(AppStrings.get('c6_don_reply_2'),
                      style: TextStyle(fontSize: 8.0, fontWeight: FontWeight.bold, color: Colors.black, height: 1.12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

    // =========================================================================
  // ИСПРАВЛЕHО: АНАТОМИЧЕСКАЯ СБОРКА БОССА ВПЛОТHУЮ К ТЕЛУ И БЕЗ КРАСHОГО ПЯТHА
  // =========================================================================
  Widget _buildUltraDetailedDonMollusk(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 🐙 1. ЩУПАЛЬЦА СТАЛИ НА КАПЛЮ БОЛЬШЕ (size * 0.28) И ЗАЛЕЗАЮТ ПОД ЗЕЛЁHЫЙ КРУГ
          Positioned(bottom: size * 0.24, left: size * 0.04, child: Transform.rotate(angle: -0.3, child: CustomPaint(size: Size(size * 0.28, size * 0.58), painter: _DetailedTentaclePainter(isLeft: true)))),
          Positioned(top: size * 0.06, left: size * 0.12, child: Transform.rotate(angle: -1.3, child: CustomPaint(size: Size(size * 0.25, size * 0.53), painter: _DetailedTentaclePainter(isLeft: true)))),
          Positioned(top: size * 0.06, right: size * 0.12, child: Transform.rotate(angle: 1.3, child: CustomPaint(size: Size(size * 0.25, size * 0.53), painter: _DetailedTentaclePainter(isLeft: false)))),
          Positioned(bottom: size * 0.24, right: size * 0.04, child: Transform.rotate(angle: 0.4, child: CustomPaint(size: Size(size * 0.28, size * 0.58), painter: _DetailedTentaclePainter(isLeft: false)))),

          // 🐷 2. ИСПРАВЛЕНО: УШКИ СТАЛИ ПОДЛИННЕЕ (ОВАЛЫ) И ЗАЛЕЗАЮТ ПРЯМО НА ТЕЛО БОССА
          Positioned(
            top: size * 0.10, left: size * 0.08, 
            child: Transform.rotate(
              angle: -0.2,
              child: Container(
                width: size * 0.18, height: size * 0.26, // Сделали уши длинными вытянутыми овалами
                decoration: BoxDecoration(
                  color: const Color(0xFF689F38),
                  borderRadius: BorderRadius.circular(size * 0.09), // Скругление под длинный овал
                  border: Border.all(color: Colors.black, width: 1.8),
                ),
                child: Center(child: Container(width: size * 0.08, height: size * 0.14, decoration: BoxDecoration(color: const Color(0xFF558B2F), borderRadius: BorderRadius.circular(size * 0.05)))),
              ),
            ),
          ),
          Positioned(
            top: size * 0.10, right: size * 0.08, 
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: size * 0.18, height: size * 0.26, 
                decoration: BoxDecoration(
                  color: const Color(0xFF689F38),
                  borderRadius: BorderRadius.circular(size * 0.09),
                  border: Border.all(color: Colors.black, width: 1.8),
                ),
                child: Center(child: Container(width: size * 0.08, height: size * 0.14, decoration: BoxDecoration(color: const Color(0xFF558B2F), borderRadius: BorderRadius.circular(size * 0.05)))),
              ),
            ),
          ),

          // 🦀 3. ДВЕ НИЖНИЕ КЛЕШНИ: Идут строго ВВЕРХ, одинаковые полукругом и залезают на подложку
          Positioned(
            bottom: size * 0.16, left: -size * 0.02,
            child: Transform.rotate(angle: -0.1, child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _DetailedCrabClawPainter(isOpen: false))),
          ),
          Positioned(
            bottom: size * 0.16, right: -size * 0.02,
            child: Transform.rotate(angle: 0.1, child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _DetailedCrabClawPainter(isOpen: false))),
          ),

          // 🦀 4. ВЕРХНЯЯ КЛЕШНЯ: Тоже идёт строго вверх по центру макушки головы
          Positioned(
            top: -size * 0.12, left: size * 0.33,
            child: CustomPaint(size: Size(size * 0.34, size * 0.34), painter: _DetailedCrabClawPainter(isOpen: true)),
          ),

          // ИСПРАВЛЕНО: Красное пятно крови и обрубок полностью УДАЛЕНЫ с тела Босса по ТЗ!

          // 🟢 5. ЦЕНТРАЛЬНОЕ ЗЕЛИКОВОЕ ТЕЛО БОССА (Ложится ПОВЕРХ всех залезших конечностей)
          Container(
            width: size * 0.70,
            height: size * 0.70,
            decoration: BoxDecoration(
              color: const Color(0xFF558B2F),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1B5E20), width: 2.2),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/maksim_boss.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF558B2F)), 
              ),
            ),
          ),
        ],
      ),
    );
  }


  // =========================================================================
  // МАКСИМАЛЬНО ДЕТАЛИЗИРОВАННЫЙ ЗАДНИЙ ФОН: 3D ПЛИТКА И ГОТИЧЕСКИЕ СВОДЫ КРЫШИ
  // =========================================================================
  Widget _buildAdvanced3DFrame({required Widget child}) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black, width: 3.5),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              // Тёмный гранитный фон стен тронного зала
              Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF14141E), Color(0xFF06060A)])))),
              
              // 📐 1. РЕЛЬЕФНАЯ ГОТИЧЕСКАЯ КРЫША ЗАМКА: Балки сходятся в 3D перспективу
              Positioned(top: 0, left: 0, right: 0, child: CustomPaint(size: const Size(double.infinity, 35), painter: _CastleCeiling3DPainter())),

              // 🧱 2. РЕЛЬЕФНАЯ КАМЕННАЯ ПЛИТКА НА ПОЛУ: Швы расходятся веером для глубины
              Positioned(bottom: 0, left: 0, right: 0, child: CustomPaint(size: const Size(double.infinity, 24), painter: _CastleFloorTilesPainter())),
              
              child,
            ],
          ),
        ),
      ),
    );
  }

  
  
  // Интерактивный кубик выбора фраз
  Widget _buildChoiceBox(String text, int choiceId) {
    return GestureDetector(
      onTap: () => setState(() => _selectedChoice = choiceId),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0F),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.red.shade900.withOpacity(0.5), width: 1.2),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 7.2, fontWeight: FontWeight.w600, height: 1.1), textAlign: TextAlign.center),
      ),
    );
  }

  Widget _buildNavigationButton() {
  if (_currentFrame == 3 && _selectedChoice == 0) {
    return SizedBox(
      height: 46, 
      child: Center(
        child: Text(AppStrings.get('c6_select_prompt'), 
          style: TextStyle(color: Colors.redAccent, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 1.1),
        ),
      ),
    );
  }
  
  return Container(
    width: double.infinity, 
    constraints: const BoxConstraints(maxWidth: 240), 
    height: 46,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF37474F), 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
  if (_currentFrame < 3) {
    setState(() => _currentFrame++);
    // ВЫЗОВ AudioManager.playMolluskTheme() УДАЛЁН
  } else {
    if (_selectedChoice == 1) {
  // 🟥 ПЕРЕХОД НА ПЛОХУЮ ЛИНИЮ БЕЗ КАКИХ-ЛИБО СТАРТОВЫХ ЗВУКОВ!
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const Level6BadRouteScreen()),
  );
}

 else if (_selectedChoice == 2) {
      // Идем по хорошему пути
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Level6GoodRouteScreen()), // Имя класса из level6_comic_screen.dart
      );
    }
  }
},
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, 
        children: [
          Text(AppStrings.get('btn_next'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)), 
          SizedBox(width: 8), 
          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.white),
        ],
      ),
    ),
  );
}


  
  // Вспомогательные лорные элементы
  Widget _buildCastleToner() => Container(width: 35, height: 50, decoration: const BoxDecoration(color: Color(0xFF25252D), borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8))));
  
  Widget _buildAdvanced3DThrone() {
    return SizedBox(
      width: 40, height: 58,
      child: Stack(
        children: [
          Positioned(bottom: 4, left: 4, right: 4, child: Container(height: 54, decoration: BoxDecoration(color: const Color(0xFF3E2723), borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)), border: Border.all(color: const Color(0xFF1A0C00), width: 1.8)))),
                    // Левый подлокотник (ИСПРАВЛЕHО: цвет перенесён внутрь decoration)
          Positioned(
            bottom: 4, left: 0, 
            child: Container(
              width: 5, height: 26, 
              decoration: BoxDecoration(
                color: const Color(0xFF4E342E),
                border: Border.all(color: Colors.black, width: 0.8),
              ),
            ),
          ),
          // Правый подлокотник (ИСПРАВЛЕHО: цвет перенесён внутрь decoration)
          Positioned(
            bottom: 4, right: 0, 
            child: Container(
              width: 5, height: 26, 
              decoration: BoxDecoration(
                color: const Color(0xFF4E342E),
                border: Border.all(color: Colors.black, width: 0.8),
              ),
            ),
          ),
          Positioned(bottom: 6, left: 3, right: 3, child: Container(height: 14, color: const Color(0xFF4E342E))),
          
          // 🔴 МЯГКАЯ КРАСHАЯ ПОДУШКА-ПОДЛОЖКА НА СИДЕНЬЕ
          Positioned(bottom: 14, left: 4, right: 4, child: Container(height: 6, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFD32F2F), Color(0xFFFF5252), Color(0xFFB71C1C)]), borderRadius: BorderRadius.circular(2)))),
        ],
      ),
    );
  }

      // =========================================================================
  // ИСПРАВЛЕHО: ТОТЕМ ГНЕВА БОЛЬШЕ НЕ ЧЁРНЫЙ! УБРАНА СИСТЕМНАЯ ПОДЛОЖКА КОНТЕЙНЕРА
  // =========================================================================
  Widget _buildGoldTotemFromPhoto(double size) {
    return SizedBox(
      width: size, 
      height: size * 1.1,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Чёрный квадратный постамент-основание по фотографии
          Positioned(
            bottom: 0, 
            child: Container(
              width: size * 0.75, 
              height: size * 0.16, 
              decoration: BoxDecoration(
                color: const Color(0xFF111116), 
                borderRadius: BorderRadius.circular(2), 
                border: Border.all(color: Colors.black, width: 1.5),
              ),
            ),
          ),
          // Стройная золотая ножка статуи
          Positioned(
            bottom: size * 0.14, 
            child: Container(
              width: size * 0.14, 
              height: size * 0.32, 
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE5A632), Color(0xFFFFD54F), Color(0xFFB57C1E)],
                ),
              ),
            ),
          ),
          // ИСПРАВЛЕHО: Обернули крылья в SizedBox, чтобы убрать баг сжатия CustomPaint
          Positioned(
            bottom: size * 0.38, 
            child: SizedBox(
              width: size * 1.05,
              height: size * 0.65,
              child: CustomPaint(
                painter: _GoldWingsPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCharacterBase(String assetPath, double size, bool isPig) {
    return Container(
      width: size, 
      height: size, 
      decoration: BoxDecoration(
        color: const Color(0xFFE53935), 
        shape: BoxShape.circle, 
        border: Border.all(color: Colors.black, width: 2.0),
      ), 
      child: ClipOval(
        child: Image.asset(assetPath, fit: BoxFit.cover),
      ),
    );
  }
}

// =========================================================================
// КЛАСС 1: ВЫСОКОДЕТАЛИЗИРОВАННЫЙ РИСОВАЛЬЩИК ЩУПАЛЬЦА ОСЬМИНОГА С ПРИСОСКАМИ
// =========================================================================
class _DetailedTentaclePainter extends CustomPainter {
  final bool isLeft;
  _DetailedTentaclePainter({required this.isLeft});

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
    // ИСПРАВЛЕНО: Сильные радиальные кубические кривые для красивого круглого изгиба щупальца!
    path.cubicTo(isLeft ? -w * 0.7 : w * 1.7, h * 0.7, isLeft ? w * 0.1 : w * 0.9, h * 0.2, w * 0.5, 0);
    path.lineTo(w * 0.7, 0);
    path.cubicTo(isLeft ? w * 0.3 : w * 0.7, h * 0.2, isLeft ? -w * 0.4 : w * 1.4, h * 0.7, w * 0.8, h);
    path.close();

    canvas.drawPath(path, tentaclePaint);
    canvas.drawPath(path, strokePaint);

        // ПРОРАБОТКА: Расставляем присоски, сделав их на каплю МЕНЬШЕ для детализации
    for (int i = 1; i <= 6; i++) {
      double factor = i * 0.14;
      double cx = isLeft ? w * (0.32 - factor * 0.15) : w * (0.68 + factor * 0.15);
      double cy = h * factor;
      
      // ИСПРАВЛЕHО: Уменьшили базовый радиус присосок с 3.4 до 2.2!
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
// =========================================================================
// КЛАСС 2: УЛЬТРА-ПРОРАБОТАНHЫЕ КРАБОВЫЕ КЛЕШHИ (СУСТАВЫ, ЗАЖИМЫ И ЗУБЦЫ)
// =========================================================================
class _DetailedCrabClawPainter extends CustomPainter {
  final bool isOpen;
  _DetailedCrabClawPainter({required this.isOpen});

      @override
  void paint(Canvas canvas, Size size) {
    final clawPaint = Paint()..color = const Color(0xFF2E6F22)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;
    
    final w = size.width;
    final h = size.height;

    // 1. Прочный сустав-основание лапы (локоть)
    final jointPath = Path()
      ..moveTo(w * 0.4, h)
      ..lineTo(w * 0.3, h * 0.6)
      ..lineTo(w * 0.7, h * 0.6)
      ..lineTo(w * 0.6, h)
      ..close();
    canvas.drawPath(jointPath, clawPaint);
    canvas.drawPath(jointPath, strokePaint);

    // 2. ИСПРАВЛЕНО: Правая створка зажима в виде идеального налитого полукруга
    final mainClawPath = Path()
      ..moveTo(w * 0.3, h * 0.6)
      ..cubicTo(w * 0.05, h * 0.4, w * 0.1, 0, w * 0.5, 0)
      ..lineTo(w * 0.45, h * 0.2)
      ..cubicTo(w * 0.3, h * 0.3, w * 0.35, h * 0.5, w * 0.7, h * 0.6)
      ..close();
    canvas.drawPath(mainClawPath, clawPaint);
    canvas.drawPath(mainClawPath, strokePaint);

    // 3. ИСПРАВЛЕНО: Левая створка зажима тоже идет плавным полукругом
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

    // 4. ТЕКСТУРА: Ровно 2 мелких острых зубца
    final toothPaint = Paint()..color = Colors.white70..style = PaintingStyle.fill;
    canvas.drawTriangle(Offset(w * 0.38, h * 0.25), Offset(w * 0.34, h * 0.28), Offset(w * 0.42, h * 0.29), toothPaint);
    canvas.drawTriangle(Offset(w * 0.46, h * 0.32), Offset(w * 0.42, h * 0.35), Offset(w * 0.48, h * 0.36), toothPaint);
  }



  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =========================================================================
// ВЕКТОРНЫЙ ХУДОЖНИК ЩУПАЛЬЦА С КРУГЛЫМИ ПРИСОСКАМИ ИЗНУТРИ
// =========================================================================
class _MolluskTentacleWithSuctionsPainter extends CustomPainter {
  final bool isLeft;
  _MolluskTentacleWithSuctionsPainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final tentaclePaint = Paint()..color = const Color(0xFF0288D1)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final suctionPaint = Paint()..color = Colors.white70..style = PaintingStyle.fill;
    final suctionHolePaint = Paint()..color = const Color(0xFF01579B)..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.5, size.height);
    path.cubicTo(isLeft ? 0.0 : size.width, size.height * 0.6, isLeft ? size.width * 0.1 : size.width * 0.9, size.height * 0.2, size.width * 0.5, 0);
    path.lineTo(size.width * 0.8, 0);
    path.cubicTo(isLeft ? size.width * 0.4 : size.width * 0.6, size.height * 0.2, isLeft ? size.width * 0.3 : size.width * 0.7, size.height * 0.6, size.width * 0.8, size.height);
    path.close();

    canvas.drawPath(path, tentaclePaint);
    canvas.drawPath(path, strokePaint);

    // РАССЧИТЫВАЕМ И ОТРИСОВЫВАЕМ ПРИСОСКИ:
    final suctionStrokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 0.5;

    for (int i = 1; i < 5; i++) {
      double hFactor = i * 0.22;
      double sx = isLeft ? size.width * 0.25 : size.width * 0.75;
      canvas.drawCircle(Offset(sx, size.height * hFactor), 3.0, suctionPaint);
      canvas.drawCircle(Offset(sx, size.height * hFactor), 3.0, suctionStrokePaint);
      canvas.drawCircle(Offset(sx, size.height * hFactor), 1.2, suctionHolePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =========================================================================
// ХЕЛПЕР-РАСШИРЕНИЕ ДЛЯ УДОБНОЙ ОТРИСОВКИ ТРЕУГОЛЬНЫХ ЗУБЬЕВ КЛЕШНИ
// =========================================================================
extension _CanvasTriangleExt on Canvas {
  void drawTriangle(Offset p1, Offset p2, Offset p3, Paint paint) {
    final path = Path()..moveTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..lineTo(p3.dx, p3.dy)..close();
    drawPath(path, paint);
    // Накладываем тонкий контрастный чёрный контур на каждый зубчик
    drawPath(path, Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 0.5);
  }
}

// =========================================================================
// КЛАССЫ РЕЛЬЕФНЫХ ХУДОЖНИКОВ ДЛЯ БЕСКОНЕЧНОГО 3D ОКРУЖЕНИЯ ТРОННОГО ЗАЛА
// =========================================================================
  class _GoldWingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // 1. НАШ ЧИСТЫЙ ЯРКО-ЖЁЛТЫЙ ЦВЕТ МАСКИ ОРЛА (СПЛОШНАЯ ЗАЛИВКА)
    final goldPaint = Paint()
      ..color = const Color(0xFFFFD54F) // Точный жёлтый оттенок маски орла
      ..style = PaintingStyle.fill;
      
    // 2. УЛЬТРА-МЯГКИЙ ЕДВА ЗАМЕТНЫЙ ВНЕШНИЙ КОНТУР В ТОН МЕТАЛЛА
    final strokePaint = Paint()
      ..color = const Color(0xFFFFD54F).withOpacity(0.2) // Сделали контур практически прозрачным
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final path = Path();
    
    // ГЕОМЕТРИЯ ПОЛНОЦЕННЫХ БOЛЬШИХ И МАССИВНЫХ КРЫЛЬЕВ ОРЛА
    path.moveTo(size.width * 0.5, size.height);
    
    // Левое крыло: мощный, размашистый изгиб далеко влево и вверх
    path.cubicTo(size.width * 0.25, size.height * 0.8, -size.width * 0.2, size.height * 0.2, -size.width * 0.1, -size.height * 0.25); 
    path.cubicTo(size.width * 0.15, size.height * 0.2, size.width * 0.35, size.height * 0.5, size.width * 0.5, size.height * 0.35);
    
    // Правое крыло: симметричный массивный размах вправо и вверх
    path.cubicTo(size.width * 0.65, size.height * 0.5, size.width * 0.85, size.height * 0.2, size.width * 1.1, -size.height * 0.25); 
    path.cubicTo(size.width * 1.2, size.height * 0.2, size.width * 0.75, size.height * 0.8, size.width * 0.5, size.height);
    path.close();

    // Заливаем большие крылья монолитным чистым жёлтым цветом
    canvas.drawPath(path, goldPaint);
    // Кладём микро-обводку по внешнему краю
    canvas.drawPath(path, strokePaint);

    // ИСПРАВЛЕHО: Все оранжевые полоски маленьких перьев полностью удалены из цикла!
    // Теперь полотно крыла идеально чистое и гладкое.

    canvas.restore();
  }
 @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
  }

class _CastleFloorTilesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tilePaint = Paint()..color = const Color(0xFF1E1E24)..style = PaintingStyle.fill;
    final linePaint = Paint()..color = const Color(0xFF111114)..style = PaintingStyle.stroke..strokeWidth = 1.6;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), tilePaint);

    // Горизонтальные стыки: сужаются (уплотняются) к нижнему краю экрана
    for (int i = 0; i < 5; i++) {
      double hY = size.height * (0.8 - (i * i * 0.8 / 16));
      canvas.drawLine(Offset(0, hY), Offset(size.width, hY), linePaint);
    }

    int linesCount = 12; 
    for (int i = 0; i <= linesCount; i++) {
      // ОБРАТНЫЙ ВЕЕР: Линии расширяются от низа к верху (вглубь комнаты)
      double topX = size.width * (i / linesCount);            
      double bottomX = size.width * (0.3 + (i * 0.4 / linesCount)); 
      canvas.drawLine(Offset(topX, 0), Offset(bottomX, size.height), linePaint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CastleCeiling3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ceilPaint = Paint()..color = const Color(0xFF15151D)..style = PaintingStyle.fill;
    final beamPaint = Paint()..color = const Color(0xFF09090D)..style = PaintingStyle.stroke..strokeWidth = 2.2;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), ceilPaint);

    for (int i = 0; i <= 6; i++) {
      // ОБРАТНАЯ ПЕРСПЕКТИВА ПОТОЛКА: Линии сходятся у переднего края и расширяются назад
      double endX = size.width * (i / 6);
      canvas.drawLine(Offset(size.width * 0.5, 0), Offset(endX, size.height), beamPaint);
    }
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), beamPaint);

    final windowPaint = Paint()..color = const Color(0xFF09090E)..style = PaintingStyle.fill;
    final windowStrokePaint = Paint()..color = const Color(0xFF09090D)..style = PaintingStyle.stroke..strokeWidth = 1.0;
    
    double winW = 6;
    double winH = 14;
    for (int i = 1; i < 4; i++) {
      // Окошки разъезжаются шире к дальней стене в обратной перспективе
      double winX = size.width * (0.2 + (0.3 * i)) - (winW / 2);
      Rect winRect = Rect.fromLTWH(winX, size.height - winH - 2, winW, winH);
      canvas.drawRRect(RRect.fromRectAndRadius(winRect, const Radius.circular(2)), windowPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(winRect, const Radius.circular(2)), windowStrokePaint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// =========================================================================
// ИСПРАВЛЕНО: СКРЫТЫЙ СЛЕДЯЩИЙ ОСКАЛ (ДВА ГЛАЗА-РОМБА + ПРОРАБОТАННАЯ ДУГА ЛИЦА)
// =========================================================================
class _CastleSecretMouthPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final whitePaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final linePaint = Paint()..color = Colors.white.withOpacity(0.4)..style = PaintingStyle.stroke..strokeWidth = 1.2;

    // 1. ДВА ГЛАЗА-РОМБА ВЕРХНЕЙ СЛЕДКИ
    // Левый глаз
    final leftEye = Path()
      ..moveTo(size.width * 0.20, 0)
      ..lineTo(size.width * 0.32, size.height * 0.2)
      ..lineTo(size.width * 0.24, size.height * 0.45)
      ..lineTo(size.width * 0.12, size.height * 0.2)
      ..close();
    canvas.drawPath(leftEye, whitePaint);

    // Правый глаз
    final rightEye = Path()
      ..moveTo(size.width * 0.80, 0)
      ..lineTo(size.width * 0.88, size.height * 0.2)
      ..lineTo(size.width * 0.76, size.height * 0.45)
      ..lineTo(size.width * 0.68, size.height * 0.2)
      ..close();
    canvas.drawPath(rightEye, whitePaint);

    // 2. ПРОРАБОТАННАЯ ОКРУГЛАЯ ДУГА ЛИЦА ЗЛОДЕЯ (Тонкий контур подбородка босса)
    final faceOutline = Path()
      ..moveTo(size.width * 0.02, size.height * 0.1)
      ..cubicTo(size.width * 0.1, size.height * 0.95, size.width * 0.9, size.height * 0.95, size.width * 0.98, size.height * 0.1);
    canvas.drawPath(faceOutline, linePaint);

    // 3. ПИКСЕЛЬНАЯ УЛЫБКА ИЗ ЗУБОВ-КВАДРАТИКОВ ПОВАЛЕННАЯ НА ДУГУ
    int teethCount = 7;
    for (int i = 0; i < teethCount; i++) {
      double offsetX = (size.width * 0.08) + (i * (size.width * 0.84 / (teethCount - 1)));
      double progress = i / (teethCount - 1);
      double offsetY = size.height * 0.62 + (sin(progress * pi) * (size.height * 0.15));
      
      canvas.drawRect(Rect.fromLTWH(offsetX, offsetY, 1.8, 1.8), whitePaint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ВЕКТОРНЫЙ ХУДОЖHИК ОБРУБКА СТВОЛА КЛЕШНИ С ИЗРЕЗАННЫМ КРАЕМ
class _RaggedStumpPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final meatPaint = Paint()..color = const Color(0xFF33691E)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;
    final bloodPaint = Paint()..color = const Color(0xFFC62828)..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.15);
    path.lineTo(size.width * 0.8, size.height * 0.15); // Верхняя грань
    
    // ИСПРАВЛЕHО: Изрезанный, рваный зигзагообразный край сустава на стыке с телом!
    path.lineTo(size.width * 0.75, size.height * 0.35);
    path.lineTo(size.width * 0.90, size.height * 0.50);
    path.lineTo(size.width * 0.70, size.height * 0.65);
    path.lineTo(size.width * 0.85, size.height * 0.85);
    
    path.lineTo(0, size.height * 0.85); // Нижня граница ствола
    path.close();

    canvas.drawPath(path, meatPaint);
    canvas.drawPath(path, strokePaint);

    final bloodStrokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.0;
    
    // Сверху заляпываем стык рваным кровяным пятном с обводкой
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.5), 5.5, bloodPaint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.5), 5.5, bloodStrokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ClawCloudShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Облако белое полупрозрачное. Тень на нем делаем чуть сероватой для едва заметного контраста
    final shadowPaint = Paint()..color = const Color(0x22455A64)..style = PaintingStyle.fill;
    
    // Рисуем крошечный горизонтальный силуэт клешни медали SECRET
    double cw = size.width;
    double ch = size.height;
    
    // Тело клешни
    canvas.drawOval(Rect.fromLTWH(0, ch * 0.2, cw * 0.6, ch * 0.6), shadowPaint);
    // Длинный верхний щипец, вытянутый вперед горизонтально
    final topClaw = Path()
      ..moveTo(cw * 0.5, ch * 0.3)
      ..cubicTo(cw * 0.7, -ch * 0.2, cw * 0.9, ch * 0.1, cw, ch * 0.3)
      ..lineTo(cw * 0.7, ch * 0.4)
      ..close();
    canvas.drawPath(topClaw, shadowPaint);
    // Нижний встречный щипец
    final bottomClaw = Path()
      ..moveTo(cw * 0.5, ch * 0.7)
      ..cubicTo(cw * 0.7, ch * 1.2, cw * 0.9, ch * 0.8, cw * 0.95, ch * 0.6)
      ..lineTo(cw * 0.7, ch * 0.6)
      ..close();
    canvas.drawPath(bottomClaw, shadowPaint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// РИСОВАЛЬЩИК РЕЧЕВЫХ ПУЗЫРЕЙ ДЛЯ КОМИКСА ШЕРИФА (С ХВОСТИКАМИ СНИЗУ)
class ComicBubblePainter extends CustomPainter {
  final double tailX; // Позиция хвостика по оси X
  ComicBubblePainter({required this.tailX});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final borderPaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.8;

    final path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(10)));
    
    // Хвостик облачка указывает строго вниз на макушку говорящего персонажа!
    double sx = size.width * tailX;
    path.moveTo(sx - 5, size.height);
    path.lineTo(sx, size.height + 8);
    path.lineTo(sx + 5, size.height);

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ПОЛНОСТЬЮ ЗАМЕНИ СТАРЫЙ МЕТОД _buildComicFrame НА ЭТОТ КОРРЕКТНЫЙ:
Widget _buildComicFrame({required Widget child, required bool isRoom}) {
  return Container(
    decoration: BoxDecoration(
      // Если это кабинет (isRoom = true) — красим в бежевый, если луг (isRoom = false) — в яркое небо
      color: isRoom ? const Color(0xFFD7CCC8) : Colors.blue.shade300,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.black, width: 3.5),
      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 4))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          // ЕСЛИ ЭТО ЛУГ (ВТОРАЯ СТРАНИЦА): Отрисовываем солнце, облака и сочную траву луга в основании
          if (!isRoom) ...[
            // Яркое круглое солнце в углу кадра
            Positioned(top: -15, right: -15, child: Container(width: 50, height: 50, decoration: const BoxDecoration(color: Color(0xFFFFF176), shape: BoxShape.circle))),
            // Облака на небе
            Positioned(top: 15, left: 10, child: Icon(Icons.cloud_rounded, size: 24, color: Colors.white.withOpacity(0.5))),
            Positioned(top: 30, right: 35, child: Icon(Icons.cloud_rounded, size: 20, color: Colors.white.withOpacity(0.5))),
            // Сочный зеленый луг в самом низу кадра
            Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 35, color: const Color(0xFF4CAF50))),
          ],
          
          // ЕСЛИ ЭТО КАБИНЕТ (ПЕРВАЯ СТРАНИЦА): Рисуем только коричневый деревянный пол кабинета
          if (isRoom)
            Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 16, color: const Color(0xFF8D6E63))),
            
          child, // Поверх фона накладываются сами персонажи и диалоги
        ],
      ),
    ),
  );
}
