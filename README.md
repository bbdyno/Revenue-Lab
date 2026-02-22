# RevenueLab

Tuist 기반 멀티 플랫폼 MVP 예제입니다.

- iOS 앱: UIKit + SnapKit
- macOS 앱: AppKit + SnapKit
- 공용 Core 모듈: 수익 계산/시나리오 저장/빌드 정보
- 다국어: `ko`(기본), `en`
- IAP: StoreKit 2 구매/복원/entitlement 상태 반영
- 시나리오 관리: 추가/수정/삭제(CRUD)
- Compare/Reports: 시나리오 비교표 + 기간 선택(6/12/24) + 비교 라인 + CSV 내보내기

## 요구사항

- Xcode 17 이상
- Tuist 4 이상

## 설치/실행

```bash
tuist install
tuist generate
```

생성된 `RevenueLab.xcworkspace`를 열어 실행합니다.

- iOS 실행 스킴: `RevenueLab`
- macOS 실행 스킴: `RevenueLabMac`

CLI 빌드 예시:

```bash
xcodebuild -workspace RevenueLab.xcworkspace -scheme RevenueLab -destination 'generic/platform=iOS Simulator' build
xcodebuild -workspace RevenueLab.xcworkspace -scheme RevenueLabMac -destination 'platform=macOS' build
xcodebuild -workspace RevenueLab.xcworkspace -scheme RevenueLab -destination 'platform=iOS Simulator,name=iPhone 17' test
xcodebuild -workspace RevenueLab.xcworkspace -scheme RevenueLabMac -destination 'platform=macOS' test
```

## 폴더 구조

```text
.
├─ Tuist.swift
├─ Package.swift
├─ Workspace.swift
├─ Tuist/
│  └─ ProjectDescriptionHelpers/
├─ Projects/
│  ├─ Core/
│  ├─ App-iOS/
│  └─ App-macOS/
```

- `Projects/Core`: 공용 계산/저장/빌드정보 모듈
- `Projects/App-iOS`: UIKit 탭 기반 앱
- `Projects/App-macOS`: AppKit SplitView 기반 앱

## IAP 설정(실서비스 연결)

앱에는 StoreKit 2 스캐폴딩이 포함되어 있으며, 실제 결제를 위해서는 App Store Connect 연결이 필요합니다.

- 제품 ID(코드 상수)
  - `com.example.revenuelab.pro.monthly`
  - `com.example.revenuelab.pro.yearly`
- iOS: `Projects/App-iOS/Sources/IAP/IAPProductIDs.swift`
- macOS: `Projects/App-macOS/Sources/Features/IAP/IAPProductIDs.swift`

실서비스 반영 순서:

1. App Store Connect에서 위 Product ID로 구독 상품 생성
2. 앱 Bundle ID/권한/계약 상태 확인
3. Sandbox Test 계정으로 구매/복원 시나리오 검증

## 다국어 추가 방법

1. 각 타깃의 문자열 파일에 동일한 키를 추가합니다.
   - `Projects/App-iOS/Resources/ko.lproj/Localizable.strings`
   - `Projects/App-iOS/Resources/en.lproj/Localizable.strings`
   - `Projects/App-macOS/Resources/ko.lproj/Localizable.strings`
   - `Projects/App-macOS/Resources/en.lproj/Localizable.strings`
2. `tuist generate`를 다시 실행합니다.
3. 코드에서 생성된 접근자를 사용합니다.
   - iOS: `RevenueLabStrings.<key>`
   - macOS: `RevenueLabMacStrings.<key>`

## 버전/빌드 정책

- 마케팅 버전: `MARKETING_VERSION = 1.0.0`
- 업로드용 빌드 버전(CFBundleVersion): `CURRENT_PROJECT_VERSION = 2026.0222.1`
  - 형식: `YYYY.MMDD.rev` (3세그먼트)
- 표시용 빌드 태그: `RL_BUILD_TAG = 2026.02.22.1`
  - About 화면/앱 UI 표시에만 사용

### 왜 분리하나?

App Store/TestFlight 업로드 시 `CFBundleVersion`이 3세그먼트 제약에 걸릴 수 있습니다.
`2026.02.22.1` 같은 4세그먼트는 거절 가능성이 있어, 업로드용은 `2026.0222.1`로 고정하고,
표시용 태그는 `RL_BUILD_TAG`로 별도 관리합니다.

## 주의사항

- `.xcodeproj`, `.xcworkspace`는 Tuist 생성물이므로 커밋하지 않습니다.
- 앱 소스에서는 `NSLocalizedString(...)` 직접 호출 대신 Tuist 생성 문자열 접근자를 사용합니다.
- iOS/macOS 모두 스토리보드 미사용 구조입니다. `Main.storyboard` 관련 오류가 보이면 `tuist generate`를 다시 실행해 최신 Info.plist를 반영하세요.
