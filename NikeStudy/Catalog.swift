import UIKit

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

    override func prepareForReuse() {
        super.prepareForReuse()
        photo.reset()
        toggle = nil
    }

    func display(_ item: Product, store: CatalogStore) {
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

final class CatalogController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UISearchResultsUpdating {
    enum Mode { case home, favorites }
    private enum Order: String, CaseIterable {
        case featured = "Featured"
        case ascending = "Price: Low to High"
        case descending = "Price: High to Low"
    }
    private let store: CatalogStore
    private let mode: Mode
    private var items: [Product] = []
    private var order: Order = .featured
    private let strip = CategoryStrip(Category.allCases.map(\.rawValue), spacing: 32, inset: 18)
    private let grid = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    private let search = UISearchController(searchResultsController: nil)
    private let refresh = UIRefreshControl()
    private let message = label("", 17, .medium, color: .secondaryLabel)
    private let spinner = UIActivityIndicatorView(style: .large)
    private var lastWidth: CGFloat = 0

    init(store: CatalogStore, mode: Mode) {
        self.store = store
        self.mode = mode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = mode == .home ? "Best Sellers" : "Favorites"
        if mode == .home {
            navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"),
                                                               style: .plain, target: self, action: #selector(returnToShop))
            navigationItem.leftBarButtonItem?.accessibilityLabel = "Return to Shop"
        }
        view.backgroundColor = .white
        search.obscuresBackgroundDuringPresentation = false
        search.searchResultsUpdater = self
        search.searchBar.placeholder = "Search products"
        search.automaticallyShowsCancelButton = true
        definesPresentationContext = true
        configureSort()
        grid.backgroundColor = .white
        grid.dataSource = self
        grid.delegate = self
        grid.keyboardDismissMode = .onDrag
        grid.alwaysBounceVertical = true
        grid.refreshControl = refresh
        refresh.addAction(UIAction { [weak self] _ in self?.store.load() }, for: .valueChanged)
        grid.register(ProductCell.self, forCellWithReuseIdentifier: "product")
        view.place(strip)
        view.place(grid)
        message.textAlignment = .center
        message.isUserInteractionEnabled = false
        view.place(message)
        view.place(spinner)
        NSLayoutConstraint.activate([
            strip.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            strip.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            strip.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            strip.heightAnchor.constraint(equalToConstant: mode == .favorites ? 0 : 60),
            grid.topAnchor.constraint(equalTo: strip.bottomAnchor),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            grid.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            message.centerXAnchor.constraint(equalTo: grid.centerXAnchor),
            message.centerYAnchor.constraint(equalTo: grid.centerYAnchor),
            message.widthAnchor.constraint(equalTo: grid.widthAnchor, multiplier: 0.8),
            spinner.centerXAnchor.constraint(equalTo: grid.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: grid.centerYAnchor)
        ])
        strip.isHidden = mode == .favorites
        strip.onSelect = { [weak self] _ in self?.filter(scrollToTop: true) }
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

    func show(_ category: Category) {
        loadViewIfNeeded()
        navigationController?.popToRootViewController(animated: false)
        search.searchBar.text = nil
        strip.select(Category.allCases.firstIndex(of: category) ?? 0)
        filter(scrollToTop: true)
    }

    @objc private func returnToShop() {
        search.isActive = false
        tabBarController?.selectedIndex = 1
    }

    @objc func startSearch() {
        if navigationItem.searchController == nil {
            navigationItem.searchController = search
            navigationItem.hidesSearchBarWhenScrolling = false
            DispatchQueue.main.async { [weak self] in
                self?.search.isActive = true
                self?.search.searchBar.becomeFirstResponder()
            }
        } else {
            search.isActive = false
            search.searchBar.text = nil
            navigationItem.searchController = nil
            filter(scrollToTop: true)
        }
    }

    func updateSearchResults(for searchController: UISearchController) { filter(scrollToTop: true) }

    private func configureSort() {
        let options = Order.allCases.map { option in
            UIAction(title: option.rawValue, state: option == order ? .on : .off) { [weak self] _ in
                self?.order = option
                self?.filter(scrollToTop: true)
            }
        }
        let menu = UIMenu(options: .singleSelection, children: options)
        let sort = UIBarButtonItem(image: UIImage(systemName: "slider.horizontal.3"), menu: menu)
        sort.accessibilityLabel = "Sort products"
        let magnifier = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(startSearch))
        navigationItem.rightBarButtonItems = [magnifier, sort]
    }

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

    private func filter(scrollToTop: Bool) {
        let group = Category.allCases[strip.index]
        let query = (search.searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        items = store.products.filter { product in
            (mode == .home || store.favorites.contains(product.id)) &&
            (group == .all || product.category == group) &&
            (query.isEmpty || "\(product.name) \(product.subtitle)".localizedCaseInsensitiveContains(query))
        }
        switch order {
        case .ascending: items.sort { $0.price < $1.price }
        case .descending: items.sort { $0.price > $1.price }
        case .featured: break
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

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let details = ProductController(product: items[indexPath.item], store: store)
        navigationController?.pushViewController(details, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let w = max(1, (collectionView.bounds.width - 5) / 2)
        // У пары карточек всегда одна высота, включая строки со статусом и количеством цветов.
        let first = indexPath.item - indexPath.item % 2
        let pair = items[first..<min(first + 2, items.count)]
        let extraLine = pair.contains { $0.badge != nil && $0.colors != nil }
        return CGSize(width: w, height: w + (extraLine ? 172 : 150))
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat { 5 }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat { 4 }
}
