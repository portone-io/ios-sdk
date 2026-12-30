enum BrowserSdkMethod: String {
  case requestPayment
  case requestIssueBillingKey
  case requestIdentityVerification

  static let loadFailureCode = "BrowserSdkLoadFailed"

  func html(requestJSON: String) -> String {
    """
    <!doctype html>
    <html>
    <head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    </head>
    <body>
    <script src="https://cdn.portone.io/v2/browser-sdk.js"></script>
    <script>
    document.addEventListener('DOMContentLoaded', async () => {
      const request = \(requestJSON);
      const handler = window.webkit.messageHandlers.errorHandler;
      if (!window.PortOne) {
        handler.postMessage({
          code: "\(Self.loadFailureCode)",
          message: "포트원 브라우저 SDK를 불러오지 못했습니다.",
          paymentId: request.paymentId || "",
          identityVerificationId: request.identityVerificationId || ""
        });
        return;
      }
      try {
        await PortOne.\(rawValue)({
          ...request,
          redirectUrl: "https://ios-sdk.portone.io/done",
        });
      } catch (e) {
        handler.postMessage({ message: e.message });
      }
    });
    </script>
    </body>
    </html>
    """
  }
}
