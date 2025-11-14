import AVKit
import Photos
import PencilKit
import os

final class MediaPageVC: UIViewController {
    private static let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 100 * 1024 * 1024 // 100 MB
        return cache
    }()
    
    private static var videoCache: [String: URL] = [:] {
        didSet {
            if videoCache.count > 10 { // Limit 10 videos
                let oldest = videoCache.keys.first! // Assume insertion order or use OrderedDict
                videoCache.removeValue(forKey: oldest)
            }
        }
    }
    
    private let item: PickedMedia
    private var imageView: UIImageView!
    private var playerVC: AVPlayerViewController?
    private let spinner = UIActivityIndicatorView(style: .large)
    private var statusObserver: NSKeyValueObservation?
    
    // Canvas для разметки (только для фото)
    private var canvas: PKCanvasView?
    private var toolPicker: PKToolPicker?
    
    private let key: String
    init(item: PickedMedia) {
        self.item = item
        switch item {
        case .image(_, let p, _, _), .video(_, let p, _, _):
            self.key = String(describing: ObjectIdentifier(p))
        }
        super.init(nibName: nil, bundle: nil)
        
        NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: .main) { _ in
            Self.imageCache.removeAllObjects()
            Self.videoCache.removeAll()
        }
    }
    
    deinit {
        statusObserver?.invalidate()
        playerVC?.player?.pause()
        if let canvas { toolPicker?.setVisible(false, forFirstResponder: canvas) }
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        // Общий спиннер
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        view.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        switch item {
        // ----------- PHOTO -----------
        case .image(let thumb, let provider, _, _):
            // 0. Placeholder
            imageView = UIImageView(image: thumb)
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.accessibilityLabel = NSLocalizedString("media.imagePreview", comment: "Image preview")
            view.insertSubview(imageView, belowSubview: spinner)

            NSLayoutConstraint.activate([
                imageView.topAnchor.constraint(equalTo: view.topAnchor),
                imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])

            if let cached = Self.imageCache.object(forKey: key as NSString) {
                imageView.image = cached
                spinner.stopAnimating()
                return
            }

            provider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
                guard let self else { return }
                if let error {
                    os_log("Image load error: %@", log: .default, type: .error, error.localizedDescription)
                    DispatchQueue.main.async {
                        self.spinner.stopAnimating()
                        self.showAlert(title: NSLocalizedString("error.title", comment: ""), message: NSLocalizedString("error.imageLoadFailed", comment: "Failed to load image"))
                    }
                    return
                }
                guard let full = object as? UIImage else { return }
                Self.imageCache.setObject(full, forKey: self.key as NSString)
                DispatchQueue.main.async {
                    UIView.transition(with: self.imageView, duration: 0.25, options: .transitionCrossDissolve) {
                        self.imageView.image = full
                    }
                    self.spinner.stopAnimating()
                }
            }
            
        // --------------- VIDEO ---------------
        case .video(_, _, let assetId, _):
            // 0. Кэш?
            if let cached = Self.videoCache[key] {
                setupPlayer(with: cached)
                return
            }

            // 1. Находим PHAsset по id (чтобы спросить AVAsset)
            let fetch = PHAsset.fetchAssets(withLocalIdentifiers: [assetId], options: nil)
            guard let asset = fetch.firstObject else { return }

            let opts = PHVideoRequestOptions()
            opts.isNetworkAccessAllowed = true // Разрешаем загрузку из iCloud
            opts.deliveryMode = .highQualityFormat

            PHImageManager.default().requestAVAsset(forVideo: asset, options: opts) { [weak self] av, _, info in
                guard let self else { return }
                if let error = info?[PHImageErrorKey] as? Error {
                    os_log("Video load error: %@", log: .default, type: .error, error.localizedDescription)
                    DispatchQueue.main.async {
                        self.spinner.stopAnimating()
                        self.showAlert(title: NSLocalizedString("error.title", comment: ""), message: NSLocalizedString("error.videoLoadFailed", comment: "Failed to load video"))
                    }
                    return
                }
                guard let urlAsset = av as? AVURLAsset else { return }
                let url = urlAsset.url
                Self.videoCache[self.key] = url
                DispatchQueue.main.async { self.setupPlayer(with: url) }
            }
        }
    }
    
    // MARK: - AVPlayer helper
    private func setupPlayer(with url: URL) {
        let player = AVPlayer(url: url)
        playerVC = AVPlayerViewController()
        playerVC!.player = player
        playerVC!.view.frame = view.bounds
        playerVC!.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        playerVC?.player?.accessibilityLabel = NSLocalizedString("media.videoPlayer", comment: "Video player")
        addChild(playerVC!)
        view.insertSubview(playerVC!.view, belowSubview: spinner)
        playerVC!.didMove(toParent: self)
        
        // Скрываем спиннер, когда готово
        self.statusObserver = player.currentItem?.observe(\.status, options: [.new]) { [weak self] item, _ in
            if item.status == .readyToPlay {
                DispatchQueue.main.async { self?.spinner.stopAnimating() }
            }
        }
        player.play()
        
    }
    
    // MARK: - Markup (photo only)
    func enableMarkup() {
        guard case .image = item, canvas == nil else { return }
        
        canvas = PKCanvasView(frame: view.bounds)
        canvas!.backgroundColor = .clear
        canvas!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(canvas!)
        
        toolPicker = PKToolPicker()
        toolPicker!.setVisible(true, forFirstResponder: canvas!)
        toolPicker!.addObserver(canvas!)
        canvas!.becomeFirstResponder()
    }
    
    func disableMarkup() {
        toolPicker?.setVisible(false, forFirstResponder: canvas ?? UIView())
        canvas?.removeFromSuperview()
        canvas = nil
    }
}

