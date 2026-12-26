import UIKit

final class ProductController: UIViewController, UIScrollViewDelegate {
    @IBOutlet private weak var gallery: UIScrollView!
    @IBOutlet private weak var previews: UIScrollView!
    @IBOutlet private weak var progress: UIView!
    private var product: Product?
    private var baseURL: URL?
    private let indicator = UIView()
    private var thumbnails: [(button: UIButton, image: UIImageView)] = []
    private var page = 0
    private var pageWidth: CGFloat = 0

    func configure(product: Product, baseURL: URL?) {
        self.product = product
        self.baseURL = baseURL
    }
    // MARK: Галерея и миниатюры
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let product = product else { return }
        title = product.name
        navigationItem.rightBarButtonItem = navigationArtwork("magnifyingglass")
        gallery.delegate = self
        gallery.contentInsetAdjustmentBehavior = .never
        indicator.backgroundColor = UIColor(white: 0.36, alpha: 1)
        progress.addSubview(indicator)
        progress.isHidden = product.photos.count < 2
        let images = stack([], axis: .horizontal)
        let miniatures = stack([], spacing: 4, axis: .horizontal)
        let rows: [(UIScrollView, UIStackView)] = [(gallery, images), (previews, miniatures)]
        for (scroll, row) in rows {
            scroll.place(row)
            NSLayoutConstraint.activate([
                row.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
                row.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
                row.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
                row.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
                row.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor)
            ])
        }
        for (index, path) in product.photos.enumerated() {
            let photo = ProductPhoto()
            images.addArrangedSubview(photo)
            photo.widthAnchor.constraint(equalTo: gallery.frameLayoutGuide.widthAnchor).isActive = true
            let thumbnail = UIImageView()
            thumbnail.contentMode = .scaleAspectFit
            thumbnail.isUserInteractionEnabled = false
            // Основное фото и миниатюра используют один ответ.
            photo.show(path, base: baseURL) { [weak thumbnail] image in
                thumbnail?.image = image
            }
            thumbnail.backgroundColor = photo.backgroundColor
            let button = UIButton(type: .custom)
            button.backgroundColor = .black
            button.fill(with: thumbnail)
            button.accessibilityLabel = "Photo \(index + 1)"
            button.addAction(UIAction { [weak self] _ in
                guard let self = self else { return }
                self.gallery.setContentOffset(CGPoint(x: CGFloat(index) * self.pageWidth, y: 0), animated: true)
            }, for: .touchUpInside)
            miniatures.addArrangedSubview(button)
            button.widthAnchor.constraint(equalTo: button.heightAnchor).isActive = true
            thumbnails.append((button, thumbnail))
        }
        select(product.cover)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if pageWidth != gallery.bounds.width {
            gallery.layoutIfNeeded()
            pageWidth = gallery.bounds.width
            gallery.contentOffset.x = CGFloat(page) * pageWidth
        }
        positionIndicator()
    }
    // MARK: Бегунок галереи
    private func positionIndicator() {
        guard pageWidth > 0, thumbnails.count > 1 else { return }
        let distance = pageWidth * CGFloat(thumbnails.count - 1)
        let fraction = max(0, min(1, gallery.contentOffset.x / distance))
        let width = progress.bounds.width * 0.12
        indicator.frame = CGRect(x: (progress.bounds.width - width) * fraction, y: 0,
                                 width: width, height: progress.bounds.height)
    }
    // MARK: Выбор миниатюры при свайпе
    private func select(_ index: Int) {
        guard thumbnails.indices.contains(index) else { return }
        page = index
        for (i, thumb) in thumbnails.enumerated() {
            thumb.button.isSelected = i == page
            thumb.image.alpha = i == page ? 0.9 : 1
        }
        let button = thumbnails[index].button
        previews.scrollRectToVisible(button.convert(button.bounds, to: previews), animated: true)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard pageWidth > 0 else { return }
        positionIndicator()
        let target = Int((scrollView.contentOffset.x / pageWidth).rounded())
        if target != page { select(target) }
    }
}
