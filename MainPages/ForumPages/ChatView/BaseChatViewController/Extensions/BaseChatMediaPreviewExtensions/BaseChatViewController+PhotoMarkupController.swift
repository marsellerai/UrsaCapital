import UIKit
import PencilKit
import AVFoundation

final class PhotoMarkupController: UIViewController, PKToolPickerObserver {

    // MARK: - Public API
    typealias Completion = (UIImage?) -> Void      // вернёт результат
    private let original: UIImage
    private let onDone: Completion

    // MARK: - UI
    private let imageView = UIImageView()
    private let canvas    = PKCanvasView()
    private let toolPicker = PKToolPicker()

    // MARK: - Init
    init(image: UIImage, completion: @escaping Completion) {
        self.original = image
        self.onDone   = completion
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()
            view.backgroundColor = .black

        imageView.image = original
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.accessibilityLabel = NSLocalizedString("image.originalPhoto", comment: "Original photo for markup")
        view.addSubview(imageView)

        canvas.translatesAutoresizingMaskIntoConstraints = false
        canvas.backgroundColor = .clear
        canvas.accessibilityLabel = NSLocalizedString("canvas.drawingArea", comment: "Drawing canvas")
        view.addSubview(canvas)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            canvas.topAnchor.constraint(equalTo: imageView.topAnchor),
            canvas.leadingAnchor.constraint(equalTo: imageView.leadingAnchor),
            canvas.trailingAnchor.constraint(equalTo: imageView.trailingAnchor),
            canvas.bottomAnchor.constraint(equalTo: imageView.bottomAnchor)
        ])

        // PKToolPicker
        toolPicker.addObserver(canvas)
        toolPicker.setVisible(true, forFirstResponder: canvas)
        canvas.becomeFirstResponder()

        // Top-bar
        addTopBar()
    }

    // MARK: - UI: bar + actions
    private func addTopBar() {
        let bar = UIView()
        bar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bar)

        let cancel = makeButton(NSLocalizedString("button.cancel", comment: "Cancel button"))
        cancel.accessibilityLabel = NSLocalizedString("button.cancel", comment: "")
        cancel.accessibilityHint = NSLocalizedString("hint.cancelMarkup", comment: "Cancel markup and discard changes")

        let save = makeButton(NSLocalizedString("button.save", comment: "Save button"))
        save.accessibilityLabel = NSLocalizedString("button.save", comment: "")
        save.accessibilityHint = NSLocalizedString("hint.saveMarkup", comment: "Save marked up photo")

        let undo = makeIcon("arrow.uturn.backward")
        undo.addTarget(self, action: #selector(undoTapped), for: .touchUpInside)
        undo.accessibilityLabel = NSLocalizedString("button.undo", comment: "Undo last action")
        
        let redo = makeIcon("arrow.uturn.forward")
        redo.addTarget(self, action: #selector(redoTapped), for: .touchUpInside)
        redo.accessibilityLabel = NSLocalizedString("button.redo", comment: "Redo undone action")
        
        [cancel, save, undo, redo].forEach { bar.addSubview($0) }

        // layout
        NSLayoutConstraint.activate([
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bar.heightAnchor.constraint(equalToConstant: 44),

            cancel.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 16),
            cancel.centerYAnchor.constraint(equalTo: bar.centerYAnchor),

            save.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -16),
            save.centerYAnchor.constraint(equalTo: bar.centerYAnchor),

            undo.centerXAnchor.constraint(equalTo: bar.centerXAnchor, constant: -20),
            undo.centerYAnchor.constraint(equalTo: bar.centerYAnchor),

            redo.centerXAnchor.constraint(equalTo: bar.centerXAnchor, constant: 20),
            redo.centerYAnchor.constraint(equalTo: bar.centerYAnchor)
        ])
    }

    private func makeButton(_ title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = UIFont.preferredFont(forTextStyle: .body)
        b.tintColor = .white
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }

    private func makeIcon(_ sf: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: sf), for: .normal)
        b.tintColor = .white
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }

    // MARK: - Actions
    @objc private func cancelTapped()  { dismiss(animated: true) { self.onDone(nil) } }
    
    @objc private func saveTapped() {
        // во сколько раз оригинал больше canvas
        let scale = original.size.width / canvas.bounds.width

        // рисуем только штрихи, масштабированные до размера фото
        let drawingImage = canvas.drawing.image(from: canvas.bounds, scale: scale)

        // обычный формат по умолчанию
        let renderer = UIGraphicsImageRenderer(size: original.size)
        let composed = renderer.image { _ in
            original.draw(in: CGRect(origin: .zero, size: original.size))
            drawingImage.draw(in: CGRect(origin: .zero, size: original.size))
        }

        dismiss(animated: true) { self.onDone(composed) }
    }

    @objc private func undoTapped()    { canvas.undoManager?.undo() }
    @objc private func redoTapped()    { canvas.undoManager?.redo() }
}
