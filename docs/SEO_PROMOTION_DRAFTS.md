# 동서알리미 (`com.dsu.notifier`) 검색 노출·홍보 글 초안

Google Play 스토어 주소(`https://play.google.com/store/apps/details?id=com.dsu.notifier&hl=ko`)는 개발자가 Search Console에 직접 제출할 수 없기 때문에, **실제 운영 중인 공개 페이지·블로그·커뮤니티에서 자연스럽게 연결(백링크)**해 두는 것이 색인 속도를 높이는 가장 정석적인 방법입니다.

아래 초안은 그대로 복사해 필요한 부분만 다듬어 직접 게시해 주세요.

---

## 1. Google Search Console 등록 체크리스트 (필수)

1. [Google Search Console](https://search.google.com/search-console) 접속 → **속성 추가** → **URL 접두어** 선택
2. `https://backsong001.github.io/dsu-notifier/` 입력
3. 소유권 확인 (HTML 파일 다운로드 후 `site/`에 추가해 푸시하거나, `site/index.html` `<head>`에 `<meta name="google-site-verification" ...>` 추가)
4. 좌측 **Sitemaps** → `sitemap.xml` 제출
5. 상단 검색창에 `https://backsong001.github.io/dsu-notifier/` 입력 → **색인 생성 요청**
6. [Google 리치 결과 테스트](https://search.google.com/test/rich-results)에 `https://backsong001.github.io/dsu-notifier/` 입력해 `MobileApplication` JSON-LD가 정상 인식되는지 확인

> 팁: **Google Play Console** 스토어 등록정보(제목·간단한 설명·자세한 설명)에도 `동서알리미`, `DSU Notifier`, `동서대학교 공지`, `동서대 학사/장학/취업 알림` 같은 실제 검색 키워드를 자연스럽게 포함해 두면 스토어 내부·구글 검색 모두에 유리합니다.

---

## 2. 개발 블로그 초안 (벨로그 / 티스토리 / 미디엄)

**제목:** 학교 공지 놓치기 싫어서 만든 동서대학교 공지 알림 앱 ‘동서알리미’ 출시기 (Flutter + Supabase + FCM)

**본문:**

매번 동서대학교 홈페이지를 들어가 학사·장학·취업 공지를 확인하는 게 번거로워 직접 Android 앱을 만들어 Google Play에 출시했습니다.

- **Google Play 다운로드:** https://play.google.com/store/apps/details?id=com.dsu.notifier&hl=ko
- **공식 안내 페이지:** https://backsong001.github.io/dsu-notifier/
- **GitHub 저장소:** https://github.com/BackSong001/dsu-notifier
- **패키지명:** `com.dsu.notifier`

### 어떤 앱인가요?
- 학사, 공지/행사, 취업, 모집, 장학, 입찰 6개 게시판을 한 화면에서 모아볼 수 있습니다.
- 관심 있는 게시판의 알림만 켜두면 새 공지가 올라왔을 때 푸시 알림으로 받아볼 수 있습니다.
- 회원가입이나 로그인 없이 설치한 기기 단위로 구독과 저장(별표)을 관리합니다.

### 기술 구성
- **Frontend:** Flutter (Android)
- **Backend / DB:** Supabase Edge Functions + PostgreSQL + Cron
- **Push:** Firebase Cloud Messaging (FCM)

10분 주기로 학교 게시판을 수집하고 `pCode + idx` 조합으로 중복 없이 새 글을 판별한 뒤, `notification_outbox` 큐에 트랜잭션으로 적재해 1분마다 `FOR UPDATE SKIP LOCKED`로 발송합니다.

동서대 재학생분들이나 비슷한 학교 공지 알림 앱을 만들어보고 싶은 분들께 도움이 되면 좋겠습니다. 피드백은 GitHub Issues로 언제든 환영합니다!

---

## 3. 동서대 학생 커뮤니티 초안 (에브리타임 / 오픈채팅 등)

**제목:** 동서대 공지 놓치기 싫어서 만든 무료 알림 앱 공유합니다 (동서알리미)

**본문:**

학사·장학·취업·모집 공지 올라온 거 매번 홈페이지 들어가서 보기 귀찮아서 직접 앱으로 만들어 플레이스토어에 올렸습니다.

- 회원가입/로그인 없음 (무료, 광고 없음)
- 학사, 공지/행사, 취업, 모집, 장학, 입찰 모아보기 & 제목 검색
- 원하는 게시판 종 버튼만 켜면 새 공지 푸시 알림
- 나중에 볼 공지 별표 저장 & 클릭 시 학교 원문 이동

구글 플레이스토어에서 **"동서알리미"** 검색하거나 아래 링크로 설치할 수 있어요!
https://play.google.com/store/apps/details?id=com.dsu.notifier&hl=ko

안내 페이지: https://backsong001.github.io/dsu-notifier/
(개인 제작 비공식 앱입니다. 불편한 점이나 추가됐으면 하는 기능 댓글로 알려주세요!)

---

## 4. IT/메이커 커뮤니티 초안 (Disquiet / GeekNews / OKKY)

**제목:** [Show] 동서알리미 - Flutter & Supabase로 만든 동서대학교 공지 푸시 알림 앱

**본문:**

동서대학교 6개 주요 공지 게시판을 10분 주기로 수집해 원하는 게시판의 새 공지를 FCM 푸시로 알려주는 Android 앱 **동서알리미(`com.dsu.notifier`)**를 출시했습니다.

- Google Play: https://play.google.com/store/apps/details?id=com.dsu.notifier&hl=ko
- 공식 페이지: https://backsong001.github.io/dsu-notifier/
- GitHub: https://github.com/BackSong001/dsu-notifier

계정 시스템 없이 설치 기기 UUID로 구독과 북마크를 관리하며, 공지 저장과 알림 outbox 예약을 단일 트랜잭션으로 처리해 중복 발송과 누락을 줄이는 데 집중했습니다.
