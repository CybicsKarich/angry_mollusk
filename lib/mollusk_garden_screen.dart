import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class MolluskGardenScreen extends StatefulWidget {
  const MolluskGardenScreen({super.key});

  @override
  State<MolluskGardenScreen> createState() => _MolluskGardenScreenState();
}

class _MolluskGardenScreenState extends State<MolluskGardenScreen> {
  // false = Экран Огорода, true = Экран Тронного зала
  bool _isThroneRoom = false;
    bool _isShopOpen = false;
      double _ivanBalance = 10.0;

  @override
  void initState() {
    super.initState();
    _loadIvanBalance();
  }

  Future<void> _loadIvanBalance() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _ivanBalance = prefs.getDouble('ivandrop_shared_balance') ?? 10.0;
    });
  }

  Future<void> _buyPlant(GardenPlantDef plant) async {
    if (_ivanBalance < plant.price) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Недостаточно \$ в IvanDrop! Нужно ${plant.price}\$'),
          backgroundColor: const Color(0xFFD32F2F),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final newBal = double.parse((_ivanBalance - plant.price).toStringAsFixed(2));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('ivandrop_shared_balance', newBal);

    if (!mounted) return;
    setState(() {
      _ivanBalance = newBal;
      _isShopOpen = false;
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🌱 Растение «${plant.name}» успешно куплено и посажено!'),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static const List<GardenPlantDef> _shopPlants = [
    GardenPlantDef(id: 'borshchevik', name: 'Борщевик Сракоцеп', price: 50, growHours: 5, satiety: 1, note: 'Зелёный стебель с белыми зонтиками'),
    GardenPlantDef(id: 'mukhomor', name: 'Мухомор Пантерный', price: 300, growHours: 4, satiety: 2, note: 'Коричневая шляпка с крапинками'),
    GardenPlantDef(id: 'zaedub', name: 'Заедуб Красный', price: 590, growHours: 10, satiety: 3, note: 'Небольшой дуб с багровой кроной'),
    GardenPlantDef(id: 'chili', name: 'Огненный чили', price: 1500, growHours: 3, satiety: 3, note: 'Жгучий красный перец чили'),
    GardenPlantDef(id: 'luk', name: 'Лук-бздун', price: 3300, growHours: 5, satiety: 4, note: 'Сочный лук с жёлто-бурой аурой'),
    GardenPlantDef(id: 'blevanda', name: 'Блеванда обыкновенная', price: 6000, growHours: 2, satiety: 2, note: 'Фиолетовая лаванда (оранжевая лунка)'),
    GardenPlantDef(id: 'kartofel', name: 'Картофель Капсульный', price: 7500, growHours: 1, satiety: 2, note: 'Синяя капсула в форме картошки'),
    GardenPlantDef(id: 'cactus', name: 'Кактус Синий', price: 10000, growHours: 2, satiety: 3, note: 'Колючий синий пустынный кактус'),
    GardenPlantDef(id: 'liliya', name: 'Лилия Императорская', price: 100000, growHours: 1, satiety: 8, note: 'Оранжевые колокольцы с короной листьев'),
  ];

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      body: Stack(
        children: [
          _isThroneRoom ? _buildThroneRoomView() : _buildGardenView(),
          if (_isShopOpen) _buildShopOverlay(),
        ],
      ),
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
                  onTap: () => setState(() => _isShopOpen = true),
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

    Widget _buildShopPlantCard(GardenPlantDef plant) {
    final bool isLegendary = plant.price >= 100000;
    final bool isRare = plant.price >= 6000 && plant.price < 100000;
    final Color borderColor = isLegendary ? const Color(0xFFFFD54F) : (isRare ? const Color(0xFF7E57C2) : const Color(0xFF3E4756));
    final bool canAfford = _ivanBalance >= plant.price;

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
                    onPressed: () => _buyPlant(plant),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAfford ? const Color(0xFF2E7D32) : const Color(0xFF2C323D),
                      foregroundColor: canAfford ? Colors.white : const Color(0xFF90A4AE),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                        side: BorderSide(color: canAfford ? const Color(0xFF66BB6A) : Colors.white12, width: 1),
                      ),
                    ),
                    child: Text('${plant.price}\$', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ),
                ),
              ],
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
      ),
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
            bottom: 22,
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
                      bottom: 24,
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

                    // 7. СЛЕВА ПО ВЕРТИКАЛИ: ИНВЕНТАРЬ (РЮКЗАК) ВЫРАЩЕННЫХ РАСТЕНИЙ (5 СЛОТОВ)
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
                      return Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.symmetric(vertical: 2.5),
                        decoration: BoxDecoration(color: const Color(0xFF0B0D12), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF394252), width: 1.5)),
                        child: const Center(child: Icon(Icons.eco_outlined, color: Colors.white12, size: 18)),
                      );
                    }),
                  ],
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

class _PlantArtworkPainter extends CustomPainter {
  final String plantId;
  _PlantArtworkPainter({required this.plantId});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.5;

