# 🌸 브라보 마이 라이프 — 구글 플레이 스토어 등록 완전 가이드

---

## 📁 프로젝트 구조

```
my-story-app/
├── app/
│   ├── build.gradle              ← Android 앱 설정
│   ├── proguard-rules.pro
│   └── src/main/
│       ├── AndroidManifest.xml   ← TWA 핵심 설정
│       ├── assets/
│       │   ├── index.html        ★ 실제 앱 화면 (웹앱)
│       │   ├── manifest.json     ← PWA 매니페스트
│       │   ├── sw.js             ← 오프라인 서비스워커
│       │   ├── assetlinks.json   ← 도메인 인증용
│       │   └── icons/            ← PWA 아이콘들
│       └── res/
│           ├── mipmap-*/         ← 앱 아이콘 (각 해상도)
│           └── values/           ← 색상, 문자열, 테마
├── build.gradle
├── settings.gradle
├── build_release.sh              ★ 빌드 스크립트
└── DEPLOY_GUIDE.md               ← 이 파일
```

---

## 🛠 Step 1 — 개발 환경 준비

### 필수 설치 항목
| 항목 | 버전 | 다운로드 |
|------|------|---------|
| Android Studio | 최신 | https://developer.android.com/studio |
| JDK | 17 이상 | Android Studio에 포함 |
| Android SDK | API 34 | Android Studio → SDK Manager |

### Android Studio에서 프로젝트 열기
1. `File → Open` 선택
2. `my-story-app` 폴더 선택
3. Gradle 동기화 자동 진행 (2~5분)

---

## 🌐 Step 2 — 웹 서버에 앱 배포 (TWA 필수)

TWA 방식은 **실제 웹 URL**이 필요합니다.

### 추천 무료 호스팅
| 서비스 | 특징 | 주소 |
|--------|------|------|
| **Vercel** | 가장 간편, 무료 | https://vercel.com |
| Netlify | 드래그앤드롭 배포 | https://netlify.com |
| GitHub Pages | GitHub 연동 | https://pages.github.com |

### Vercel 배포 방법 (권장)
```bash
# 1) assets 폴더를 별도 폴더로 복사
cp -r app/src/main/assets/ ./web-deploy/

# 2) Vercel CLI 설치 및 배포
npm i -g vercel
cd web-deploy
vercel --prod

# 배포 완료 후 URL 예시: https://haengbok.vercel.app
```

---

## 🔗 Step 3 — 도메인 연결 설정

배포 완료 후 **두 군데** URL을 실제 도메인으로 교체하세요.

### AndroidManifest.xml 수정
```xml
<!-- ★ 실제 도메인으로 교체 -->
<data android:scheme="https" android:host="haengbok.vercel.app"/>

<meta-data
    android:name="android.support.customtabs.trusted.DEFAULT_URL"
    android:value="https://haengbok.vercel.app" />
```

### assetlinks.json 서버에 업로드
파일 위치: `https://haengbok.vercel.app/.well-known/assetlinks.json`

```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.mystoryapp.haengbok",
    "sha256_cert_fingerprints": ["여기에_SHA256_지문_입력"]
  }
}]
```

> ⚠️ SHA-256 지문은 Step 4 빌드 후 keystore에서 추출합니다.

---

## 🔑 Step 4 — 서명 키 생성 & 빌드

### 방법 A: 스크립트 사용 (터미널)
```bash
cd my-story-app
chmod +x build_release.sh

# 스크립트 안의 패스워드를 원하는 값으로 먼저 수정하세요!
nano build_release.sh

./build_release.sh
```

### 방법 B: Android Studio 사용 (GUI)
1. `Build → Generate Signed Bundle/APK`
2. `Android App Bundle` 선택 → Next
3. `Create new...` 클릭
4. Keystore 정보 입력:
   - **Path**: `haengbok-release.keystore` (안전한 곳에 보관!)
   - **Password**: 강력한 비밀번호
   - **Alias**: `haengbok`
   - **Validity**: 25년
   - **이름/조직** 정보 입력
5. `release` 선택 → Finish

### SHA-256 지문 추출
```bash
keytool -list -v \
  -keystore haengbok-release.keystore \
  -alias haengbok \
  | grep SHA256
```
→ 출력된 값을 `assetlinks.json`에 붙여넣기

---

## 🏪 Step 5 — 구글 플레이 콘솔 등록

### 개발자 계정 준비
- https://play.google.com/console 접속
- 개발자 등록비: **$25 (1회)**
- 신용카드 결제 후 즉시 등록 가능

