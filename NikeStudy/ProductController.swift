import UIKit

final class ProductController: UIViewController, UIScrollViewDelegate {
    private let product: Product
    private let baseURL: URL?
    private let gallery = UIScrollView()
    private let previews = UIScrollView()
    private let progress = UIView()
    private let indicator = UIView()
    private var thumbnails: [(button: UIButton, image: UIImageView)] = []
    private var page = 0
    private var pageWidth: CGFloat = 0

    init(product: Product, baseURL: URL?) {
        self.product = product
        self.baseURL = baseURL
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = product.name
        view.backgroundColor = .white
        navigationItem.rightBarButtonItem = navigationArtwork("magnifyingglass")
        gallery.isPagingEnabled = true
        gallery.delegate = self
        gallery.showsHorizontalScrollIndicator = false
        gallery.contentInsetAdjustmentBehavior = .never
        previews.showsHorizontalScrollIndicator = false
        progress.backgroundColor = UIColor(white: 0.87, alpha: 1)
        indicator.backgroundColor = UIColor(white: 0.36, alpha: 1)
        progress.addSubview(indicator)
        progress.isHidden = product.photos.count < 2
        view.place(gallery)
        view.place(progress)
        view.place(previews)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            gallery.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            gallery.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            gallery.topAnchor.constraint(equalTo: safe.topAnchor),
            gallery.bottomAnchor.constraint(equalTo: previews.topAnchor, constant: -5),
            progress.centerXAnchor.constraint(equalTo: gallery.centerXAnchor),
            progress.widthAnchor.constraint(equalTo: gallery.widthAnchor, multiplier: 0.66),
            progress.heightAnchor.constraint(equalToConstant: 3),
            progress.bottomAnchor.constraint(equalTo: gallery.bottomAnchor, constant: -19),
            previews.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            previews.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            previews.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.252),
            previews.bottomAnchor.constraint(equalTo: safe.bottomAnchor)
        ])
        let images = stack([], axis: .horizontal)
        let miniatures = stack([], spacing: 4, axis: .horizontal)
        for (scroll, row) in [(gallery, images), (previews, miniatures)] {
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

    private func positionIndicator() {
        guard pageWidth > 0, thumbnails.count > 1 else { return }
        let distance = pageWidth * CGFloat(thumbnails.count - 1)
        let fraction = max(0, min(1, gallery.contentOffset.x / distance))
        let width = progress.bounds.width * 0.12
        indicator.frame = CGRect(x: (progress.bounds.width - width) * fraction, y: 0,
                                 width: width, height: progress.bounds.height)
    }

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
