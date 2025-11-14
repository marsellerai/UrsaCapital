import UIKit
import AVFoundation

// MARK: - Main SelectedLessonViewController
@MainActor
class SelectedLessonViewController: UIViewController {
    
    // MARK: - Properties
    var lesson: Lesson?
    private var audioPlayer: AVAudioPlayer?
    private var currentSubtopic = 0
    private var lessonContent: LessonContent?
    
    // MARK: - UI Components
    private let welcomeView = WelcomeView()
    private let lessonView = LessonContentView()
    private let completionView = CompletionView()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadLessonContent()
        showWelcomeScreen()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        audioPlayer?.stop()
    }
    
    // MARK: - Setup
    private func setupUI() {
        // Beautiful gradient background
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        gradient.colors = [
            UIColor(red: 0.05, green: 0.06, blue: 0.15, alpha: 1).cgColor,
            UIColor(red: 0.08, green: 0.1, blue: 0.25, alpha: 1).cgColor,
            UIColor(red: 0.1, green: 0.15, blue: 0.35, alpha: 1).cgColor
        ]
        gradient.locations = [0, 0.5, 1]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradient, at: 0)
        
        navigationItem.hidesBackButton = true
        
        // Add all views but hide them initially
        [welcomeView, lessonView, completionView].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.alpha = 0
            NSLayoutConstraint.activate([
                $0.topAnchor.constraint(equalTo: view.topAnchor),
                $0.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                $0.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                $0.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
        
        // Setup delegates
        welcomeView.delegate = self
        lessonView.delegate = self
        completionView.delegate = self
    }
    
    private func loadLessonContent() {
        lessonContent = LessonContent.fullContent(for: lesson?.identifier ?? "1")
    }
    
    // MARK: - Screen Navigation
    private func showWelcomeScreen() {
        welcomeView.configure(with: lesson)
        UIView.animate(withDuration: 0.5) {
            self.welcomeView.alpha = 1
        }
        playIntroAudio()
    }
    
    private func showLessonContent() {
        guard let content = lessonContent,
              currentSubtopic < content.subtopics.count else {
            showCompletionScreen()
            return
        }
        
        let subtopic = content.subtopics[currentSubtopic]
        lessonView.configure(with: subtopic, lessonTitle: lesson?.title ?? "")
        
        UIView.animate(withDuration: 0.3, animations: {
            self.welcomeView.alpha = 0
            self.completionView.alpha = 0
        }) { _ in
            UIView.animate(withDuration: 0.5) {
                self.lessonView.alpha = 1
            }
            self.lessonView.startPresentation()
        }
    }
    
    private func showCompletionScreen() {
        UIView.animate(withDuration: 0.3, animations: {
            self.lessonView.alpha = 0
        }) { _ in
            UIView.animate(withDuration: 0.5) {
                self.completionView.alpha = 1
            }
        }
    }
    
    // MARK: - Audio
    private func playIntroAudio() {
        playAudio(named: "audio_intro")
    }
    
    private func playAudio(named fileName: String) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.welcomeView.enableStartButton()
            }
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
        } catch {
            print("Error playing audio: \(error)")
            welcomeView.enableStartButton()
        }
    }
}

// MARK: - Audio Delegate
extension SelectedLessonViewController: @MainActor AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if welcomeView.alpha == 1 {
            welcomeView.enableStartButton()
        } else if lessonView.alpha == 1 {
            lessonView.audioDidFinish()
        }
    }
}

// MARK: - Welcome View Delegate
extension SelectedLessonViewController: @MainActor WelcomeViewDelegate {
    func didTapStartLearning() {
        showLessonContent()
    }
}

// MARK: - Lesson View Delegate
extension SelectedLessonViewController: @MainActor LessonContentViewDelegate {
    func didTapNext() {
        currentSubtopic += 1
        showLessonContent()
    }
    
    func didRequestAudioPlay(for block: ContentBlock) {
        playAudio(named: block.audioFileName ?? "")
    }
}

// MARK: - Completion View Delegate
extension SelectedLessonViewController: @MainActor CompletionViewDelegate {
    func didTapQuiz() {
        let quizVC = QuizViewController()
        quizVC.lesson = lesson
        navigationController?.pushViewController(quizVC, animated: true)
    }
    
    func didTapNextLesson() {
        navigationController?.popViewController(animated: false)
    }
    
    func didTapFinish() {
        navigationController?.popToRootViewController(animated: true)
    }
}

// MARK: - Welcome View
protocol WelcomeViewDelegate: AnyObject {
    func didTapStartLearning()
}

class WelcomeView: UIView {
    weak var delegate: WelcomeViewDelegate?
    
