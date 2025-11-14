import UIKit
import PhotosUI
import AVFoundation
import UniformTypeIdentifiers
import os

extension BaseChatViewController: MediaViewerDelegate {
    
    func updateMediaPreview() {
        guard !pickedMedia.isEmpty else {
            removeMediaPreview()
            return
        }

        // Создаём контейнер, если он ещё не существует
        if previewContainer == nil {
            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            container.layer.cornerRadius = 8
            container.clipsToBounds = true
            backdrop.addSubview(container)

            let scroll = UIScrollView()
            scroll.translatesAutoresizingMaskIntoConstraints = false
            scroll.showsHorizontalScrollIndicator = false
            scroll.alwaysBounceHorizontal = true
            container.addSubview(scroll)

            let stack = UIStackView()
            stack.axis = .horizontal
            stack.spacing = 8
            stack.translatesAutoresizingMaskIntoConstraints = false
            scroll.addSubview(stack)

            // Динамическая высота
            let minHeight: CGFloat = 100 // Min for usability
            let maxHeight: CGFloat = 200
            let dynamicHeight = max(minHeight, min(maxHeight, view.bounds.height * 0.25))

            container.accessibilityElementsHidden = false // Make accessible
            container.accessibilityLabel = NSLocalizedString("preview.mediaContainer", comment: "Media preview container")

            stack.accessibilityLabel = NSLocalizedString("preview.mediaStack", comment: "Stack of media previews")

            // Создаём констрейнты отдельно
            let containerHeightConstraint = container.heightAnchor.constraint(equalToConstant: dynamicHeight)
            containerHeightConstraint.identifier = "previewContainerHeight"
            
            let stackHeightConstraint = stack.heightAnchor.constraint(equalTo: container.heightAnchor)
            stackHeightConstraint.identifier = "stackHeight"

            NSLayoutConstraint.activate([
                container.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor, constant: 8),
                container.trailingAnchor.constraint(equalTo: backdrop.trailingAnchor, constant: -8),
                containerHeightConstraint,

                scroll.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                scroll.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                scroll.topAnchor.constraint(equalTo: container.topAnchor),
                scroll.bottomAnchor.constraint(equalTo: container.bottomAnchor),

                stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
                stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
                stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
                stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
                stackHeightConstraint
            ])

            previewContainer = container
            previewScroll = scroll
            previewStack = stack

            // Отключаем верхние констрейнты поля ввода
            textViewTopWithPreviewConstraint?.isActive = false

            // Привязываем поле ввода под превью
            textViewTopWithPreviewConstraint = backdrop.topAnchor.constraint(
                equalTo: container.bottomAnchor, constant: 8
            )
            textViewTopWithPreviewConstraint?.isActive = true

            view.layoutIfNeeded()
        }

        guard let stack = previewStack else { return }

        // Определяем текущие вью и их индексы
        var currentViews = stack.arrangedSubviews
        var newViews: [UIView] = []

        // Создаём или обновляем вью для каждого медиа
        for (idx, media) in pickedMedia.enumerated() {
            let attachmentId = media.attachmentId
            var imageView: UIImageView
            if idx < currentViews.count, let existingView = currentViews[idx] as? UIImageView {
                imageView = existingView
                currentViews.remove(at: idx)
            } else {
                imageView = UIImageView()
                imageView.contentMode = .scaleAspectFit
                imageView.clipsToBounds = true
                imageView.layer.cornerRadius = 12
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.isUserInteractionEnabled = true
                let tap = UITapGestureRecognizer(target: self, action: #selector(openMediaFullscreen(_:)))
                imageView.addGestureRecognizer(tap)
                imageView.alpha = 0 // Для анимации появления
            }

            imageView.tag = idx

            switch media {
            case .image(let thumb, let provider, _, _):
                imageView.image = thumb
                addThumbnail(imageView, originalSize: thumb.size)
                addProgressBar(for: provider, attachmentId: attachmentId)
            case .video(let thumb, let provider, _, _):
                imageView.image = thumb
                addThumbnail(imageView, originalSize: thumb.size, isVideo: true)
                addProgressBar(for: provider, attachmentId: attachmentId)
            }

            // Обновляем кнопку удаления
            if let del = imageView.subviews.compactMap({ $0 as? UIButton }).first {
                del.tag = idx
            } else {
                let del = UIButton(type: .system)
                del.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
                del.tintColor = .white
                del.translatesAutoresizingMaskIntoConstraints = false
                del.tag = idx
                del.addTarget(self, action: #selector(deleteMedia(_:)), for: .touchUpInside)
                imageView.addSubview(del)
                NSLayoutConstraint.activate([
                    del.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 2),
                    del.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -2),
                    del.widthAnchor.constraint(equalToConstant: 20),
                    del.heightAnchor.constraint(equalToConstant: 20)
                ])
            }

            newViews.append(imageView)
        }

