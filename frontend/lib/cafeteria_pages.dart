import 'package:flutter/material.dart';

class _CafeteriaColors {
  static const primary = Color(0xFFE11837);
  static const primaryLight = Color(0xFFFCE8EC);
  static const background = Color(0xFFF7F7F8);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF222222);
  static const secondaryText = Color(0xFF555555);
  static const tertiaryText = Color(0xFF777777);
  static const border = Color(0xFFDDDDDD);
  static const borderLight = Color(0xFFEEEEEE);
}

class FoodMenuItem {
  const FoodMenuItem(this.name, this.price);

  final String name;
  final String price;

  int get priceValue =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

class FoodMenuCategory {
  const FoodMenuCategory({
    required this.name,
    required this.icon,
    required this.items,
  });

  final String name;
  final IconData icon;
  final List<FoodMenuItem> items;
}

const foodTheFarmUpdatedAt = '2026-12-29';

const foodTheFarmMenuCategories = <FoodMenuCategory>[
  FoodMenuCategory(
    name: '찌개/밥',
    icon: Icons.soup_kitchen_outlined,
    items: [
      FoodMenuItem('순두부찌개(공기밥)', '5,900원'),
      FoodMenuItem('돼지김치찌개(공기밥)', '5,900원'),
      FoodMenuItem('참치김치찌개', '5,900원'),
      FoodMenuItem('된장찌개 (공기밥)', '5,900원'),
      FoodMenuItem('차돌된장찌개(공기밥)', '6,900원'),
      FoodMenuItem('부대찌개(공기밥)', '7,500원'),
      FoodMenuItem('마라맛부대찌개(공기밥)', '8,000원'),
    ],
  ),
  FoodMenuCategory(
    name: '세트',
    icon: Icons.dinner_dining_outlined,
    items: [
      FoodMenuItem('순두부고기정식', '8,500원'),
      FoodMenuItem('돼지김치찌개고기정식', '8,500원'),
      FoodMenuItem('참치김치찌개 고기정식', '8,500원'),
      FoodMenuItem('된장찌개고기정식', '8,500원'),
      FoodMenuItem('차돌된장찌개 고기정식', '9,500원'),
      FoodMenuItem('순두부돈까스정식', '8,500원'),
      FoodMenuItem('참치김치찌개 돈까스정식', '8,500원'),
      FoodMenuItem('돼지김치찌개돈까스정식', '8,500원'),
      FoodMenuItem('된장찌개돈까스정식', '8,500원'),
      FoodMenuItem('차돌된장찌개 돈까스정식', '9,500원'),
      FoodMenuItem('순두부삼겹살정식', '8,500원'),
      FoodMenuItem('김치찌개 삼겹살정식', '8,500원'),
      FoodMenuItem('된장찌개 삼겹살정식', '8,500원'),
      FoodMenuItem('순두부찌개 + 비빔밥', '8,200원'),
      FoodMenuItem('돼지김치찌개 + 비빔밥', '8,200원'),
      FoodMenuItem('참치김치찌개 + 비빔밥', '8,200원'),
      FoodMenuItem('된장찌개 + 비빔밥', '8,200원'),
      FoodMenuItem('차돌된장찌개 + 비빔밥', '9,200원'),
      FoodMenuItem('(세트) 라면+등심돈까스', '6,800원'),
      FoodMenuItem('(세트) 우동+등심돈까스', '7,000원'),
      FoodMenuItem('알밥 + 미니우동', '7,000원'),
    ],
  ),
  FoodMenuCategory(
    name: '돈까스/덮밥/비빔밥',
    icon: Icons.rice_bowl_outlined,
    items: [
      FoodMenuItem('등심돈까스', '6,900원'),
      FoodMenuItem('치즈돈까스', '7,900원'),
      FoodMenuItem('고구마치즈돈까스', '7,900원'),
      FoodMenuItem('생선까스', '7,200원'),
      FoodMenuItem('제육덮밥', '6,500원'),
      FoodMenuItem('돼지불백덮밥', '6,500원'),
      FoodMenuItem('참치마요덮밥', '6,500원'),
      FoodMenuItem('스팸마요덮밥', '6,500원'),
      FoodMenuItem('불닭스팸마요덮밥', '7,000원'),
      FoodMenuItem('돈까스마요덮밥', '7,500원'),
      FoodMenuItem('치킨마요덮밥', '7,500원'),
      FoodMenuItem('불닭치킨마요덮밥', '8,000원'),
      FoodMenuItem('카레 덮밥', '5,000원'),
      FoodMenuItem('돈까스카레덮밥', '7,000원'),
      FoodMenuItem('새우카레덮밥', '8,500원'),
      FoodMenuItem('알밥', '5,000원'),
      FoodMenuItem('비빔밥', '5,500원'),
      FoodMenuItem('불백 비빔밥', '7,500원'),
      FoodMenuItem('제육비빔밥', '7,500원'),
      FoodMenuItem('야채참치비빔밥', '7,500원'),
    ],
  ),
  FoodMenuCategory(
    name: '분식',
    icon: Icons.ramen_dining_outlined,
    items: [
      FoodMenuItem('떡볶이', '5,000원'),
      FoodMenuItem('라볶이', '5,000원'),
      FoodMenuItem('라볶이돈까스', '6,500원'),
      FoodMenuItem('돈까스떡볶이', '6,500원'),
      FoodMenuItem('라면', '3,500원'),
      FoodMenuItem('만두라면', '4,500원'),
      FoodMenuItem('치즈라면', '4,000원'),
      FoodMenuItem('떡라면', '4,500원'),
      FoodMenuItem('땡초라면', '4,000원'),
      FoodMenuItem('해장라면', '4,500원'),
      FoodMenuItem('우동', '4,200원'),
      FoodMenuItem('냄비어묵우동', '5,500원'),
      FoodMenuItem('새우튀김 우동', '6,000원'),
      FoodMenuItem('카레우동', '5,200원'),
      FoodMenuItem('만두국(공기밥)', '5,900원'),
      FoodMenuItem('(vegan)야채만두국', '5,900원'),
      FoodMenuItem('떡국', '5,900원'),
      FoodMenuItem('야채비빔만두', '5,000원'),
    ],
  ),
  FoodMenuCategory(
    name: '사이드',
    icon: Icons.tapas_outlined,
    items: [
      FoodMenuItem('미니돈까스', '2,500원'),
      FoodMenuItem('공기밥', '1,000원'),
      FoodMenuItem('김말이(2개)', '1,200원'),
      FoodMenuItem('만두튀김 (3개)', '1,500원'),
      FoodMenuItem('치즈스틱 (2개)', '1,800원'),
      FoodMenuItem('삶은계란', '600원'),
      FoodMenuItem('소시지(1개)', '2,000원'),
      FoodMenuItem('갈비만두(3개)', '1,800원'),
      FoodMenuItem('돼지불백', '2,500원'),
      FoodMenuItem('제육', '2,500원'),
      FoodMenuItem('순살치킨', '2,500원'),
      FoodMenuItem('슬라이스치즈1장', '700원'),
      FoodMenuItem('해쉬브라운', '1,100원'),
      FoodMenuItem('팝콘치킨강정', '2,000원'),
      FoodMenuItem('계란후라이', '600원'),
      FoodMenuItem('피카츄 돈까스', '1,500원'),
      FoodMenuItem('새우튀김', '2,000원'),
    ],
  ),
  FoodMenuCategory(
    name: '음료',
    icon: Icons.local_drink_outlined,
    items: [
      FoodMenuItem('콜라', '1,500원'),
      FoodMenuItem('사이다', '1,500원'),
      FoodMenuItem('환타', '1,500원'),
      FoodMenuItem('식혜', '1,500원'),
      FoodMenuItem('밀키스', '1,500원'),
      FoodMenuItem('제로콜라', '1,500원'),
      FoodMenuItem('웰치스', '1,500원'),
    ],
  ),
  FoodMenuCategory(
    name: '겨울철 별미',
    icon: Icons.ac_unit_outlined,
    items: [
      FoodMenuItem('물오뎅', '700원'),
      FoodMenuItem('빨간오뎅', '1,000원'),
      FoodMenuItem('물떡', '800원'),
      FoodMenuItem('물오뎅3개', '2,000원'),
    ],
  ),
];

/// 푸드더팜 메뉴판 페이지
class FoodTheFarmPage extends StatefulWidget {
  const FoodTheFarmPage({super.key});

