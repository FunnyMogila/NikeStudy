import UIKit

enum Category: String, Codable, CaseIterable {
    case all = "All"
    case tops = "Tops & T-Shirts"
    case hoodies = "Hoodies & Pullovers"
    case pants = "Pants"
    case shoes = "Shoes"
    case accessories = "Accessories & Equipment"
}
// MARK: - Модель товара и разбор JSON
struct Product: Decodable, Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let category: Category
    let price: Decimal
    let badge: String?
    let colors: Int?
    let photos: [String]
    let coverIndex: Int?

    var cover: Int {
        guard let index = coverIndex, photos.indices.contains(index) else { return 0 }
        return index
    }

    var priceText: String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = price == Decimal(NSDecimalNumber(decimal: price).intValue) ? 0 : 2
        formatter.maximumFractionDigits = 2
        let amount = formatter.string(from: price as NSDecimalNumber) ?? "\(price)"
        return "US$" + amount
    }

    static func decode(_ data: Data) throws -> [Product] {
        let products = try JSONDecoder().decode([Product].self, from: data)
        guard !products.isEmpty, Set(products.map(\.id)).count == products.count,
              products.allSatisfy({ !$0.id.isEmpty && !$0.photos.isEmpty && $0.price >= 0 }) else {
            throw URLError(.cannotParseResponse)
        }
        return products
    }
}
// MARK: - Хранилище каталога
final class CatalogStore: NSObject {
    static let changed = Notification.Name("NikeStudy.catalogChanged")
    private let key = "favoriteProductIDs"
    private(set) var products: [Product] = []
    private(set) var favorites = Set(UserDefaults.standard.stringArray(forKey: "favoriteProductIDs") ?? [])
    private(set) var loading = false
    private(set) var remoteURL: URL?
    static var localURL: URL {
        Bundle.main.bundleURL.appendingPathComponent("Catalog/products.json")
    }

    private var endpoint: URL? {
        let custom = ProcessInfo.processInfo.environment["CATALOG_URL"]
        let value = custom ?? Bundle.main.object(forInfoDictionaryKey: "CatalogURL") as? String
        guard let value = value, let url = URL(string: value), url.host != nil else { return nil }
        return url
    }
    // MARK: Избранное в UserDefaults
    func toggle(_ id: String) {
        if !favorites.insert(id).inserted { favorites.remove(id) }
        UserDefaults.standard.set(Array(favorites), forKey: key)
        NotificationCenter.default.post(name: Self.changed, object: self, userInfo: ["favorite": id])
    }

    private func notify() {
        NotificationCenter.default.post(name: Self.changed, object: self)
    }
    // MARK: Запрос каталога и локальная копия
    func load() {
        guard !loading else { return }
        loading = true
        notify()
        guard let url = endpoint else { finish(nil, from: nil); return }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
        URLSession.shared.dataTask(with: request) { [weak self] data, response, _ in
            var catalog: [Product]?
            if let data = data, let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                catalog = try? Product.decode(data)
            }
            let result = catalog
            DispatchQueue.main.async { self?.finish(result, from: response?.url) }
        }.resume()
    }

    private func finish(_ remote: [Product]?, from url: URL?) {
        if let remote = remote, let url = url {
            products = remote
            remoteURL = url
            print("Catalog: \(products.count) items via \(url.host ?? "HTTP")")
        } else {
            if products.isEmpty, let data = try? Data(contentsOf: Self.localURL) {
                products = (try? Product.decode(data)) ?? []
                remoteURL = nil
            }
            if endpoint == nil {
                print("Catalog: \(products.count) bundled items (offline mode)")
            } else {
                print("Catalog: request failed, showing \(products.count) available items")
            }
        }
        loading = false
        notify()
    }
}
// MARK: - Фотографии, кэш и отмена запросов
// Ячейка отменяет предыдущий запрос при переиспользовании.
// Даже если ответ уже в очереди, идентификатор не даст ему заменить новое фото.
final class ProductPhoto: UIView {
    private static let cache = NSCache<NSURL, UIImage>()
    private let image = UIImageView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var task: URLSessionDataTask?
    private var current: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 242.0 / 255.0, alpha: 1)
        isUserInteractionEnabled = false
        image.contentMode = .scaleAspectFit
        image.clipsToBounds = true
        fill(with: image)
        place(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func reset() {
        task?.cancel()
        task = nil
        current = nil
        image.image = nil
        image.alpha = 1
        spinner.stopAnimating()
    }

    func show(_ path: String, base: URL?, onDisplay: ((UIImage?) -> Void)? = nil) {
        let local = CatalogStore.localURL.deletingLastPathComponent().appendingPathComponent((path as NSString).lastPathComponent)
        let candidate = URL(string: path, relativeTo: base)?.absoluteURL
        let url: URL
        if let candidate = candidate, ["http", "https"].contains(candidate.scheme ?? "") {
            url = candidate
        } else { url = local }
        if url == current && (image.image != nil || task != nil) && onDisplay == nil { return }
        reset()
        current = url
        let light = ["elite", "heritage", "jordanbag", "crossbag", "forceWhite", "forceBlack"]
        let name = url.deletingPathExtension().lastPathComponent
        backgroundColor = UIColor(white: (light.contains(name) ? 246.0 : 242.0) / 255.0, alpha: 1)
        if let cached = Self.cache.object(forKey: url as NSURL) {
            image.image = cached
            onDisplay?(cached)
            return
        }
        spinner.startAnimating()
        let display: (Data?) -> Void = { [weak self] data in
            // PNG каталога загружаются напрямую. Повторная подготовка через
            // preparingForDisplay() даёт ошибку декомпрессии -17102 в симуляторе.
            let downloaded = data.flatMap { UIImage(data: $0) }
            let photo = downloaded ?? UIImage(contentsOfFile: local.path)
            DispatchQueue.main.async {
                guard let self = self, self.current == url else { return }
                self.spinner.stopAnimating()
                self.task = nil
                self.image.image = photo ?? UIImage(systemName: "photo")
                onDisplay?(self.image.image)
                if let photo = photo, url.isFileURL || downloaded != nil {
                    Self.cache.setObject(photo, forKey: url as NSURL)
                }
                #if DEBUG
                let source = downloaded != nil ? "HTTP" : (photo == nil ? "missing" : "bundle")
                print("Photo: \(url.lastPathComponent) via \(source)")
                #endif
                if !url.isFileURL {
                    self.image.alpha = 0
                    UIView.animate(withDuration: 0.2) { self.image.alpha = 1 }
                }
            }
        }
        if url.isFileURL {
            DispatchQueue.global(qos: .userInitiated).async { display(nil) }
        } else {
            let request = URLRequest(url: url, timeoutInterval: 12)
            task = URLSession.shared.dataTask(with: request) { data, response, error in
                if (error as? URLError)?.code == .cancelled { return }
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                display((200..<300).contains(code) ? data : nil)
            }
            task?.resume()
        }
    }
}
