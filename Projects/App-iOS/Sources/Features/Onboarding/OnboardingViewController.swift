import UIKit
import SnapKit

final class OnboardingViewController: UIViewController {

    struct Page {
        let iconName: String
        let iconColor: UIColor
        let title: String
        let subtitle: String
    }

    private let pages: [Page] = [
        Page(
            iconName: "list.bullet.rectangle.portrait",
            iconColor: TFColor.accent,
            title: RevenueLabStrings.onboardingPage1Title,
            subtitle: RevenueLabStrings.onboardingPage1Subtitle
        ),
        Page(
            iconName: "play.square",
            iconColor: TFColor.sky,
            title: RevenueLabStrings.onboardingPage2Title,
            subtitle: RevenueLabStrings.onboardingPage2Subtitle
        ),
        Page(
            iconName: "chart.bar.xaxis",
            iconColor: TFColor.lavender,
            title: RevenueLabStrings.onboardingPage3Title,
            subtitle: RevenueLabStrings.onboardingPage3Subtitle
        )
    ]

    var onFinished: (() -> Void)?

    private let scrollView = UIScrollView()
    private let pageControl = UIPageControl()
    private let skipButton = UIButton(type: .system)
    private let nextButton = TFPrimaryButton(title: "")
    private var pageViews: [UIView] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TFColor.background
        setupUI()
        updateButtonState()
    }

    // MARK: - Setup

    private func setupUI() {
        // Skip button (top-right)
        skipButton.setTitle(RevenueLabStrings.onboardingSkip, for: .normal)
        skipButton.titleLabel?.font = TFTypography.callout(weight: .medium)
        skipButton.setTitleColor(TFColor.textSecondary, for: .normal)
        skipButton.addTarget(self, action: #selector(didTapSkip), for: .touchUpInside)

        view.addSubview(skipButton)
        skipButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(TFSpacing.lg)
            make.trailing.equalToSuperview().offset(-TFSpacing.screenMargin)
        }

        // ScrollView
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        scrollView.bounces = false

        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(skipButton.snp.bottom).offset(TFSpacing.xl)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-140)
        }

        // Pages
        for page in pages {
            let pageView = makePageView(page)
            pageViews.append(pageView)
            scrollView.addSubview(pageView)
        }

        // Page control
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = TFColor.accent
        pageControl.pageIndicatorTintColor = TFColor.accent.withAlphaComponent(0.2)
        pageControl.addTarget(self, action: #selector(pageControlChanged), for: .valueChanged)

        view.addSubview(pageControl)
        pageControl.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-100)
        }

        // Next / Get Started button
        nextButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)

        view.addSubview(nextButton)
        nextButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(TFSpacing.screenMargin)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-TFSpacing.xl)
            make.height.equalTo(50)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = scrollView.bounds.width
        let height = scrollView.bounds.height

        for (index, pageView) in pageViews.enumerated() {
            pageView.frame = CGRect(
                x: CGFloat(index) * width,
                y: 0,
                width: width,
                height: height
            )
        }

        scrollView.contentSize = CGSize(width: width * CGFloat(pages.count), height: height)
    }

    // MARK: - Page Factory

    private func makePageView(_ page: Page) -> UIView {
        let container = UIView()

        // Icon
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 56, weight: .light)
        let iconImageView = UIImageView(image: UIImage(systemName: page.iconName, withConfiguration: iconConfig))
        iconImageView.tintColor = page.iconColor
        iconImageView.contentMode = .scaleAspectFit

        let iconBg = UIView()
        iconBg.backgroundColor = page.iconColor.withAlphaComponent(0.08)
        iconBg.layer.cornerRadius = 50
        iconBg.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(56)
        }

        // Title
        let titleLabel = UILabel()
        titleLabel.text = page.title
        titleLabel.font = TFTypography.largeTitle()
        titleLabel.textColor = TFColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.text = page.subtitle
        subtitleLabel.font = TFTypography.body()
        subtitleLabel.textColor = TFColor.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconBg, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = TFSpacing.lg
        stack.alignment = .center

        container.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-TFSpacing.xxl)
            make.leading.trailing.equalToSuperview().inset(TFSpacing.xxl)
        }

        iconBg.snp.makeConstraints { make in
            make.size.equalTo(100)
        }

        return container
    }

    // MARK: - Actions

    @objc private func didTapSkip() {
        finishOnboarding()
    }

    @objc private func didTapNext() {
        if pageControl.currentPage < pages.count - 1 {
            let nextPage = pageControl.currentPage + 1
            let offsetX = CGFloat(nextPage) * scrollView.bounds.width
            scrollView.setContentOffset(CGPoint(x: offsetX, y: 0), animated: true)
            pageControl.currentPage = nextPage
            updateButtonState()
        } else {
            finishOnboarding()
        }
    }

    @objc private func pageControlChanged() {
        let offsetX = CGFloat(pageControl.currentPage) * scrollView.bounds.width
        scrollView.setContentOffset(CGPoint(x: offsetX, y: 0), animated: true)
        updateButtonState()
    }

    private func updateButtonState() {
        let isLast = pageControl.currentPage == pages.count - 1
        let title = isLast ? RevenueLabStrings.onboardingGetStarted : RevenueLabStrings.onboardingContinue
        nextButton.updateTitle(title)

        skipButton.isHidden = isLast
    }

    private func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: "RevenueLab.OnboardingCompleted")
        onFinished?()
    }

    static var hasCompletedOnboarding: Bool {
        UserDefaults.standard.bool(forKey: "RevenueLab.OnboardingCompleted")
    }
}

// MARK: - UIScrollViewDelegate

extension OnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let page = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
        pageControl.currentPage = page
        updateButtonState()
    }
}
