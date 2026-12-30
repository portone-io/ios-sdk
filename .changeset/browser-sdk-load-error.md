---
"PortOneSdk": patch
---

결제·빌링키 발급·본인인증 WebView에서 브라우저 SDK를 불러오지 못하면 `onCompletion`의 `.failure(.failed(...))`에 `BrowserSdkLoadFailed` 코드를 전달합니다.
