//
//  IAPProductIDs.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

enum IAPProductIDs {
    // TODO: App Store Connect에서 동일 Product ID를 생성/연결해야 실제 결제가 동작합니다.
    static let proMonthly = "com.example.revenuelab.pro.monthly"
    static let proYearly = "com.example.revenuelab.pro.yearly"

    static let all: [String] = [
        proMonthly,
        proYearly
    ]
}
