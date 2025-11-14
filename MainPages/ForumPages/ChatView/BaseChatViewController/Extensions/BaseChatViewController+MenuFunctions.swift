import UIKit
import PhotosUI
import os.log

extension BaseChatViewController: PHPickerViewControllerDelegate {
    
    @objc func galleryButtonTapped() {
        print("Gallery button tapped") 
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if status == .authorized || status == .limited {
                    var config = PHPickerConfiguration(photoLibrary: .shared())
                    config.selectionLimit = 5
                    config.filter = .any(of: [.images, .videos])
                    config.preselectedAssetIdentifiers = self.selectedAssetIds
                    let picker = PHPickerViewController(configuration: config)
                    picker.delegate = self
                    self.present(picker, animated: true)
                } else {
                    self.showAlert(title: NSLocalizedString("error.photosAccessTitle", comment: "Photos access denied title"),
                                   message: NSLocalizedString("error.photosAccessMessage", comment: "Please enable photos access in Settings"))
                }
            }
        }
    }

    @objc func cameraButtonTapped() {
        print("Camera button tapped")
        // Добавьте здесь логику для камеры
    }

    @objc func audioButtonTapped() {
        print("Audio button tapped")
        // Добавьте здесь логику для аудио
    }

    @objc func filesButtonTapped() {
        print("Files button tapped")
        // Добавьте здесь логику для файлов
    }

    @objc func stickersButtonTapped() {
        print("Stickers button tapped")
        // Добавьте здесь логику для стикеров
    }
    
    //MARK: - Gallery button
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        Task { @MainActor in
            guard !results.isEmpty else { return }
            
            let freshResults = results.filter { res in
                guard let id = res.assetIdentifier else { return false }
                return !selectedAssetIds.contains(id)
            }
            
            let available = max(0, 5 - pickedMedia.count)
            guard available > 0 else { return }
            
            // Начинаем кэширование миниатюр
            let assetsToCache: [PHAsset] = freshResults.prefix(available).compactMap { result in
                guard let assetId = result.assetIdentifier else { return nil }
                let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [assetId], options: nil)
                return fetchResult.firstObject
            }
            
            let scale = currentDisplayScale()
            let target = CGSize(width: previewHeight * scale, height: previewHeight * scale)
            cachingImageManager.startCachingImages(
                for: assetsToCache,
                targetSize: target,
                contentMode: .aspectFill,
                options: nil
            )
            
            for result in freshResults.prefix(available) {
                guard let assetId = result.assetIdentifier else { continue }
                let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [assetId], options: nil)
                guard let asset = fetchResult.firstObject else { continue }
                
                let opts = PHImageRequestOptions()
                opts.deliveryMode = .highQualityFormat
                opts.resizeMode = .fast
                opts.isNetworkAccessAllowed = true
                
                let attachmentId = UUID().uuidString // Создаём временный attachmentId
                cachingImageManager.requestImage(
                    for: asset,
                    targetSize: target,
                    contentMode: .aspectFill,
                    options: opts
                ) { [weak self] img, info in
                    guard let self = self else { return }
                    
                    if let error = info?[PHImageErrorKey] as? Error {
                        os_log("Thumbnail load error: %@", log: .default, type: .error, error.localizedDescription)
                        DispatchQueue.main.async {
                            self.finishProgress(for: attachmentId)
                            self.showErrorIcon(for: result.itemProvider, attachmentId: attachmentId)
                        }
                        return
                    }
                    
                    guard let thumb = img else { return }
                    
                    if asset.mediaType == .image {
                        self.pickedMedia.append(.image(thumbnail: thumb, provider: result.itemProvider, assetId: assetId, attachmentId: attachmentId))
                        self.startLoadImage(from: result.itemProvider, attachmentId: attachmentId)
                    } else {
                        self.pickedMedia.append(.video(thumbnail: thumb, provider: result.itemProvider, assetId: assetId, attachmentId: attachmentId))
                        self.startLoadVideo(from: result.itemProvider, attachmentId: attachmentId)
                    }
                    
                    self.selectedAssetIds.append(assetId)
                    DispatchQueue.main.async { self.updateMediaPreview() }
                }
            }
            
            // Stop caching after processing
            cachingImageManager.stopCachingImages(for: assetsToCache, targetSize: target, contentMode: .aspectFill, options: nil)
        }
    }
    
    private func showErrorIcon(for provider: NSItemProvider, attachmentId: String) {
        guard let idx = pickedMedia.firstIndex(where: { $0.provider == provider }),
              let stack = previewStack,
              idx < stack.arrangedSubviews.count else { return }
        
        let thumb = stack.arrangedSubviews[idx]
        
        // Очищаем прогресс-бар
        finishProgress(for: attachmentId)
        
        // Добавляем иконку ошибки
        let errorIcon = UIImageView(image: UIImage(systemName: "exclamationmark.triangle"))
        errorIcon.tintColor = .systemRed
        errorIcon.translatesAutoresizingMaskIntoConstraints = false
        errorIcon.accessibilityLabel = NSLocalizedString("error.mediaLoad", comment: "Media load failed icon")
        errorIcon.isAccessibilityElement = true
        thumb.addSubview(errorIcon)
        NSLayoutConstraint.activate([
            errorIcon.centerXAnchor.constraint(equalTo: thumb.centerXAnchor),
            errorIcon.centerYAnchor.constraint(equalTo: thumb.centerYAnchor),
            errorIcon.widthAnchor.constraint(equalToConstant: 24),
            errorIcon.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        // Делаем превью кликабельным для повторной попытки
        let tap = UITapGestureRecognizer(target: self, action: #selector(retryLoadMedia(_:)))
        thumb.addGestureRecognizer(tap)
        thumb.tag = idx
        thumb.accessibilityHint = NSLocalizedString("hint.tapToRetry", comment: "Tap to retry loading media")
    }
    
    @objc private func retryLoadMedia(_ gesture: UITapGestureRecognizer) {
        guard let idx = gesture.view?.tag,
              idx < pickedMedia.count else { return }
        
        let media = pickedMedia[idx]
        let provider = media.provider
        let attachmentId = media.attachmentId
        
        // Удаляем иконку ошибки
        gesture.view?.subviews.first(where: { $0 is UIImageView && $0 !== gesture.view })?.removeFromSuperview()
        
        // Повторяем загрузку
        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [media.assetId], options: nil)
        guard let asset = fetchResult.firstObject else { return }
        
        let scale = currentDisplayScale()
        let target = CGSize(width: previewHeight * scale, height: previewHeight * scale)
        let opts = PHImageRequestOptions()
        opts.deliveryMode = .highQualityFormat
        opts.resizeMode = .fast
        opts.isNetworkAccessAllowed = true
        
        cachingImageManager.requestImage(
            for: asset,
            targetSize: target,
            contentMode: .aspectFill,
            options: opts
        ) { [weak self] img, info in
            guard let self = self else { return }
            if let error = info?[PHImageErrorKey] as? Error {
                os_log("Retry thumbnail load error: %@", log: .default, type: .error, error.localizedDescription)
                DispatchQueue.main.async {
                    self.showErrorIcon(for: provider, attachmentId: attachmentId)
                }
                cachingImageManager.stopCachingImages(for: [asset], targetSize: target, contentMode: .aspectFill, options: nil)
                return
            }
            guard let thumb = img else { return }
            
            // Обновляем модель, сохраняя attachmentId
            self.pickedMedia[idx] = asset.mediaType == .image
                ? .image(thumbnail: thumb, provider: provider, assetId: media.assetId, attachmentId: attachmentId)
                : .video(thumbnail: thumb, provider: provider, assetId: media.assetId, attachmentId: attachmentId)
            
            DispatchQueue.main.async { self.updateMediaPreview() }
            // Вызываем с attachmentId
            if asset.mediaType == .image {
                self.startLoadImage(from: provider, attachmentId: attachmentId)
            } else {
                self.startLoadVideo(from: provider, attachmentId: attachmentId)
            }
            
            cachingImageManager.stopCachingImages(for: [asset], targetSize: target, contentMode: .aspectFill, options: nil)
        }
    }
    
    // MARK: - Helpers
    
    private func currentDisplayScale() -> CGFloat {
        // Prefer the screen associated with our view hierarchy, fallback to traitCollection
        if let scale = view.window?.windowScene?.screen.scale {
            return scale
        }
        return traitCollection.displayScale
    }
}
