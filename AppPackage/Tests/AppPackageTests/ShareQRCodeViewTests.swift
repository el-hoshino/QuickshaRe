import Foundation
import Testing
import ViewInspector
@testable import AppPackage

@MainActor
struct ShareQRCodeViewTests {
    private var japanese: Locale = Locale(identifier: "ja")
    private var mainlandChinese: Locale = Locale(identifier: "zh-Hans-CN")

    @Test
    func `Identical values have different scan headings for links and text`() throws {
        let url = try #require(URL(string: "https://example.com/History?q=%E6%97%A5%E6%9C%AC&lang=en"))
        let picture = try #require(QRPictureGenerator().qrPicture(for: url.absoluteString))
        let link = ShareQRCodeView.Item(content: .url(url), picture: picture)
        let text = ShareQRCodeView.Item(content: .text(url.absoluteString), picture: picture)

        let linkView = try ShareQRCodeView(items: [link], onClose: {}).inspect()
        let textView = try ShareQRCodeView(items: [text], onClose: {}).inspect()
        _ = try linkView.find(text: "Scan to open the link")
        _ = try textView.find(text: "Scan to read the text")

        _ = try linkView.find(text: "スキャンしてリンクを開く", locale: japanese)
        _ = try textView.find(text: "スキャンしてテキストを読む", locale: japanese)
        _ = try linkView.find(text: "扫码打开链接", locale: mainlandChinese)
        _ = try textView.find(text: "扫码查看文本", locale: mainlandChinese)
        for locale in [japanese, mainlandChinese] {
            _ = try linkView.find(text: url.absoluteString, locale: locale)
            _ = try textView.find(text: url.absoluteString, locale: locale)
        }
    }

    @Test
    func `Shared text matching a localization key appears verbatim`() throws {
        let text = "History"
        let picture = try #require(QRPictureGenerator().qrPicture(for: text))
        let item = ShareQRCodeView.Item(content: .text(text), picture: picture)
        let view = try ShareQRCodeView(items: [item], onClose: {}).inspect()
        _ = try view.find(text: "テキスト", locale: japanese)
        _ = try view.find(text: text, locale: japanese)
        _ = try view.find(text: "文本", locale: mainlandChinese)
        _ = try view.find(text: text, locale: mainlandChinese)
    }

    @Test
    func `Localized messages distinguish empty input from encoding failure`() throws {
        let empty = try ShareQRCodeView(items: [], onClose: {}).inspect()
        _ = try empty.find(text: "共有できる項目がありません", locale: japanese)
        _ = try empty.find(text: "リンクまたはテキストを共有すると、QRコードを作成できます。", locale: japanese)
        _ = try empty.find(text: "没有可共享的内容", locale: mainlandChinese)
        _ = try empty.find(text: "共享链接或文本即可生成二维码。", locale: mainlandChinese)

        let item = ShareQRCodeView.Item(content: .text("Text"), picture: nil)
        let failed = try ShareQRCodeView(items: [item], onClose: {}).inspect()
        _ = try failed.find(text: "QRコードを作成できません", locale: japanese)
        _ = try failed.find(text: "リンクやテキストを短くしてみてください。", locale: japanese)
        _ = try failed.find(text: "Text", locale: japanese)
        _ = try failed.find(text: "无法生成二维码", locale: mainlandChinese)
        _ = try failed.find(text: "请换用更短的链接或精简文本。", locale: mainlandChinese)
        _ = try failed.find(text: "Text", locale: mainlandChinese)
    }
}
