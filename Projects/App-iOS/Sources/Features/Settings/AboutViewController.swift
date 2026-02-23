import UIKit
import SnapKit
import RevenueLabCore

final class AboutViewController: UIViewController {
    private let versionLabel = UILabel()
    private let buildLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.aboutTitle
        view.backgroundColor = TFColor.background

        configureUI()
        bindBuildInfo()
    }

    private func configureUI() {
        versionLabel.font = TFTypography.body()
        versionLabel.textColor = TFColor.textPrimary
        buildLabel.font = TFTypography.body()
        buildLabel.textColor = TFColor.textSecondary

        let card = TFCardView()

        view.addSubview(card)
        card.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(TFSpacing.xl)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(TFSpacing.screenMargin)
        }

        card.contentView.addSubview(versionLabel)
        card.contentView.addSubview(buildLabel)

        versionLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }

        buildLabel.snp.makeConstraints { make in
            make.top.equalTo(versionLabel.snp.bottom).offset(TFSpacing.sm)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    private func bindBuildInfo() {
        let info = AppBuildInfo(bundle: .main)
        versionLabel.text = "\(RevenueLabStrings.versionLabel): \(info.version)"
        buildLabel.text = "\(RevenueLabStrings.buildLabel): \(info.buildTag)"
    }
}