    switch (plantId) {
      case 'borshchevik':
        final stem = Paint()..color = const Color(0xFF43A047)..strokeWidth = 4.0..strokeCap = StrokeCap.round;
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
        final cap = Path()..moveTo(w * 0.14, h * 0.52)..cubicTo(w * 0.14, h * 0.16, w * 0.86, h * 0.16, w * 0.86, h * 0.52)..close();
        canvas.drawPath(cap, Paint()..color = const Color(0xFF6D4C41));
        canvas.drawPath(cap, stroke);
        final spotPaint = Paint()..color = const Color(0xFFFFF8E1);
        canvas.drawCircle(Offset(w * 0.34, h * 0.38), 2.8, spotPaint);
        canvas.drawCircle(Offset(w * 0.52, h * 0.30), 3.2, spotPaint);
        canvas.drawCircle(Offset(w * 0.68, h * 0.40), 2.6, spotPaint);
        break;
      case 'chili':
        final pepper = Path()..moveTo(w * 0.38, h * 0.26)..cubicTo(w * 0.68, h * 0.24, w * 0.78, h * 0.58, w * 0.32, h * 0.88)..cubicTo(w * 0.46, h * 0.66, w * 0.48, h * 0.44, w * 0.38, h * 0.26)..close();
        canvas.drawPath(pepper, Paint()..color = const Color(0xFFE53935));
        canvas.drawPath(pepper, stroke);
        final stemTop = Path()..moveTo(w * 0.36, h * 0.28)..lineTo(w * 0.28, h * 0.14)..lineTo(w * 0.46, h * 0.24)..close();
        canvas.drawPath(stemTop, Paint()..color = const Color(0xFF43A047));
        canvas.drawPath(stemTop, stroke);
        break;
      case 'luk':
        final gasGlow = Paint()..color = const Color(0xFFB59410).withValues(alpha: 0.45)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
        canvas.drawCircle(Offset(w * 0.5, h * 0.62), 20, gasGlow);
        final shoot = Paint()..color = const Color(0xFF66BB6A)..strokeWidth = 3.2..strokeCap = StrokeCap.round;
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
        final stalkPaint = Paint()..color = const Color(0xFF43A047)..strokeWidth = 2.0;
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
        canvas.drawRRect(leftArm, blueCactus); canvas.drawRRect(leftArm, stroke);
        canvas.drawRRect(rightArm, blueCactus); canvas.drawRRect(rightArm, stroke);
        canvas.drawRRect(mainTrunk, blueCactus); canvas.drawRRect(mainTrunk, stroke);
        break;
      case 'zaedub':
        final trunk = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.42, h * 0.54, w * 0.16, h * 0.36), const Radius.circular(3));
        canvas.drawRRect(trunk, Paint()..color = const Color(0xFF5D4037)); canvas.drawRRect(trunk, stroke);
        final redLeaves = Paint()..color = const Color(0xFFC62828);
        canvas.drawCircle(Offset(w * 0.34, h * 0.44), 12, redLeaves);
        canvas.drawCircle(Offset(w * 0.66, h * 0.44), 12, redLeaves);
        canvas.drawCircle(Offset(w * 0.50, h * 0.30), 14, redLeaves);
        canvas.drawCircle(Offset(w * 0.50, h * 0.30), 14, stroke..strokeWidth = 1.2);
        break;
      case 'kartofel':
        final potatoPath = Path()..moveTo(w * 0.34, h * 0.20)..cubicTo(w * 0.68, h * 0.14, w * 0.78, h * 0.46, w * 0.66, h * 0.82)..cubicTo(w * 0.44, h * 0.92, w * 0.20, h * 0.74, w * 0.26, h * 0.40)..cubicTo(w * 0.28, h * 0.28, w * 0.30, h * 0.22, w * 0.34, h * 0.20)..close();
        canvas.drawPath(potatoPath, Paint()..color = const Color(0xFF29B6F6));
        canvas.drawPath(potatoPath, stroke);
        canvas.drawLine(Offset(w * 0.26, h * 0.52), Offset(w * 0.72, h * 0.52), Paint()..color = const Color(0xFF01579B)..strokeWidth = 1.6);
        canvas.drawCircle(Offset(w * 0.42, h * 0.34), 1.5, Paint()..color = const Color(0xFF01579B));
        canvas.drawCircle(Offset(w * 0.56, h * 0.68), 1.5, Paint()..color = const Color(0xFF01579B));
        break;
      case 'liliya':
        final lStem = Paint()..color = const Color(0xFF388E3C)..strokeWidth = 3.2..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.5, h * 0.90), Offset(w * 0.5, h * 0.14), lStem);
        final orangeBell = Paint()..color = const Color(0xFFFF6D00);
        final leftBell = Path()..moveTo(w * 0.48, h * 0.34)..lineTo(w * 0.22, h * 0.54)..lineTo(w * 0.38, h * 0.58)..close();
        final rightBell = Path()..moveTo(w * 0.52, h * 0.34)..lineTo(w * 0.78, h * 0.54)..lineTo(w * 0.62, h * 0.58)..close();
        final centerBell = Path()..moveTo(w * 0.50, h * 0.36)..lineTo(w * 0.41, h * 0.62)..lineTo(w * 0.59, h * 0.62)..close();
        canvas.drawPath(leftBell, orangeBell); canvas.drawPath(leftBell, stroke..strokeWidth = 1.1);
        canvas.drawPath(rightBell, orangeBell); canvas.drawPath(rightBell, stroke);
        canvas.drawPath(centerBell, orangeBell); canvas.drawPath(centerBell, stroke);
        final crownLeaf = Paint()..color = const Color(0xFF66BB6A)..strokeWidth = 2.4..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.5, h * 0.24), Offset(w * 0.28, h * 0.12), crownLeaf);
        canvas.drawLine(Offset(w * 0.5, h * 0.22), Offset(w * 0.50, h * 0.08), crownLeaf);
        canvas.drawLine(Offset(w * 0.5, h * 0.24), Offset(w * 0.72, h * 0.12), crownLeaf);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PlantArtworkPainter oldDelegate) => oldDelegate.plantId != plantId;
}

