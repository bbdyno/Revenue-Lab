//
//  AboutViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit
import SnapKit
import RevenueLabCore

final class AboutViewController: UIViewController {
    private let versionLabel = UILabel()
    private let buildLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.aboutTitle

        configureUI()
        bindBuildInfo()
    }

    private func configureUI() {
        view.backgroundColor = .systemBackground

        versionLabel.font = .preferredFont(forTextStyle: .body)
        buildLabel.font = .preferredFont(forTextStyle: .body)

        view.addSubview(versionLabel)
        view.addSubview(buildLabel)

        versionLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
        }

        buildLabel.snp.makeConstraints { make in
            make.top.equalTo(versionLabel.snp.bottom).offset(12)
            make.leading.trailing.equalTo(versionLabel)
        }
    }

    private func bindBuildInfo() {
        let info = AppBuildInfo(bundle: .main)
        versionLabel.text = "\(RevenueLabStrings.versionLabel): \(info.version)"
        buildLabel.text = "\(RevenueLabStrings.buildLabel): \(info.buildTag)"
    }
}
