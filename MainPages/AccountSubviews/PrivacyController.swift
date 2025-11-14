import UIKit
import CoreLocation

class PrivacyViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, CLLocationManagerDelegate {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let locationManager = CLLocationManager()
    
    /// Indicates whether location services are enabled.
    /// Updates the status of location services based on the user's authorization.
    private var isLocationEnabled: Bool {
        get {
            return locationManager.authorizationStatus == .authorizedWhenInUse || locationManager.authorizationStatus == .authorizedAlways
        }
        set {
            toggleLocationServices(enabled: newValue)
        }
    }
    
    /// Indicates whether analytics data collection is enabled.
    private var isAnalyticsEnabled = true
    
    /// Indicates whether the user has opted to receive marketing emails.
    private var receiveMarketingEmails = true
    
    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface and configures the location manager.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        locationManager.delegate = self
    }
    
    /// Configures the user interface elements of the view controller.
    /// Sets up the table view and other visual components.
    private func setupUI() {
        title = NSLocalizedString("privacy_settings", comment: "")
        view.backgroundColor = .systemBackground
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(UISwitchTableViewCell.self, forCellReuseIdentifier: "switchCell")
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    /// Returns the number of sections in the table view.
    /// - Parameter tableView: The table view requesting this information.
    /// - Returns: The number of sections in the table view.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 4
    }
    
    /// Returns the number of rows in a given section of the table view.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The section for which to return the number of rows.
    /// - Returns: The number of rows in the specified section.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    /// Returns the title for the header of the specified section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The section for which the header title is required.
    /// - Returns: The title of the header for the specified section.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return NSLocalizedString("location_services", comment: "")
        case 1: return NSLocalizedString("data_collection", comment: "")
        case 2: return NSLocalizedString("marketing_preferences", comment: "")
        default: return nil
        }
    }
    
    /// Returns the title for the footer of the specified section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The section for which the footer title is required.
    /// - Returns: The title of the footer for the specified section.
    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        switch section {
        case 0: return NSLocalizedString("allow_loc", comment: "")
        case 1: return NSLocalizedString("allow_data", comment: "")
        case 2: return NSLocalizedString("opt_in", comment: "")
        default: return nil
        }
    }
    
    /// Returns the cell to insert in a particular location of the table view.
    /// Configures cells based on the section, including switch cells for toggling privacy settings.
    /// - Parameters:
    ///   - tableView: The table view requesting this cell.
    ///   - indexPath: The index path specifying the location of the cell.
    /// - Returns: A configured UITableViewCell instance.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = tableView.dequeueReusableCell(withIdentifier: "switchCell", for: indexPath) as! UISwitchTableViewCell
            cell.configure(with: NSLocalizedString("enable_loc", comment: ""), isOn: isLocationEnabled) { [weak self] isOn in
                self?.isLocationEnabled = isOn
            }
            return cell
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: "switchCell", for: indexPath) as! UISwitchTableViewCell
            cell.configure(with: NSLocalizedString("enable_analytics", comment: ""), isOn: isAnalyticsEnabled) { [weak self] isOn in
                self?.isAnalyticsEnabled = isOn
                
            }
            return cell
        case 2:
            let cell = tableView.dequeueReusableCell(withIdentifier: "switchCell", for: indexPath) as! UISwitchTableViewCell
            cell.configure(with: NSLocalizedString("receive_email", comment: ""), isOn: receiveMarketingEmails) { [weak self] isOn in
                self?.receiveMarketingEmails = isOn
                
            }
            return cell
        case 3:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = NSLocalizedString("reset_privacy", comment: "")
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .systemRed
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    /// Handles the selection of a table view cell.
    /// Displays an alert when the "Reset Privacy Settings" cell is selected.
    /// - Parameters:
    ///   - tableView: The table view containing the selected cell.
    ///   - indexPath: The index path of the selected cell.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 3 {
            
            let alertController = UIAlertController(
                title: NSLocalizedString("reset_privacy", comment: ""),
                message: NSLocalizedString("reset_privacy_confirmation", comment: ""),
                preferredStyle: .alert
            )
            alertController.addAction(UIAlertAction(title: NSLocalizedString("cancel", comment: ""), style: .cancel, handler: nil))
            alertController.addAction(UIAlertAction(title: NSLocalizedString("reset", comment: ""), style: .destructive) { _ in
                
            })
            present(alertController, animated: true)
        }
    }
    
    /// Toggles the location services based on user interaction.
    /// Requests location authorization if enabled, or displays an alert if disabled.
    /// - Parameter enabled: A Boolean value indicating whether location services should be enabled.
    private func toggleLocationServices(enabled: Bool) {
        if enabled {
            locationManager.requestWhenInUseAuthorization()
        } else {
            let alert = UIAlertController(
                title: NSLocalizedString("disable_location", comment: ""),
                message: NSLocalizedString("disable_location_message", comment: ""),
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: NSLocalizedString("ok", comment: ""), style: .default, handler: nil))
            present(alert, animated: true)
        }
    }
    
    // MARK: - CLLocationManagerDelegate
    
    /// Called when the authorization status for the application changes.
    /// Updates the UI based on the new authorization status.
    /// - Parameters:
    ///   - manager: The location manager object reporting the event.
    ///   - status: The new authorization status for the application.
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            print("User has not yet made a choice regarding location services.")
        case .restricted, .denied:
            print("User denied or restricted location services.")
        case .authorizedWhenInUse, .authorizedAlways:
            print("User granted location services access.")
        @unknown default:
            break
        }
        tableView.reloadData()
    }
}
