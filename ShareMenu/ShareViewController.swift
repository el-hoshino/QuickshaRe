//
//  ShareViewController.swift
//  ShareMenu
//
//  Created by 史翔新 on 2020/01/09.
//  Copyright © 2020 Crazism. All rights reserved.
//

@preconcurrency import UIKit
import SwiftUI
import AppPackage

@objc(ShareExtensionViewController)
class ShareViewController: UIViewController {
    private struct Dismiss: Error {}

    private var loadTask: Task<Void, Never>?
    private lazy var generator = QRPictureGenerator()
    private lazy var historyManager = HistoryManager()

    override func viewDidLoad() {
        super.viewDidLoad()

        let host = UIHostingController(rootView: shareView(items: nil))
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)

        loadTask = Task { [weak self] in
            await self?.loadContent(into: host)
        }
    }

    private func shareView(items: [ShareQRCodeView.Item]?) -> ShareQRCodeView {
        ShareQRCodeView(items: items) { [weak self] content in
            self?.historyManager.addHistory(content)
        } onClose: { [weak self] in
            self?.loadTask?.cancel()
            self?.extensionContext?.cancelRequest(withError: Dismiss())
        }
    }

    private func loadContent(into host: UIHostingController<ShareQRCodeView>) async {
        let inputs = extensionContext?.inputItems.compactMap { $0 as? NSExtensionItem } ?? []
        let sharedContents = await SharedQRContent.read(from: inputs.flatMap { $0.attachments ?? [] })
        guard !Task.isCancelled else { return }

        let pictures = sharedContents.map { generator.qrPictureIfAvailable(for: $0.value) }
        let items = zip(sharedContents, pictures).map { content, picture in
            ShareQRCodeView.Item(content: content, picture: picture)
        }
        host.rootView = shareView(items: items)
        if let first = sharedContents.first, let firstPicture = pictures.first, firstPicture != nil {
            historyManager.addHistory(first.value)
        }
    }
}
