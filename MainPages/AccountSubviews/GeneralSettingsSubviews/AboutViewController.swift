import UIKit

/// A view controller that displays information about the Ursa Academy application,
/// including features, benefits, and a brief introduction.
class AboutViewController: UIViewController {

    /// A scrollable view that allows users to scroll through the content if it exceeds the screen size.
    private let scrollView = UIScrollView()
    
    /// A container view that holds all the content displayed within the scroll view.
    private let contentView = UIView()

    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface and initializes the content layout.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    /// Configures the user interface of the `AboutViewController`.
    /// Sets up the scroll view, content view, and their constraints,
    /// then populates the content view with relevant information.
    private func setupUI() {
        // Set the background color of the view
        view.backgroundColor = .systemBackground
        
        // Set the title of the view controller
        title = NSLocalizedString("about_ursa", comment: "Title for the About screen")

        // Disable autoresizing mask translation for scrollView and contentView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        // Add the scroll view to the main view
        view.addSubview(scrollView)
        
        // Add the content view to the scroll view
        scrollView.addSubview(contentView)

        // Define and activate constraints for scrollView and contentView
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Call the method to populate the content view
        setupContent()
    }

    /// Populates the content view with various sections that describe the application's features.
    /// This includes adding the Ursa Academy logo, a welcome message, and detailed descriptions
    /// of the app's key features using stack views for easy layout management.
    private func setupContent() {
        // Create a vertical stack view to organize the content
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false

        // Add the stack view to the content view
        contentView.addSubview(stackView)

        // Define and activate constraints for the stack view
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])

        // Add the Ursa Academy logo to the stack view
        let logoImageView = UIImageView(image: UIImage(named: "UrsaLogo"))
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.heightAnchor.constraint(equalToConstant: 150).isActive = true
        stackView.addArrangedSubview(logoImageView)

        // Add the title label for Ursa Academy
        let titleLabel = UILabel()
        titleLabel.text = "Ursa Academy"
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(titleLabel)

        // Add a welcome label with a localized message
        let welcomeLabel = UILabel()
        welcomeLabel.text = NSLocalizedString("about_welcome", comment: "Welcome message for the About screen")
        welcomeLabel.font = .systemFont(ofSize: 18, weight: .bold)
        welcomeLabel.textAlignment = .center
        welcomeLabel.numberOfLines = 0
        stackView.addArrangedSubview(welcomeLabel)

        // Add sections describing various features of the application
        addFeatureSection(to: stackView,
                          title: NSLocalizedString("course_content", comment: "Title for the Course Content feature"),
                          description: NSLocalizedString("course_content_text", comment: "Description for the Course Content feature"),
                          imageName: "books")

        addFeatureSection(to: stackView,
                          title: NSLocalizedString("user_friendly", comment: "Title for the User-Friendly feature"),
                          description: NSLocalizedString("user_friendly_text", comment: "Description for the User-Friendly feature"),
                          imageName: "userFriendly")

        addFeatureSection(to: stackView,
                          title: NSLocalizedString("deep_knowledge", comment: "Title for the Deep Knowledge feature"),
                          description: NSLocalizedString("deep_knowledge_text", comment: "Description for the Deep Knowledge feature"),
                          imageName: "deepKnowledge")

        addFeatureSection(to: stackView,
                          title: NSLocalizedString("certification_completion", comment: "Title for the Certification feature"),
                          description: NSLocalizedString("certification_text", comment: "Description for the Certification feature"),
                          imageName: "certificate")

        addFeatureSection(to: stackView,
                          title: NSLocalizedString("exam", comment: "Title for the Exam feature"),
                          description: NSLocalizedString("exam_text", comment: "Description for the Exam feature"),
                          imageName: "exams")

        addFeatureSection(to: stackView,
                          title: NSLocalizedString("accessable", comment: "Title for the Accessibility feature"),
                          description: NSLocalizedString("accessable_text", comment: "Description for the Accessibility feature"),
                          imageName: "mobileFriendly")

        // Add a summary label at the end of the content
        let summaryLabel = UILabel()
        summaryLabel.text = NSLocalizedString("in_summary", comment: "Summary statement for the About screen")
        summaryLabel.font = .systemFont(ofSize: 18, weight: .bold)
        summaryLabel.textAlignment = .center
        summaryLabel.numberOfLines = 0
        stackView.addArrangedSubview(summaryLabel)
    }

    /// Adds a feature section to the provided stack view.
    /// Each section includes a title, a description, and an image representing the feature.
    /// - Parameters:
    ///   - stackView: The `UIStackView` to which the feature section should be added.
    ///   - title: A `String` representing the title of the feature.
    ///   - description: A `String` representing the description of the feature.
    ///   - imageName: The name of the image asset to display for this feature.
    private func addFeatureSection(to stackView: UIStackView, title: String, description: String, imageName: String) {
        // Create and configure the title label
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        // Create and configure the description label
        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0

        // Create and configure the image view for the feature
        let imageView = UIImageView(image: UIImage(named: imageName))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.heightAnchor.constraint(equalToConstant: 250).isActive = true

        // Add the configured elements to the stack view
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(descriptionLabel)
        stackView.addArrangedSubview(imageView)
    }
}
