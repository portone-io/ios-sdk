import WebKit
import XCTest

@testable import PortOneSdk

final class BrowserSdkLoadTests: XCTestCase {
  @MainActor
  func testMissingBrowserSdk() {
    let payment = expectation(description: "Payment")
    let verification = expectation(description: "Identity verification")
    let billing = expectation(description: "Billing key")
    let message = "포트원 브라우저 SDK를 불러오지 못했습니다."
    let code = "BrowserSdkLoadFailed"

    let views = [
      load(
        .requestPayment,
        handler: PaymentWebView.Coordinator { result in
          XCTAssertEqual(
            result,
            .failure(
              .failed(
                txId: "", paymentId: "pay", code: code, message: message, pgCode: nil,
                pgMessage: nil)))
          payment.fulfill()
        }),
      load(
        .requestIdentityVerification,
        handler: IdentityVerificationWebView.Coordinator { result in
          XCTAssertEqual(
            result,
            .failure(
              .failed(
                identityVerificationTxId: "", identityVerificationId: "verify", code: code,
                message: message, pgCode: nil, pgMessage: nil)))
          verification.fulfill()
        }),
      load(
        .requestIssueBillingKey,
        handler: IssueBillingKeyWebView.Coordinator { result in
          XCTAssertEqual(
            result, .failure(.failed(code: code, message: message, pgCode: nil, pgMessage: nil)))
          billing.fulfill()
        }),
    ]
    withExtendedLifetime(views) {
      wait(for: [payment, verification, billing], timeout: 45)
    }
  }

  @MainActor
  func testSdkRejection() {
    let completed = expectation(description: "Invalid argument")
    let view = load(
      .requestPayment,
      script: "window.PortOne = { requestPayment: async () => { throw new Error('denied') } };",
      handler: PaymentWebView.Coordinator { result in
        XCTAssertEqual(result, .failure(.invalidArgument(message: "denied")))
        completed.fulfill()
      })
    withExtendedLifetime(view) {
      wait(for: [completed], timeout: 45)
    }
  }

  @MainActor
  private func load(
    _ method: BrowserSdkMethod, script: String = "", handler: WKScriptMessageHandler
  ) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.userContentController.add(handler, name: "errorHandler")
    let webView = WKWebView(frame: .zero, configuration: configuration)
    let html = method.html(requestJSON: #"{"paymentId":"pay","identityVerificationId":"verify"}"#)
      .replacingOccurrences(
        of: #"<script src="https://cdn.portone.io/v2/browser-sdk.js"></script>"#,
        with: "<script>\(script)</script>")
    webView.loadHTMLString(html, baseURL: nil)
    return webView
  }
}
