import UIKit
// MARK: - Ячейка товара и сердечко
private final class ProductCell: UICollectionViewCell {
    private let photo = ProductPhoto()
    private let heart = UIButton(type: .system)
    private let badge = label("", 14, .medium, lines: 1)
    private let name = label("", 14, .semibold, lines: 2)
    private let subtitle = label("", 14, color: UIColor(white: 0.41, alpha: 1), lines: 2)
    private let colors = label("", 14, color: UIColor(white: 0.41, alpha: 1), lines: 1)
    private let price = label("", 14, .semibold, lines: 1)
    var toggle: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        contentView.place(photo)
        let circle = UIView()
        circle.isUserInteractionEnabled = false
        circle.backgroundColor = .white
        circle.layer.cornerRadius = 14
        contentView.place(circle)
        contentView.place(heart)
        heart.tintColor = .black
        heart.setPreferredSymbolConfiguration(.init(pointSize: 15, weight: .medium), forImageIn: .normal)
        heart.addAction(UIAction { [weak self] _ in self?.toggle?() }, for: .touchUpInside)
        badge.textColor = UIColor(red: 0.99, green: 0.31, blue: 0.16, alpha: 1)
        let info = stack([badge, name, subtitle, colors, price], spacing: 3)
        info.setCustomSpacing(6, after: badge)
        contentView.place(info)
        NSLayoutConstraint.activate([
            photo.topAnchor.constraint(equalTo: contentView.topAnchor),
            photo.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            photo.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            photo.heightAnchor.constraint(equalTo: photo.widthAnchor),
            heart.widthAnchor.constraint(equalToConstant: 44),
            heart.heightAnchor.constraint(equalToConstant: 44),
            heart.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 1),
            heart.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -1),
            circle.widthAnchor.constraint(equalToConstant: 28),
            circle.heightAnchor.constraint(equalToConstant: 28),
            circle.centerXAnchor.constraint(equalTo: heart.centerXAnchor),
            circle.centerYAnchor.constraint(equalTo: heart.centerYAnchor),
            info.topAnchor.constraint(equalTo: photo.bottomAnchor, constant: 15),
            info.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            info.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }
    // MARK: Повторное использование ячейки
    override func prepareForReuse() {
        super.prepareForReuse()
        photo.reset()
        toggle = nil
    }

    func display(_ item: Product, store: CatalogStore) {
        accessibilityIdentifier = "product-\(item.id)"
        name.text = item.name
        subtitle.text = item.subtitle
        price.text = item.priceText
        badge.text = item.badge
        badge.isHidden = item.badge == nil
        colors.text = item.colors.map { "\($0) Colours" }
        colors.isHidden = item.colors == nil
        photo.show(item.photos[item.cover], base: store.remoteURL)
        updateFavorite(store.favorites.contains(item.id))
        toggle = { [weak store] in store?.toggle(item.id) }
    }

    func updateFavorite(_ selected: Bool) {
        heart.setImage(UIImage(systemName: selected ? "heart.fill" : "heart"), for: .normal)
        heart.accessibilityLabel = (selected ? "Remove from Favorites: " : "Add to Favorites: ") + (name.text ?? "")
    }
}
// MARK: - Home и Favorites
final class CatalogController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    enum Mode { case home, favorites }
    @IBOutlet private weak var grid: UICollectionView!
    @IBOutlet private weak var message: UILabel!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var categoryContainer: UIView?
    // Только у Home есть полоса категорий. Favorites показывает все сохранённые товары.
    private var mode: Mode { categoryContainer == nil ? .favorites : .home }
    private var store: CatalogStore!
    private var items: [Product] = []
    private let strip = CategoryStrip(Category.allCases.map(\.rawValue), spacing: 32, inset: 18)
    private let refresh = UIRefreshControl()
    private var lastWidth: CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let tabs = tabBarController as? StoreTabs else {
            preconditionFailure("CatalogController requires StoreTabs")
        }
        store = tabs.store
        if let categoryContainer = categoryContainer {
            categoryContainer.fill(with: strip)
            strip.accessibilityIdentifier = "catalogCategories"
            strip.onSelect = { [weak self] _ in self?.filter(scrollToTop: true) }
            navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"),
                                                               style: .plain, target: self, action: #selector(returnToShop))
            navigationItem.leftBarButtonItem?.accessibilityLabel = "Return to Shop"
            navigationItem.rightBarButtonItems = [navigationArtwork("magnifyingglass"),
                                                   navigationArtwork("slider.horizontal.3")]
        }
        grid.accessibilityIdentifier = mode == .home ? "catalogGrid" : "favoritesGrid"
        grid.dataSource = self
        grid.delegate = self
        grid.refreshControl = refresh
        refresh.addAction(UIAction { [weak self] _ in self?.store.load() }, for: .valueChanged)
        grid.register(ProductCell.self, forCellWithReuseIdentifier: "product")
        message.textColor = .secondaryLabel
        NotificationCenter.default.addObserver(self, selector: #selector(changed), name: CatalogStore.changed, object: store)
        filter(scrollToTop: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if grid.bounds.width != lastWidth {
            lastWidth = grid.bounds.width
            grid.collectionViewLayout.invalidateLayout()
        }
    }

    @objc private func returnToShop() {
        tabBarController?.selectedIndex = 1
    }
    // MARK: Обновление избранного
    @objc private func changed(_ note: Notification) {
        if mode == .home, note.userInfo?["favorite"] != nil {
            for path in grid.indexPathsForVisibleItems where items.indices.contains(path.item) {
                let cell = grid.cellForItem(at: path) as? ProductCell
                cell?.updateFavorite(store.favorites.contains(items[path.item].id))
            }
            return
        }
        if !store.loading { refresh.endRefreshing() }
        filter(scrollToTop: false)
    }
    // MARK: Фильтр категорий и пустая сетка
    private func filter(scrollToTop: Bool) {
        let group = Category.allCases[strip.index]
        items = store.products.filter { product in
            (mode == .home || store.favorites.contains(product.id)) &&
            (group == .all || product.category == group)
        }
        grid.reloadData()
        if scrollToTop { grid.setContentOffset(.zero, animated: false) }
        if items.isEmpty && store.loading { spinner.startAnimating() } else { spinner.stopAnimating() }
        message.isHidden = !items.isEmpty || store.loading
        if store.products.isEmpty {
            message.text = "Couldn’t load products.\nPull down to retry."
        } else if mode == .favorites && store.favorites.isEmpty {
            message.text = "Tap a heart to save your favorites."
        } else {
            message.text = "No matching products."
        }
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { items.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "product", for: indexPath) as! ProductCell
        cell.display(items[indexPath.item], store: store)
        return cell
    }
    // MARK: ShowProduct и передача товара
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        performSegue(withIdentifier: "ShowProduct", sender: items[indexPath.item])
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "ShowProduct",
              let details = segue.destination as? ProductController,
              let product = sender as? Product else { return }
        details.configure(product: product, baseURL: store.remoteURL)
    }
    // MARK: Размеры двух колонок
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing = (collectionViewLayout as? UICollectionViewFlowLayout)?.minimumInteritemSpacing ?? 0
        let w = max(1, (collectionView.bounds.width - spacing) / 2)
        // У пары карточек всегда одна высота, включая строки со статусом и количеством цветов.
        let first = indexPath.item - indexPath.item % 2
        let pair = items[first..<min(first + 2, items.count)]
        let extraLine = pair.contains { $0.badge != nil && $0.colors != nil }
        return CGSize(width: w, height: w + (extraLine ? 172 : 150))
    }
}
