# 꼬미 Android

꼬미는 HWP와 HWPX를 우선 지원하는 Flutter 문서 뷰어입니다. 앱에 포함한 [rhwp](https://github.com/edwardkim/rhwp) WebAssembly를 Android WebView에서 실행합니다. 문서 바이트는 Android 파일 제공자에서 앱 내부의 WebView로 전달됩니다.

- **HWP/HWPX** · rhwp WebView로 오프라인 열람, 암호 입력, 텍스트 선택, 검색 결과 강조, 페이지 이동과 확대, PDF 저장. 배포용 HWP는 문서에 설정된 복사·인쇄 제한을 따릅니다.
- **PDF** · 암호 입력, 선택 가능한 텍스트, 하단 페이지 이동과 검색 결과 강조
- **DOC/DOCX/DOTX/DOCM/ODT/RTF** · 오프라인 열람, 검색, PDF 저장. Word 계열 문서는 화면 너비에 맞춰 재배치합니다. RTF는 본문 미리보기를 제공합니다.
- **XLS/XLSX/XLTX/XLSM/ODS** · 시트별 오프라인 열람, 검색, PDF 저장. 스프레드시트는 시트별로 일부 범위를 표시합니다.
- **PPT/PPTX/PPSX/POTX/ODP** · 슬라이드별 오프라인 열람, 검색, PDF 저장
- **TXT/CSV/TSV/Markdown** · 오프라인 열람, 검색과 PDF 저장
- **이미지** · SVG 미리보기와 PDF 저장 지원

홈에서 주간 열람, 이번 주 페이지 수, 연속 사용, 최근 문서(최대 50개)와 상식 카드를 확인할 수 있습니다. 같은 앱으로 업데이트할 때는 기존 홈 통계, 시스템 뷰어 선호, 접근 가능한 최근 문서 기록을 이어받습니다.

## Android 빌드

Android SDK 37과 Flutter가 필요합니다.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --target-platform android-arm64
```

Android 앱의 파일 선택, 공유, 검색, 암호 및 저장 흐름은 별도 테스트에서 검증할 수 있습니다. 아래 명령은 지정한 테스트용 에뮬레이터의 꼬미 미리보기 데이터만 초기화합니다. 시스템 UI가 영어인 Google Android 이미지와 호스트의 Poppler `pdftotext`가 필요합니다.

```sh
python3 test/android_e2e.py --serial emulator-5562
python3 test/android_migration_e2e.py --serial emulator-5562
```

PPTX·PPSX·POTX는 Office Kit로 표시합니다. 암호화된 프레젠테이션과 다른 Office 파일은 OpenDocument Reader를 사용합니다. DOCM·XLSM의 매크로는 실행하지 않습니다. PDF 저장은 기기에서 렌더링한 결과를 인쇄합니다.

디버그 APK는 `com.kobbokkom.kkomi.preview`로 설치되어 Play 설치본과 함께 사용할 수 있습니다. 하단 배너에는 AdMob 테스트 광고를 사용합니다.

릴리스 빌드는 배포 스토어별로 별도의 AdMob 앱과 배너 단위를 사용합니다. Gradle 속성 `androidAdMobAppId`와 Flutter의 `--dart-define=ANDROID_ADMOB_BANNER_ID=...`는 Google Play 빌드에만 적용됩니다. 업로드 서명 정보는 로컬 `android/key.properties`의 `storeFile`, `storePassword`, `keyAlias`, `keyPassword`에 설정합니다.

원스토어용 `com.kobbokkom.kkomi.onestore` APK는 기존 릴리스 파일과 경로가 겹치지 않도록 서명을 설정한 별도 임시 체크아웃에서 `ORG_GRADLE_PROJECT_distribution=onestore flutter build apk --release`로 빌드합니다. `build/app/outputs/flutter-apk/app-release.apk`를 원스토어용 파일명으로 복사해 제출합니다.

## iOS 빌드

iOS 18 이상에서 Files로 문서를 열 수 있습니다. HWP와 HWPX는 기기 안에서 rhwp를 실행합니다. iOS 디버그 빌드는 AdMob 테스트 ID를, 릴리스 빌드는 기존 꼬미 iOS 앱과 배너 ID를 사용합니다. 앱 ID는 `ios/Flutter/Release.xcconfig`, 배너 ID는 `IOS_ADMOB_BANNER_ID`에서 설정합니다.

꼬미의 현재 iOS 배포에서는 [`ios/Runner/Info.plist`](ios/Runner/Info.plist)의 `ITSAppUsesNonExemptEncryption=false`를 사용합니다. TestFlight에서 이 값이 들어가지 않은 빌드가 ‘수출 규정 정보 누락’으로 표시되면 App Store Connect에서 같은 응답을 저장하고 내부 그룹의 테스트 상태를 확인합니다. 암호화 기능이나 배포 범위가 바뀔 때 이 설정을 검토합니다.

서드파티 라이선스와 고지는 `assets/js/rhwp-LICENSE.txt`, `assets/js/rhwp-NOTICES.zip`, `assets/js/vendor/`, `tools/hwp-policy/THIRD_PARTY_NOTICES.txt`에 있습니다.
