import UIKit

// В макете строки заголовка разбиты вручную. Уменьшаем кегль для узких экранов.
private func headline(_ text: String, size: CGFloat, lineHeight: CGFloat, width: CGFloat) -> UILabel {
    let rows = text.components(separatedBy: "\n")
    let font = UIFont.systemFont(ofSize: size, weight: .semibold)
    let longest = rows.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 1
    let scale = min(1, width / max(1, longest))
    let result = label("", size * scale, .semibold, color: .white)
    let scaledFont = font.withSize(size * scale)
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineSpacing = max(0, lineHeight * scale - scaledFont.lineHeight)
    result.attributedText = NSAttributedString(string: text, attributes: [
        .kern: -0.5 * scale, .paragraphStyle: paragraph, .font: scaledFont,
        .foregroundColor: UIColor.white
    ])
    result.isAccessibilityElement = true
    result.accessibilityTraits = .header
    return result
}

final class WelcomeController: UIViewController {
    private let background = UIView()
    private let mark = picture("swoosh", mode: .scaleAspectFit)
    private let content = UIView()
    private var started = false
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        view.fill(with: background)
        background.fill(with: picture("welcome"))
        // Полупрозрачный чёрный слой и нижний градиент из фрейма 2.
        background.fill(with: Shade([0.30, 0.30, 1, 1], positions: [0, 0.36, 0.83, 1]))
        let text = headline("Nike App\nBringing Nike Members\nthe best products,\ninspiration and stories\nin sport.",
                            size: 28, lineHeight: 33, width: view.bounds.width - 44)

        let buttons = stack([
            pill("Join Us") { [weak self] in self?.showRegistration() },
            pill("Sign In", outline: true) { [weak self] in
                self?.navigationController?.pushViewController(IntroController(), animated: true)
            }
        ], spacing: 13, axis: .horizontal)
        buttons.distribution = .fillEqually

        view.place(content)
        content.place(text)
        content.place(buttons)
        view.place(mark)
        let bottom = buttons.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -64)
        bottom.priority = .defaultHigh
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -26),
            content.topAnchor.constraint(equalTo: text.topAnchor),
            text.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            text.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            buttons.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 32),
            buttons.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 1),
            buttons.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -1),
            buttons.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            bottom,
            buttons.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            mark.widthAnchor.constraint(equalToConstant: 76),
            mark.heightAnchor.constraint(equalToConstant: 28),
            mark.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 1),
            mark.bottomAnchor.constraint(equalTo: text.topAnchor, constant: -44),
            mark.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])
        background.alpha = 0
        content.alpha = 0
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if !started && !UIAccessibility.isReduceMotionEnabled {
            mark.transform = CGAffineTransform(translationX: view.bounds.midX - mark.center.x,
                                              y: view.bounds.midY - mark.center.y)
                .scaledBy(x: 130.0 / 76.0, y: 130.0 / 76.0)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        view.layoutIfNeeded()
        let reduce = UIAccessibility.isReduceMotionEnabled
        UIView.animate(withDuration: reduce ? 0.2 : 0.85, delay: reduce ? 0 : 0.65,
                       options: [.curveEaseInOut], animations: {
            self.mark.transform = .identity
            self.background.alpha = 1
            self.content.alpha = 1
        })
    }

    private func showRegistration() {
        let form = RegistrationController()
        form.modalPresentationStyle = .pageSheet
        form.sheetPresentationController?.detents = [.large()]
        present(form, animated: true)
    }
}

final class IntroController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.18, alpha: 1)
        let collage = UIView()
        view.fill(with: collage)
        // Пропорции мозаики из макета 375 × 812. Каждая фотография — отдельный слой.
        let tiles: [(String, CGFloat, CGFloat, CGFloat, CGFloat)] = [
            ("tile1", 11, 222, 142, 184), ("tile2", 166, 204, 198, 202),
            ("tile3", 0, 419, 154, 304), ("tile4", 166, 418, 144, 203),
            ("tile5", 322, 418, 53, 203), ("tile6", 166, 633, 209, 113),
            ("tile7", 0, 730, 154, 82)
        ]
        for (name, x, y, w, h) in tiles {
            let item = picture(name)
            item.layer.cornerRadius = 6
            if name == "tile2" {
                item.backgroundColor = UIColor(red: 0.23, green: 0.26, blue: 0.27, alpha: 1)
            }
            collage.place(item)
            NSLayoutConstraint.activate([
                item.widthAnchor.constraint(equalTo: collage.widthAnchor, multiplier: w / 375),
                item.heightAnchor.constraint(equalTo: collage.heightAnchor, multiplier: h / 812),
                NSLayoutConstraint(item: item, attribute: .centerX, relatedBy: .equal,
                                   toItem: collage, attribute: .right, multiplier: (x + w / 2) / 375, constant: 0),
                NSLayoutConstraint(item: item, attribute: .centerY, relatedBy: .equal,
                                   toItem: collage, attribute: .bottom, multiplier: (y + h / 2) / 812, constant: 0)
            ])
        }
        view.fill(with: Shade([1, 1, 0.6, 0.14, 0], positions: [0, 0.08, 0.26, 0.36, 0.46]))
        view.fill(with: Shade([0, 0.93, 1], positions: [0.83, 0.925, 1]))
        let strip = progressStrip(0.35)
        let heading = headline("To personalize your\nexperience and\nconnect you to sport,\nwe’ve got a few\nquestions for you.",
                               size: 30, lineHeight: 39, width: view.bounds.width - 42)
        let button = pill("Get Started") { [weak self] in
            self?.navigationController?.pushViewController(InterestsController(), animated: true)
        }
        view.place(strip)
        view.place(heading)
        view.place(button)
        NSLayoutConstraint.activate([
            strip.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            strip.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            heading.topAnchor.constraint(equalTo: strip.bottomAnchor, constant: 32),
            heading.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            heading.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.widthAnchor.constraint(equalToConstant: 162),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18)
        ])
    }
}

final class InterestsController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let interests = ["Air Max", "Baseball", "Big & Tall", "Cross-Training", "Dance",
                             "Lacrosse", "Maternity", "N7", "Nike Sportswear"]
    private var selection = Set<Int>()
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        view.fill(with: picture("interestBackground", mode: .scaleToFill))
        view.fill(with: Shade([0.08, 0, 0.16]))
        let strip = progressStrip(0.45, width: 191)
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorColor = .white.withAlphaComponent(0.24)
        table.separatorInset = .zero
        table.rowHeight = 96
        table.showsVerticalScrollIndicator = false
        table.dataSource = self
        table.delegate = self
        let next = pill("Next") { [weak self] in
            guard let window = self?.view.window else { return }
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                window.rootViewController = StoreTabs()
            })
        }
        view.place(strip)
        view.place(table)
        view.place(next)
        NSLayoutConstraint.activate([
            strip.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            strip.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            table.topAnchor.constraint(equalTo: strip.bottomAnchor, constant: 10),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            table.bottomAnchor.constraint(equalTo: next.topAnchor, constant: -16),
            next.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            next.widthAnchor.constraint(equalToConstant: 135),
            next.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -26)
        ])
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

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if !selection.insert(indexPath.row).inserted { selection.remove(indexPath.row) }
        tableView.reloadRows(at: [indexPath], with: .none)
    }
}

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
