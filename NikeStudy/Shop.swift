import UIKit

private struct Promotion {
    let title: String
    let image: String
}
// MARK: - Подборки Men, Women и Kids
final class ShopController: UIViewController {
    @IBOutlet private weak var scroll: UIScrollView!
    @IBOutlet private weak var categoryContainer: UIView!
    @IBOutlet private weak var carousel: UIScrollView!
    @IBOutlet private weak var banners: UIStackView!
    private let strip = CategoryStrip(["Men", "Women", "Kids"], spacing: 19, inset: 18)
    private let tileRatio: CGFloat = 220.0 / 375.0
    private let tiles = stack([], spacing: 5, axis: .horizontal)

    private let collections = [
        [Promotion(title: "Best Sellers", image: "shop1"), Promotion(title: "Featured in Nike Air", image: "shop2"),
         Promotion(title: "Jordan Essentials", image: "shop3")],
        [Promotion(title: "Nike Air", image: "shop4"), Promotion(title: "Training", image: "shop5"),
         Promotion(title: "Best Sellers", image: "shop1")],
        [Promotion(title: "Everyday Essentials", image: "shop6"), Promotion(title: "Air Max", image: "shop7"),
         Promotion(title: "Club Fleece", image: "shop3")]
    ]
    private let sections = [
        Promotion(title: "New & Featured", image: "banner1"), Promotion(title: "Shoes", image: "banner2"),
        Promotion(title: "Clothing", image: "banner3"), Promotion(title: "Accessories & Equipment", image: "banner4")
    ]
    // MARK: Прокрутка страницы и карусели
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.rightBarButtonItem = navigationArtwork("magnifyingglass")
        scroll.contentInsetAdjustmentBehavior = .never
        carousel.accessibilityIdentifier = "shopCollections"
        scroll.accessibilityIdentifier = "shopContent"
        categoryContainer.fill(with: strip)
        carousel.place(tiles)
        NSLayoutConstraint.activate([
            tiles.topAnchor.constraint(equalTo: carousel.contentLayoutGuide.topAnchor),
            tiles.leadingAnchor.constraint(equalTo: carousel.contentLayoutGuide.leadingAnchor, constant: 20),
            tiles.trailingAnchor.constraint(equalTo: carousel.contentLayoutGuide.trailingAnchor, constant: -20),
            tiles.bottomAnchor.constraint(equalTo: carousel.contentLayoutGuide.bottomAnchor),
            tiles.heightAnchor.constraint(equalTo: carousel.frameLayoutGuide.heightAnchor)
        ])
        strip.onSelect = { [weak self] _ in self?.reload() }
        reload()
    }
    // MARK: Обновление плиток и баннеров
    private func reload() {
        let groups: [UIStackView] = [tiles, banners]
        for group in groups {
            for item in group.arrangedSubviews { item.removeFromSuperview() }
        }
        for item in collections[strip.index] {
            let tile = UIView()
            tiles.addArrangedSubview(tile)
            // На фрейме 7 видны первые 130 из 220 точек второй фотографии.
            let widthRatio: CGFloat = item.image == "shop2" ? 130.0 / 375.0 : tileRatio
            let image = picture(item.image, mode: item.image == "shop1" || item.image == "shop2" ? .scaleAspectFill : .scaleAspectFit)
            image.backgroundColor = UIColor(white: item.image == "shop6" ? 246.0 / 255.0 : 242.0 / 255.0, alpha: 1)
            let title = label(item.title, 15, .semibold, lines: 1)
            title.adjustsFontSizeToFitWidth = true
            title.minimumScaleFactor = 0.8
            tile.place(image)
            tile.place(title)
            NSLayoutConstraint.activate([
                tile.widthAnchor.constraint(equalTo: carousel.frameLayoutGuide.widthAnchor, multiplier: widthRatio),
                image.leadingAnchor.constraint(equalTo: tile.leadingAnchor),
                image.trailingAnchor.constraint(equalTo: tile.trailingAnchor),
                image.topAnchor.constraint(equalTo: tile.topAnchor),
                image.heightAnchor.constraint(equalTo: carousel.frameLayoutGuide.widthAnchor, multiplier: tileRatio),
                title.leadingAnchor.constraint(equalTo: tile.leadingAnchor),
                title.trailingAnchor.constraint(equalTo: tile.trailingAnchor),
                title.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 16)
            ])
        }
        carousel.contentOffset = .zero
        for offset in sections.indices {
            let item = sections[(offset + strip.index) % sections.count]
            let banner = UIView()
            banners.addArrangedSubview(banner)
            banner.fill(with: picture(item.image))
            banner.fill(with: Shade([0.10, 0.38, 0.20], positions: [0, 0.5, 1]))
            let title = label(item.title, 20, .semibold, color: .white)
            banner.place(title)
            NSLayoutConstraint.activate([
                banner.heightAnchor.constraint(equalTo: banner.widthAnchor, multiplier: 0.295),
                title.leadingAnchor.constraint(equalTo: banner.leadingAnchor, constant: 18),
                title.centerYAnchor.constraint(equalTo: banner.centerYAnchor)
            ])
        }
    }
}
