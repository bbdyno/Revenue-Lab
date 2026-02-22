//
//  AppDelegate.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit
import OSLog

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var mainWindowController: MainWindowController?
    private let logger = Logger(subsystem: "com.example.revenuelab.mac", category: "AppLifecycle")

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if DEBUG
        print("[RevenueLabMac] applicationDidFinishLaunching")
        #endif
        logger.info("applicationDidFinishLaunching")
        NSApp.setActivationPolicy(.regular)
        showMainWindow()
        NSApp.activate(ignoringOtherApps: true)

        // State restoration can close windows on launch depending on previous app state.
        // Ensure the primary window is visible after the initial launch cycle settles.
        DispatchQueue.main.async { [weak self] in
            self?.showMainWindow()
            NSApp.activate(ignoringOtherApps: true)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.showMainWindow()
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        #if DEBUG
        print("[RevenueLabMac] applicationDidBecomeActive windows=\(NSApp.windows.count)")
        #endif
        logger.info("applicationDidBecomeActive windows=\(NSApp.windows.count)")
        if NSApp.windows.isEmpty {
            showMainWindow()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationShouldSaveApplicationState(_ app: NSApplication) -> Bool {
        false
    }

    func applicationShouldRestoreApplicationState(_ app: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        #if DEBUG
        print("[RevenueLabMac] applicationShouldHandleReopen visible=\(flag)")
        #endif
        logger.info("applicationShouldHandleReopen visible=\(flag)")
        if !flag {
            showMainWindow()
        }
        NSApp.activate(ignoringOtherApps: true)
        return true
    }

    private func showMainWindow() {
        #if DEBUG
        print("[RevenueLabMac] showMainWindow begin hasController=\(self.mainWindowController != nil)")
        #endif
        logger.info("showMainWindow begin hasController=\(self.mainWindowController != nil)")
        if mainWindowController == nil {
            mainWindowController = MainWindowController()
        }

        mainWindowController?.showWindow(nil)

        guard let window = mainWindowController?.window else {
            #if DEBUG
            print("[RevenueLabMac] showMainWindow failed window=nil")
            #endif
            logger.error("showMainWindow failed window=nil")
            return
        }

        let intersectsAnyScreen = NSScreen.screens.contains { screen in
            screen.visibleFrame.intersects(window.frame)
        }
        if !intersectsAnyScreen {
            #if DEBUG
            print("[RevenueLabMac] showMainWindow recenter offscreen window")
            #endif
            logger.info("showMainWindow recenter offscreen window")
            window.center()
        }

        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        #if DEBUG
        print("[RevenueLabMac] showMainWindow done visible=\(window.isVisible)")
        #endif
        logger.info("showMainWindow done visible=\(window.isVisible) frame=\(window.frame.debugDescription, privacy: .public)")
    }
}
