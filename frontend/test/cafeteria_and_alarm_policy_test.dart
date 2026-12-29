import 'package:dsu_notifier/api_client.dart';
import 'package:dsu_notifier/cafeteria_pages.dart';
import 'package:dsu_notifier/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fixtures.dart';

class RecordingClient extends NoticeApiClient {
  RecordingClient({Map<String, bool>? initialBoards})
    : boards = initialBoards ?? <String, bool>{};

  final Map<String, bool> boards;
  final List<Map<String, bool>> savedPayloads = [];

  @override
  Future<NoticePage> getNotices({
    String? boardCode,
    int limit = 20,
    String? cursor,
    String? search,
  }) async {
    return NoticePage(
      items: [makeNotice(title: '테스트 공지')],
      nextCursor: null,
      totalCount: 1,
    );
  }

  @override
  Future<Map<String, bool>> getPreferences(String deviceId) async =>
      Map<String, bool>.from(boards);

  @override
  Future<Set<String>> getNoticePreferences(String deviceId) async => {};

  @override
  Future<Map<String, dynamic>> savePreferences(
    String deviceId,
    Map<String, bool> nextBoards,
  ) async {
    savedPayloads.add(Map<String, bool>.from(nextBoards));
    boards.addAll(nextBoards);
    return {'saved': true};
  }
}

