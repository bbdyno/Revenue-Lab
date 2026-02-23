//
//  MainWindowController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit

final class MainWindowController: NSWindowController {
    init() {
        let splitViewController = MainSplitViewController()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1_120, height: 740),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )

        window.title = RevenueLabMacStrings.appName
        window.minSize = NSSize(width: 680, height: 420)
        window.center()
        window.isReleasedWhenClosed = false
        window.contentViewController = splitViewController

        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
}
