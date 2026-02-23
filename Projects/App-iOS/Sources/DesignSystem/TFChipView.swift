import UIKit
import SnapKit

final class TFChipView: UIView {

    var isChipSelected: Bool = false {
        didSet { applyState() }
    }

    private let titleLabel = UILabel()

    init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup() {
        layer.cornerRadius = TFRadius.chip

        titleLabel.font = TFTypography.caption(weight: .medium)
        titleLabel.textAlignment = .center

        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: TFSpacing.xs,
                left: TFSpacing.md,
                bottom: TFSpacing.xs,
                right: TFSpacing.md
            ))
        }

        applyState()
    }

    func updateTitle(_ title: String) {
        titleLabel.text = title
    }

    private func applyState() {
        if isChipSelected {
            backgroundColor = TFColor.accent
            titleLabel.textColor = .white
        } else {
            backgroundColor = TFColor.accentTint(0.08)
            titleLabel.textColor = TFColor.accent
        }
    }
}
