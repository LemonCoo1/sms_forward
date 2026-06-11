import AppIntents
import UIKit

@available(iOS 16.0, *)
struct ForwardSMSIntent: AppIntent {
    static var title: LocalizedStringResource = "转发短信"
    static var description = IntentDescription("将短信内容转发到短信转发 APP 进行处理")

    @Parameter(title: "发件人")
    var sender: String

    @Parameter(title: "短信内容")
    var body: String

    func perform() async throws -> some IntentResult {
        let urlString = "smsforward://forward?sender=\(sender.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"

        if let url = URL(string: urlString) {
            await MainActor.run {
                UIApplication.shared.open(url)
            }
        }

        return .result()
    }
}

@available(iOS 16.0, *)
struct ForwardSMSAppShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ForwardSMSIntent(),
            phrases: [
                "转发短信",
                "Forward SMS",
            ],
            shortTitle: "转发短信",
            systemImageName: "message"
        )
    }
}