final class MediaViewerController: UIViewController, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    weak var delegate: MediaViewerDelegate?
    private var items: [PickedMedia]
    private var currentIndex: Int
    
    private let pageVC: UIPageViewController
    private var pages: [MediaPageVC] = []
    
    // MARK: - UI elements
    private let markupBtn = UIButton(type: .system)
    
    init(items: [PickedMedia], startIndex: Int) {
        self.items = items
        self.currentIndex = startIndex
        self.pageVC = UIPageViewController(transitionStyle: .scroll,
                                           navigationOrientation: .horizontal,
                                           options: nil)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        // Build pages
        pages = items.map { MediaPageVC(item: $0) }
        
        // Гарантируем валидный индекс
        currentIndex = min(currentIndex, max(pages.count - 1, 0))
        
        // PageVC
        addChild(pageVC)
        pageVC.dataSource = self
        pageVC.delegate = self
        pageVC.setViewControllers([pages[currentIndex]], direction: .forward, animated: false)
        pageVC.view.frame = view.bounds
        pageVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(pageVC.view)
        pageVC.didMove(toParent: self)
        
        markupBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(markupBtn)
        
        // Markup button
        markupBtn.setImage(UIImage(systemName: "pencil.tip"), for: .normal)
        markupBtn.tintColor = .white
        markupBtn.addTarget(self, action: #selector(toggleMarkup), for: .touchUpInside)
        
        // Layout
        NSLayoutConstraint.activate([
            markupBtn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            markupBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            markupBtn.widthAnchor.constraint(equalToConstant: 32),
            markupBtn.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Отмена",
                                                           style: .plain,
                                                           target: self,
                                                           action: #selector(dismissSelf))
        let rightStyle: UIBarButtonItem.Style
        if #available(iOS 26.0, *) {
            rightStyle = .prominent
        } else {
            rightStyle = .done
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Готово",
                                                            style: rightStyle,
                                                            target: self,
                                                            action: #selector(dismissSelf))
        navigationItem.leftBarButtonItem?.tintColor = .white
        navigationItem.rightBarButtonItem?.tintColor = .white
        
        refreshMarkupAvailability()
    }
    
    // MARK: - Markup handling
    @objc private func toggleMarkup() {
        // 1. Pattern-matching с метками
        guard case .image(let thumb, let provider, let assetId, let attachmentId) = items[currentIndex] else { return }
        
        let editor = PhotoMarkupController(image: thumb) { [weak self] edited in
            guard let self, let edited else { return }
            
            // 2. Обновляем item с новым thumbnail, сохраняя provider, assetId и attachmentId
            self.items[currentIndex] = .image(
                thumbnail: edited,
                provider: provider,
                assetId: assetId,
                attachmentId: attachmentId
            )
            
            // Перерисовываем страницу
            self.pages[currentIndex].view.removeFromSuperview()
            self.pages[currentIndex] = MediaPageVC(item: self.items[currentIndex])
            self.pageVC.setViewControllers([self.pages[currentIndex]],
                                           direction: .forward,
                                           animated: false)
        }
        
        editor.modalPresentationStyle = .fullScreen
        present(editor, animated: true)
    }
    
    private func refreshMarkupAvailability() {
        // Markup только для фото
        if case .image = items[currentIndex] {
            markupBtn.isHidden = false
        } else {
            markupBtn.isHidden = true
        }
    }
    
    // MARK: - Page VC datasource
    func pageViewController(_ pvc: UIPageViewController, viewControllerBefore vc: UIViewController) -> UIViewController? {
        guard let idx = pages.firstIndex(of: vc as! MediaPageVC), idx > 0 else { return nil }
        return pages[idx - 1]
    }
    
    func pageViewController(_ pvc: UIPageViewController, viewControllerAfter vc: UIViewController) -> UIViewController? {
        guard let idx = pages.firstIndex(of: vc as! MediaPageVC), idx < pages.count - 1 else { return nil }
        return pages[idx + 1]
    }
    
    func pageViewController(_ pvc: UIPageViewController, didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed, let page = pvc.viewControllers?.first as? MediaPageVC,
           let idx = pages.firstIndex(of: page) {
            currentIndex = idx
            refreshMarkupAvailability()
        }
    }
    
    @objc private func dismissSelf() {
        delegate?.mediaViewer(self, didUpdate: items)
        dismiss(animated: true)
    }
}