void main() {
  testWidgets('drawer removes keyword alarm and adds FoodTheFarm menu', (
    tester,
  ) async {
    await tester.pumpWidget(DsuNotifierApp(initialNotices: [makeNotice()]));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.textContaining('키워드 알람'), findsNothing);

    await tester.tap(find.text('학식 메뉴'));
    await tester.pumpAndSettle();

    expect(find.text('푸드더팜'), findsOneWidget);
  });

  testWidgets('FoodTheFarm page displays categories, prices, filter, and search', (
    tester,
  ) async {
    await tester.pumpWidget(DsuNotifierApp(initialNotices: [makeNotice()]));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('학식 메뉴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('푸드더팜'));
    await tester.pumpAndSettle();

    expect(find.text('푸드더팜'), findsOneWidget);
    expect(find.text('순두부찌개(공기밥)'), findsOneWidget);
    expect(find.text('5,900원'), findsWidgets);
    final priceText = tester.widget<Text>(find.text('5,900원').first);
    expect(priceText.style?.color, const Color(0xFF222222));

    // 세트 카테고리 분류 및 가격 낮은 순 정렬 확인
    final setMealChip = find.widgetWithText(ChoiceChip, '세트');
    await tester.ensureVisible(setMealChip);
    await tester.tap(setMealChip);
    await tester.pumpAndSettle();

    expect(find.text('(세트) 라면+등심돈까스'), findsOneWidget);
    expect(find.text('순두부찌개(공기밥)'), findsNothing);
    expect(
      tester.getTopLeft(find.text('(세트) 라면+등심돈까스')).dy,
      lessThan(tester.getTopLeft(find.text('순두부고기정식')).dy),
    );

    // 전체 메뉴 중복 없음 확인
    final allMenuNames = foodTheFarmMenuCategories
        .expand((category) => category.items.map((item) => item.name))
        .toList();
    expect(allMenuNames.length, allMenuNames.toSet().length);
    final setNames = foodTheFarmMenuCategories
        .firstWhere((c) => c.name == '세트')
        .items
        .map((i) => i.name)
        .toSet();
    expect(setNames.contains('(세트) 라면+등심돈까스'), isTrue);
    expect(setNames.contains('(세트) 우동+등심돈까스'), isTrue);
    expect(setNames.contains('알밥 + 미니우동'), isTrue);

    // 카테고리 필터 선택
    final winterChip = find.widgetWithText(ChoiceChip, '겨울철 별미');
    await tester.ensureVisible(winterChip);
    await tester.tap(winterChip);
    await tester.pumpAndSettle();

    expect(find.text('물오뎅'), findsOneWidget);
    expect(find.text('700원'), findsOneWidget);
    expect(find.text('순두부찌개(공기밥)'), findsNothing);

    // 전체로 복귀 후 검색
    final allChip = find.widgetWithText(ChoiceChip, '전체');
    await tester.ensureVisible(allChip);
    await tester.tap(allChip);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '치즈돈까스');
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.text('치즈돈까스'),
      ),
      findsOneWidget,
    );
    expect(find.text('고구마치즈돈까스'), findsOneWidget);
    expect(find.text('물오뎅'), findsNothing);
  });

  testWidgets(
    'CafeteriaInfoPage shows text guide for 3 cafeterias and working shortcuts',
    (tester) async {
      const channel = MethodChannel('dsu_notifier/native');
      String? openedUrl;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'openUrl') {
              openedUrl = (call.arguments as Map)['url'] as String;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      await tester.pumpWidget(DsuNotifierApp(initialNotices: [makeNotice()]));
      await tester.pumpAndSettle();

      // 대시보드에서 학식정보 페이지로 이동 (다이얼로그가 아닌 새 페이지)
      await tester.tap(find.text('학식정보'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('학식정보'), findsOneWidget);
      expect(find.textContaining('글로벌빌리지'), findsWidgets);
      expect(find.textContaining('뉴밀레니엄'), findsWidgets);
      expect(find.textContaining('푸드더팜'), findsWidgets);

      final verticalList = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      await tester.scrollUntilVisible(
        find.textContaining('스튜던트 플라자 1층'),
        300,
        scrollable: verticalList,
      );
      expect(find.textContaining('스튜던트 플라자 1층'), findsOneWidget);
      expect(find.textContaining('키오스크 주문'), findsOneWidget);

      // 상단 바로가기 영역으로 복귀 후 바로가기 동작 검증
      await tester.scrollUntilVisible(
        find.text('뉴밀학식'),
        -300,
        scrollable: verticalList,
      );

      // 뉴밀학식 바로가기 동작
      await tester.tap(find.text('뉴밀학식'));
      await tester.pumpAndSettle();
      expect(openedUrl, 'http://www.lunchmenu.co.kr/menu/latest?rsat_div=ALL');

      // 글빌학식 바로가기 동작
      await tester.tap(find.text('글빌학식'));
      await tester.pumpAndSettle();
      expect(find.text('글빌학식'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // 푸드더팜 바로가기 동작
      await tester.tap(find.text('푸드더팜').first);
      await tester.pumpAndSettle();
      expect(find.text('순두부찌개(공기밥)'), findsOneWidget);
    },
  );

  testWidgets(
    'new device with permission granted enables all 6 board alarms by default',
    (tester) async {
      final client = RecordingClient(initialBoards: {});
      await tester.pumpWidget(
        DsuNotifierApp(
          client: client,
          deviceId: 'new-device-id',
          initialPermissionGranted: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(client.savedPayloads.length, 1);
      expect(client.savedPayloads.first.length, 6);
      expect(client.savedPayloads.first.values.every((v) => v == true), isTrue);

      await tester.tap(find.byTooltip('알람설정'));
      await tester.pumpAndSettle();

      final switches = tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switches.isNotEmpty, isTrue);
      for (final tile in switches) {
        expect(tile.value, isTrue);
        expect(tile.onChanged, isNotNull);
      }
    },
  );

  testWidgets(
    'existing device keeps custom board alarm settings without overwriting',
    (tester) async {
      final client = RecordingClient(
        initialBoards: {'MN2000194': false, 'MN2000191': true},
      );
      await tester.pumpWidget(
        DsuNotifierApp(
          client: client,
          deviceId: 'existing-device-id',
          initialPermissionGranted: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(client.savedPayloads, isEmpty);

      await tester.tap(find.byTooltip('알람설정'));
      await tester.pumpAndSettle();

      final first = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile).first,
      );
      expect(first.value, isFalse);
      expect(first.onChanged, isNotNull);
    },
  );

  testWidgets(
    'when notification permission is denied, all alarm toggles are disabled and guide is shown',
    (tester) async {
      final client = RecordingClient(initialBoards: {});
      await tester.pumpWidget(
        DsuNotifierApp(
          client: client,
          deviceId: 'denied-device-id',
          initialPermissionGranted: false,
        ),
      );
      await tester.pumpAndSettle();

      // 권한이 꺼져 있으면 디폴트 전체 켜기를 실행하지 않음
      expect(client.savedPayloads, isEmpty);

      // 알람설정 화면에서 모든 스위치 비활성화 + 안내 메시지 노출
      await tester.tap(find.byTooltip('알람설정'));
      await tester.pumpAndSettle();

      expect(find.textContaining('알림을 허용'), findsWidgets);
      final switches = tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switches.isNotEmpty, isTrue);
      for (final tile in switches) {
        expect(tile.onChanged, isNull);
      }

      // 공지사항 게시판 종 버튼도 비활성화
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('공지사항 전체 보기'));
      await tester.pumpAndSettle();

      final bellButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('학사 알림 켜기'),
          matching: find.byType(IconButton),
        ),
      );
      expect(bellButton.onPressed, isNull);
    },
  );
}
