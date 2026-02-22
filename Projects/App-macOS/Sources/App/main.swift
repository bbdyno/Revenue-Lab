//
//  main.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit

private let app = NSApplication.shared
private let delegate = AppDelegate()
app.delegate = delegate
_ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
