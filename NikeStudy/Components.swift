import UIKit

extension UIView {
    func place(_ child: UIView) {
        addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
    }

    func fill(with child: UIView, inset: CGFloat = 0) {
        place(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: topAnchor, constant: inset),
            child.leadingAnchor.constraint(equalTo: leadingAnchor, constant: inset),
            child.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -inset),
            child.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -inset)
        ])
    }
}

func label(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight = .regular,
           color: UIColor = .black, lines: Int = 0) -> UILabel {
    let result = UILabel()
    result.text = text
    result.font = .systemFont(ofSize: size, weight: weight)
    result.textColor = color
    result.numberOfLines = lines
    return result
}

func stack(_ views: [UIView], spacing: CGFloat = 0, axis: NSLayoutConstraint.Axis = .vertical) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views)
    stack.spacing = spacing
    stack.axis = axis
    return stack
}

func picture(_ name: String, mode: UIView.ContentMode = .scaleAspectFill) -> UIImageView {
    let image = UIImageView(image: UIImage(named: name))
    image.contentMode = mode
    image.clipsToBounds = true
    image.isAccessibilityElement = false
    return image
}

// В макете эти значки относятся к оформлению, у них нет действий.
func navigationArtwork(_ symbol: String) -> UIBarButtonItem {
    let image = UIImageView(image: UIImage(systemName: symbol))
    image.tintColor = .black
    image.isAccessibilityElement = false
    return UIBarButtonItem(customView: image)
}

func pill(_ title: String, outline: Bool = false, action: @escaping () -> Void) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
    button.setTitleColor(outline ? .white : .black, for: .normal)
    button.backgroundColor = outline ? .clear : .white
    button.layer.cornerRadius = 25
    button.layer.borderWidth = outline ? 1 : 0
    button.layer.borderColor = UIColor.white.cgColor
    button.heightAnchor.constraint(equalToConstant: 50).isActive = true
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
}

final class Shade: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    init(_ stops: [CGFloat], positions: [NSNumber]? = nil) {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        let gradient = layer as! CAGradientLayer
        gradient.colors = stops.map { UIColor.black.withAlphaComponent($0).cgColor }
        gradient.locations = positions
    }

    required init?(coder: NSCoder) { fatalError() }
}

func progressStrip(_ fraction: CGFloat, width: CGFloat = 166) -> UIView {
    let track = UIView()
    track.backgroundColor = .white.withAlphaComponent(0.35)
    track.layer.cornerRadius = 2
    let fill = UIView()
    fill.backgroundColor = .white
    fill.layer.cornerRadius = 2
    track.place(fill)
    NSLayoutConstraint.activate([
        track.heightAnchor.constraint(equalToConstant: 4),
        track.widthAnchor.constraint(equalToConstant: width),
        fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: fraction),
        fill.heightAnchor.constraint(equalTo: track.heightAnchor),
        fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
        fill.topAnchor.constraint(equalTo: track.topAnchor)
    ])
    return track
}

// Одна и та же полоса работает для разделов Shop и для фильтров каталога.
final class CategoryStrip: UIScrollView {
    private let row = UIStackView()
    private let line = UIView()
    private var buttons: [UIButton] = []
    private(set) var index = 0
    var onSelect: ((Int) -> Void)?

    init(_ titles: [String], spacing: CGFloat = 22, inset: CGFloat = 20) {
        super.init(frame: .zero)
        showsHorizontalScrollIndicator = false
        delaysContentTouches = false
        contentInsetAdjustmentBehavior = .never
        row.axis = .horizontal
        row.spacing = spacing
        place(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentLayoutGuide.leadingAnchor, constant: inset),
            row.trailingAnchor.constraint(equalTo: contentLayoutGuide.trailingAnchor, constant: -inset),
            row.topAnchor.constraint(equalTo: contentLayoutGuide.topAnchor),
            row.bottomAnchor.constraint(equalTo: contentLayoutGuide.bottomAnchor),
            row.heightAnchor.constraint(equalTo: frameLayoutGuide.heightAnchor)
        ])
        for (i, title) in titles.enumerated() {
            let item = UIButton(type: .custom)
            item.setTitle(title, for: .normal)
            item.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
            item.setTitleColor(.systemGray, for: .normal)
            item.setTitleColor(.black, for: .selected)
            item.isSelected = i == 0
            item.accessibilityIdentifier = title
            item.setContentCompressionResistancePriority(.required, for: .horizontal)
            item.addAction(UIAction { [weak self] _ in
                self?.select(i)
                self?.onSelect?(i)
            }, for: .touchUpInside)
            row.addArrangedSubview(item)
            buttons.append(item)
        }
        line.backgroundColor = .black
        addSubview(line)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard buttons.indices.contains(index) else { return }
        row.layoutIfNeeded()
        let rect = row.convert(buttons[index].frame, to: self)
        line.frame = CGRect(x: rect.minX, y: bounds.height - 2, width: rect.width, height: 2)
    }

    func select(_ newIndex: Int) {
        guard buttons.indices.contains(newIndex) else { return }
        layoutIfNeeded()
        buttons[index].isSelected = false
        index = newIndex
        buttons[index].isSelected = true
        setNeedsLayout()
        UIView.animate(withDuration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.26,
                       delay: 0, options: [.beginFromCurrentState, .curveEaseInOut]) {
            self.layoutIfNeeded()
        }
        let rect = row.convert(buttons[index].frame, to: self)
        scrollRectToVisible(rect.insetBy(dx: -18, dy: 0), animated: true)
    }
}