        // Удаляем лишние вью
        currentViews.forEach { $0.removeFromSuperview() }

        // Добавляем новые вью с анимацией
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        newViews.forEach { stack.addArrangedSubview($0) }
        UIView.animate(withDuration: 0.25) {
            newViews.forEach { $0.alpha = 1 }
        }
    }

    func previewContainerHeght() {
        if let container = previewContainer {
            let maxHeight: CGFloat = 200
            let dynamicHeight = min(maxHeight, view.bounds.height * 0.25)
            
            // Находим и обновляем констрейнт высоты
            if let heightConstraint = container.constraints.first(where: { $0.identifier == "previewContainerHeight" }) {
                heightConstraint.constant = dynamicHeight
            }
            if let stack = previewStack,
               let stackHeightConstraint = stack.constraints.first(where: { $0.identifier == "stackHeight" }) {
                stackHeightConstraint.constant = dynamicHeight
            }
            view.layoutIfNeeded()
        }
    }

    private func addThumbnail(_ imageView: UIImageView, originalSize: CGSize, isVideo: Bool = false) {
        let aspect = originalSize.width / originalSize.height
        
        // Удаляем существующие ограничения ширины, чтобы избежать конфликтов
        let aspectConstraint = imageView.widthAnchor.constraint(equalTo: imageView.heightAnchor, multiplier: aspect)
        aspectConstraint.priority = .defaultHigh // Flexible if needed
        aspectConstraint.isActive = true
        
        // Добавляем новое ограничение ширины
        imageView.widthAnchor.constraint(equalTo: imageView.heightAnchor, multiplier: aspect).isActive = true
        
        // Добавляем imageView в стек, если ещё не добавлен
        if imageView.superview != previewStack {
            previewStack?.addArrangedSubview(imageView)
        }
        
        guard isVideo else { return }
        // Удаляем существующие play-иконки, чтобы избежать дублирования
        imageView.subviews.filter { $0 is UIImageView }.forEach { $0.removeFromSuperview() }
        
        let play = UIImageView(image: UIImage(systemName: "play.circle.fill"))
        play.tintColor = .white
        play.translatesAutoresizingMaskIntoConstraints = false
        play.accessibilityLabel = NSLocalizedString("icon.playVideo", comment: "Play video icon")
        play.isAccessibilityElement = true
        imageView.addSubview(play)
        NSLayoutConstraint.activate([
            play.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            play.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            play.widthAnchor.constraint(equalToConstant: 30),
            play.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    @objc private func openMediaFullscreen(_ gr: UITapGestureRecognizer) {
        guard let idx = gr.view?.tag else { return }
        let viewer = MediaViewerController(items: pickedMedia, startIndex: idx)
        viewer.delegate = self

        let nav = UINavigationController(rootViewController: viewer)
        nav.modalPresentationStyle = .fullScreen
        nav.navigationBar.barStyle = .black // белый текст
        present(nav, animated: true)
    }

    func removeMediaPreview() {
        previewContainer?.removeFromSuperview()
        previewContainer = nil
        previewScroll = nil
        previewStack = nil

        textViewTopWithPreviewConstraint?.isActive = false
        view.layoutIfNeeded()
        
        barByAttachmentId.forEach { $0.value.removeFromSuperview() }
        barByAttachmentId.removeAll()
    }

    // iOS 26 target: используем AVURLAsset + generateCGImageAsynchronously
    private func makeThumbnail(for url: URL, completion: @escaping (UIImage) -> Void) {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        let time = CMTime(seconds: 0, preferredTimescale: 600)
        
        generator.generateCGImageAsynchronously(for: time) { cgImage, _, error in
            if let error = error {
                os_log("Thumbnail gen failed for video: %@", log: .default, type: .error, error.localizedDescription)
            }
            let image = cgImage.map { UIImage(cgImage: $0) } ?? UIImage(systemName: "video")!
            DispatchQueue.main.async { completion(image) }
        }
    }
    
    func startLoadImage(from provider: NSItemProvider, attachmentId: String) {
        addProgressBar(for: provider, attachmentId: attachmentId)
        let progress = provider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error {
                    os_log("Image load error: %@", log: .default, type: .error, error.localizedDescription)
                    self.finishProgress(for: attachmentId)
                    self.showErrorAlert(message: "Failed to load image: \(error.localizedDescription)")
                    return
                }
                self.finishProgress(for: attachmentId)
            }
        }
        observe(progress: progress, for: provider)
    }

    func startLoadVideo(from provider: NSItemProvider, attachmentId: String) {
        addProgressBar(for: provider, attachmentId: attachmentId)
        let progress = provider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { [weak self] url, error in
            guard let self, let url = url else {
                DispatchQueue.main.async {
                    self?.finishProgress(for: attachmentId)
                    self?.showErrorAlert(message: error?.localizedDescription ?? "Failed to load video")
                }
                return
            }
            // Генерируем превью асинхронно
            self.makeThumbnail(for: url) { [weak self] thumb in
                guard let self = self else { return }
                if let idx = self.pickedMedia.firstIndex(where: { $0.attachmentId == attachmentId }) {
                    self.pickedMedia[idx] = .video(
                        thumbnail: thumb,
                        provider: provider,
                        assetId: self.pickedMedia[idx].assetId,
                        attachmentId: attachmentId
                    )
                    self.updateMediaPreview()
                }
                self.finishProgress(for: attachmentId)
            }
        }
        observe(progress: progress, for: provider)
    }

    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func observe(progress: Progress?, for provider: NSItemProvider) {
        guard let pr = progress else { return }
        let observation = pr.observe(\.fractionCompleted, options: [.new]) { [weak self] pr, _ in
            DispatchQueue.main.async {
                // Обновляем прогресс-бар через attachmentId
                if let idx = self?.pickedMedia.firstIndex(where: { $0.provider == provider }),
                   let attachmentId = self?.pickedMedia[idx].attachmentId,
                   let progressBar = self?.barByAttachmentId[attachmentId] {
                    progressBar.setProgress(Float(pr.fractionCompleted), animated: true)
                }
            }
        }
        observations.setObject(observation, forKey: provider)
    }

    private func addProgressBar(for provider: NSItemProvider, attachmentId: String) {
        // Индекс в модели
        guard let idx = pickedMedia.firstIndex(where: { $0.provider == provider }),
              let stack = previewStack,
              idx < stack.arrangedSubviews.count,
              barByAttachmentId[attachmentId] == nil else { return }

        let thumb = stack.arrangedSubviews[idx]

        // Создаём полосу прогресса
        let bar = UIProgressView(progressViewStyle: .bar)
        bar.trackTintColor = .clear
        bar.progressTintColor = .systemBlue.withAlphaComponent(0.9)
        bar.translatesAutoresizingMaskIntoConstraints = false
        thumb.addSubview(bar)

        NSLayoutConstraint.activate([
            bar.leadingAnchor.constraint(equalTo: thumb.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: thumb.trailingAnchor),
            bar.topAnchor.constraint(equalTo: thumb.topAnchor)
        ])

        barByAttachmentId[attachmentId] = bar
    }

    func finishProgress(for attachmentId: String) {
        guard let bar = barByAttachmentId[attachmentId] else { return }
        UIView.animate(withDuration: 0.25, animations: {
            bar.alpha = 0
        }) { _ in
            bar.removeFromSuperview()
        }
        barByAttachmentId.removeValue(forKey: attachmentId)
    }
    
    @objc private func deleteMedia(_ sender: UIButton) {
        guard let imageView = sender.superview,
              let stack = previewStack,
              let idx = stack.arrangedSubviews.firstIndex(of: imageView),
              idx < pickedMedia.count else { return }

        // Удаляем из модели и синхронизируем selectedAssetIds
        let removed = pickedMedia.remove(at: idx)
        let removedId = removed.assetId
        let attachmentId = removed.attachmentId

        if let pos = selectedAssetIds.firstIndex(of: removedId) {
            selectedAssetIds.remove(at: pos)
        }

        // Останавливаем кэширование для удалённого ассета
        if let asset = PHAsset.fetchAssets(withLocalIdentifiers: [removedId], options: nil).firstObject {
            cachingImageManager.stopCachingImages(
                for: [asset],
                targetSize: CGSize(width: previewHeight * 2, height: previewHeight * 2),
                contentMode: .aspectFill,
                options: nil
            )
        }

        finishProgress(for: attachmentId)

        // Анимация удаления
        let shift = imageView.bounds.width + stack.spacing
        UIView.animate(withDuration: 0.25, animations: {
            imageView.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
            imageView.alpha = 0
        }, completion: { _ in
            stack.removeArrangedSubview(imageView)
            imageView.removeFromSuperview()

            for (newIdx, view) in stack.arrangedSubviews.enumerated() {
                view.subviews.compactMap { $0 as? UIButton }.first?.tag = newIdx
            }

            if let scroll = self.previewScroll {
                let targetX = max(scroll.contentOffset.x - shift, 0)
                UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut]) {
                    scroll.contentOffset.x = targetX
                    scroll.layoutIfNeeded()
                }
            }

            if self.pickedMedia.isEmpty {
                self.removeMediaPreview()
            }
        })
    }
    
    func mediaViewer(_ viewer: MediaViewerController, didUpdate items: [PickedMedia]) {
        pickedMedia = items // Заменяем модель
        updateMediaPreview() // Перерисовываем
    }
}
