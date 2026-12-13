//
//  ShareViewController.swift
//  ShareMenu
//
//  Created by 史翔新 on 2020/01/09.
//  Copyright © 2020 Crazism. All rights reserved.
//

import UIKit
import SwiftUI
import AppPackage

@objc(ShareExtensionViewController)
class ShareViewController: UIViewController {
    private struct Dismiss: Error {}

    private var loadTask: Task<Void, Never>?
    private lazy var generator = QRPictureGenerator()

    override func viewDidLoad() {
        super.viewDidLoad()

        let host = UIHostingController(rootView: makeShareView(items: nil))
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

        let inputs = extensionContext?.inputItems.compactMap { $0 as? NSExtensionItem } ?? []
        let providers = inputs.flatMap { $0.attachments ?? [] }
        loadTask = Task { [weak self] in
            let contents = await SharedQRContent.read(from: providers)
            guard let self, !Task.isCancelled else { return }

            let items = contents.map { content in
                ShareQRCodeView.Item(content: content, picture: generator.qrPicture(for: content.value))
            }
            host.rootView = makeShareView(items: items)
        }
    }

    private func makeShareView(items: [ShareQRCodeView.Item]?) -> some View {
        ShareQRCodeView(items: items)
            .onClose { [weak self] in
                self?.loadTask?.cancel()
                self?.extensionContext?.cancelRequest(withError: Dismiss())
            }
            .environment(\._historyManager, items.map { _ in HistoryManager() })
    }
}
