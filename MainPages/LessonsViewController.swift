import UIKit
import Firebase

@MainActor
class LessonsViewController: UIViewController {
    private lazy var dimmingView: UIView = {
        let view = UIView(frame: self.view.bounds)
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.alpha = 0
        return view
    }()
    
    private var sideMenuView: UIView!
    private var isMenuVisible = false
    private let menuWidth: CGFloat = 250
    private var menuButton: UIButton!
    private var lessonMenuViewController: LessonMenuViewController?
    private enum SideMenuState {
        case open, closed
    }
    private var menuState: SideMenuState = .closed
    
    // MARK: - Welcome Screen Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let gradientLayer = CAGradientLayer()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.text = "Добро пожаловать в мир инвестиций"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.alpha = 0
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Начните свой путь к финансовой независимости"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.9)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.alpha = 0
        return label
    }()
    
    private let candlestickChartView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        view.layer.cornerRadius = 20
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        view.alpha = 0
        return view
    }()
    
    private let benefitsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 25
        stack.distribution = .fillEqually
        stack.alpha = 0
        return stack
    }()
    
    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.text = "👆 Нажмите на меню, чтобы начать обучение"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.alpha = 0
        return label
    }()
    
    private var floatingElements: [UIView] = []
    private var candlesticks: [CALayer] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupWelcomeScreen()
        setupSideMenu()
        setupGestureRecognizers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        resetMenuButtonState()
        animateWelcomeElements()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        setupGradientBackground()
        setupMenuButton()
    }
    
    private func setupGradientBackground() {
        gradientLayer.colors = [
            UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1).cgColor,
            UIColor(red: 0.15, green: 0.15, blue: 0.3, alpha: 1).cgColor,
            UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 1).cgColor
        ]
        gradientLayer.locations = [0, 0.5, 1]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupWelcomeScreen() {
        // Setup ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Add welcome elements
        welcomeLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        candlestickChartView.translatesAutoresizingMaskIntoConstraints = false
        benefitsStackView.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(welcomeLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(candlestickChartView)
        contentView.addSubview(benefitsStackView)
        contentView.addSubview(instructionLabel)
        
        // Setup candlestick chart
        setupCandlestickChart()
        
        // Setup benefits
        setupBenefits()
        
        // Setup floating decorative elements
        setupFloatingElements()
        
        // Constraints
        NSLayoutConstraint.activate([
            welcomeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            welcomeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            welcomeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 15),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            candlestickChartView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 30),
            candlestickChartView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            candlestickChartView.widthAnchor.constraint(equalToConstant: 300),
            candlestickChartView.heightAnchor.constraint(equalToConstant: 200),
            
            benefitsStackView.topAnchor.constraint(equalTo: candlestickChartView.bottomAnchor, constant: 40),
            benefitsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            benefitsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            instructionLabel.topAnchor.constraint(equalTo: benefitsStackView.bottomAnchor, constant: 40),
            instructionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            instructionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    private func setupCandlestickChart() {
        // Add grid lines
        for i in 0..<5 {
            let gridLine = CALayer()
            gridLine.backgroundColor = UIColor.white.withAlphaComponent(0.05).cgColor
            gridLine.frame = CGRect(x: 10, y: CGFloat(i) * 40 + 20, width: 280, height: 0.5)
            candlestickChartView.layer.addSublayer(gridLine)
        }
        
        // Create candlesticks
        let candleData: [(open: CGFloat, close: CGFloat, high: CGFloat, low: CGFloat, isGreen: Bool)] = [
            (100, 110, 115, 95, true),
            (110, 105, 112, 102, false),
            (105, 120, 125, 103, true),
            (120, 115, 122, 110, false),
            (115, 130, 135, 113, true),
            (130, 145, 150, 128, true),
            (145, 140, 148, 135, false),
            (140, 155, 160, 138, true),
            (155, 165, 170, 152, true),
            (165, 160, 168, 155, false)
        ]
        
        let chartHeight: CGFloat = 160
        let _: CGFloat = 280
        let candleWidth: CGFloat = 20
        let spacing: CGFloat = 8
        
        for (index, data) in candleData.enumerated() {
            let xPosition = CGFloat(index) * (candleWidth + spacing) + 20
            
            // Normalize values to chart height
            let maxValue: CGFloat = 170
            let minValue: CGFloat = 90
            let range = maxValue - minValue
            
            let highY = chartHeight - ((data.high - minValue) / range * chartHeight) + 20
            let lowY = chartHeight - ((data.low - minValue) / range * chartHeight) + 20
            let openY = chartHeight - ((data.open - minValue) / range * chartHeight) + 20
            let closeY = chartHeight - ((data.close - minValue) / range * chartHeight) + 20
            
            // Create shadow (wick)
            let shadowLayer = CALayer()
            shadowLayer.backgroundColor = data.isGreen ? UIColor.systemGreen.cgColor : UIColor.systemRed.cgColor
            shadowLayer.frame = CGRect(x: xPosition + candleWidth/2 - 1, y: highY, width: 2, height: lowY - highY)
            shadowLayer.opacity = 0
            candlestickChartView.layer.addSublayer(shadowLayer)
            candlesticks.append(shadowLayer)
            
            // Create body
            let bodyLayer = CALayer()
            bodyLayer.backgroundColor = data.isGreen ? UIColor.systemGreen.cgColor : UIColor.systemRed.cgColor
            let bodyTop = min(openY, closeY)
            let bodyHeight = abs(openY - closeY)
            bodyLayer.frame = CGRect(x: xPosition, y: bodyTop, width: candleWidth, height: max(bodyHeight, 2))
            bodyLayer.cornerRadius = 2
            bodyLayer.opacity = 0
            candlestickChartView.layer.addSublayer(bodyLayer)
            candlesticks.append(bodyLayer)
        }
    }
    
    private func setupBenefits() {
        let benefits = [
            ("🎯", "Что вы получите", "Полное понимание фондового рынка, от базовых принципов до продвинутых стратегий опционов и фьючерсов"),
            ("📚", "Структурированное обучение", "Более 100 уроков, разделенных на 15 тематических разделов - от основ до психологии трейдинга"),
            ("💡", "Практические навыки", "Реальные кейсы, имитация торговли и анализ настоящих сделок для закрепления знаний"),
            ("🏆", "Преимущество курса", "Единственный курс, который охватывает всё: от IPO до деривативов, от технического анализа до управления портфелем"),
            ("🔒", "Управление рисками", "Научитесь защищать капитал с помощью стоп-лоссов, диверсификации и профессионального риск-менеджмента")
        ]
        
        for benefit in benefits {
            let card = createBenefitCard(icon: benefit.0, title: benefit.1, description: benefit.2)
            benefitsStackView.addArrangedSubview(card)
        }
    }
    
    private func createBenefitCard(icon: String, title: String, description: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        container.layer.cornerRadius = 15
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        
        // Add subtle gradient
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.white.withAlphaComponent(0.05).cgColor,
            UIColor.white.withAlphaComponent(0.02).cgColor
        ]
        gradientLayer.locations = [0, 1]
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 400, height: 110)
        gradientLayer.cornerRadius = 15
        container.layer.insertSublayer(gradientLayer, at: 0)
        
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = .systemFont(ofSize: 36)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = UIColor.systemGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let descLabel = UILabel()
        descLabel.text = description
        descLabel.font = .systemFont(ofSize: 14)
        descLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        descLabel.numberOfLines = 0
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(iconLabel)
        container.addSubview(titleLabel)
        container.addSubview(descLabel)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(greaterThanOrEqualToConstant: 110),
            
            iconLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            iconLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            
            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descLabel.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
    
    private func setupFloatingElements() {
        let symbols = ["$", "€", "¥", "£", "₿"]
        
        for i in 0..<5 {
            let label = UILabel()
            label.text = symbols[i]
            label.font = .systemFont(ofSize: 24, weight: .light)
            label.textColor = UIColor.white.withAlphaComponent(0.2)
            label.alpha = 0
            
            view.insertSubview(label, at: 1)
            floatingElements.append(label)
            
            let randomX = CGFloat.random(in: 20...(view.bounds.width - 40))
            let randomY = CGFloat.random(in: 100...(view.bounds.height - 100))
            label.frame = CGRect(x: randomX, y: randomY, width: 30, height: 30)
        }
    }
    
    private func animateWelcomeElements() {
        // Animate main elements
        UIView.animate(withDuration: 0.8, delay: 0.2, options: .curveEaseOut) {
            self.welcomeLabel.alpha = 1
            self.welcomeLabel.transform = CGAffineTransform(translationX: 0, y: -10)
        }
        
        UIView.animate(withDuration: 0.8, delay: 0.4, options: .curveEaseOut) {
            self.subtitleLabel.alpha = 1
            self.subtitleLabel.transform = CGAffineTransform(translationX: 0, y: -10)
        }
        
        // Animate candlestick chart
        UIView.animate(withDuration: 0.8, delay: 0.6, options: .curveEaseOut) {
            self.candlestickChartView.alpha = 1
        } completion: { _ in
            self.animateCandlesticks()
        }
        
        // Animate benefit cards
        UIView.animate(withDuration: 0.8, delay: 0.8, options: .curveEaseOut) {
            self.benefitsStackView.alpha = 1
            self.benefitsStackView.transform = CGAffineTransform(translationX: 0, y: -10)
        }
        
        // Animate instruction with pulse
        UIView.animate(withDuration: 0.8, delay: 1.2, options: .curveEaseOut) {
            self.instructionLabel.alpha = 1
        } completion: { _ in
            self.addPulseAnimation(to: self.instructionLabel)
        }
        
        // Animate floating elements
        for (index, element) in floatingElements.enumerated() {
            animateFloatingElement(element, delay: Double(index) * 0.2)
        }
    }
    
    private func animateCandlesticks() {
        for (index, candlestick) in candlesticks.enumerated() {
            let delay = Double(index) * 0.05
            
            CATransaction.begin()
            CATransaction.setAnimationDuration(0.3)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeOut))
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                candlestick.opacity = 1
                
                // Add continuous subtle animation to some candlesticks
                if index % 3 == 0 {
                    let animation = CABasicAnimation(keyPath: "opacity")
                    animation.fromValue = 0.7
                    animation.toValue = 1.0
                    animation.duration = 2.0
                    animation.autoreverses = true
                    animation.repeatCount = .infinity
                    animation.beginTime = CACurrentMediaTime() + Double.random(in: 0...1)
                    candlestick.add(animation, forKey: "glow")
                }
            }
            
            CATransaction.commit()
        }
    }
    
    private func addPulseAnimation(to view: UIView) {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.duration = 2.0
        pulse.fromValue = 1.0
        pulse.toValue = 1.05
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        view.layer.add(pulse, forKey: "pulse")
    }
    
    private func animateFloatingElement(_ element: UIView, delay: Double) {
        UIView.animate(withDuration: 1.0, delay: delay, options: [.curveEaseOut]) {
            element.alpha = 0.3
        } completion: { _ in
            self.addFloatingAnimation(to: element)
        }
    }
    
    private func addFloatingAnimation(to view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "position")
        let path = UIBezierPath()
        path.move(to: view.center)
        path.addCurve(to: CGPoint(x: view.center.x + 30, y: view.center.y - 30),
                      controlPoint1: CGPoint(x: view.center.x + 10, y: view.center.y),
                      controlPoint2: CGPoint(x: view.center.x + 20, y: view.center.y - 15))
        path.addCurve(to: view.center,
                      controlPoint1: CGPoint(x: view.center.x + 20, y: view.center.y - 45),
                      controlPoint2: CGPoint(x: view.center.x + 10, y: view.center.y - 30))
        
        animation.path = path.cgPath
        animation.duration = Double.random(in: 8...12)
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        view.layer.add(animation, forKey: "floating")
    }
    
    private func setupMenuButton() {
        menuButton = UIButton(type: .system)
        menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        menuButton.addTarget(self, action: #selector(didTapMenuButton), for: .touchUpInside)
        menuButton.tintColor = .white
        
        NSLayoutConstraint.activate([
            menuButton.widthAnchor.constraint(equalToConstant: 40),
            menuButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: menuButton)
    }
    
    // MARK: - Side Menu Setup
    
    private func setupSideMenu() {
        lessonMenuViewController = LessonMenuViewController()
        lessonMenuViewController?.delegate = self
        addChild(lessonMenuViewController!)
        lessonMenuViewController?.view.frame = CGRect(x: -menuWidth, y: 0, width: menuWidth, height: view.frame.height)
        view.addSubview(lessonMenuViewController!.view)
        lessonMenuViewController?.didMove(toParent: self)
        
        view.insertSubview(dimmingView, belowSubview: lessonMenuViewController!.view)
    }
    
    private func setupGestureRecognizers() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture(_:)))
        dimmingView.addGestureRecognizer(tapGesture)
        
        let swipeLeftGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture(_:)))
        swipeLeftGesture.direction = .left
        view.addGestureRecognizer(swipeLeftGesture)
        
        let swipeRightGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture(_:)))
        swipeRightGesture.direction = .right
        view.addGestureRecognizer(swipeRightGesture)
    }
    
    @objc private func didTapMenuButton() {
        toggleSideMenu()
    }
    
    @objc private func handleTapGesture(_ gesture: UITapGestureRecognizer) {
        if menuState == .open {
            toggleSideMenu()
        }
    }
    
    @objc private func handleSwipeGesture(_ gesture: UISwipeGestureRecognizer) {
        switch gesture.direction {
        case .left:
            if menuState == .open {
                toggleSideMenu()
            }
        case .right:
            if menuState == .closed {
                toggleSideMenu()
            }
        default:
            break
        }
    }
    
    private func toggleSideMenu() {
        let isMenuCurrentlyVisible = lessonMenuViewController?.view.frame.origin.x == 0
        let targetState: SideMenuState = isMenuCurrentlyVisible ? .closed : .open
        let xOffset: CGFloat = targetState == .open ? 0 : -menuWidth

        // Animate menu icon change
        UIView.transition(with: menuButton, duration: 0.3, options: .transitionCrossDissolve, animations: {
            if targetState == .open {
                self.menuButton.setImage(UIImage(systemName: "xmark"), for: .normal)
                self.menuButton.transform = CGAffineTransform(rotationAngle: .pi / 4)
            } else {
                self.menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
                self.menuButton.transform = .identity
            }
        })
        
        UIView.animate(withDuration: 0.3) {
            self.lessonMenuViewController?.view.frame.origin.x = xOffset
            self.dimmingView.alpha = targetState == .open ? 1 : 0
        }

        menuState = targetState
    }
    
    private func resetMenuButtonState() {
        menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        menuButton.transform = .identity
        menuState = .closed
    }
}

extension LessonsViewController: @preconcurrency LessonMenuDelegate {
    func didSelectLesson(_ lesson: Lesson) {
        let selectedLessonVC = SelectedLessonViewController()
        selectedLessonVC.lesson = lesson
        navigationController?.pushViewController(selectedLessonVC, animated: true)
        toggleSideMenu()
    }
}