    private let characterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "Person")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.alpha = 0
        return imageView
    }()
    
    private let startButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Начать обучение", for: .normal)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.layer.cornerRadius = 25
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.alpha = 0
        button.isEnabled = false
        return button
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(characterImageView)
        addSubview(startButton)
        
        NSLayoutConstraint.activate([
            characterImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            characterImageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -50),
            characterImageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.7),
            characterImageView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.5),
            
            startButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            startButton.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -50),
            startButton.widthAnchor.constraint(equalToConstant: 200),
            startButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        startButton.addTarget(self, action: #selector(startButtonTapped), for: .touchUpInside)
        
        // Animate character appearance
        UIView.animate(withDuration: 1.0, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            self.characterImageView.alpha = 1
            self.characterImageView.transform = CGAffineTransform(translationX: 0, y: -10)
        })
    }
    
    func configure(with lesson: Lesson?) {}
    
    func enableStartButton() {
        UIView.animate(withDuration: 0.5, animations: {
            self.startButton.alpha = 1
            self.startButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }) { _ in
            self.startButton.isEnabled = true
            self.addPulseAnimation(to: self.startButton)
        }
    }
    
    private func addPulseAnimation(to view: UIView) {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.duration = 1.5
        pulse.fromValue = 1.0
        pulse.toValue = 1.08
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        view.layer.add(pulse, forKey: "pulse")
    }
    
    @objc private func startButtonTapped() {
        delegate?.didTapStartLearning()
    }
}

// MARK: - Lesson Content View
protocol LessonContentViewDelegate: AnyObject {
    func didTapNext()
    func didRequestAudioPlay(for block: ContentBlock)
}

class LessonContentView: UIView {
    weak var delegate: LessonContentViewDelegate?
    
    private var currentSubtopic: Subtopic?
    private var contentBlocks: [ContentBlock] = []
    private var currentBlockIndex = -1
    private var bubbles: [BubbleView] = []
    private var expandedRows = Set<Int>()
    
    // UI Components
    private let characterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "Person")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.layer.shadowColor = UIColor.white.withAlphaComponent(0.5).cgColor
        imageView.layer.shadowOpacity = 0.3
        imageView.layer.shadowOffset = CGSize(width: 0, height: 2)
        imageView.layer.shadowRadius = 4
        return imageView
    }()
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.showsVerticalScrollIndicator = false
        table.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0)
        return table
    }()
    
    private let bubblesScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        scrollView.layer.cornerRadius = 20
        scrollView.layer.borderWidth = 1
        scrollView.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let bubblesContentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let nextButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Далее", for: .normal)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 22
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 6
        button.translatesAutoresizingMaskIntoConstraints = false
        button.alpha = 0
        return button
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(characterImageView)
        addSubview(tableView)
        addSubview(bubblesScrollView)
        bubblesScrollView.addSubview(bubblesContentView)
        addSubview(nextButton)
        
        NSLayoutConstraint.activate([
            characterImageView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            characterImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            characterImageView.widthAnchor.constraint(equalToConstant: 80),
            characterImageView.heightAnchor.constraint(equalToConstant: 80),
            
            tableView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: characterImageView.trailingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            tableView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.45),
            
            bubblesScrollView.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 10),
            bubblesScrollView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            bubblesScrollView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            bubblesScrollView.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -10),
            
            bubblesContentView.topAnchor.constraint(equalTo: bubblesScrollView.topAnchor),
            bubblesContentView.leadingAnchor.constraint(equalTo: bubblesScrollView.leadingAnchor),
            bubblesContentView.bottomAnchor.constraint(equalTo: bubblesScrollView.bottomAnchor),
            bubblesContentView.heightAnchor.constraint(equalTo: bubblesScrollView.heightAnchor),
            
            nextButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            nextButton.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -20),
            nextButton.widthAnchor.constraint(equalToConstant: 120),
            nextButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ContentCell.self, forCellReuseIdentifier: "ContentCell")
        
        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
    }
    
    func configure(with subtopic: Subtopic, lessonTitle: String) {
        currentSubtopic = subtopic
        contentBlocks = subtopic.blocks
        currentBlockIndex = -1
        expandedRows.removeAll()
        
        bubbles.forEach { $0.removeFromSuperview() }
        bubbles.removeAll()
        nextButton.alpha = 0
        
        tableView.reloadData()
        
        // Show all bubbles for this subtopic
        showAllBubbles()
    }
    
    func startPresentation() {
        if !contentBlocks.isEmpty {
            presentNextBlock()
        }
    }
    
    private func presentNextBlock() {
        currentBlockIndex += 1
        
        guard currentBlockIndex < contentBlocks.count else {
            showNextButton()
            return
        }
        
        // Collapse previous block if exists
        if currentBlockIndex > 0 {
            expandedRows.remove(currentBlockIndex - 1)
            let prevIndexPath = IndexPath(row: currentBlockIndex - 1, section: 0)
            tableView.reloadRows(at: [prevIndexPath], with: .fade)
        }
        
        // Expand current block
        expandedRows.insert(currentBlockIndex)
        let indexPath = IndexPath(row: currentBlockIndex, section: 0)
        tableView.reloadRows(at: [indexPath], with: .automatic)
        tableView.scrollToRow(at: indexPath, at: .top, animated: true)
        
        // Play audio for current block
        let block = contentBlocks[currentBlockIndex]
        delegate?.didRequestAudioPlay(for: block)
    }
    
    func audioDidFinish() {
        // Called when audio finishes playing
        presentNextBlock()
    }
    
    private func showAllBubbles() {
        var allTermsAndFormulas: [(text: String, type: BubbleType, explanation: String)] = []
        
        // Collect all terms and formulas from all blocks
        for block in contentBlocks {
            for term in block.terms {
                allTermsAndFormulas.append((term.title, .term, term.explanation))
            }
            for formula in block.formulas {
                allTermsAndFormulas.append((formula.title, .formula, formula.explanation))
            }
        }
        
        // Ensure layout is up to date
        layoutIfNeeded()
        
        // Determine available width from context (avoid UIScreen.main)
        let scrollWidth = bubblesScrollView.bounds.width > 0
            ? bubblesScrollView.bounds.width
            : (window?.windowScene?.screen.bounds.width ?? bounds.width)
        let availableWidth = max(scrollWidth - 40, 0) // mirrors previous "- 40" margin
        
        // Create bubbles with physics-like positioning
        let bubbleSize: CGFloat = 70
        let padding: CGFloat = 10
        var xOffset: CGFloat = padding
        var yOffset: CGFloat = padding
        var maxY: CGFloat = 0
        
        for item in allTermsAndFormulas {
            let bubble = BubbleView(text: item.text, type: item.type, explanation: item.explanation)
            bubble.delegate = self
            bubble.frame = CGRect(x: xOffset, y: yOffset, width: bubbleSize, height: bubbleSize)
            
            bubblesContentView.addSubview(bubble)
            bubbles.append(bubble)
            
            // Animate appearance
            bubble.alpha = 0
            bubble.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            UIView.animate(withDuration: 0.5, delay: Double(bubbles.count - 1) * 0.05, usingSpringWithDamping: 0.7, initialSpringVelocity: 0, options: [], animations: {
                bubble.alpha = 1
                bubble.transform = .identity
            })
            
            // Update position for next bubble
            xOffset += bubbleSize + padding
            maxY = max(maxY, yOffset + bubbleSize)
            
            // Move to next row if needed
            if xOffset + bubbleSize > availableWidth {
                xOffset = padding
                yOffset += bubbleSize + padding
            }
        }
        
        // Update content size using contextual width
        bubblesScrollView.contentSize = CGSize(width: scrollWidth, height: maxY + bubbleSize + padding)
    }
    
    private func showNextButton() {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            self.nextButton.alpha = 1
            self.nextButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.nextButton.transform = .identity
            }
        }
    }
    
    @objc private func nextButtonTapped() {
        delegate?.didTapNext()
    }
}

