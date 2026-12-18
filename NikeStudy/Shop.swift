import UIKit

private struct Promotion {
    let title: String
    let image: String
    let category: Category

    init(_ title: String, _ image: String, _ category: Category) {
        self.title = title
        self.image = image
        self.category = category
    }
}

final class ShopController: UIViewController {
    var openCategory: ((Category) -> Void)?
    private let strip = CategoryStrip(["Men", "Women", "Kids"], spacing: 19, inset: 18)
    private let tileRatio: CGFloat = 220.0 / 375.0
    private let scroll = UIScrollView()
    private let carousel = UIScrollView()
    private let tiles = stack([], spacing: 5, axis: .horizontal)
    private let banners = stack([], spacing: 5)

    private let collections = [
        [Promotion("Best Sellers", "shop1", .all), Promotion("Featured in Nike Air", "shop2", .shoes),
         Promotion("Jordan Essentials", "shop3", .hoodies)],
        [Promotion("Nike Air", "shop4", .shoes), Promotion("Training", "shop5", .tops),
         Promotion("Best Sellers", "shop1", .all)],
        [Promotion("Everyday Essentials", "shop6", .accessories), Promotion("Air Max", "shop7", .shoes),
         Promotion("Club Fleece", "shop3", .hoodies)]
    ]
    private let sections = [
        Promotion("New & Featured", "banner1", .all), Promotion("Shoes", "banner2", .shoes),
        Promotion("Clothing", "banner3", .hoodies), Promotion("Accessories & Equipment", "banner4", .accessories)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(search))
        scroll.showsVerticalScrollIndicator = false
        scroll.contentInsetAdjustmentBehavior = .never
        carousel.showsHorizontalScrollIndicator = false
        carousel.alwaysBounceHorizontal = true
        let heading = label("Shop", 28, .medium)
        let subtitle = label("Must-Haves, Best Sellers & More", 20, .semibold, lines: 1)
        subtitle.adjustsFontSizeToFitWidth = true
        subtitle.minimumScaleFactor = 0.8
        let body = UIView()
        view.place(scroll)
        scroll.place(body)
        for item in [heading, strip, subtitle, carousel, banners] as [UIView] { body.place(item) }
        carousel.place(tiles)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            body.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            body.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            body.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            body.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            body.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            heading.leadingAnchor.constraint(equalTo: body.leadingAnchor, constant: 18),
            heading.topAnchor.constraint(equalTo: body.topAnchor, constant: 5),
            strip.leadingAnchor.constraint(equalTo: body.leadingAnchor),
            strip.trailingAnchor.constraint(equalTo: body.trailingAnchor),
            strip.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 13),
            strip.heightAnchor.constraint(equalToConstant: 54),
            subtitle.topAnchor.constraint(equalTo: strip.bottomAnchor, constant: 26),
            subtitle.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: body.trailingAnchor, constant: -16),
            carousel.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 25),
            carousel.leadingAnchor.constraint(equalTo: body.leadingAnchor),
            carousel.trailingAnchor.constraint(equalTo: body.trailingAnchor),
            carousel.heightAnchor.constraint(equalTo: body.widthAnchor, multiplier: tileRatio, constant: 40),
            tiles.topAnchor.constraint(equalTo: carousel.contentLayoutGuide.topAnchor),
            tiles.leadingAnchor.constraint(equalTo: carousel.contentLayoutGuide.leadingAnchor, constant: 20),
            tiles.trailingAnchor.constraint(equalTo: carousel.contentLayoutGuide.trailingAnchor, constant: -20),
            tiles.bottomAnchor.constraint(equalTo: carousel.contentLayoutGuide.bottomAnchor),
            tiles.heightAnchor.constraint(equalTo: carousel.frameLayoutGuide.heightAnchor),
            banners.topAnchor.constraint(equalTo: carousel.bottomAnchor, constant: 35),
            banners.leadingAnchor.constraint(equalTo: body.leadingAnchor),
            banners.trailingAnchor.constraint(equalTo: body.trailingAnchor),
            banners.bottomAnchor.constraint(equalTo: body.bottomAnchor, constant: -10)
        ])
        strip.onSelect = { [weak self] _ in self?.reload() }
        reload()
    }

    private func reload() {
        for group in [tiles, banners] {
            for item in group.arrangedSubviews { item.removeFromSuperview() }
        }
        for item in collections[strip.index] {
            let tile = control(item)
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
            let banner = control(item)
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

    private func control(_ item: Promotion) -> UIControl {
        let control = UIControl()
        control.isAccessibilityElement = true
        control.accessibilityLabel = item.title
        control.accessibilityTraits = .button
        control.addAction(UIAction { [weak self] _ in self?.openCategory?(item.category) }, for: .touchUpInside)
        return control
    }

    @objc private func search() {
        openCategory?(.all)
        guard let navigation = tabBarController?.selectedViewController as? UINavigationController,
              let home = navigation.viewControllers.first as? CatalogController else { return }
        home.startSearch()
    }
}
