import 'dart:math';
import 'package:flutter/material.dart';

class MolluskGardenScreen extends StatefulWidget {
  const MolluskGardenScreen({super.key});

  @override
  State<MolluskGardenScreen> createState() => _MolluskGardenScreenState();
}

class _MolluskGardenScreenState extends State<MolluskGardenScreen> {
  // false = Экран Огорода, true = Экран Тронного зала
  bool _isThroneRoom = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      body: _isThroneRoom ? _buildThroneRoomView() : _buildGardenView(),
    );
  }

    // =========================================================================
  // ЛОКАЦИЯ 1: ОГОРОД МОЛЛЮСКА (СОЧНАЯ ТРАВА НА ВЕСЬ ЭКРАН + ЗАБОРЧИК + ГРЯДКА С 6 ЛУНКАМИ)
  // =========================================================================
  Widget _buildGardenView() {
    final size = MediaQuery.of(context).size;

    return SizedBox.expand(
      child: Stack(
        children: [
          // 1. Эстетичный фон сочной травы на весь экран с текстурой травинок, камушков и цветов
          Positioned.fill(
            child: CustomPaint(
              painter: _GardenLawnPainter(),
            ),
          ),

          // 2. ЦЕНТРАЛЬНАЯ ВСКОПАННАЯ ГРЯДКА В ДЕРЕВЯННОЙ ОКАНТОВКЕ С 6 ЛУНКАМИ (2x3)
          Center(
            child: Container(
              width: size.width * 0.56,
              height: size.height * 0.58,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                // Деревянный садовый короб вокруг грядки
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  // Глубокая вскопанная плодородная земля с мягким внутренним затенением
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
                    // Верхний ряд: 3 лунки
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(3, (i) => _buildSoilHole(i + 1)),
                    ),
                    // Нижний ряд: 3 лунки
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(3, (i) => _buildSoilHole(i + 4)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. ВЕРХНЯЯ ПАНЕЛЬ: Кнопка НАЗАД, заголовок и баланс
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
                    child: const Text(
                      r'0.00$',
                      style: TextStyle(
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
                ),
                const SizedBox(height: 16),
                _buildSideToolButton(
                  icon: Icons.backpack_rounded,
                  label: 'РЮКЗАК (0/5)',
                  bgColor: const Color(0xFF0288D1),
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
                  label: 'ЛОПАТА',
                  bgColor: const Color(0xFF455A64),
                ),
                const SizedBox(height: 16),
                _buildSideToolButton(
                  customPainter: _WateringCanIconPainter(),
                  label: 'ЛЕЙКА',
                  bgColor: const Color(0xFF00897B),
                ),
              ],
            ),
          ),

          // 6. ВНИЗУ ПО ЦЕНТРУ: КНОПКА ПЕРЕХОДА В ТРОННЫЙ ЗАЛ
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() => _isThroneRoom = true);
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
          ),
        ],
      ),
    );
  }


  // Одна лунка в земле
  Widget _buildSoilHole(int index) {
    return Container(
      width: 74,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: const Color(0xFF261612), width: 2.5),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF2B1914),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  // Боковая кнопка (Магазин, Рюкзак, Лопата, Лейка)
  Widget _buildSideToolButton({
    IconData? icon,
    CustomPainter? customPainter,
    required String label,
    required Color bgColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 4)),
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
            color: Colors.black.withValues(alpha: 0.78),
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
    );
  }

    // =========================================================================
  // ЛОКАЦИЯ 2: ТРОННЫЙ ЗАЛ ДОНА МОЛЛЮСКА (ТОЛЬКО БОЛЬШОЙ ТРОН + МОЛЛЮСК + СЫТОСТЬ + ИНВЕНТАРЬ + ДНЕВНИК)
  // =========================================================================
  Widget _buildThroneRoomView() {
    return SizedBox.expand(
      child: Stack(
        children: [
          // 1. Тёмные гранитные стены тронного зала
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

          // 2. Готический свод крыши сверху (строго 44px по высоте)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 44,
            child: CustomPaint(
              painter: _GardenThroneCeilingPainter(),
            ),
          ),

          // 3. Каменная плитка пола снизу (строго 34px по высоте)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 34,
            child: CustomPaint(
              painter: _GardenThroneFloorPainter(),
            ),
          ),

          // 4. БОЛЬШОЙ ТРОН И ДОН МОЛЛЮСК, СИДЯЩИЙ НА НЁМ ПО ЦЕНТРУ ЗАЛА
          Positioned(
            bottom: 68,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 165,
                height: 195,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Большой трон (увеличенная версия трона из 6-го уровня)
                    _buildLargeRoyalThrone(),
                    // Дон Моллюск сидит прямо на красной подушке трона
                    Positioned(
                      bottom: 48,
                      child: _buildSittingDonMollusk(115),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. ШКАЛА СЫТОСТИ НАД ДОНОМ МОЛЛЮСКОМ (0 / 8)
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 240,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF12151C).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFB300), width: 2),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 8)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'СЫТОСТЬ ДОНА: 0 / 8',
                      style: TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: List.generate(8, (idx) {
                        return Expanded(
                          child: Container(
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF262B36),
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

          // 6. ВЕРХНЯЯ ПАНЕЛЬ: Кнопка «В ОГОРОД» слева и «ДНЕВНИК» справа
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _isThroneRoom = false);
                    },
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    label: const Text(
                      'В ОГОРОД',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.menu_book_rounded, color: Colors.black, size: 20),
                    label: const Text(
                      'ДНЕВНИК',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD54F),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 7. ВНИЗУ ПО ЦЕНТРУ: ИНВЕНТАРЬ (РЮКЗАК) ВЫРАЩЕННЫХ РАСТЕНИЙ (5 СЛОТОВ)
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF141821).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF5C6BC0), width: 2.2),
                  boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 10)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (slotIdx) {
                    return Container(
                      width: 44,
                      height: 44,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0D12),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFF394252), width: 1.5),
                      ),
                      child: const Center(
                        child: Icon(Icons.eco_outlined, color: Colors.white12, size: 20),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  // Большой королевский трон (увеличенная версия трона из 6-го уровня)
  Widget _buildLargeRoyalThrone() {
    return SizedBox(
      width: 145,
      height: 195,
      child: Stack(
        children: [
          // Высокая спинка трона
          Positioned(
            bottom: 10,
            left: 14,
            right: 14,
            child: Container(
              height: 185,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                ),
                border: Border.all(color: const Color(0xFF1A0C00), width: 3.5),
                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 12)],
              ),
            ),
          ),
          // Левый подлокотник
          Positioned(
            bottom: 10,
            left: 0,
            child: Container(
              width: 18,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFF4E342E),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.black, width: 2.0),
              ),
            ),
          ),
          // Правый подлокотник
          Positioned(
            bottom: 10,
            right: 0,
            child: Container(
              width: 18,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFF4E342E),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.black, width: 2.0),
              ),
            ),
          ),
          // Основание сиденья
          Positioned(
            bottom: 16,
            left: 10,
            right: 10,
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF4E342E),
                border: Border.all(color: Colors.black, width: 1.5),
              ),
            ),
          ),
          // Мягкая красная подушка сиденья
          Positioned(
            bottom: 42,
            left: 14,
            right: 14,
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD32F2F), Color(0xFFFF5252), Color(0xFFB71C1C)],
                ),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.black, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Дон Моллюск, сидящий на троне
  Widget _buildSittingDonMollusk(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Щупальца
          Positioned(
            bottom: size * 0.16,
            left: size * 0.02,
            child: Transform.rotate(
              angle: -0.35,
              child: CustomPaint(
                size: Size(size * 0.28, size * 0.56),
                painter: _GardenTentaclePainter(isLeft: true),
              ),
            ),
          ),
          Positioned(
            top: size * 0.08,
            left: size * 0.10,
            child: Transform.rotate(
              angle: -1.25,
              child: CustomPaint(
                size: Size(size * 0.24, size * 0.50),
                painter: _GardenTentaclePainter(isLeft: true),
              ),
            ),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.10,
            child: Transform.rotate(
              angle: 1.25,
              child: CustomPaint(
                size: Size(size * 0.24, size * 0.50),
                painter: _GardenTentaclePainter(isLeft: false),
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.16,
            right: size * 0.02,
            child: Transform.rotate(
              angle: 0.35,
              child: CustomPaint(
                size: Size(size * 0.28, size * 0.56),
                painter: _GardenTentaclePainter(isLeft: false),
              ),
            ),
          ),

          // Ушки
          Positioned(
            top: size * 0.10,
            left: size * 0.08,
            child: Transform.rotate(
              angle: -0.2,
              child: Container(
                width: size * 0.18,
                height: size * 0.26,
                decoration: BoxDecoration(
                  color: const Color(0xFF689F38),
                  borderRadius: BorderRadius.circular(size * 0.09),
                  border: Border.all(color: Colors.black, width: 2.0),
                ),
                child: Center(
                  child: Container(
                    width: size * 0.08,
                    height: size * 0.14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF558B2F),
                      borderRadius: BorderRadius.circular(size * 0.05),
                    ),
                  ),
                ),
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
                decoration: BoxDecoration(
                  color: const Color(0xFF689F38),
                  borderRadius: BorderRadius.circular(size * 0.09),
                  border: Border.all(color: Colors.black, width: 2.0),
                ),
                child: Center(
                  child: Container(
                    width: size * 0.08,
                    height: size * 0.14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF558B2F),
                      borderRadius: BorderRadius.circular(size * 0.05),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Боковые клешни
          Positioned(
            bottom: size * 0.14,
            left: -size * 0.02,
            child: Transform.rotate(
              angle: -0.1,
              child: CustomPaint(
                size: Size(size * 0.34, size * 0.34),
                painter: _GardenClawPainter(isOpen: false),
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.14,
            right: -size * 0.02,
            child: Transform.rotate(
              angle: 0.1,
              child: CustomPaint(
                size: Size(size * 0.34, size * 0.34),
                painter: _GardenClawPainter(isOpen: false),
              ),
            ),
          ),

          // Верхняя клешня на макушке
          Positioned(
            top: -size * 0.12,
            left: size * 0.33,
            child: CustomPaint(
              size: Size(size * 0.34, size * 0.34),
              painter: _GardenClawPainter(isOpen: true),
            ),
          ),

          // Центральное тело босса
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
}

// =========================================================================
// ВЕКТОРНЫЕ РИСОВАЛЬЩИКИ ИНСТРУМЕНТОВ (ЛОПАТА, ЛЕЙКА) И ТРОННОГО ЗАЛА
// =========================================================================

class _ShovelIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final handlePaint = Paint()..color = const Color(0xFFD7CCC8)..style = PaintingStyle.fill;
    final metalPaint = Paint()..color = const Color(0xFFCFD8DC)..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.6;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(pi / 4);

    // Рукоятка-перекладина сверху
    final grip = RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -14, 10, 3.5), const Radius.circular(1.5));
    canvas.drawRRect(grip, handlePaint);
    canvas.drawRRect(grip, strokePaint);

    // Черенок
    const shaft = Rect.fromLTWH(-1.8, -11, 3.6, 13);
    canvas.drawRect(shaft, handlePaint);
    canvas.drawRect(shaft, strokePaint);

    // Штык лопаты
    final blade = Path()
      ..moveTo(-6, 2)
      ..lineTo(6, 2)
      ..lineTo(5, 10)
      ..lineTo(0, 15)
      ..lineTo(-5, 10)
      ..close();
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

    // Корпус лейки
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.28, size.height * 0.38, size.width * 0.44, size.height * 0.44),
      const Radius.circular(4),
    );
    canvas.drawRRect(body, canPaint);
    canvas.drawRRect(body, strokePaint);

    // Ручка сверху/сзади
    final handle = Path()
      ..moveTo(size.width * 0.34, size.height * 0.38)
      ..cubicTo(size.width * 0.12, size.height * 0.16, size.width * 0.72, size.height * 0.16, size.width * 0.66, size.height * 0.38);
    canvas.drawPath(handle, strokePaint..strokeWidth = 2.4);

    // Носик лейки
    final spout = Path()
      ..moveTo(size.width * 0.70, size.height * 0.68)
      ..lineTo(size.width * 0.90, size.height * 0.42)
      ..lineTo(size.width * 0.84, size.height * 0.38)
      ..lineTo(size.width * 0.68, size.height * 0.56)
      ..close();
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

class _GardenWingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()..color = const Color(0xFFFFD54F)..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(size.width * 0.5, size.height);
    path.cubicTo(size.width * 0.25, size.height * 0.8, -size.width * 0.2, size.height * 0.2, -size.width * 0.1, -size.height * 0.25);
    path.cubicTo(size.width * 0.15, size.height * 0.2, size.width * 0.35, size.height * 0.5, size.width * 0.5, size.height * 0.35);
    path.cubicTo(size.width * 0.65, size.height * 0.5, size.width * 0.85, size.height * 0.2, size.width * 1.1, -size.height * 0.25);
    path.cubicTo(size.width * 1.2, size.height * 0.2, size.width * 0.75, size.height * 0.8, size.width * 0.5, size.height);
    path.close();
    canvas.drawPath(path, goldPaint);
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

    // 1. Основной сочный градиент газона (светлее по центру, глубже по краям)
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

    // 2. Мягкие светлые и тёмные пятна мха/травы для объёма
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

    // 3. Декоративные пучки травинок по всему лугу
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
      // Пропускаем центральную область под грядкой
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

    // 4. Небольшие садовые камушки и полевые цветочки по краям участка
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

    // 5. Мягкая атмосферная виньетка по краям экрана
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