// MARK: - TableView DataSource & Delegate
extension LessonContentView: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contentBlocks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ContentCell", for: indexPath) as! ContentCell
        let block = contentBlocks[indexPath.row]
        let isExpanded = expandedRows.contains(indexPath.row)
        let isVisible = indexPath.row <= currentBlockIndex
        cell.configure(with: block, isExpanded: isExpanded, isVisible: isVisible)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        // Only allow interaction with already presented blocks
        if indexPath.row <= currentBlockIndex {
            if expandedRows.contains(indexPath.row) {
                expandedRows.remove(indexPath.row)
            } else {
                expandedRows.insert(indexPath.row)
            }
            tableView.reloadRows(at: [indexPath], with: .fade)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

// MARK: - Bubble View Delegate
extension LessonContentView: BubbleViewDelegate {
    func didTapBubble(_ bubble: BubbleView) {}
}

// MARK: - Content Cell
class ContentCell: UITableViewCell {
    private var block: ContentBlock?
    private var typewriterTimer: Timer?
    private var currentTextIndex = 0
    private var fullText = ""
    private var isAnimating = false
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let contentTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.font = .systemFont(ofSize: 15)
        textView.textColor = UIColor.white.withAlphaComponent(0.9)
        textView.backgroundColor = .clear
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.textContainerInset = UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
        return textView
    }()
    
    private let chevronImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "chevron.down")
        imageView.tintColor = UIColor.white.withAlphaComponent(0.6)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(contentTextView)
        containerView.addSubview(chevronImageView)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -8),
            
            chevronImageView.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            chevronImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            chevronImageView.widthAnchor.constraint(equalToConstant: 20),
            chevronImageView.heightAnchor.constraint(equalToConstant: 20),
            
            contentTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            contentTextView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            contentTextView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            contentTextView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with block: ContentBlock, isExpanded: Bool, isVisible: Bool) {
        self.block = block
        
        titleLabel.text = block.title
        fullText = block.text
        
        // Hide if not yet presented
        containerView.alpha = isVisible ? 1 : 0
        chevronImageView.alpha = isVisible ? 1 : 0
        
        if isExpanded && isVisible {
            contentTextView.isHidden = false
            chevronImageView.transform = CGAffineTransform(rotationAngle: .pi)
            
            if !isAnimating {
                startTypewriterAnimation()
            }
        } else {
            contentTextView.isHidden = true
            contentTextView.text = ""
            chevronImageView.transform = .identity
            stopTypewriterAnimation()
        }
    }
    
    private func startTypewriterAnimation() {
        isAnimating = true
        currentTextIndex = 0
        contentTextView.text = ""
        
        typewriterTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.currentTextIndex < self.fullText.count {
                let index = self.fullText.index(self.fullText.startIndex, offsetBy: self.currentTextIndex)
                self.contentTextView.text = String(self.fullText[...index])
                self.currentTextIndex += 1
            } else {
                self.stopTypewriterAnimation()
            }
        }
    }
    
    private func stopTypewriterAnimation() {
        typewriterTimer?.invalidate()
        typewriterTimer = nil
        isAnimating = false
    }
}

