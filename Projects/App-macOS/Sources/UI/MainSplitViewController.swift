//
//  MainSplitViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit
import RevenueLabCore

protocol SidebarSelectionDelegate: AnyObject {
    func sidebarViewController(_ viewController: SidebarViewController, didSelect scenario: Scenario)
}

final class MainSplitViewController: NSSplitViewController {
    private let sidebarViewController = SidebarViewController()
    private let contentViewController = ContentViewController()

    override func viewDidLoad() {
        super.viewDidLoad()

        sidebarViewController.delegate = self

        let sidebarItem = NSSplitViewItem(sidebarWithViewController: sidebarViewController)
        let contentItem = NSSplitViewItem(viewController: contentViewController)
        sidebarItem.minimumThickness = 220
        sidebarItem.maximumThickness = 360
        contentItem.minimumThickness = 400

        addSplitViewItem(sidebarItem)
        addSplitViewItem(contentItem)
    }
}

extension MainSplitViewController: SidebarSelectionDelegate {
    func sidebarViewController(_ viewController: SidebarViewController, didSelect scenario: Scenario) {
        contentViewController.updateScenario(scenario)
    }
}
