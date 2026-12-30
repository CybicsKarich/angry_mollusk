import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_strings.dart';

class LegalDocs {
  static void showPrivacyPolicy(BuildContext context, {bool? forceEnglish}) {
    final bool isEn = forceEnglish ?? (AppStrings.currentLang == 'en');
    final String title = isEn ? 'PRIVACY POLICY' : 'ПОЛИТИКА КОНФИДЕНЦИАЛЬНОСТИ';

    final String body = isEn
        ? '''
Effective Date: December 30, 2026
Developer: Karrick Studio
Contact Email: karrickstudio@gmail.com

1. GENERAL PROVISIONS
This Privacy Policy explains how Karrick Studio handles information in the mobile game "Angry Mollusk" (including built-in modes "IvanDrop" and "Mollusk's Garden").

2. DATA WE COLLECT AND STORE
We respect your privacy and does not collect personal data such as your name, phone number, address, contacts, photos, or GPS location.
• Local Game Data: Level progress, stars, achievements, audio/control settings, virtual balance, inventory items, and garden state are stored locally on your device memory.
• Anonymous Player ID: Upon first launch, the game generates a random 8-digit technical identifier (Player ID). It is anonymous and used only for customer support upon your request, delivering in-game gifts, and enforcing fair-play rules (banning cheaters).

3. NETWORK CONNECTIONS
Internet access is used strictly for technical purposes:
• Loading game configuration, promotional codes, developer announcements, and ban-list status from the official server configuration file.
• Synchronizing accurate network time (HTTP Date headers) to protect in-game timers from device clock manipulation.

4. NOTIFICATIONS
The game may send local device notifications (reminders when plants mature in Mollusk's Garden, when free cases open in IvanDrop, or important developer announcements). You can turn notifications off anytime in the in-game Settings or in your phone's system settings.

5. DATA DELETION & YOUR RIGHTS
You can delete all local game data and reset your Player ID at any time by clearing the app data in your Android settings or uninstalling the game.

6. CONTACT US
For any privacy questions or data inquiries, contact Karrick Studio at:
karrickstudio@gmail.com
'''
        : '''
Дата вступления в силу: 30 декабря 2026 г.
Разработчик: Karrick Studio
Почта для связи: karrickstudio@gmail.com

1. ОБЩИЕ ПОЛОЖЕНИЯ
Настоящая Политика конфиденциальности описывает, как студия Karrick Studio обрабатывает данные в мобильной игре «Angry Mollusk» (включая встроенные режимы «IvanDrop» и «Огород Моллюска»).

2. КАКИЕ ДАННЫЕ ХРАНИТ ИГРА
Мы уважаем вашу конфиденциальность и не собираем персональные данные: ФИО, номер телефона, адрес, контакты, фотографии или GPS-геолокацию.
• Локальные сохранения: прогресс уровней, звёзды, достижения, настройки звука и управления, виртуальный баланс, инвентарь и состояние грядок хранятся исключительно локально в памяти вашего устройства.
• Анонимный Player ID: при первом запуске приложение генерирует случайный 8-значный технический номер. Он не связан с вашей личностью и используется только для поддержки по вашему обращению, выдачи внутриигровых подарков по ID и соблюдения правил честной игры (блокировки нарушителей).

3. СЕТЕВЫЕ ЗАПРОСЫ
Подключение к интернету используется только для технических задач:
• Загрузка актуальных игровых настроек, серверных промокодов, объявлений разработчика и статуса блокировки.
• Сверка точного мирового времени для защиты игровых таймеров от перемотки часов устройства.

4. УВЕДОМЛЕНИЯ
Игра может отправлять локальные системные уведомления на ваше устройство (напоминания о созревании растений в «Огороде Моллюска», открытии бесплатных кейсов в «IvanDrop» и новости разработчика). Вы можете отключить уведомления в любой момент в Настройках игры или в настройках телефона.

5. УДАЛЕНИЕ ДАННЫХ И ПРАВА ПОЛЬЗОВАТЕЛЯ
Вы можете в любой момент удалить все локальные сохранения и сбросить свой Player ID, очистив данные приложения в настройках Android или удалив игру с устройства.

6. КОНТАКТЫ
По всем вопросам конфиденциальности пишите в Karrick Studio:
karrickstudio@gmail.com
''';

    _showDocModal(context, title: title, body: body, isEn: isEn);
  }

