import 'dart:async';

import 'package:dsu_notifier/api_client.dart';
import 'package:dsu_notifier/main.dart';
import 'package:dsu_notifier/skeleton_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fixtures.dart';

class TrackingNoticeClient extends NoticeApiClient {
  final List<({String? boardCode, int limit, String? search})> calls = [];
  Completer<NoticePage>? pending;

  @override
  Future<NoticePage> getNotices({
    String? boardCode,
    int limit = 20,
    String? cursor,
    String? search,
  }) async {
    calls.add((boardCode: boardCode, limit: limit, search: search));
    if (pending != null) {
      final current = pending!;
      pending = null;
      return current.future;
    }
    return NoticePage(
      items: [
        makeNotice(
          id: 'n-${boardCode ?? 'home'}',
          boardCode: boardCode ?? 'MN2000194',
          boardName: boardCode == 'MN2000195'
              ? '장학'
              : boardCode == 'MN2000191'
              ? '공지/행사'
              : '학사',
          title: '공지-${boardCode ?? 'home'}',
        ),
      ],
      nextCursor: null,
      totalCount: 1,
    );
  }

  @override
  Future<Map<String, bool>> getPreferences(String deviceId) async => {
    'MN2000194': true,
  };

  @override
  Future<Set<String>> getNoticePreferences(String deviceId) async => {};
}

void main() {
  test('boardCodeFromNoticeUrl extracts valid board codes and rejects others', () {
    expect(
      boardCodeFromNoticeUrl(
        'https://www.dongseo.ac.kr/kr/index.php?pCode=MN2000194&mode=view&idx=1',
      ),
      'MN2000194',
    );
    expect(
      boardCodeFromNoticeUrl(
        'https://www.dongseo.ac.kr/kr/index.php?pCode=job_plus&mode=view&idx=2',
      ),
      'job_plus',
    );
    expect(
      boardCodeFromNoticeUrl(
        'https://www.dongseo.ac.kr/kr/index.php?pCode=MN2000195&mode=view&idx=3',
      ),
      'MN2000195',
    );
    expect(boardCodeFromNoticeUrl('https://evil.example/?pCode=MN2000194'), isNull);
    expect(boardCodeFromNoticeUrl('https://www.dongseo.ac.kr/kr/?pCode=UNKNOWN'), isNull);
    expect(boardCodeFromNoticeUrl(''), isNull);
  });

  testWidgets('dashboard shows skeleton while loading and sorts recent notices by date', (
    tester,
  ) async {
    final client = TrackingNoticeClient();
    final completer = Completer<NoticePage>();
    client.pending = completer;

    await tester.pumpWidget(DsuNotifierApp(client: client));
    await tester.pump();

    expect(client.calls.length, 1);
    expect(client.calls.first.boardCode, isNull);
    expect(client.calls.first.limit, 100);
    expect(find.byType(DashboardNoticeSkeleton), findsOneWidget);

    completer.complete(
      NoticePage(
        items: [
          makeNotice(
            id: 'old-pin',
            title: '오래된 고정 공지',
            isNotice: true,
            publishedAt: '2026-08-01',
          ),
          makeNotice(
            id: 'new-regular',
            title: '최신 일반 공지',
            isNotice: false,
            publishedAt: '2026-12-29',
          ),
        ],
        nextCursor: null,
        totalCount: 2,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardNoticeSkeleton), findsNothing);
    await tester.scrollUntilVisible(
      find.text('오래된 고정 공지'),
      300,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('최신 일반 공지'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('최신 일반 공지')).dy,
      lessThan(tester.getTopLeft(find.text('오래된 고정 공지')).dy),
    );
  });

  testWidgets('board tab uses skeleton on first load and memory cache on revisit', (
    tester,
  ) async {
    final client = TrackingNoticeClient();
    await tester.pumpWidget(DsuNotifierApp(client: client));
    await tester.pumpAndSettle();

    // 학사 첫 로드 시 스켈레톤 노출
    final firstBoardCompleter = Completer<NoticePage>();
    client.pending = firstBoardCompleter;
    await tester.tap(find.text('공지사항 전체 보기'));
    await tester.pump();

    expect(find.byType(NoticeCardSkeletonList), findsOneWidget);
    firstBoardCompleter.complete(
      NoticePage(
        items: [makeNotice(id: 'haksa-1', boardCode: 'MN2000194', title: '캐시될 학사 공지')],
        nextCursor: null,
        totalCount: 1,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('캐시될 학사 공지'), findsOneWidget);

    final haksaCallsBefore =
        client.calls.where((c) => c.boardCode == 'MN2000194').length;

    // 공지/행사 이동 후 학사로 복귀 -> 메모리 캐시로 즉시 표시, 추가 네트워크 요청 없음
    await tester.tap(find.text('공지/행사'));
    await tester.pumpAndSettle();
    expect(find.text('공지-MN2000191'), findsOneWidget);

    await tester.tap(find.text('학사'));
    await tester.pumpAndSettle();

    expect(find.text('캐시될 학사 공지'), findsOneWidget);
    final haksaCallsAfter =
        client.calls.where((c) => c.boardCode == 'MN2000194').length;
    expect(haksaCallsAfter, haksaCallsBefore);
  });

  testWidgets('opens matching board tab from initial notification URL', (
    tester,
  ) async {
    const channel = MethodChannel('dsu_notifier/native');
    String? pendingUrl =
        'https://www.dongseo.ac.kr/kr/index.php?pCode=MN2000195&mode=view&idx=999';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'consumeInitialNoticeUrl') {
            final url = pendingUrl;
            pendingUrl = null;
            return url;
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final client = TrackingNoticeClient();
    await tester.pumpWidget(DsuNotifierApp(client: client));
    await tester.pumpAndSettle();

    expect(find.text('장학 공지사항'), findsOneWidget);
    expect(find.text('공지-MN2000195'), findsOneWidget);
  });

  testWidgets('shows restart prompt when Play flexible update is downloaded', (
    tester,
  ) async {
    const channel = MethodChannel('dsu_notifier/native');
    var completed = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'completeAppUpdate') completed = true;
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final client = TrackingNoticeClient();
    await tester.pumpWidget(DsuNotifierApp(client: client));
    await tester.pumpAndSettle();

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('appUpdateDownloaded'),
          ),
          (_) {},
        );
    await tester.pumpAndSettle();

    expect(find.textContaining('새 버전 업데이트가 준비되었습니다'), findsOneWidget);
    await tester.tap(find.text('재시작'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });
}
