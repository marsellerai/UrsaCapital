import UIKit
import SwiftUI

extension BaseChatViewController {
    
    // MARK: - Collection View Setup
    
    func setupCollectionView() {
        setupBackgroundView()
        configureCollectionView()
        registerCollectionViewCells()
        view.addSubview(collectionView)
    }
    
    func configureUIComponents() {
        setupInputComponents()
        setupConstraints()
        collectionView.delegate = self
    }
    
    private func setupBackgroundView() {
        let backgroundView = MainBackgroundView(frame: .zero)
        backgroundView.accessibilityElementsHidden = true
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func configureCollectionView() {
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.backgroundView = nil
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .interactive
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .automatic
        collectionView.bottomEdgeEffect.style = .soft
        collectionView.bottomEdgeEffect.isHidden = false
        
        collectionView.isPrefetchingEnabled = true
        collectionView.remembersLastFocusedIndexPath = true
        trashButton.isHidden = true
        collectionView.prefetchDataSource = self
        collectionView.setCollectionViewLayout(createLayout(),animated: false)
        
        let interaction = UIScrollEdgeElementContainerInteraction()
        interaction.scrollView = collectionView
        interaction.edge = .bottom
        backdrop.addInteraction(interaction)
    }
    
    private func registerCollectionViewCells() {
        collectionView.register(
            MessageCell.self,
            forCellWithReuseIdentifier: MessageCell.reuseIdentifier
        )
        collectionView.register(
            SectionHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: SectionHeader.identifier
        )
    }
    
    
    // MARK: - Input Components Setup
    
    func setupInputComponents() {
        addInputComponentsToView()
        installMinimalInput()
    }

    private func installMinimalInput() {
        backdrop.addSubview(glassContainerView)
        glassContainerView.contentView.addSubview(menuButton)
        glassContainerView.contentView.addSubview(glassEffectView)
        glassEffectView.contentView.addSubview(textView)
        glassEffectView.contentView.addSubview(sendButton)
        textView.addSubview(placeholderLabel)

        menuButton.menu = UIMenu(children: [
            UIAction(title: "Photos", image: UIImage(systemName: "photo.artframe.circle")) { [weak self] _ in self?.galleryButtonTapped() },
            UIAction(title: "Camera", image: UIImage(systemName: "camera.circle"))       { [weak self] _ in self?.cameraButtonTapped() },
            UIAction(title: "Audio", image: UIImage(systemName: "waveform.circle"))      { [weak self] _ in self?.audioButtonTapped() },
            UIAction(title: "Files", image: UIImage(systemName: "folder.circle"))        { [weak self] _ in self?.filesButtonTapped() },
            UIAction(title: "Stickers", image: UIImage(systemName: "circle.hexagongrid.circle")) { [weak self] _ in self?.stickersButtonTapped() }
        ])
        
        NSLayoutConstraint.activate([
            glassContainerView.topAnchor.constraint(equalTo: backdrop.topAnchor, constant: 8),
            glassContainerView.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor, constant: 8),
            glassContainerView.trailingAnchor.constraint(equalTo: backdrop.trailingAnchor, constant: -8),
            glassContainerView.bottomAnchor.constraint(equalTo: backdrop.keyboardLayoutGuide.topAnchor, constant: -8),
        ])

        textViewHeightConstraint = glassEffectView.heightAnchor.constraint(greaterThanOrEqualToConstant: 36)
        textViewHeightConstraint.isActive = true

        NSLayoutConstraint.activate([
            menuButton.leadingAnchor.constraint(equalTo: glassContainerView.contentView.leadingAnchor, constant: 8),
            menuButton.bottomAnchor.constraint(equalTo: backdrop.keyboardLayoutGuide.topAnchor, constant: -8),
            menuButton.widthAnchor.constraint(equalToConstant: 36),
            menuButton.heightAnchor.constraint(equalToConstant: 36),
        ])
        
        NSLayoutConstraint.activate([
            glassEffectView.leadingAnchor.constraint(equalTo: menuButton.trailingAnchor, constant: 8),
            glassEffectView.topAnchor.constraint(equalTo: glassContainerView.contentView.topAnchor),
            glassEffectView.bottomAnchor.constraint(equalTo: glassContainerView.contentView.bottomAnchor),
            glassEffectView.trailingAnchor.constraint(equalTo: glassContainerView.contentView.trailingAnchor, constant: -8)
        ])
        
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: glassEffectView.contentView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: glassEffectView.contentView.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -3),
            textView.bottomAnchor.constraint(equalTo: glassEffectView.contentView.bottomAnchor)
        ])
        
        NSLayoutConstraint.activate([
            sendButton.trailingAnchor.constraint(equalTo: glassEffectView.contentView.trailingAnchor, constant: -3),
            sendButton.bottomAnchor.constraint(equalTo: glassEffectView.contentView.bottomAnchor, constant: -3),
            sendButton.widthAnchor.constraint(equalToConstant: 50),
            sendButton.heightAnchor.constraint(equalToConstant: 30)
        ])

        NSLayoutConstraint.activate([
            placeholderLabel.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: 14),
            placeholderLabel.centerYAnchor.constraint(equalTo: textView.centerYAnchor),
            placeholderLabel.trailingAnchor.constraint(lessThanOrEqualTo: textView.trailingAnchor, constant: -8)
        ])
    }

    private func addInputComponentsToView() {
        view.addSubview(backdrop)
        view.addSubview(scrollToBottomButton)
        backdrop.addSubview(trashButton)
    }
    
    // MARK: - Constraints Setup
    
    func setupConstraints() {
        configureKeyboardLayoutGuide()
        activateMainConstraints()
    }
    
    private func configureKeyboardLayoutGuide() {
        view.keyboardLayoutGuide.usesBottomSafeArea = false
        view.keyboardLayoutGuide.keyboardDismissPadding = 50
    }
    
    private func activateMainConstraints() {
        NSLayoutConstraint.activate([
            
            view.keyboardLayoutGuide.topAnchor.constraint(equalTo: backdrop.bottomAnchor),
            view.safeAreaLayoutGuide.bottomAnchor.constraint(
                greaterThanOrEqualTo: textView.bottomAnchor
            ),

            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.bottomAnchor)
        ])

        setupScrollToBottomButtonConstraints()
        setupInputFieldConstraints() 
    }
    
    private func setupScrollToBottomButtonConstraints() {
        NSLayoutConstraint.activate([
            scrollToBottomButton.trailingAnchor.constraint(
                equalTo: backdrop.trailingAnchor,
                constant: -16
            ),
            scrollToBottomButton.bottomAnchor.constraint(
                equalTo: backdrop.topAnchor,
                constant: -10
            ),
            scrollToBottomButton.widthAnchor.constraint(equalToConstant: 35),
            scrollToBottomButton.heightAnchor.constraint(equalToConstant: 35)
        ])
    }
    
    private func setupInputFieldConstraints() {
        NSLayoutConstraint.activate([
            // Trash button
            trashButton.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor, constant: 8),
            trashButton.trailingAnchor.constraint(
                equalTo: backdrop.trailingAnchor,
                constant: -8
            ),
            trashButton.bottomAnchor.constraint(
                equalTo: backdrop.keyboardLayoutGuide.topAnchor,
                constant: -8
            ),
            trashButton.heightAnchor.constraint(equalToConstant: 36)
        ])
    }
    
    
    // MARK: - Constraint Updates
    
    func updateTextFieldConstraints(animated: Bool = true) {
        let block = { self.view.layoutIfNeeded() }
        animated ? UIView.animate(withDuration: 0.25, animations: block) : block()
    }
}

// MARK: - Extensions

extension MessageCell {
    static let reuseIdentifier = "MessageCell"
}
