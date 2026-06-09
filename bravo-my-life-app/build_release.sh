#!/bin/bash
# =====================================================
# 브라보 마이 라이프 — 서명 키 생성 & 빌드 스크립트
# =====================================================

set -e
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
KEYSTORE="$APP_DIR/haengbok-release.keystore"

echo ""
echo "======================================"
echo "  브라보 마이 라이프 — 릴리즈 키 생성"
echo "======================================"
echo ""

# 1) Keystore 생성
if [ ! -f "$KEYSTORE" ]; then
  echo "▶ Release keystore 생성 중..."
  keytool -genkey -v \
    -keystore "$KEYSTORE" \
    -alias haengbok \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass 'your_store_password' \
    -keypass 'your_key_password' \
    -dname "CN=HaengbokSungan, OU=Mobile, O=MyStoryApp, L=Seoul, ST=Seoul, C=KR"
  echo "✅ Keystore 생성 완료: $KEYSTORE"
else
  echo "✅ 기존 Keystore 사용: $KEYSTORE"
fi

echo ""
echo "▶ SHA-256 지문 (assetlinks.json에 넣으세요):"
keytool -list -v \
  -keystore "$KEYSTORE" \
  -alias haengbok \
  -storepass 'your_store_password' 2>/dev/null \
  | grep "SHA256:" | sed 's/.*SHA256:/  SHA256:/'

echo ""
echo "======================================"
echo "  APK / AAB 빌드"
echo "======================================"
echo ""

cd "$APP_DIR"

# gradlew 실행 권한 부여
chmod +x gradlew 2>/dev/null || true

echo "▶ Release AAB 빌드 중... (첫 빌드는 10~15분 소요)"
./gradlew bundleRelease \
  -Pandroid.injected.signing.store.file="$KEYSTORE" \
  -Pandroid.injected.signing.store.password='your_store_password' \
  -Pandroid.injected.signing.key.alias='haengbok' \
  -Pandroid.injected.signing.key.password='your_key_password'

AAB_PATH="$APP_DIR/app/build/outputs/bundle/release/app-release.aab"
if [ -f "$AAB_PATH" ]; then
  echo ""
  echo "🎉 빌드 성공!"
  echo "📦 AAB 파일 위치: $AAB_PATH"
  echo ""
  echo "다음 단계: Google Play Console에 AAB 업로드"
else
  echo "⚠️  AAB 파일을 찾을 수 없습니다. 빌드 로그를 확인하세요."
fi
