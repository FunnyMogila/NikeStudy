import UIKit

private final class FormField: UIView {
    let input = UITextField()
    let icon = UIButton(type: .system)

    init(_ title: String, sample: String = "", symbol: String? = nil, floating: Bool = true) {
        super.init(frame: .zero)
        layer.borderWidth = 0.8
        layer.borderColor = UIColor.systemGray.cgColor
        layer.cornerRadius = 9
        input.text = sample
        input.accessibilityLabel = title
        input.font = .systemFont(ofSize: 16)
        if !floating {
            input.attributedPlaceholder = NSAttributedString(string: title, attributes: [.foregroundColor: UIColor.black])
        }
        input.returnKeyType = .done
        input.addAction(UIAction { [weak self] _ in self?.input.resignFirstResponder() },
                        for: .editingDidEndOnExit)
        place(input)
        place(icon)
        icon.isHidden = symbol == nil
        icon.tintColor = .black
        icon.setImage(symbol.flatMap { UIImage(systemName: $0) }, for: .normal)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 55),
            input.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            input.trailingAnchor.constraint(equalTo: icon.leadingAnchor, constant: -4),
            input.centerYAnchor.constraint(equalTo: centerYAnchor),
            input.heightAnchor.constraint(equalToConstant: 44),
            icon.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            icon.centerYAnchor.constraint(equalTo: centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: symbol == nil ? 0 : 44),
            icon.heightAnchor.constraint(equalToConstant: 44)
        ])
        if floating {
            let caption = label(" \(title) ", 12, color: .systemGray)
            caption.backgroundColor = .white
            place(caption)
            NSLayoutConstraint.activate([
                caption.centerYAnchor.constraint(equalTo: topAnchor),
                caption.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10)
            ])
        }
    }

    required init?(coder: NSCoder) { fatalError() }
}

