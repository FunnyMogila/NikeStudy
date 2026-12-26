import UIKit

// В макете строки заголовка разбиты вручную. Уменьшаем кегль для узких экранов.
func styleHeadline(_ result: UILabel, size: CGFloat, lineHeight: CGFloat, width: CGFloat) {
    let text = result.text ?? ""
    let rows = text.components(separatedBy: "\n")
    let font = UIFont.systemFont(ofSize: size, weight: .semibold)
    let longest = rows.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 1
    let scale = min(1, width / max(1, longest))
    let scaledFont = font.withSize(size * scale)
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineSpacing = max(0, lineHeight * scale - scaledFont.lineHeight)
    result.attributedText = NSAttributedString(string: text, attributes: [
        .kern: -0.5 * scale, .paragraphStyle: paragraph, .font: scaledFont,
        .foregroundColor: UIColor.white
    ])
    result.isAccessibilityElement = true
    result.accessibilityTraits = .header
}
// MARK: - Приветствие
final class WelcomeController: UIViewController {
    @IBOutlet private weak var background: UIImageView!
    @IBOutlet private weak var mark: UIImageView!
    @IBOutlet private weak var content: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var joinButton: UIButton!
    @IBOutlet private weak var signInButton: UIButton!
    private var started = false
    private var titleWidth: CGFloat = 0
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    // MARK: Градиент и кнопки
    override func viewDidLoad() {
        super.viewDidLoad()
        background.fill(with: Shade([0.30, 0.30, 1, 1], positions: [0, 0.36, 0.83, 1]))
        stylePill(joinButton)
        stylePill(signInButton, outline: true)
        background.alpha = 0
        content.alpha = 0
    }
    // MARK: Join Us и показ формы
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let form = segue.destination as? RegistrationController {
            form.modalPresentationStyle = .pageSheet
            form.sheetPresentationController?.detents = [.large()]
        }
    }
    // MARK: Анимация логотипа и фона
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if titleLabel.bounds.width > 0, titleWidth != titleLabel.bounds.width {
            titleWidth = titleLabel.bounds.width
            styleHeadline(titleLabel, size: 28, lineHeight: 33, width: titleWidth)
            view.layoutIfNeeded()
        }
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
}