  static void showTermsOfUse(BuildContext context, {bool? forceEnglish}) {
    final bool isEn = forceEnglish ?? (AppStrings.currentLang == 'en');
    final String title = isEn ? 'TERMS OF USE (EULA)' : 'ПОЛЬЗОВАТЕЛЬСКОЕ СОГЛАШЕНИЕ';

    final String body = isEn
        ? '''
Effective Date: December 30, 2026
Developer: Karrick Studio
Contact Email: karrickstudio@gmail.com

1. ACCEPTANCE OF TERMS
By installing, launching, or playing "Angry Mollusk" (including "IvanDrop" and "Mollusk's Garden"), you accept this Terms of Use Agreement. If you do not agree with these terms, please close and uninstall the application.

2. INTELLECTUAL PROPERTY
All game code, visual artwork, characters (including Bunnyhop, Don Mollusk, Svinomatkin, Sheriff), storylines, music, and sound effects are the intellectual property of Karrick Studio. Copying, decompiling, or distributing modified versions of the game without permission is prohibited.

3. VIRTUAL ITEMS & IN-GAME CURRENCY
All currencies (\$), coins, cases, skins, plants, and rewards inside "Angry Mollusk", "IvanDrop", and "Mollusk's Garden" are purely virtual game elements for entertainment purposes only.
• Virtual items have no real-world monetary value.
• They cannot be sold, transferred, or exchanged for real money or physical goods.
• Case openings and mini-games are simulated entertainment mechanics and do not constitute gambling.

4. FAIR PLAY & PROHIBITED ACTIONS
Players are strictly prohibited from:
• Modifying game files, memory, or network traffic to alter balances, items, or progress.
• Intentionally changing device date/time to bypass in-game cooldowns and timers.
• Exploiting bugs or distributing cheats.
Karrick Studio reserves the right to restrict access to the game for any Player ID violating these rules.

5. BETA TESTING & CONFIDENTIALITY RULES
If you are participating in closed beta testing of "Angry Mollusk":
• Sharing, forwarding, uploading, or distributing the game installation file (APK) or any test materials to third parties without prior explicit agreement with the developer (Karrick Studio) is strictly prohibited.
• Any violation of this rule immediately resets all earned beta-tester points to zero and disqualifies the participant from beta-testing rewards and contests.

6. DISCLAIMER OF WARRANTIES
The game is provided "as is". Karrick Studio may update, balance, or modify game mechanics, rewards, and server configurations at any time to improve gameplay.

7. SUPPORT & CONTACT
For bug reports, beta-testing feedback, ban appeals, or questions regarding these Terms, contact us at:
karrickstudio@gmail.com
'''
        : '''
Дата вступления в силу: 30 декабря 2026 г.
Разработчик: Karrick Studio
Почта для связи: karrickstudio@gmail.com

1. ПРИНЯТИЕ УСЛОВИЙ
Устанавливая, запуская или используя игру «Angry Mollusk» (включая режимы «IvanDrop» и «Огород Моллюска»), вы принимаете настоящее Пользовательское соглашение. Если вы не согласны с его условиями, пожалуйста, закройте и удалите приложение.

2. ИНТЕЛЛЕКТУАЛЬНАЯ СОБСТВЕННОСТЬ
Весь программный код, графика, персонажи (включая Ваню Баннихопа, Дона Моллюска, Свиноматкина, Шерифа), сюжет, музыка и звуковые эффекты принадлежат студии Karrick Studio. Запрещается взлом, декомпиляция и распространение изменённых версий игры без разрешения разработчика.

3. ВИРТУАЛЬНАЯ ВАЛЮТА И ИГРОВЫЕ ПРЕДМЕТЫ
Вся внутриигровая валюта (\$), монеты, кейсы, скины, растения и награды в «Angry Mollusk», «IvanDrop» и «Огороде Моллюска» являются исключительно виртуальными игровыми элементами, созданными для развлечения.
• Виртуальные предметы не имеют реальной денежной стоимости.
• Их нельзя продать, передать или обменять на реальные деньги либо материальные ценности.
• Открытие кейсов и мини-игры являются игровой симуляцией и не являются азартными играми на деньги.

4. ПРАВИЛА ЧЕСТНОЙ ИГРЫ
Игрокам строго запрещается:
• Вмешиваться в файлы или память игры для накрутки баланса, предметов или прогресса.
• Намеренно переводить дату и время на устройстве для обхода игровых таймеров.
• Использовать уязвимости игры в корыстных целях или распространять читы.
При нарушении правил Karrick Studio вправе заблокировать доступ к игре для соответствующего Player ID.

5. ПРАВИЛА БЕТА-ТЕСТИРОВАНИЯ (ЗАКРЫТЫЙ ТЕСТ)
Если вы являетесь бета-тестером игры «Angry Mollusk»:
• Передавание установочного файла игры (APK), скриншотов или любых тестовых материалов третьим лицам без предварительного согласования с разработчиком (Karrick Studio) строго запрещено.
• В случае передачи игры третьим лицам без соглашения с разработчиком все набранные баллы бета-тестера полностью обнуляются, а участник дисквалифицируется из розыгрыша наград.

6. ОГРАНИЧЕНИЕ ОТВЕТСТВЕННОСТИ
Игра предоставляется по принципу «как есть». Разработчик вправе обновлять, изменять баланс, награды и серверные настройки игры для улучшения игрового процесса.

7. ПОДДЕРЖКА И КОНТАКТЫ
По вопросам работы игры, отчётам об ошибках бета-теста и предложениям пишите на почту:
karrickstudio@gmail.com
''';

    _showDocModal(context, title: title, body: body, isEn: isEn);
  }

  static void _showDocModal(
    BuildContext context, {
    required String title,
    required String body,
    required bool isEn,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF0E1117),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Colors.orange, width: 2.5),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 340),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(color: Colors.white24, height: 1),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    body,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      height: 1.38,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: 'karrickstudio@gmail.com'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEn ? 'Email copied!' : 'Почта скопирована!'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0288D1),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      isEn ? 'COPY EMAIL' : 'КОПИРОВАТЬ ПОЧТУ',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      isEn ? 'CLOSE' : 'ЗАКРЫТЬ',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

