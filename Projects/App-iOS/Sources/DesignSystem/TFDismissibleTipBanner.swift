import UIKit
import SnapKit

final class TFDismissibleTipBanner: UIView {

    private let iconImageView = UIImageView()
    private let textLabel = UILabel()
    private let dismissButton = UIButton(type: .system)
    private let dismissKey: String

    var onDismiss: (() -> Void)?

    init(icon: String, text: String, dismissKey: String) {
        self.dismissKey = dismissKey
        super.init(frame: .zero)
        setup(icon: icon, text: text)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    var isDismissed: Bool {
        UserDefaults.standard.bool(forKey: dismissKey)
    }

    private func setup(icon: String, text: String) {
        backgroundColor = TFColor.sky.withAlphaComponent(0.08)
        layer.cornerRadius = TFRadius.card

        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        iconImageView.image = UIImage(systemName: icon, withConfiguration: config)
        iconImageView.tintColor = TFColor.sky
        iconImageView.contentMode = .scaleAspectFit

        textLabel.text = text
        textLabel.font = TFTypography.callout()
        textLabel.textColor = TFColor.textPrimary
        textLabel.numberOfLines = 0

        let xConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        dismissButton.setImage(UIImage(systemName: "xmark", withConfiguration: xConfig), for: .normal)
        dismissButton.tintColor = TFColor.textTertiary
        dismissButton.addTarget(self, action: #selector(didDismiss), for: .touchUpInside)

        addSubview(iconImageView)
        addSubview(textLabel)
        addSubview(dismissButton)

        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(TFSpacing.lg)
            make.top.equalToSuperview().offset(TFSpacing.md)
            make.size.equalTo(20)
        }

        dismissButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-TFSpacing.md)
            make.top.equalToSuperview().offset(TFSpacing.md)
            make.size.equalTo(24)
        }

        textLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(TFSpacing.sm)
            make.trailing.equalTo(dismissButton.snp.leading).offset(-TFSpacing.sm)
            make.top.equalToSuperview().offset(TFSpacing.md)
            make.bottom.equalToSuperview().offset(-TFSpacing.md)
        }
    }

    @objc private func didDismiss() {
        UserDefaults.standard.set(true, forKey: dismissKey)
        UIView.animate(withDuration: 0.25, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            self.isHidden = true
            self.onDismiss?()
        }
    }
}
