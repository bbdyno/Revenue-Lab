import UIKit
import SnapKit

final class TFCardView: UIView {

    let contentView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCard()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setupCard() {
        backgroundColor = TFColor.cardBackground
        layer.cornerRadius = TFRadius.card
        layer.borderWidth = 1
        layer.borderColor = TFColor.cardBorder.cgColor

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.04
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 8

        addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(TFSpacing.lg)
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        layer.borderColor = TFColor.cardBorder.cgColor
    }
}