  @override
  State<FoodTheFarmPage> createState() => _FoodTheFarmPageState();
}

class _FoodTheFarmPageState extends State<FoodTheFarmPage> {
  static const _allCategory = '전체';

  final _searchController = TextEditingController();
  String _selectedCategory = _allCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FoodMenuCategory> get _filteredCategories {
    final normalizedQuery = _query.trim().toLowerCase();
    final result = <FoodMenuCategory>[];

    for (final category in foodTheFarmMenuCategories) {
      if (_selectedCategory != _allCategory &&
          category.name != _selectedCategory) {
        continue;
      }
      final items = (normalizedQuery.isEmpty
              ? List<FoodMenuItem>.of(category.items)
              : category.items
                    .where(
                      (item) =>
                          item.name.toLowerCase().contains(normalizedQuery),
                    )
                    .toList())
        ..sort((a, b) => a.priceValue.compareTo(b.priceValue));
      if (items.isNotEmpty) {
        result.add(
          FoodMenuCategory(
            name: category.name,
            icon: category.icon,
            items: items,
          ),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filteredCategories;
    final filterLabels = [
      _allCategory,
      ...foodTheFarmMenuCategories.map((c) => c.name),
    ];

    return Scaffold(
      backgroundColor: _CafeteriaColors.background,
      appBar: AppBar(
        title: const Text(
          '푸드더팜',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: _CafeteriaColors.primary,
          ),
        ),
        centerTitle: true,
        backgroundColor: _CafeteriaColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: _CafeteriaColors.surface,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '스튜던트 플라자 1층 · 키오스크 주문 ($foodTheFarmUpdatedAt 기준)',
                    style: TextStyle(
                      color: _CafeteriaColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: '메뉴명을 검색해 주세요',
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '검색어 지우기',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filterLabels.map((label) {
                        final selected = _selectedCategory == label;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            selectedColor: _CafeteriaColors.primaryLight,
                            backgroundColor: _CafeteriaColors.background,
                            side: BorderSide(
                              color: selected
                                  ? _CafeteriaColors.primary
                                  : _CafeteriaColors.borderLight,
                            ),
                            labelStyle: TextStyle(
                              color: selected
                                  ? _CafeteriaColors.primary
                                  : _CafeteriaColors.text,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = label),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _CafeteriaColors.borderLight),
            Expanded(
              child: categories.isEmpty
                  ? const Center(
                      child: Text(
                        '검색 조건에 맞는 메뉴가 없습니다.',
                        style: TextStyle(color: _CafeteriaColors.secondaryText),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildCategorySection(category),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(FoodMenuCategory category) {
    return Container(
      decoration: BoxDecoration(
        color: _CafeteriaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _CafeteriaColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Icon(category.icon, color: _CafeteriaColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _CafeteriaColors.text,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _CafeteriaColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${category.items.length}개',
                    style: const TextStyle(
                      color: _CafeteriaColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _CafeteriaColors.borderLight),
          for (var i = 0; i < category.items.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category.items[i].name,
                      style: const TextStyle(
                        fontSize: 15,
                        color: _CafeteriaColors.text,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    category.items[i].price,
                    style: const TextStyle(
                      fontSize: 15,
                      color: _CafeteriaColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (i < category.items.length - 1)
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: _CafeteriaColors.borderLight,
              ),
          ],
        ],
      ),
    );
  }
}

/// 학식 이용 안내 및 바로가기 전용 페이지
class CafeteriaInfoPage extends StatelessWidget {
  const CafeteriaInfoPage({
    super.key,
    required this.onOpenGlobalVillage,
    required this.onOpenNewMillennium,
    required this.onOpenFoodTheFarm,
  });

  final VoidCallback onOpenGlobalVillage;
  final VoidCallback onOpenNewMillennium;
  final VoidCallback onOpenFoodTheFarm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _CafeteriaColors.background,
      appBar: AppBar(
        title: const Text(
          '학식정보',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: _CafeteriaColors.primary,
          ),
        ),
        centerTitle: true,
        backgroundColor: _CafeteriaColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const Text(
              '학식 바로가기',
              style: TextStyle(
                color: _CafeteriaColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '식단 및 메뉴 확인',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _CafeteriaColors.text,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _shortcutCard(
                    icon: Icons.restaurant,
                    title: '글빌학식',
                    subtitle: '주간 식단표',
                    onTap: onOpenGlobalVillage,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _shortcutCard(
                    icon: Icons.open_in_new,
                    title: '뉴밀학식',
                    subtitle: '외부 식단표',
                    onTap: onOpenNewMillennium,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _shortcutCard(
                    icon: Icons.storefront_outlined,
                    title: '푸드더팜',
                    subtitle: '전체 메뉴판',
                    onTap: onOpenFoodTheFarm,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              '학식 이용 안내',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _CafeteriaColors.text,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '교내 주요 학생식당의 운영 시간, 위치, 결제 방식을 안내합니다.',
              style: TextStyle(
                color: _CafeteriaColors.secondaryText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextGuideSection(
              title: '글로벌빌리지',
              lines: const [
                '위치: 글로벌빌리지 6층',
                '운영시간: 중식 11:00 ~ 13:30 / 석식 17:00 ~ 18:30',
                '가격 및 결제: 6,000원 (카드 결제)',
              ],
            ),
            const SizedBox(height: 12),
            _buildTextGuideSection(
              title: '뉴밀레니엄',
              lines: const [
                '위치: 뉴밀레니엄관 15층',
                '운영시간: 중식 11:30 ~ 13:30',
                '가격 및 결제: 7,000원 (현금, 계좌이체)',
              ],
            ),
            const SizedBox(height: 12),
            _buildTextGuideSection(
              title: '푸드더팜',
              lines: const [
                '위치: 스튜던트 플라자 1층',
                '운영시간: -',
                '결제방식: 키오스크 주문',
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              '※ 방학·공휴일 및 현장 사정에 따라 운영 시간과 메뉴 가격이 변동될 수 있습니다.',
              style: TextStyle(
                color: _CafeteriaColors.tertiaryText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _CafeteriaColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: _CafeteriaColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: _CafeteriaColors.primary, size: 22),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _CafeteriaColors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: _CafeteriaColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextGuideSection({
    required String title,
    required List<String> lines,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _CafeteriaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _CafeteriaColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _CafeteriaColors.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            lines.join('\n'),
            style: const TextStyle(
              fontSize: 14,
              height: 1.7,
              color: _CafeteriaColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