### 앱 만들기
1. `앱 만들기` 클릭
2. 앱 정보 입력:
   - **앱 이름**: 브라보 마이 라이프
   - **기본 언어**: 한국어
   - **앱 유형**: 앱
   - **무료/유료**: 무료

### 스토어 등록 정보 작성

#### 앱 설명 (복사해서 사용하세요)
```
[짧은 설명 — 80자 이내]
소중한 기억을 자서전으로, 꿈을 버킷리스트로 기록하는 인생 기록 앱

[긴 설명 — 4000자 이내]
브라보 마이 라이프은 어르신과 온 가족을 위한 따뜻한 인생 기록 앱입니다.

✏️ 나만의 자서전 쓰기
- 10가지 핵심 질문으로 인생 이야기를 구성합니다
- AI가 입력한 내용을 아름다운 자서전 문체로 다듬어 드립니다
- 자동 저장으로 언제든지 이어 쓸 수 있습니다

⭐ 버킷리스트 관리
- 이루고 싶은 꿈을 기록하고 완료 체크를 하세요
- 전체/완료/진행 중 현황을 한눈에 확인합니다

📖 자서전 모아보기
- 완성된 이야기를 책처럼 모아 볼 수 있습니다
- 텍스트 파일로 내보내기해 가족과 공유하세요

🌸 따뜻한 디자인
- 눈이 편안한 크림색 배경과 큰 글씨
- 어르신도 쉽게 사용할 수 있는 직관적인 UI
```

#### 카테고리
- **앱 카테고리**: 라이프스타일
- **태그**: 자서전, 일기, 버킷리스트, 가족, 회고록

### 필요한 이미지 에셋
| 항목 | 크기 | 개수 |
|------|------|------|
| 앱 아이콘 | 512×512 PNG | 1개 |
| 피처드 이미지 | 1024×500 PNG | 1개 |
| 스크린샷 (휴대전화) | 1080×1920 이상 | 최소 2개 |

> 스크린샷은 Android Studio 에뮬레이터나 실제 기기에서 캡처하세요.

---

## 📋 Step 6 — 콘텐츠 등급 설문

1. `콘텐츠 등급 → 설문지 시작`
2. 카테고리: **유틸리티**
3. 모든 항목 "아니오" 선택 (폭력, 성인 콘텐츠 없음)
4. 등급 결과: **전체 이용가 (G)**

---

## 🚀 Step 7 — 출시

### AAB 파일 업로드
1. `프로덕션 → 새 버전 만들기`
2. `app-release.aab` 업로드
3. 버전 노트 작성:
   ```
   v1.0.0 — 첫 출시
   • 자서전 쓰기 (10가지 질문, AI 문장 다듬기)
   • 버킷리스트 관리
   • 자서전 모아보기 및 내보내기
   ```
4. `검토를 위해 저장` → `출시`

### 검토 기간
- 첫 출시: **3~7일** 소요
- 이후 업데이트: 수 시간 ~ 1일

---

## ✅ 출시 전 최종 체크리스트

- [ ] 도메인 배포 완료 (Vercel 등)
- [ ] AndroidManifest.xml 도메인 교체
- [ ] assetlinks.json 서버에 업로드
- [ ] SHA-256 지문 assetlinks.json에 입력
- [ ] Keystore 파일 안전하게 백업 (분실 시 업데이트 불가!)
- [ ] Release AAB 빌드 완료
- [ ] 스토어 등록 정보 작성 완료
- [ ] 스크린샷 2장 이상 준비
- [ ] 콘텐츠 등급 완료
- [ ] 개인정보처리방침 URL 입력

---

## ❓ 자주 묻는 질문

**Q. assetlinks.json 없이 출시할 수 있나요?**
A. 가능하지만, 앱 실행 시 Chrome 주소창이 보입니다. 진정한 네이티브 앱 경험을 위해 필수입니다.

**Q. Keystore 파일을 잃어버리면?**
A. 앱 업데이트가 영구적으로 불가능합니다. 반드시 클라우드(Google Drive 등)에 백업하세요.

**Q. 유료 앱으로 전환할 수 있나요?**
A. 무료 → 유료 전환은 구글 정책상 불가합니다. 처음부터 유료로 등록하거나 인앱결제를 추가하세요.

**Q. iOS App Store에도 출시하려면?**
A. Mac + Xcode가 필요합니다. PWA를 WKWebView로 래핑하는 방식을 사용하세요.

---

*Made with ❤️ — 브라보 마이 라이프 v1.0.0*