// MARK: - Bubble View
enum BubbleType {
    case term
    case formula
}

protocol BubbleViewDelegate: AnyObject {
    func didTapBubble(_ bubble: BubbleView)
}

class BubbleView: UIView {
    weak var delegate: BubbleViewDelegate?
    
    private let text: String
    private let type: BubbleType
    private let explanation: String
    
    private let label: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .semibold)
        label.textAlignment = .center
        label.numberOfLines = 2
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let gradientLayer = CAGradientLayer()
    
    init(text: String, type: BubbleType, explanation: String) {
        self.text = text
        self.type = type
        self.explanation = explanation
        super.init(frame: .zero)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    private func setupUI() {
            gradientLayer.cornerRadius = 35
            
            switch type {
            case .term:
                gradientLayer.colors = [
                    UIColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 0.9).cgColor,
                    UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.9).cgColor
                ]
            case .formula:
                gradientLayer.colors = [
                    UIColor(red: 1.0, green: 0.6, blue: 0.4, alpha: 0.9).cgColor,
                    UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 0.9).cgColor
                ]
            }
            
            gradientLayer.locations = [0, 1]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0)
            gradientLayer.endPoint = CGPoint(x: 1, y: 1)
            
            label.textColor = .white
            label.text = text
            
            layer.cornerRadius = 35
            layer.masksToBounds = false
            
            layer.shadowColor = type == .term ?
                UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1).cgColor :
                UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 1).cgColor
            layer.shadowOpacity = 0.5
            layer.shadowOffset = .zero
            layer.shadowRadius = 10
            
            layer.insertSublayer(gradientLayer, at: 0)
            
            addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: centerXAnchor),
                label.centerYAnchor.constraint(equalTo: centerYAnchor),
                label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
                label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
            ])
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
            addGestureRecognizer(tapGesture)
            
            addFloatingAnimation()
        }
        
        private func addFloatingAnimation() {
            let animation = CABasicAnimation(keyPath: "transform.translation.y")
            animation.duration = 2.0 + Double.random(in: 0...1)
            animation.fromValue = -3
            animation.toValue = 3
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            layer.add(animation, forKey: "floating")
        }
        
        @objc private func handleTap() {
            UIView.animate(withDuration: 0.1, animations: {
                self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    self.transform = .identity
                }
            }
            
            delegate?.didTapBubble(self)
            showPopup()
        }
        
        private func showPopup() {
            guard let window = window else { return }
            
            // Remove any existing popup
            window.subviews.forEach { view in
                if view is PopupView {
                    view.removeFromSuperview()
                }
            }
            
            let popup = PopupView(title: text, explanation: explanation)
            popup.alpha = 0
            popup.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            
            window.addSubview(popup)
            popup.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                popup.centerXAnchor.constraint(equalTo: window.centerXAnchor),
                popup.centerYAnchor.constraint(equalTo: window.centerYAnchor),
                popup.widthAnchor.constraint(equalTo: window.widthAnchor, multiplier: 0.85),
                popup.heightAnchor.constraint(lessThanOrEqualTo: window.heightAnchor, multiplier: 0.4)
            ])
            
            UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: [], animations: {
                popup.alpha = 1
                popup.transform = .identity
            })
        }
    }

    // MARK: - Popup View
    class PopupView: UIView {
        private let backgroundView: UIView = {
            let view = UIView()
            view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()
        
        private let containerView: UIView = {
            let view = UIView()
            view.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 0.95)
            view.layer.cornerRadius = 20
            view.layer.borderWidth = 1
            view.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()
        
        private let titleLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 20, weight: .bold)
            label.textAlignment = .center
            label.textColor = .white
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let explanationTextView: UITextView = {
            let textView = UITextView()
            textView.font = .systemFont(ofSize: 15)
            textView.isEditable = false
            textView.backgroundColor = .clear
            textView.textColor = UIColor.white.withAlphaComponent(0.9)
            textView.translatesAutoresizingMaskIntoConstraints = false
            return textView
        }()
        
        private let closeButton: UIButton = {
            let button = UIButton(type: .system)
            button.setTitle("Закрыть", for: .normal)
            button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
            button.layer.cornerRadius = 20
            button.translatesAutoresizingMaskIntoConstraints = false
            return button
        }()
        
        init(title: String, explanation: String) {
            super.init(frame: .zero)
            titleLabel.text = title
            explanationTextView.text = explanation
            setupUI()
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        private func setupUI() {
            addSubview(backgroundView)
            addSubview(containerView)
            containerView.addSubview(titleLabel)
            containerView.addSubview(explanationTextView)
            containerView.addSubview(closeButton)
            
            NSLayoutConstraint.activate([
                backgroundView.topAnchor.constraint(equalTo: topAnchor),
                backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
                backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
                backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor),
                
                containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
                containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
                containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 30),
                containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -30),
                
                titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
                titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
                titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
                
                explanationTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
                explanationTextView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
                explanationTextView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
                explanationTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 60),
                
                closeButton.topAnchor.constraint(equalTo: explanationTextView.bottomAnchor, constant: 20),
                closeButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                closeButton.widthAnchor.constraint(equalToConstant: 120),
                closeButton.heightAnchor.constraint(equalToConstant: 40),
                closeButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20)
            ])
            
            closeButton.addTarget(self, action: #selector(close), for: .touchUpInside)
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleBackgroundTap))
            backgroundView.addGestureRecognizer(tapGesture)
        }
        
        @objc private func close() {
            UIView.animate(withDuration: 0.3, animations: {
                self.alpha = 0
                self.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            }) { _ in
                self.removeFromSuperview()
            }
        }
        
        @objc private func handleBackgroundTap() {
            close()
        }
    }

    // MARK: - Completion View
    protocol CompletionViewDelegate: AnyObject {
        func didTapQuiz()
        func didTapNextLesson()
        func didTapFinish()
    }

    class CompletionView: UIView {
        weak var delegate: CompletionViewDelegate?
        
        private let confettiLayer = CAEmitterLayer()
        
        private let congratsLabel: UILabel = {
            let label = UILabel()
            label.text = "🎉 Поздравляем, вы прошли урок!"
            label.font = .systemFont(ofSize: 26, weight: .bold)
            label.textColor = .white
            label.textAlignment = .center
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let quizButton: UIButton = {
            let button = createStyledButton(title: "📝 Пройти квиз", backgroundColor: UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1))
            return button
        }()
        
        private let nextLessonButton: UIButton = {
            let button = createStyledButton(title: "➡️ Следующий урок", backgroundColor: UIColor(red: 0.3, green: 0.7, blue: 0.5, alpha: 1))
            return button
        }()
        
        private let finishButton: UIButton = {
            let button = createStyledButton(title: "✓ Завершить", backgroundColor: UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1))
            return button
        }()
        
        private static func createStyledButton(title: String, backgroundColor: UIColor) -> UIButton {
            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.backgroundColor = backgroundColor
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
            button.layer.cornerRadius = 25
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.3
            button.layer.shadowOffset = CGSize(width: 0, height: 4)
            button.layer.shadowRadius = 8
            button.translatesAutoresizingMaskIntoConstraints = false
            return button
        }
        
        private let stackView: UIStackView = {
            let stack = UIStackView()
            stack.axis = .vertical
            stack.spacing = 20
            stack.distribution = .fillEqually
            stack.translatesAutoresizingMaskIntoConstraints = false
            return stack
        }()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            setupUI()
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        override func layoutSubviews() {
            super.layoutSubviews()
            confettiLayer.emitterPosition = CGPoint(x: bounds.width / 2, y: -10)
            confettiLayer.emitterSize = CGSize(width: bounds.width, height: 1)
        }
        
        private func setupUI() {
            addSubview(congratsLabel)
            addSubview(stackView)
            
            stackView.addArrangedSubview(quizButton)
            stackView.addArrangedSubview(nextLessonButton)
            stackView.addArrangedSubview(finishButton)
            
            NSLayoutConstraint.activate([
                congratsLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 100),
                congratsLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
                congratsLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40),
                
                stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
                stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 50),
                stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -50),
                stackView.heightAnchor.constraint(equalToConstant: 200)
            ])
            
            [quizButton, nextLessonButton, finishButton].forEach { button in
                button.heightAnchor.constraint(equalToConstant: 50).isActive = true
            }
            
            quizButton.addTarget(self, action: #selector(quizTapped), for: .touchUpInside)
            nextLessonButton.addTarget(self, action: #selector(nextLessonTapped), for: .touchUpInside)
            finishButton.addTarget(self, action: #selector(finishTapped), for: .touchUpInside)
            
            setupConfetti()
            animateAppearance()
        }
        
        private func setupConfetti() {
            confettiLayer.emitterShape = .line
            
            let colors: [UIColor] = [.systemRed, .systemBlue, .systemGreen, .systemYellow, .systemPurple]
            
            confettiLayer.emitterCells = colors.map { color in
                let cell = CAEmitterCell()
                cell.birthRate = 3
                cell.lifetime = 3
                cell.velocity = 150
                cell.velocityRange = 50
                cell.emissionLongitude = .pi
                cell.emissionRange = .pi / 4
                cell.spin = 2
                cell.spinRange = 3
                cell.scale = 0.5
                cell.scaleRange = 0.3
                cell.contents = UIImage(systemName: "circle.fill")?.cgImage
                cell.color = color.cgColor
                return cell
            }
            
            layer.addSublayer(confettiLayer)
        }
        
        private func animateAppearance() {
            congratsLabel.alpha = 0
            congratsLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            stackView.alpha = 0
            stackView.transform = CGAffineTransform(translationX: 0, y: 50)
            
            UIView.animate(withDuration: 0.6, delay: 0.2, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: [], animations: {
                self.congratsLabel.alpha = 1
                self.congratsLabel.transform = .identity
            })
            
            UIView.animate(withDuration: 0.6, delay: 0.5, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3, options: [], animations: {
                self.stackView.alpha = 1
                self.stackView.transform = .identity
            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                self.confettiLayer.birthRate = 0
            }
        }
        
        @objc private func quizTapped() {
            animateButtonTap(quizButton)
            delegate?.didTapQuiz()
        }
        
        @objc private func nextLessonTapped() {
            animateButtonTap(nextLessonButton)
            delegate?.didTapNextLesson()
        }
        
        @objc private func finishTapped() {
            animateButtonTap(finishButton)
            delegate?.didTapFinish()
        }
        
        private func animateButtonTap(_ button: UIButton) {
            UIView.animate(withDuration: 0.1, animations: {
                button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    button.transform = .identity
                }
            }
        }
    }

    // MARK: - Data Models
    struct LessonContent {
        let subtopics: [Subtopic]
        
        static func fullContent(for lessonId: String) -> LessonContent {
            if lessonId == "1" {
                return LessonContent(subtopics: [
                    Subtopic(
                        title: "Введение в фондовый рынок",
                        blocks: [
                            ContentBlock(
                                title: "1. Зачем человечеству фондовый рынок",
                                text: "Фондовый рынок — это инфраструктура, которая соединяет тех, кто нуждается в капитале (компании и государства), с теми, у кого есть сбережения (домохозяйства, фонды, корпорации). Он выполняет несколько ключевых функций: Привлечение капитала: эмитент выпускает ценные бумаги (акции, облигации), чтобы финансировать рост. Ликвидность: инвестор может превратить бумагу обратно в деньги в любой момент торгового дня. Ценообразование: миллионы сделок каждую секунду агрегируют информацию и формируют «справедливую» (рыночную) цену. Распределение риска: вы можете покупать, продавать, хеджировать — переносить риск тому, кто готов его принять. Дисциплина и контроль: требования к раскрытию информации и публичная оценка рынком повышают качество корпоративного управления. Без этих механизмов экономика была бы медленной и закрытой: идеи оставались бы в головах, а не превращались в продукты.",
                                audioFileName: "audio1",
                                duration: 8,
                                terms: [
                                    Term(title: "Эмитент", explanation: "Организация, выпускающая ценные бумаги для привлечения капитала"),
                                    Term(title: "Ликвидность", explanation: "Способность быстро превратить актив в деньги без существенной потери стоимости"),
                                    Term(title: "Капитал", explanation: "Финансовые ресурсы, используемые для инвестирования и развития бизнеса"),
                                    Term(title: "Хеджирование", explanation: "Страхование от неблагоприятного изменения цены актива")
                                ],
                                formulas: [
                                    Formula(title: "Рыночная цена", explanation: "Цена, формируемая спросом и предложением на рынке"),
                                    Formula(title: "Раскрытие", explanation: "Обязательная публикация информации о деятельности компании")
                                ]
                            ),
                            ContentBlock(
                                title: "2. Что именно торгуется: ценные бумаги",
                                text: "Мы говорим «фондовый» рынок, но на самом деле внутри — экосистема инструментов: Акции — доли в капитале компании; дают право на остаточный доход и голос. Депозитарные расписки — косвенное владение акциями иностранной компании. Облигации — долговые расписки с купоном и сроком погашения. Паи/ETF — корзины активов, собранные провайдером по определённой стратегии или индексу. Права и варранты — производные на капитал компании. Деривативы (опционы, фьючерсы) — контракты на цену базового актива.",
                                audioFileName: "audio2",
                                duration: 6,
                                terms: [
                                    Term(title: "Акция", explanation: "Ценная бумага, дающая право на долю в компании и участие в прибыли"),
                                    Term(title: "Облигация", explanation: "Долговая ценная бумага с фиксированным доходом"),
                                    Term(title: "ETF", explanation: "Exchange-Traded Fund - биржевой фонд, торгуемый как акция"),
                                    Term(title: "Дериватив", explanation: "Производный финансовый инструмент, стоимость которого зависит от базового актива")
                                ],
                                formulas: [
                                    Formula(title: "Купон", explanation: "Периодический платеж по облигации"),
                                    Formula(title: "Дивиденды", explanation: "Часть прибыли компании, выплачиваемая акционерам")
                                ]
                            ),
                            ContentBlock(
                                title: "3. Два этажа рынка: первичный и вторичный",
                                text: "Представьте двухэтажное здание. Первичный рынок — это когда компания впервые продаёт новые акции инвесторам через IPO или direct listing. Цена формируется через бук-билдинг или аукцион; компания получает деньги в обмен на новые доли. Вторичный рынок — это всё, что происходит после размещения. Инвесторы торгуют акциями между собой; компания денег уже не получает, но получает «рыночный термометр» — оценку капитала. Именно вторичный рынок создаёт ликвидность и непрерывное ценообразование. Без первичного этажа не было бы топлива для роста; без вторичного — не было бы мотивации вкладываться.",
                                audioFileName: "audio3",
                                duration: 7,
                                terms: [
                                    Term(title: "IPO", explanation: "Initial Public Offering - первичное публичное размещение акций"),
                                    Term(title: "Direct Listing", explanation: "Прямой листинг без привлечения новых средств"),
                                    Term(title: "Бук-билдинг", explanation: "Процесс формирования цены IPO через сбор заявок от инвесторов")
                                ],
                                formulas: [
                                    Formula(title: "Листинг", explanation: "Процедура включения ценных бумаг в список торгуемых на бирже")
                                ]
                            )
                        ]
                    ),
                    Subtopic(
                        title: "Механика ценообразования и торговли",
                        blocks: [
                            ContentBlock(
                                title: "7. Как формируется цена",
                                text: "Цена — это точка, где встречаются предельная готовность купить и предельная готовность продать. В стакане это выглядит как лестница лимитных заявок. Спред — разница между лучшей покупкой (bid) и лучшей продажей (ask). Чем уже спред и больше заявок по глубине, тем выше ликвидность. Проскальзывание (slippage) — разница между ожидаемой ценой и фактическим исполнением. Рыночное воздействие (market impact) — крупный ордер сдвигает цену, «съедая» глубину. На длинном горизонте появляется связь риск-доходность: E[Ri] = Rf + βi(E[Rm] - Rf) + α, где Rf — безрисковая ставка, β — чувствительность к рынку.",
                                audioFileName: "audio7",
                                duration: 8,
                                terms: [
                                    Term(title: "Bid", explanation: "Цена покупки - лучшая цена, по которой покупатели готовы купить"),
                                    Term(title: "Ask", explanation: "Цена продажи - лучшая цена, по которой продавцы готовы продать"),
                                    Term(title: "Спред", explanation: "Разница между ценой покупки (bid) и продажи (ask)"),
                                    Term(title: "Slippage", explanation: "Проскальзывание - разница между ожидаемой и фактической ценой исполнения"),
                                    Term(title: "Market Impact", explanation: "Влияние крупного ордера на движение цены")
                                ],
                                formulas: [
                                    Formula(title: "E[Ri]", explanation: "Ожидаемая доходность актива"),
                                    Formula(title: "β (бета)", explanation: "Коэффициент чувствительности актива к рыночным колебаниям"),
                                    Formula(title: "α (альфа)", explanation: "Избыточная доходность сверх рыночной"),
                                    Formula(title: "Rf", explanation: "Безрисковая ставка доходности")
                                ]
                            ),
                            ContentBlock(
                                title: "8. Как работают торги: заявки и приоритеты",
                                text: "Лимитный ордер — вы указываете цену, по которой готовы купить/продать. Контроль над ценой, риск — неисполнение. Рыночный ордер — немедленное исполнение по лучшим доступным ценам. Контроль над исполнением, риск — проскальзывание. Stop/Stop-limit — активируются при достижении триггера. IOC/Fill-or-Kill — алгоритмы исполнения. В CLOB заявки ранжируются по принципу price-time priority: лучшая цена приоритетнее, при равной цене — раньше поставленная заявка исполняется первой. Аукционы открытия и закрытия концентрируют институциональный оборот. Circuit breakers приостанавливают торги при резких движениях.",
                                audioFileName: "audio8",
                                duration: 8,
                                terms: [
                                    Term(title: "Лимитный ордер", explanation: "Заявка с указанием конкретной цены покупки/продажи"),
                                    Term(title: "Рыночный ордер", explanation: "Заявка на немедленное исполнение по текущей рыночной цене"),
                                    Term(title: "Stop-ордер", explanation: "Заявка, активируемая при достижении определенной цены"),
                                    Term(title: "IOC", explanation: "Immediate-Or-Cancel - исполнить немедленно или отменить"),
                                    Term(title: "Fill-or-Kill", explanation: "Исполнить полностью или отменить целиком")
                                ],
                                formulas: [
                                    Formula(title: "Price-Time", explanation: "Приоритет исполнения: сначала лучшая цена, потом время подачи"),
                                    Formula(title: "Аукцион", explanation: "Механизм определения цены открытия/закрытия торгов")
                                ]
                            ),
                            ContentBlock(
                                title: "9. Инфраструктурные риски и комплаенс",
                                text: "Рынок — это не только возможность заработать, но и набор правил. Операционные риски: сбои у брокера, перегрузка сетей, ошибочные алгоритмы. Регуляторные ограничения: запрет манипуляций, торговля инсайдом, правила раскрытия. Нарушение — не штраф за парковку, а удар по репутации и бизнесу. Юрисдикции и расчёты: разные рынки — разные календари, валюты, сроки T+1/T+2, корпоративные процедуры. Если вы инвестируете глобально, это отдельная дисциплина.",
                                audioFileName: "audio9",
                                duration: 6,
                                terms: [
                                    Term(title: "Комплаенс", explanation: "Соответствие деятельности законодательным требованиям"),
                                    Term(title: "Инсайд", explanation: "Непубличная информация, влияющая на цену актива"),
                                    Term(title: "Манипуляция", explanation: "Искусственное воздействие на цену актива"),
                                    Term(title: "Юрисдикция", explanation: "Правовая система, регулирующая рынок")
                                ],
                                formulas: [
                                    Formula(title: "T+1", explanation: "Расчеты на следующий рабочий день после сделки"),
                                    Formula(title: "Раскрытие", explanation: "Обязательная публикация информации компанией")
                                ]
                            ),
                            ContentBlock(
                                title: "10. Трейдинг и инвестирование: различия",
                                text: "Инвестирование — покупка долей ради участия в прибыли компании на длинном горизонте. Решения опираются на фундаментальные факторы: выручка, маржа, рентабельность капитала, стратегия. Ключ — диверсификация и дисциплина портфеля. Трейдинг — извлечение прибыли из кратко- и среднесрочных колебаний. Решения опираются на микроструктуру, потоки заявок, статистику, события. Ключ — управление риском сделки. Для инвестора важнее среднегодовая геометрическая доходность и волатильность портфеля; для трейдера — ожидаемая доходность сделки и распределение P&L.",
                                audioFileName: "audio10",
                                duration: 7,
                                terms: [
                                    Term(title: "Инвестирование", explanation: "Долгосрочное вложение капитала для получения прибыли"),
                                    Term(title: "Трейдинг", explanation: "Краткосрочные операции для извлечения прибыли из колебаний цен"),
                                    Term(title: "Диверсификация", explanation: "Распределение капитала между разными активами для снижения риска"),
                                    Term(title: "P&L", explanation: "Profit & Loss - прибыль и убытки от операций")
                                ],
                                formulas: [
                                    Formula(title: "Волатильность", explanation: "Мера изменчивости цены актива"),
                                    Formula(title: "Маржа", explanation: "Разница между выручкой и себестоимостью"),
                                    Formula(title: "ROE", explanation: "Return on Equity - рентабельность собственного капитала"),
                                    Formula(title: "CAGR", explanation: "Среднегодовой темп роста")
                                ]
                            ),
                            ContentBlock(
                                title: "11. Практический кейс",
                                text: "Компания готовится к размещению и публикует проспект. На первичном рынке инвесторы оценивают перспективы бизнеса, диапазон цены, условия локапов. После листинга начинается вторичный рынок: появляется спред, глубина стакана, арбитраж между площадками. Если маркет-мейкеры активно поддерживают котирование, спред сужается — ликвидность растёт, цена стабилизируется. Квартальный отчёт смещает ожидания — меняется справедливая оценка, и через механизм заявок рынок приходит к новой цене. Та же компания через год выпускает облигации — теперь это долговой инструмент, торгуется по другому закону гравитации.",
                                audioFileName: "audio11",
                                duration: 7,
                                terms: [
                                    Term(title: "Проспект", explanation: "Документ с полной информацией о размещении ценных бумаг"),
                                    Term(title: "Локап", explanation: "Период запрета на продажу акций после IPO"),
                                    Term(title: "Арбитраж", explanation: "Извлечение прибыли из разницы цен на разных площадках"),
                                    Term(title: "Стакан", explanation: "Таблица лимитных заявок на покупку и продажу")
                                ],
                                formulas: [
                                    Formula(title: "Справедливая цена", explanation: "Теоретическая стоимость актива на основе фундаментальных факторов"),
                                    Formula(title: "Квартальный отчет", explanation: "Финансовая отчетность компании за 3 месяца")
                                ]
                            ),
                            ContentBlock(
                                title: "12. Итоги: что вы теперь видите глазами рынка",
                                text: "Рынок — это не приложение на телефоне, а многоуровневая система, соединяющая идеи и капитал. Цена — это процесс, а не число: она возникает из столкновения интересов, ограничений ликвидности и информационных потоков. Любая сделка проходит через цепочку инфраструктуры — брокер, площадка, клиринг, расчёты, кастоди. Роли участников различны, и понимать чьи стимулы вы сейчас финансируете — часть профессиональной культуры инвестора. Трейдинг и инвестирование — разные ремесла, но обе дисциплины живут в одной экосистеме.",
                                audioFileName: "audio12",
                                duration: 6,
                                terms: [
                                    Term(title: "Экосистема", explanation: "Взаимосвязанная система участников и процессов рынка"),
                                    Term(title: "Стимулы", explanation: "Мотивация участников рынка к определенным действиям"),
                                    Term(title: "Культура инвестора", explanation: "Профессиональные знания и навыки для успешного инвестирования")
                                ],
                                formulas: [
                                    Formula(title: "FV = PV(1+r)^n", explanation: "Формула сложного процента: будущая стоимость инвестиций"),
                                    Formula(title: "Эффективный спред", explanation: "2 × |Pисп - Pmid| / Pmid - мера качества исполнения")
                                ]
                            )
                        ]
                    )
                ])
            }
            
            // Default content for other lessons
            return LessonContent(subtopics: [
                Subtopic(
                    title: "Введение",
                    blocks: [
                        ContentBlock(
                            title: "Основы",
                            text: "Базовая информация по теме урока.",
                            audioFileName: "audio_default",
                            duration: 3,
                            terms: [Term(title: "Термин", explanation: "Объяснение термина")],
                            formulas: [Formula(title: "Формула", explanation: "Объяснение формулы")]
                        )
                    ]
                )
            ])
        }
    }

    struct Subtopic {
        let title: String
        let blocks: [ContentBlock]
    }

    struct ContentBlock {
        let title: String
        let text: String
        let audioFileName: String?
        let duration: Int
        let terms: [Term]
        let formulas: [Formula]
    }

    struct Term {
        let title: String
        let explanation: String
    }

    struct Formula {
        let title: String
        let explanation: String
    }

    // MARK: - Quiz View Controller (Placeholder)
    class QuizViewController: UIViewController {
        var lesson: Lesson?
        
        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .systemBackground
            title = "Квиз"
            
            let label = UILabel()
            label.text = "Квиз для урока: \(lesson?.title ?? "")"
            label.textAlignment = .center
            label.translatesAutoresizingMaskIntoConstraints = false
            
            view.addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
            ])
        }
    }
