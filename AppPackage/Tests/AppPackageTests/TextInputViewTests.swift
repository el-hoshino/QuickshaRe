//
//  TextInputViewTests.swift
//  QuickshaReTests
//
//  Created by 史 翔新 on 2020/09/12.
//  Copyright © 2020 Crazism. All rights reserved.
//

import Foundation
import Testing
import ViewInspector
@testable import AppPackage

@MainActor
struct TextInputViewTests {
    @Test
    func `Text input starts with an empty multiline editor`() throws {
        let view = try TextInputView().inspect()
        let input = try view.find(ViewType.TextEditor.self)
        #expect(try input.input() == "")

        let generate = try view.find(button: "Generate QR code")
        #expect(generate.isDisabled())
        _ = try view.find(text: "Share a link or text with a scan.")

        let japanese = Locale(identifier: "ja")
        _ = try view.find(button: "QRコードを作成", locale: japanese)
        _ = try view.find(text: "テキストまたはURL", locale: japanese)
        _ = try view.find(text: "リンクやテキストをQRコードで共有。", locale: japanese)

        let mainlandChinese = Locale(identifier: "zh-Hans-CN")
        _ = try view.find(button: "生成二维码", locale: mainlandChinese)
        _ = try view.find(text: "文本或URL", locale: mainlandChinese)
        _ = try view.find(text: "扫码即可查看链接或文本。", locale: mainlandChinese)
    }
}
