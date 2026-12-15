//
//  TextInputViewTests.swift
//  QuickshaReTests
//
//  Created by 史 翔新 on 2020/09/12.
//  Copyright © 2020 Crazism. All rights reserved.
//

import XCTest
import ViewInspector
@testable import AppPackage

@MainActor
class TextInputViewTests: XCTestCase {
    func testTextInputViewStartsWithEmptyMultilineEditor() throws {
        let view = try TextInputView().inspect()
        let input = try view.find(ViewType.TextEditor.self)
        XCTAssertEqual(try input.input(), "")

        let generate = try view.find(button: "Generate QR code")
        XCTAssertTrue(generate.isDisabled())
        _ = try view.find(text: "Share a link or text as a QR code.")

        let japanese = Locale(identifier: "ja")
        _ = try view.find(button: "QRコードを作成", locale: japanese)
        _ = try view.find(text: "テキストまたはURL", locale: japanese)
        _ = try view.find(text: "リンクやテキストをQRコードで共有。", locale: japanese)

        let mainlandChinese = Locale(identifier: "zh-Hans-CN")
        _ = try view.find(button: "生成二维码", locale: mainlandChinese)
        _ = try view.find(text: "文本或URL", locale: mainlandChinese)
        _ = try view.find(text: "让对方扫码查看链接或文本。", locale: mainlandChinese)
    }
}
