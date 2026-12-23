import 'package:shared_preferences/shared_preferences.dart';

class AppStrings {
  static String currentLang = 'ru'; // 'ru' или 'en'

  // Загружаем сохранённый язык при старте игры
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    currentLang = prefs.getString('game_language') ?? 'ru';
  }

  // Переключаем и сохраняем язык на диск
  static Future<void> setLanguage(String langCode) async {
    currentLang = langCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('game_language', langCode);
  }

  // Главный метод получения текста по ключу
  static String get(String key) {
    return _localizedValues[key]?[currentLang] ?? _localizedValues[key]?['ru'] ?? key;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    // =========================================================================
    // ГЛАВНОЕ МЕНЮ И НАСТРОЙКИ
    // =========================================================================
    'menu_levels': {'ru': 'УРОВНИ', 'en': 'LEVELS'},
    'menu_achievements': {'ru': 'ДОСТИЖЕНИЯ', 'en': 'ACHIEVEMENTS'},
    'menu_extra': {'ru': 'ДОПОЛНИТЕЛЬНО', 'en': 'EXTRAS'},
    'menu_settings': {'ru': 'НАСТРОЙКИ', 'en': 'SETTINGS'},
    
    'settings_volume': {'ru': 'ГРОМКОСТЬ ЗВУКА', 'en': 'SOUND VOLUME'},
    'settings_language': {'ru': 'ЯЗЫК ИГРЫ', 'en': 'LANGUAGE'},
    'settings_controls': {'ru': 'УПРАВЛЕНИЕ (6 УРОВЕНЬ)', 'en': 'CONTROLS (LEVEL 6)'},
    'btn_back': {'ru': 'НАЗАД', 'en': 'BACK'},

    'settings_input_mode': {'ru': 'РЕЖИМ УПРАВЛЕНИЯ', 'en': 'INPUT MODE'},
    'input_touch': {'ru': 'СЕНСОР (ПАЛЕЦ)', 'en': 'TOUCH'},
    'input_keyboard': {'ru': 'КЛАВИАТУРА (W / S / ПРОБЕЛ)', 'en': 'KEYBOARD (W / S / SPACE)'},

        // =========================================================================
    // ПОШАГОВОЕ ОБУЧЕНИЕ ПРИ ПЕРВОМ ЗАХОДЕ (ONBOARDING)
    // =========================================================================
    'tut_title': {
      'ru': 'ОБУЧЕНИЕ',
      'en': 'TUTORIAL',
    },
    'tut_btn_next': {
      'ru': 'ДАЛЬШЕ',
      'en': 'NEXT',
    },
    'tut_btn_skip': {
      'ru': 'ПРОПУСТИТЬ ОБУЧЕНИЕ',
      'en': 'SKIP TUTORIAL',
    },
    'tut_btn_got_it': {
      'ru': 'Я ПОНЯЛ',
      'en': 'GOT IT',
    },
    'tut_step2_text': {
      'ru': 'В игре 6 уровней. Механика первого уровня заключается в выстреливании птиц из рогатки в свиней, которые сидят в своей крепости. Цель — убить всех свиней. Также в игре есть вкладка «Достижения», в которой располагаются достижения. Поиграть в первый уровень можно в меню уровней.',
      'en': 'There are 6 levels in the game. The mechanics of the first level consist of launching birds from a slingshot at pigs sitting in their fortress. The goal is to defeat all the pigs. There is also an Achievements tab where your awards are stored. You can play the first level in the Levels menu.',
    },
    'tut_step3_text': {
      'ru': 'При нажатии на иконку уровня можно в него поиграть. Подробнее об уровнях можно узнать во вкладке «?» под уровнем. Удачи!',
      'en': 'Tap on a level icon to play it. You can learn more about each level in the "?" tab below the level. Good luck!',
    },

        'lvl2_help_title': {
      'ru': 'УРОВЕНЬ 2 — ОБЗОР КАМЕРЫ',
      'en': 'LEVEL 2 — CAMERA PANNING',
    },
    'lvl2_help_body': {
      'ru': 'Перед вами всё то же самое, что и на Уровне 1, но крепость свиней расположена дальше.\n\n'
            '• Обзор карты: Чтобы увидеть крепость свиней, проведите пальцем по экрану справа налево (сделайте свайп влево). Чтобы вернуться обратно к рогатке — проведите пальцем в обратную сторону.',
      'en': 'Everything here works just like Level 1, except the pigs\' fortress is further away.\n\n'
            '• Camera View: To see the pigs\' fortress, swipe across the screen from right to left. Swipe back to return to the slingshot.',
    },
    'lvl3_help_title': {
      'ru': 'УРОВЕНЬ 3 — КАМЕННЫЙ ЩИТ',
      'en': 'LEVEL 3 — STONE SHIELD',
    },
   'lvl3_help_body': {
      'ru': 'Всё то же самое, что и на Уровне 2, только перед основной крепостью свиней появляется дополнительная каменная постройка-щит.\n\n'
            '• Тактика: Сначала проломите каменное укрытие спереди, чтобы расчистить путь и добраться до основной крепости со свиньями.',
      'en': 'Everything is the same as Level 2, except an additional stone shield structure stands in front of the main pigs\' fortress.\n\n'
            '• Tactics: First break through the front stone barrier to clear the path and reach the main pigs\' fortress.',
    },
    'lvl4_help_title': {
      'ru': 'УРОВЕНЬ 4 — БРОНИРОВАННОЕ СТЕКЛО',
      'en': 'LEVEL 4 — ARMORED GLASS',
    },
    'lvl4_help_body': {
      'ru': 'Всё то же самое, что и на Уровне 3, но с новой механикой: постройка-щит со свиньёй внутри сделана из сверхпрочного бронированного стекла.\n\n'
            '• Новая механика: Чтобы сломать это стекло, запустите птицу рядом с деревянным полукругом в небе — птица притянется к нему, возьмёт кое-что из него и разнесёт бронированное стекло вдребезги!\n\n'
            'А вот что именно возьмёт птица — вы узнаете в комиксе перед началом уровня.',
      'en': 'Everything is the same as Level 3, plus a brand-new mechanic: the front shield structure hiding a pig is made of heavy armored glass.\n\n'
            '• New Mechanic: To shatter this glass, launch a bird near the wooden semicircle in the sky — the bird will pull toward it, grab something from inside, and smash right through the armored glass!\n\n'
            'As for what the bird grabs — you\'ll find out in the pre-level comic.',
    },

    // =========================================================================
    // СПРАВКА ПО УРОВНЯМ (КНОПКА «?» ПОД УРОВНЯМИ)
    // =========================================================================
    'lvl_help_close': {
      'ru': 'ПОНЯТНО',
      'en': 'GOT IT',
    },
    'lvl1_help_title': {
      'ru': 'УРОВЕНЬ 1 — САМЫЙ ЛЁГКИЙ',
      'en': 'LEVEL 1 — THE EASIEST',
    },
    'lvl1_help_body': {
      'ru': '• Управление: Чтобы выстрелить, натяните рогатку с птицей, прицельтесь по траектории (она нарисована белыми точками) и отпустите.\n\n'
            '• Пауза: В правом верхнем углу расположена кнопка паузы. Там откроется меню с тремя кнопками: «Продолжить» (возвращает обратно в игру), «Заново» (перезапускает уровень) и «В меню» (выход в меню уровней).\n\n'
            '• Победа и звёзды: Чтобы победить, убейте всех свиней на уровне. Для перехода на следующий уровень нужно набрать минимум 2 звезды. Звёзды выдаются за набранные очки (Score) — для каждой звезды требуется своё количество очков.\n\n'
            '• Оверлей победы (3 кнопки):\n'
            '  1. Домик — выход в меню уровней.\n'
            '  2. Круговая стрелка — перезапуск уровня.\n'
            '  3. Стрелка вправо (вперёд) — если набрано 2 или 3 звезды, переводит на следующий уровень; если 0 или 1 звезда — перезапускает текущий уровень.\n\n'
            '• Оверлей поражения (2 кнопки): Домик и круговая стрелка.',
      'en': '• Controls: To shoot, pull back the slingshot with the bird, aim along the trajectory (shown as white dots), and release.\n\n'
            '• Pause: There is a pause button in the top right corner. It opens a menu with three buttons: "Resume" (returns to the game), "Restart" (restarts the level), and "Main Menu" (exits to the level selection screen).\n\n'
            '• Victory & Stars: Defeat all the pigs on the level to win. To unlock the next level, you need at least 2 stars. Stars are awarded based on your Score — each star requires a specific score threshold.\n\n'
            '• Victory Overlay (3 buttons):\n'
            '  1. Home — exit to the level menu.\n'
            '  2. Circular Arrow — restart the level.\n'
            '  3. Right Arrow (Next) — if you earned 2 or 3 stars, advances to the next level; if 0 or 1 star, restarts the current level.\n\n'
            '• Defeat Overlay (2 buttons): Home and Circular Arrow.',
    },
    
        'lvl5_help_title': {
      'ru': 'УРОВЕНЬ 5 — ШТОРМОВАЯ ЦИТАДЕЛЬ',
      'en': 'LEVEL 5 — STORM CITADEL',
    },
    'lvl5_help_body': {
      'ru': 'Всё то же самое, как и на Уровне 3, только защитное здание спереди стало высокой стеной из каменных балок.\n\n'
            '• Новая атмосфера: Главное отличие от всех предыдущих уровней — резкая смена погоды (гроза, ливень и вспышки молний).\n\n'
            '• Подсказка: В комиксе перед началом уровня можно приближать экран двумя пальцами (зумить), чтобы рассмотреть мелкие детали.',
      'en': 'Everything works just like Level 3, except the front defensive building is now a tall wall of stone beams.\n\n'
            '• New Weather: The main difference from previous levels is the dramatic weather change (thunderstorm, heavy rain, and lightning flashes).\n\n'
            '• Tip: In the pre-level comic, you can pinch-to-zoom the screen to inspect small details.',
    },
    'lvl6_help_title': {
      'ru': 'УРОВЕНЬ 6 — БОСС: ДОН МОЛЛЮСК',
      'en': 'LEVEL 6 — BOSS: DON MOLLUSK',
    },
        'lvl6_help_body': {
      'ru': 'Этот уровень не похож ни на один другой в игре: здесь нет луга, перед вами боевая арена.\n\n'
            '• Цель и атака по боссу: Победить Дона Моллюска (у него 8 HP). Ударить босса можно только в двух случаях: после серии из 3 атак, когда у него наступает отдышка (над головой кружатся звёзды), или один раз после принятия синей капсулы — даже если босс не в отдышке (после этого удара эффект капсулы заканчивается). Учтите, что в режиме ярости герой не бессмертен — уворачивайтесь от атак! Если коснуться босса в обычный момент (не в отдышке и без заряда капсулы) — вы потеряете 1 сердце!\n\n'
            '• Атаки босса: Дон Моллюск бьёт клешнями и щупальцами. Если он начинает крутить клешнёй — удар пойдёт по верху (оставайтесь на земле). Если крутит щупальцем — удар пойдёт по низу (перепрыгивайте). Каждое попадание отнимает 1 сердце.\n\n'
            '• Свиньи-камикадзе и капли: Босс выпускает свиней с бомбами, идущих по прямой (перепрыгивайте их), а также кидает вязкие капли, в которых герой замедляется.\n\n'
            '• Лужи крови и капсула: При потере сердца на полу появляется лужа крови шерифа — пробегая по ней, вы ускоряетесь. Наверху периодически появляется синяя капсула: подберите её в прыжке, чтобы получить +1 сердце, ускорение и возможность нанести 1 удар по боссу не во время отдышки.\n\n'
            '• Кровавый режим: Когда у босса остаётся меньше 5 HP (4 HP и ниже), арена краснеет, босс атакует быстрее и выпускает сразу две свиньи с бомбами с обеих сторон!\n\n'
            '• Управление: В Настройках можно выбрать сенсорные кнопки или клавиатуру ПК (W — вперёд, S — назад, Пробел — прыжок), а в сенсорном режиме — настроить расположение и размер кнопок под себя.',
      'en': 'This level is unlike any other in the game: instead of a meadow, you fight in a boss arena.\n\n'
            '• Goal & Attacking the Boss: Defeat Don Mollusk (8 HP). You can only damage the boss in two cases: after a series of 3 attacks when he gets dizzy (stars spin above his head), or once after taking a blue capsule — even when the boss is not dizzy (the capsule charge ends right after that hit). Note that Rage Mode does not make you invincible — keep dodging attacks! Touching the boss at any other time costs you 1 heart!\n\n'
            '• Boss Attacks: Don Mollusk strikes with claws and tentacles. Spinning a claw means a high attack (stay on the ground). Spinning a tentacle means a low sweep (jump over it). Each hit costs 1 heart.\n\n'
            '• Bomb Pigs & Drops: The boss sends bomb pigs marching straight across (jump over them) and spits sticky drops that slow you down.\n\n'
            '• Blood Pools & Capsule: Losing a heart leaves a sheriff blood pool on the floor that boosts your speed. A blue capsule occasionally spawns near the ceiling — jump to grab it for +1 heart, a speed boost, and 1 free strike on the boss outside his dizzy phase.\n\n'
            '• Blood Mode: Below 5 HP (4 HP or less), the arena turns crimson, the boss attacks faster, and two bomb pigs spawn from both sides at once!\n\n'
            '• Controls: In Settings, you can choose Touch controls or PC Keyboard (W — forward, S — back, Space — jump), and customize the position and size of the touch buttons.',
    },



    // =========================================================================
    // КОМИКС 1 УРОВНЯ (SHERIFF COMIC SCREEN)
    // =========================================================================
    'c1_title_p1': {
      'ru': 'ИСТОРИЯ ШЕРИФА',
      'en': 'THE STORY OF SHERIFF',
    },
    'c1_title_p2': {
      'ru': 'ИСТОРИЯ ШЕРИФА: НА ЛУГУ',
      'en': 'SHERIFF\'S STORY: IN THE MEADOW',
    },
    'btn_forward': {
      'ru': 'ВПЕРЁД',
      'en': 'NEXT',
    },
    'btn_lets_go': {
      'ru': 'ПОГНАЛИ!',
      'en': 'LET\'S GO!',
    },
    'c1_p1_f1': {
      'ru': 'Обычное мирное дежурство в округе... Кофе отличный.',
      'en': 'Just another peaceful patrol in the county... Great coffee.',
    },
    'c1_p1_f2': {
      'ru': 'Шериф, беда! На лугах птиц завелись зелёные свиньи под предводительством Дона Молюска! Они грабят наши склады с виагрой!',
      'en': 'Sheriff, trouble! Green pigs led by Don Mollusk invaded the bird meadows! They are looting our Viagra warehouses!',
    },
    'c1_p1_f3': {
      'ru': 'Пора расхлебать это дерьмо и проучить этих свиней!',
      'en': 'Time to clean up this mess and teach those pigs a lesson!',
    },
    'c1_p2_f1': {
      'ru': 'Так... Следы ведут сюда. Ошмётки упаковок повсюду. Свиньи где-то рядом...',
      'en': 'So... The tracks lead here. Torn wrappers everywhere. The pigs must be close...',
    },
    'c1_p2_f2_vanya1': {
      'ru': 'Я нашёл вас!',
      'en': 'Found you!',
    },
    'c1_p2_f2_pigs': {
      'ru': 'О, Шериф припёрся! Ну что, таблеточки-то тю-тю! Наш босс станет бессмертным, и ты нас ни за что не достанешь - мы построили неприступную крепость!',
      'en': 'Oh, the Sheriff showed up! Well, your pills are gone! Our boss will become immortal, and you\'ll never reach us — we built an impregnable fortress!',
    },
    'c1_p2_f2_vanya2': {
      'ru': 'Вы совершили главную ошибку в жизни, зайдя на луг птиц и начав воровать мои таблетки!',
      'en': 'You made the biggest mistake of your life stepping onto the bird meadow and stealing my pills!',
    },
    'c1_p2_f3': {
      'ru': 'Посмотрим, какую крепость вы построили!',
      'en': 'Let\'s see what kind of fortress you built!',
    },
        // =========================================================================
    // ЭКРАН УРОВНЕЙ И ДОПОЛНИТЕЛЬНО
    // =========================================================================
    'levels_title': {'ru': 'УРОВНИ', 'en': 'LEVELS'},
    'btn_play_offline': {'ru': 'ИГРАТЬ В ОФФЛАЙНЕ', 'en': 'PLAY OFFLINE'},

    // =========================================================================
    // ЭКРАН ДОСТИЖЕНИЙ (ACHIEVEMENTS)
    // =========================================================================
    'ach_title': {'ru': 'МЕНЮ ДОСТИЖЕНИЙ', 'en': 'ACHIEVEMENTS'},
    'ach_1_title': {'ru': 'Первая Кровь', 'en': 'First Blood'},
    'ach_1_desc': {
      'ru': 'Убей самую первую\nсвинью на 1 уровне',
      'en': 'Defeat the very first\npig on Level 1',
    },
    'ach_2_title': {'ru': 'Снайпер', 'en': 'Sniper'},
    'ach_2_desc': {
      'ru': 'Пройди любой уровень,\nпотратив всего 1 птицу',
      'en': 'Beat any level\nusing only 1 bird',
    },
    'ach_3_title': {'ru': 'Триумф', 'en': 'Triumph'},
    'ach_3_desc': {
      'ru': 'Пройди все 5 уровней\nна максимальные 3 звезды',
      'en': 'Complete all 5 levels\nwith 3 stars',
    },
    'ach_4_title': {'ru': 'Кровожадная месть', 'en': 'Bloodthirsty Revenge'},
    'ach_4_desc': {
      'ru': 'Ты раскрыл тайну\nскрытого сундука!',
      'en': 'You uncovered the secret\nof the hidden chest!',
    },
    'ach_5_title': {'ru': 'Новый опыт', 'en': 'New Experience'},
    'ach_5_desc': {
      'ru': 'Во вкладке дополнительно\nоткройте игру ivandrop',
      'en': 'Open the ivandrop game\nin the Extras tab',
    },
  'victory_title': {
      'ru': 'Ты победил, красавчик!',
      'en': 'You won, handsome!',
    },
    'final_score': {
      'ru': 'ИТОГОВЫЙ СЧЁТ',
      'en': 'FINAL SCORE',
    },
    'ach_unlocked_title': {
      'ru': 'ДОСТИЖЕНИЕ РАЗБЛОКИРОВАНО!',
      'en': 'ACHIEVEMENT UNLOCKED!',
    },
    'ach_unlocked_desc': {
      'ru': 'Загляни в меню достижений на главном экране!',
      'en': 'Check the achievements menu on the main screen!',
    },
    'pause_title': {
      'ru': 'ПАУЗА',
      'en': 'PAUSED',
    },
    'btn_resume': {
      'ru': 'ПРОДОЛЖИТЬ',
      'en': 'RESUME',
    },
    'btn_restart': {
      'ru': 'ЗАНОВО',
      'en': 'RESTART',
    },
    'btn_to_menu': {
      'ru': 'В МЕНЮ',
      'en': 'MAIN MENU',
    },
    'game_over_text': {
      'ru': 'ПТИЦЫ КОНЧИЛИСЬ!\nМАКСИМ ПОБЕДИЛ!',
      'en': 'OUT OF BIRDS!\nMAKSIM WINS!',
    },
    'poster_wanted': {
      'ru': 'РАЗЫСКИВАЕТСЯ',
      'en': 'WANTED',
    },
    'poster_name': {
      'ru': 'ДОН МОЛЛЮСК',
      'en': 'DON MOLLUSK',
    },
    'poster_reward': {
      'ru': 'НАГРАДА',
      'en': 'REWARD',
    },
        // =========================================================================
    // ПРЕДЫСТОРИЯ 4 УРОВНЯ (COMIC INTRO SCREEN)
    // =========================================================================
    'c4_title': {
      'ru': 'ПРЕДЫСТОРИЯ УРОВНЯ 4',
      'en': 'LEVEL 4 BACKSTORY',
    },
    'c4_f1_pigs': {
      'ru': 'Шериф уже близко к замку нашего босса. Надо что-то придумать! Сделаем крепость из бронированного стекла. Тогда он точно не сможет её сломать!',
      'en': 'Sherrif is getting close to our boss\'s castle. We need a plan! Let\'s build a fortress out of armored glass. He\'ll never break through it!',
    },
    'c4_f2_vanya': {
      'ru': 'Ах вот вы что задумали!',
      'en': 'Aha, so that\'s your plan!',
    },
    'c4_f3_vanya': {
      'ru': 'А у меня вот это есть',
      'en': 'Well, I\'ve got this!',
    },
    'c4_pill_label': {
      'ru': 'ВИАГРА',
      'en': 'VIAGRA',
    },

    // =========================================================================
    // КОМИКС 6 УРОВНЯ: ЛОГОВО ДОНА МОЛЛЮСКА (LEVEL 6 COMIC SCREEN)
    // =========================================================================
    'c6_title': {
      'ru': 'ГЛАВА VI: ЛОГОВО ДОНА МОЛЛЮСКА',
      'en': 'CHAPTER VI: DON MOLLUSK\'S LAIR',
    },
    'c6_f1_vanya': {
      'ru': 'Дон Молюск! Все твои свиньи убиты! Где же ты спрятался, выйди ко мне.',
      'en': 'Don Mollusk! All your pigs are defeated! Where are you hiding, come out and face me.',
    },
    'c6_f2_steps': {
      'ru': 'ШАГИ ИЗ ТЕМНОТЫ...',
      'en': 'FOOTSTEPS FROM THE DARKNESS...',
    },
    'c6_choice_1': {
      'ru': 'Вот ты где! Сдавайся чудовище! Твоё время пришло!',
      'en': 'There you are! Surrender, monster! Your time has come!',
    },
    'c6_choice_2': {
      'ru': 'Давай по-хорошему. отдай Древний Тотем Гнева, оставь склады с таблетками в покое и уйди слуга птиц навсегда.',
      'en': 'Let\'s do this the easy way. Hand over the Ancient Totem of Wrath, leave the pill warehouses alone, and leave the birds\' lands forever.',
    },
    'c6_don_reply_1': {
      'ru': 'Хрю-ха-ха! Сдаться тебе? Жалкая птица! Не на того напал!',
      'en': 'Oink-ha-ha! Surrender to you? Pathetic bird! You picked the wrong foe!',
    },
    'c6_don_reply_2': {
      'ru': 'По-хорошему? Ты слишком вежлив для птицы, потерявшей способность летать. Этим предметом мы лишили ваш род неба! И ты думаешь, я отдам его просто так?',
      'en': 'The easy way? You\'re too polite for a flightless bird. With this artifact we robbed your kind of the skies! And you think I\'ll just hand it over?',
    },
    'c6_select_prompt': {
      'ru': 'ВЫБЕРИТЕ ОТВЕТ ШЕРИФА ДЛЯ ПРОДОЛЖЕНИЯ СЮЖЕТА',
      'en': 'CHOOSE THE SHERIFF\'S REPLY TO CONTINUE',
    },
    'btn_next': {
      'ru': 'ДАЛЬШЕ',
      'en': 'NEXT',
    },
        // =========================================================================
    // КОМИКС 5 УРОВНЯ: ГЕНЕРАЛ СВИНОМАТКИН (SVINOMATKIN COMIC SCREEN)
    // =========================================================================
    'c5_title_p1': {
      'ru': 'ГЛАВА V: ПОДСТУПЫ К ЦИТАДЕЛИ',
      'en': 'CHAPTER V: APPROACH TO THE CITADEL',
    },
    'c5_title_p2': {
      'ru': 'ГЛАВА V: ПОСЛЕДНИЙ РУБЕЖ',
      'en': 'CHAPTER V: THE LAST STAND',
    },
    'btn_to_battle': {
      'ru': 'В БОЙ!',
      'en': 'TO BATTLE!',
    },
    'c5_p1_f1': {
      'ru': 'Вот я и дошёл до замка Дона Молюска!',
      'en': 'I\'ve finally reached Don Mollusk\'s castle!',
    },
    'c5_p1_f2_vanya': {
      'ru': 'Все твои братья разбиты! Ты остался один! Уйди с дороги, я иду к твоему боссу!',
      'en': 'All your brothers are defeated! You\'re the last one left! Step aside, I\'m coming for your boss!',
    },
    'c5_p1_f2_gen': {
      'ru': 'Хрю-ха-ха! Шериф-младший, ты слишком далеко зашёл, но здесь твой путь закончится! Дон Молюск доверил мне охранять подступы к его замку, и я не сделаю ни шагу назад!',
      'en': 'Oink-ha-ha! Sheriff Junior, you\'ve come too far, and your journey ends right here! Don Mollusk entrusted me to guard his castle gates, and I won\'t take a single step back!',
    },
    'c5_p1_f3_vanya': {
      'ru': 'Стоп, шериф-младший? Погоди-ка, кого-то ты мне напоминаешь... Ах, это ты Генерал Свиноматкин! Это ты, сорок лет назад обманул моего деда - великого шерифа-старшего! Ты ослепил его дымовой завесой и выкрал Древний Тотем Гнева, как же я мог забыть про это, ну ничего я сегодня заберу тотем у свиней и освобожу луг птиц!',
      'en': 'Wait, Sheriff Junior? Hold on, you look familiar... Ah, it\'s you, General Svinomatkin! Forty years ago you tricked my grandfather, the great Sheriff Senior! You blinded him with a smokescreen and stole the Ancient Totem of Wrath! Today I\'ll take it back and free the bird meadow!',
    },
    'c5_p1_f3_gen': {
      'ru': 'О да, я помню твоего деда! Он был силён, но слишком доверчив! Без Тотема Гнева ваш род навсегда потерял способность парить в небесах. Вы упали на землю и стали бессильными! А наш босс забрал тотем себе!',
      'en': 'Oh yes, I remember your grandfather! He was strong, yet far too trusting! Without the Totem of Wrath, your kind lost the skies forever. You fell to the earth, powerless! And our boss claimed the totem for himself!',
    },
    'c5_p2_f1_vanya': {
      'ru': 'Сегодня тотем вернётся обратно к птицам, и все свиньи в страхе сбегут с луга птиц!',
      'en': 'Today the totem returns to the birds, and all pigs will flee the meadow in terror!',
    },
    'c5_p2_f1_gen': {
      'ru': 'Вот это у тебя фантазии, постоянно повторяешь про луг и тотем! Что осталась детская травма? Хрю-ха-ха!',
      'en': 'What a wild imagination, always babbling about the meadow and the totem! Still got childhood trauma? Oink-ha-ha!',
    },
    'c5_p2_f2_vanya': {
      'ru': 'Свиноматкин, ты уже прожил своё, я сейчас разнесу твою крепость в щепки, и про травмы ты будешь говорить служа птицам!',
      'en': 'Svinomatkin, your time is up! I\'ll smash your fortress to splinters, and you\'ll be whining about trauma while serving the birds!',
    },
    'c5_p2_f2_gen': {
      'ru': 'Я построил крепость из двойного камня, ты ни за что её не сломаешь!',
      'en': 'I built this fortress out of double stone—you\'ll never break through it!',
    },
    'c5_p2_f3': {
      'ru': 'Настало время последнего боя!',
      'en': 'It\'s time for the final battle!',
    },
        // =========================================================================
    // ПЛОХАЯ ЛИНИЯ 6 УРОВНЯ И КОНЦОВКА «ДЕЛО №06» (LEVEL 6 BAD ROUTE)
    // =========================================================================
    'c6_bad_f1_vanya': {
      'ru': 'Все свиньи разбиты, ты остался один! Тебе не скрыться за стенами замка, чудовище!',
      'en': 'All your pigs are crushed, you\'re on your own! You can\'t hide behind these castle walls, monster!',
    },
    'c6_bad_f1_don': {
      'ru': 'Скрыться? Хрю-ха-ха! Глупая птица, я сам привёл тебя сюда. Я наблюдал за тобой каждую секунду! Я видел, как ты сидел в кабинете, как ты стрелял из рогатки, как ты общался со Свиноматкиным! Эх, славный был воин... Теперь ты понял, что я ждал тебя здесь и вот ты пришёл!',
      'en': 'Hide? Oink-ha-ha! Foolish bird, I led you here myself. I watched your every move! I saw you in your office, firing that slingshot, talking to Svinomatkin! Ah, what a fine warrior he was... Now you see I was waiting for you all along!',
    },
    'c6_bad_f2_vanya': {
      'ru': 'Вот это у тебя план! Ничего сейчас он будет разрушен, как и твой замок и тотем гнева вместе с лугом придёт обратно птицам!',
      'en': 'What a grand plan! Too bad it\'s about to crumble along with your castle, and the Totem of Wrath and the meadow will return to the birds!',
    },
    'c6_bad_f2_don': {
      'ru': 'Разрушишь замок? Маленькая птица разгневалась. Как и твой дед сорок лет назад!',
      'en': 'Destroy my castle? The little bird is angry. Just like your grandfather forty years ago!',
    },
    'c6_bad_f3_don': {
      'ru': 'Хрю-ха-ха! Я так и думал! Жалкая птица!',
      'en': 'Oink-ha-ha! Just as I thought! Pathetic bird!',
    },
    'btn_end': {
      'ru': 'КОНЕЦ',
      'en': 'THE END',
    },
    'bad_end_game_over': {
      'ru': 'КОНЕЦ ИГРЫ',
      'en': 'GAME OVER',
    },
    'bad_end_case_06': {
      'ru': 'Дело №06: Шериф объявлен пропавшим без вести на лугу свиней. Расследование прекращено.',
      'en': 'Case #06: The Sheriff has been declared missing in the pigs\' meadow. Investigation closed.',
    },
    'btn_levels_menu': {
      'ru': 'В МЕНЮ УРОВНЕЙ',
      'en': 'LEVEL SELECT',
    },
    'bad_end_case_07': {
      'ru': 'Дело №07: Шериф объявлен пропавшим без вести на лугу свиней. Расследование прекращено.',
      'en': 'Case #07: The Sheriff has been declared missing in the pigs\' meadow. Investigation closed.',
    },
        // =========================================================================
    // ХОРОШАЯ ЛИНИЯ И ГЕЙМПЛЕЙ 6 УРОВНЯ (LEVEL 6 GOOD ROUTE SCREEN)
    // =========================================================================
    'c6_good_f1_vanya': {
      'ru': 'Твоя власть на лугу птиц окончена, Моллюск. Отдай тотем гнева, освободи луг и мы закончим это.',
      'en': 'Your reign over the bird meadow is over, Mollusk. Hand over the Totem of Wrath, free the meadow, and let\'s end this.',
    },
    'c6_good_f1_don': {
      'ru': 'Ты слишком самоуверен для того, кто ползает по земле! Жалкая птица. Я следил за тобой с самого первого дня твоего путешествия, видел все твои битвы, я думал ты прибежишь сюда в ярости!',
      'en': 'You\'re far too cocky for someone crawling in the dirt! Pathetic bird. I\'ve watched you since day one of your journey, seen all your battles—I thought you\'d charge in here blind with rage!',
    },
    'c6_good_f2_vanya': {
      'ru': 'Я видел все твои знаки и тени. Но они меня не напугали, а лишь привели к твоей двери. Твой план провалился.',
      'en': 'I saw all your signs and shadows. They didn\'t scare me—they just led me straight to your door. Your plan has failed.',
    },
    'c6_good_f2_don': {
      'ru': 'Ах ты наглая птица! Ты думаешь, раз выжил и разрушил все постройки, то сможешь одолеть меня?! Хрю-выкуси!',
      'en': 'Why, you insolent bird! You think just because you survived and smashed a few forts, you can defeat me?! Oink—in your dreams!',
    },
    'c6_good_f3_vanya': {
      'ru': 'Похоже твой замок разваливается сам, Моллюск! Ничего, сейчас я его доломаю и убью тебя!',
      'en': 'Looks like your castle is crumbling on its own, Mollusk! No worries, I\'ll finish tearing it down along with you!',
    },
    'lvl6_boss_defeated': {
      'ru': 'ТЫ УБИЛ БОССА!',
      'en': 'YOU DEFEATED THE BOSS!',
    },
    'lvl6_sheriff_defeated': {
      'ru': 'ШЕРИФ ПОВЕРЖЕН',
      'en': 'SHERIFF DEFEATED',
    },
    'lvl6_no_lives': {
      'ru': 'У вас закончились жизни...',
      'en': 'You ran out of lives...',
    },
        // =========================================================================
    // ФИНАЛЬНЫЙ КОМИКС (LEVEL 6 VICTORY COMIC SCREEN)
    // =========================================================================
    'c6_vic_title': {
      'ru': 'ФИНАЛ: ТРИУМФ ШЕРИФА',
      'en': 'FINALE: SHERIFF\'S TRIUMPH',
    },
    'c6_vic_f1': {
      'ru': 'Всё кончено, Моллюск. Тотем наш. Наш род возвращается в небо!',
      'en': 'It\'s over, Mollusk. The totem is ours. Our kind returns to the skies!',
    },
    'c6_vic_f2': {
      'ru': 'Я смог сделать это, я победил Его! Наконец-то на лугу птицам можно вдохнуть полной грудью!',
      'en': 'I did it, I defeated Him! Finally, the birds in the meadow can breathe freely again!',
    },
    'c6_vic_f3': {
      'ru': 'Спустя столько лет птицы снова в небе! Полечу-ка я в свой любимый кабинет!',
      'en': 'After all these years, the birds are back in the sky! Time to fly back to my favorite office!',
    },
    'c6_vic_f6_tv': {
      'ru': 'Пора расхлебать это дерьмо и... что-то мне это напоминает',
      'en': 'Time to clean up this mess and... why does this feel so familiar?',
    },
        // =========================================================================
    // ТИТРЫ И КОНЦОВКИ (GOOD & TRUE ENDING SCREENS)
    // =========================================================================
    'end_thanks': {
      'ru': 'Спасибо за прохождение игры!\nНадеюсь, увидимся снова!',
      'en': 'Thanks for playing the game!\nHope to see you again!',
    },
    'stat_birds': {
      'ru': 'Запущено птиц из рогатки:',
      'en': 'Birds launched from slingshot:',
    },
    'stat_pills': {
      'ru': 'Потрачено капсул Виагры:',
      'en': 'Viagra capsules consumed:',
    },
    'stat_pigs': {
      'ru': 'Убито зелёных свиней:',
      'en': 'Green pigs defeated:',
    },
    'good_end_mark': {
      'ru': 'КОНЕЦ?',
      'en': 'THE END?',
    },
    'true_end_mark': {
      'ru': 'КОНЕЦ.',
      'en': 'THE END.',
    },
    'btn_to_main_menu': {
      'ru': 'В ГЛАВНОЕ МЕНЮ',
      'en': 'TO MAIN MENU',
    },
        // =========================================================================
    // РЕДАКТОР УПРАВЛЕНИЯ (CONTROLS EDITOR SCREEN)
    // =========================================================================
    'ctrl_hint': {
      'ru': 'ПЕРЕТАСКИВАЙТЕ КНОПКИ ПАЛЬЦЕМ ПО ЭКРАНУ',
      'en': 'DRAG BUTTONS ACROSS THE SCREEN WITH YOUR FINGER',
    },
    'ctrl_reset': {
      'ru': 'ОТКЛОНИТЬ',
      'en': 'RESET',
    },
    'ctrl_size': {
      'ru': 'РАЗМЕР КНОПОК',
      'en': 'BUTTON SIZE',
    },
    'ctrl_apply': {
      'ru': 'ПРИМЕНИТЬ',
      'en': 'APPLY',
    },
    'ctrl_left': {
      'ru': 'ВЛЕВО',
      'en': 'LEFT',
    },
    'ctrl_right': {
      'ru': 'ВПРАВО',
      'en': 'RIGHT',
    },
    'ctrl_jump': {
      'ru': 'ПРЫЖОК',
      'en': 'JUMP',
    },
    'menu_epigraph': {
      'ru': '«Не всякая победа дарит свободу»',
      'en': '"Not every victory brings freedom"',
    },
  };
}