final class RegistrationController: UIViewController {
    private let scroll = UIScrollView()
    private let birthday = FormField("Date of Birth", symbol: "calendar", floating: false)
    private let picker = UIDatePicker()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        let cancel = UIButton(type: .system)
        cancel.setTitle("Cancel", for: .normal)
        cancel.tintColor = .systemBlue
        cancel.addAction(UIAction { [weak self] _ in
            self?.view.endEditing(true)
            self?.dismiss(animated: true)
        }, for: .touchUpInside)
        let site = label("accounts.nike.com", 15, .medium, lines: 1)
        let bar = UIView()
        bar.backgroundColor = .systemGray6
        let options = label("aA   ↻", 16, color: .systemBlue)
        bar.place(cancel)
        bar.place(site)
        bar.place(options)
        let footer = browserFooter()
        view.place(bar)
        view.place(scroll)
        view.place(footer)
        scroll.keyboardDismissMode = .interactive
        scroll.contentInsetAdjustmentBehavior = .never
        let margin: CGFloat = view.bounds.width < 360 ? 20 : 34
        let contents = fields()
        scroll.place(contents)
        // Панель принадлежит листу. Клавиатура ограничивает лишь видимую часть формы.
        // При закрытии лист может уехать ниже клавиатуры, сохраняя размеры панелей.
        let aboveKeyboard = scroll.bottomAnchor.constraint(lessThanOrEqualTo: view.keyboardLayoutGuide.topAnchor)
        aboveKeyboard.priority = UILayoutPriority(999)
        let fillAvailableSpace = scroll.bottomAnchor.constraint(equalTo: footer.topAnchor)
        fillAvailableSpace.priority = .defaultHigh
        NSLayoutConstraint.activate([
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bar.heightAnchor.constraint(equalToConstant: 56),
            cancel.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 14),
            cancel.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            cancel.heightAnchor.constraint(equalToConstant: 44),
            site.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            site.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            options.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -14),
            options.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            scroll.topAnchor.constraint(equalTo: bar.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 0),
            scroll.bottomAnchor.constraint(lessThanOrEqualTo: footer.topAnchor),
            aboveKeyboard,
            fillAvailableSpace,
            footer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footer.heightAnchor.constraint(equalToConstant: 50),
            footer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            contents.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 30),
            contents.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -10),
            contents.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: margin),
            contents.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -margin),
            contents.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -2 * margin)
        ])
        NotificationCenter.default.addObserver(self, selector: #selector(revealField),
                                               name: UIResponder.keyboardDidShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(revealField),
                                               name: UITextField.textDidBeginEditingNotification, object: nil)
    }

    // Нижняя панель из макета имитирует оформление браузера. Веб-страница не загружается.
    private func browserFooter() -> UIView {
        let bar = UIView()
        bar.backgroundColor = .systemGray6
        let back = UIImageView(image: UIImage(systemName: "chevron.left"))
        let forward = UIImageView(image: UIImage(systemName: "chevron.right"))
        let share = UIImageView(image: UIImage(systemName: "square.and.arrow.up"))
        bar.tintColor = .systemBlue
        forward.tintColor = .systemGray3
        let row = stack([back, forward, UIView(), share], spacing: 54, axis: .horizontal)
        row.alignment = .center
        bar.fill(with: row, inset: 14)
        bar.accessibilityElementsHidden = true
        return bar
    }

    @objc private func revealField() {
        guard let input = scroll.subviews.flatMap({ $0.allTextFields }).first(where: { $0.isFirstResponder }) else { return }
        scroll.scrollRectToVisible(input.convert(input.bounds, to: scroll).insetBy(dx: 0, dy: -16), animated: true)
    }

    private func fields() -> UIStackView {
        let mark = picture("swoosh", mode: .scaleAspectFit)
        mark.image = mark.image?.withRenderingMode(.alwaysTemplate)
        mark.tintColor = .black
        let logoRow = UIView()
        logoRow.place(mark)
        NSLayoutConstraint.activate([
            mark.leadingAnchor.constraint(equalTo: logoRow.leadingAnchor),
            mark.topAnchor.constraint(equalTo: logoRow.topAnchor),
            mark.widthAnchor.constraint(equalToConstant: 56),
            mark.heightAnchor.constraint(equalToConstant: 21),
            logoRow.heightAnchor.constraint(equalToConstant: 21)
        ])
        let title = label("Now let's make you a\nNike Member.", min(28, view.bounds.width * 0.075), .medium)
        let email = UITextField()
        email.font = .systemFont(ofSize: 15)
        email.text = "john.mobbin1@gmail.com"
        email.textColor = .systemGray
        email.keyboardType = .emailAddress
        email.autocapitalizationType = .none
        email.autocorrectionType = .no
        email.returnKeyType = .done
        email.accessibilityLabel = "Email"
        email.addAction(UIAction { [weak email] _ in email?.resignFirstResponder() }, for: .editingDidEndOnExit)
        let edit = UIButton(type: .system)
        edit.setTitle("Edit", for: .normal)
        edit.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        edit.addAction(UIAction { [weak email] _ in
            email?.becomeFirstResponder()
            email?.selectAll(nil)
        }, for: .touchUpInside)
        edit.setContentCompressionResistancePriority(.required, for: .horizontal)
        let emailRow = stack([email, edit, UIView()], spacing: 4, axis: .horizontal)
        emailRow.heightAnchor.constraint(equalToConstant: 19).isActive = true
        let intro = stack([title, label("We’ve sent a code to", 15), emailRow], spacing: 5)
        intro.setCustomSpacing(14, after: title)
        let code = FormField("Code", symbol: "arrow.triangle.2.circlepath")
        code.input.keyboardType = .numbersAndPunctuation
        code.icon.accessibilityLabel = "Reset sample code"
        code.icon.addAction(UIAction { [weak code] _ in code?.input.text = "35450910" }, for: .touchUpInside)
        let names = stack([FormField("First name"), FormField("Surname")],
                          spacing: 12, axis: .horizontal)
        names.distribution = .fillEqually
        let password = FormField("Password", sample: "NikeDemo22", symbol: "eye")
        password.icon.tintColor = UIColor(red: 0.02, green: 0.02, blue: 0.23, alpha: 1)
        password.input.isSecureTextEntry = true
        password.input.autocorrectionType = .no
        password.input.autocapitalizationType = .none
        password.icon.accessibilityLabel = "Show or hide password"
        password.icon.addAction(UIAction { [weak password] _ in
            guard let password = password else { return }
            password.input.isSecureTextEntry.toggle()
            let symbol = password.input.isSecureTextEntry ? "eye" : "eye.slash"
            password.icon.setImage(UIImage(systemName: symbol), for: .normal)
        }, for: .touchUpInside)
        let length = label("", 12)
        let kinds = label("", 12)
        let hints = stack([password, length, kinds], spacing: 8)
        func updateHints(_ text: String) {
            let green = UIColor(red: 0.42, green: 0.60, blue: 0.38, alpha: 1)
            let longEnough = text.count >= 8
            let mixed = text.contains(where: { $0.isUppercase }) &&
                text.contains(where: { $0.isLowercase }) && text.contains(where: { $0.isNumber })
            length.text = (longEnough ? " ✓ " : " • ") + "Minimum of 8 characters"
            kinds.text = (mixed ? " ✓ " : " • ") + "Uppercase, lowercase letters and one number"
            length.textColor = longEnough ? green : .systemGray
            kinds.textColor = mixed ? green : .systemGray
        }
        updateHints(password.input.text ?? "")
        password.input.addAction(UIAction { [weak password] _ in
            updateHints(password?.input.text ?? "")
        }, for: .editingChanged)
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.maximumDate = Date()
        birthday.input.inputView = picker
        birthday.icon.accessibilityLabel = "Choose birthday"
        birthday.icon.addAction(UIAction { [weak self] _ in self?.birthday.input.becomeFirstResponder() }, for: .touchUpInside)
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
                         UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(setDate))]
        birthday.input.inputAccessoryView = toolbar
        let birth = stack([birthday, label("    Get a Nike Member Reward on your birthday.", 12, color: .systemGray)], spacing: 7)
        let form = stack([logoRow, intro, code, names, hints, birth], spacing: 29)
        form.setCustomSpacing(38, after: intro)
        return form
    }

    @objc private func setDate() {
        birthday.input.text = picker.date.formatted(date: .numeric, time: .omitted)
        birthday.input.resignFirstResponder()
    }
}

private extension UIView {
    var allTextFields: [UITextField] {
        if let field = self as? UITextField { return [field] }
        return subviews.flatMap { $0.allTextFields }
    }
}
