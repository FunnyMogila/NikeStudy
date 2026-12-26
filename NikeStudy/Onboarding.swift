import UIKit
// MARK: - Sign In и две страницы
// Два встроенных контроллера остаются на месте при перелистывании в обе стороны.
final class OnboardingController: UIViewController, UIScrollViewDelegate {
    @IBOutlet private weak var pages: UIScrollView!
    @IBOutlet private weak var introPage: UIView!
    @IBOutlet private weak var interestsPage: UIView!
    @IBOutlet private weak var track: UIView!
    @IBOutlet private weak var fill: UIView!
    @IBOutlet private weak var filledWidth: NSLayoutConstraint!
    private var lastWidth: CGFloat = 0
    private var position: CGFloat = 0

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        pages.contentInsetAdjustmentBehavior = .never
        pages.delegate = self
        pages.accessibilityIdentifier = "onboardingPages"
        track.layer.cornerRadius = 2
        fill.layer.cornerRadius = 2
        track.isAccessibilityElement = true
        track.accessibilityIdentifier = "onboardingProgress"
        track.accessibilityLabel = "Progress"
        track.accessibilityTraits = .updatesFrequently
        updateProgress(0)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = pages.bounds.width
        guard width > 0 else { return }
        if width != lastWidth {
            lastWidth = width
            pages.contentOffset.x = position.rounded() * width
        }
        scrollViewDidScroll(pages)
    }
    // MARK: Get Started и перелистывание
    func showInterests() {
        let target = CGPoint(x: pages.bounds.width, y: 0)
        pages.setContentOffset(target, animated: !UIAccessibility.isReduceMotionEnabled)
    }
    // MARK: Шкала прогресса от 35% до 45%
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.bounds.width
        guard width > 0, width == lastWidth else { return }
        updateProgress(min(1, max(0, scrollView.contentOffset.x / width)))
    }

    private func updateProgress(_ fraction: CGFloat) {
        position = fraction
        // Одна шкала над обеими страницами. При отмене жеста заполнение откатывается.
        let progress = 0.35 + (0.45 - 0.35) * fraction
        let filled = track.bounds.width * progress
        if filledWidth.constant != filled { filledWidth.constant = filled }
        track.accessibilityValue = "\(Int((100 * progress).rounded()))%"
        introPage.accessibilityElementsHidden = fraction >= 0.5
        interestsPage.accessibilityElementsHidden = fraction < 0.5
    }
}
// MARK: - Коллаж и градиенты
final class IntroController: UIViewController {
    @IBOutlet private weak var collage: UIScrollView!
    @IBOutlet private weak var mosaic: UIView!
    @IBOutlet private weak var heading: UILabel!
    @IBOutlet private weak var startButton: UIButton!
    @IBOutlet private weak var photo: UIImageView!
    private var headingWidth: CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        collage.accessibilityIdentifier = "introCollage"
        collage.contentInsetAdjustmentBehavior = .never
        for tile in mosaic.subviews {
            tile.layer.cornerRadius = 6
        }
        photo.accessibilityIdentifier = "collagePhoto"
        photo.accessibilityLabel = "Training"
        photo.isAccessibilityElement = true
        photo.accessibilityTraits = .image
        let top = Shade([1, 1, 0.6, 0.14, 0], positions: [0, 0.08, 0.26, 0.36, 0.46])
        let bottom = Shade([0, 0.93, 1], positions: [0.83, 0.925, 1])
        for shade in [top, bottom] {
            view.fill(with: shade)
            view.insertSubview(shade, belowSubview: heading)
        }
        stylePill(startButton)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard heading.bounds.width > 0, headingWidth != heading.bounds.width else { return }
        headingWidth = heading.bounds.width
        styleHeadline(heading, size: 30, lineHeight: 39, width: headingWidth)
    }

    @IBAction private func getStarted(_ sender: UIButton) {
        (parent as? OnboardingController)?.showInterests()
    }
}
// MARK: - Список интересов
final class InterestsController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var background: UIImageView!
    @IBOutlet private weak var table: UITableView!
    @IBOutlet private weak var nextButton: UIButton!
    private let interests = ["Air Max", "Baseball", "Big & Tall", "Cross-Training", "Dance",
                             "Lacrosse", "Maternity", "N7", "Nike Sportswear"]
    private var selection = Set<Int>()

    override func viewDidLoad() {
        super.viewDidLoad()
        background.fill(with: Shade([0.08, 0, 0.16]))
        stylePill(nextButton)
        table.contentInsetAdjustmentBehavior = .never
        table.backgroundColor = .clear
        table.separatorColor = .white.withAlphaComponent(0.24)
        table.separatorInset = .zero
        table.rowHeight = 96
        table.showsVerticalScrollIndicator = false
        table.dataSource = self
        table.delegate = self
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { interests.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "interest") as? InterestCell
            ?? InterestCell(style: .default, reuseIdentifier: "interest")
        let chosen = selection.contains(indexPath.row)
        cell.icon.image = UIImage(named: "interest\(indexPath.row + 1)")
        cell.name.text = interests[indexPath.row]
        cell.name.textColor = .white.withAlphaComponent(chosen ? 1 : 0.68)
        cell.accessibilityIdentifier = interests[indexPath.row]
        cell.accessibilityLabel = interests[indexPath.row]
        cell.accessibilityValue = chosen ? "On" : "Off"
        let icon = UIImageView(image: UIImage(systemName: chosen ? "checkmark.circle.fill" : "circle",
                                              withConfiguration: UIImage.SymbolConfiguration(pointSize: 27, weight: .thin)))
        icon.tintColor = .white.withAlphaComponent(chosen ? 1 : 0.55)
        cell.accessoryView = icon
        cell.accessibilityTraits = chosen ? [.button, .selected] : .button
        return cell
    }
    // MARK: Выбор и снятие отметки
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if !selection.insert(indexPath.row).inserted { selection.remove(indexPath.row) }
        tableView.reloadRows(at: [indexPath], with: .none)
    }
}
// MARK: - Ячейка интереса
private final class InterestCell: UITableViewCell {
    let icon = UIImageView()
    let name = label("", 22, lines: 1)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        icon.contentMode = .scaleAspectFill
        icon.clipsToBounds = true
        icon.layer.cornerRadius = 32
        name.adjustsFontSizeToFitWidth = true
        name.minimumScaleFactor = 0.65
        contentView.place(icon)
        contentView.place(name)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 64),
            icon.heightAnchor.constraint(equalToConstant: 64),
            icon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            icon.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            name.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 20),
            name.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            name.centerYAnchor.constraint(equalTo: icon.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }
}
// MARK: - Next и переход в магазин
// Next завершает знакомство. Новый корень окна загружает ссылка на Store.storyboard.
final class FinishOnboardingSegue: UIStoryboardSegue {
    override func perform() {
        guard let window = source.view.window else { return }
        let store = destination
        UIView.transition(with: window, duration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.3,
                          options: .transitionCrossDissolve, animations: {
            window.rootViewController = store
        })
    }
}
