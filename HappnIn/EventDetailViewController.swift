import UIKit
import MapKit

class EventDetailViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var eventImageView: UIImageView!
    @IBOutlet weak var gradientView: UIView!
    @IBOutlet weak var infoCardView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var eventTitleLabel: UILabel!
    @IBOutlet weak var eventDateLabel: UILabel!
    @IBOutlet weak var eventLocationLabel: UILabel!
    @IBOutlet weak var eventCategoryLabel: UILabel!
    @IBOutlet weak var organizerImageView: UIImageView!
    @IBOutlet weak var organizerNameLabel: UILabel!
    @IBOutlet weak var organizerRoleLabel: UILabel!
    
    // Email label added dynamically
    private var organizerEmailLabel: UILabel?
    
    // Category label for About Event section
    private var categoryDetailLabel: UILabel?
    private var guestTopToDescriptionConstraint: NSLayoutConstraint?
    private var guestTopToCategoryConstraint: NSLayoutConstraint?
    
    @IBOutlet weak var aboutEventLabel: UILabel!
    @IBOutlet weak var eventDescriptionLabel: UILabel!
    @IBOutlet weak var guestNameLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var instructionsLabel: UILabel!
    @IBOutlet weak var foodIncludedLabel: UILabel!
    @IBOutlet weak var locationTitleLabel: UILabel!
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var recenterButton: UIButton!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var getTicketsButton: UIButton!
    
    // MARK: - Properties
    var eventData: SupaEvent?
    private var eventLocationCoordinate: CLLocationCoordinate2D?
    private var ticketAvailabilityTitleLabel: UILabel?
    private var ticketAvailabilityDetailLabel: UILabel?
    private var foodToLocationStoryboardConstraint: NSLayoutConstraint?
    private var locationTopFromTicketConstraint: NSLayoutConstraint?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Guard against nil outlets
        guard mapView != nil,
              backButton != nil,
              eventImageView != nil,
              gradientView != nil,
              infoCardView != nil else {
            print("EventDetailViewController: Required outlets not connected")
            return
        }
        
        setupUI()
        setupCardBorder()
        populateEventData()
        setupMap()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Re-fetch the event from Supabase every time this screen appears so the
        // Ticket Availability section always shows the live, up-to-date counts
        guard let eventId = eventData?.id else { return }
        Task {
            guard let refreshed = try? await SupabaseManager.shared.fetchEvent(byId: eventId) else { return }
            await MainActor.run {
                self.eventData = refreshed
                self.refreshTicketAvailability(from: refreshed)
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        setupGradient()
    }
    
    // MARK: - Setup Methods
    private func setupGradient() {
        // Remove existing gradient layers
        gradientView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = gradientView.bounds
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.systemGroupedBackground.withAlphaComponent(0.3).cgColor,
            UIColor.systemGroupedBackground.withAlphaComponent(0.7).cgColor,
            UIColor.systemGroupedBackground.cgColor
        ]
        gradientLayer.locations = [0.0, 0.3, 0.7, 1.0]
        gradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupCardBorder() {
        infoCardView.layer.borderWidth = 0.2
        infoCardView.layer.borderColor = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 0.3).cgColor
        infoCardView.layer.cornerRadius = 20
        infoCardView.clipsToBounds = true

        // Remove the storyboard's fixed height constraint so the card grows to fit its content
        for constraint in infoCardView.constraints {
            if constraint.firstAttribute == .height && constraint.secondItem == nil {
                constraint.isActive = false
                break
            }
        }
        // Pin the card's bottom to the map container's bottom + 30pt padding
        infoCardView.bottomAnchor.constraint(equalTo: mapView.bottomAnchor, constant: 30).isActive = true
    }
    
    private func setupUI() {
        // Setup back button
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        backButton.layer.cornerRadius = 25
        backButton.clipsToBounds = true
        
        // Setup event image
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        
        // Setup organizer image
        organizerImageView.contentMode = .scaleAspectFill
        organizerImageView.clipsToBounds = true
        organizerImageView.layer.cornerRadius = 30
        organizerImageView.layer.borderWidth = 2
        organizerImageView.layer.borderColor = UIColor.lightGray.cgColor
        
        // Setup labels
        eventTitleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        eventDateLabel.font = UIFont.systemFont(ofSize: 16)
        eventLocationLabel.font = UIFont.systemFont(ofSize: 16)
        eventCategoryLabel.font = UIFont.systemFont(ofSize: 16)
        eventCategoryLabel.textColor = .systemGray
        organizerNameLabel.font = UIFont.boldSystemFont(ofSize: 18)
        organizerRoleLabel.font = UIFont.systemFont(ofSize: 14)
        organizerRoleLabel.textColor = .gray
        
        // Setup email label below role label
        let emailLabel = UILabel()
        emailLabel.font = UIFont.systemFont(ofSize: 12)
        emailLabel.textColor = .systemBlue
        emailLabel.numberOfLines = 1
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        organizerRoleLabel.superview?.addSubview(emailLabel)
        
        NSLayoutConstraint.activate([
            emailLabel.topAnchor.constraint(equalTo: organizerRoleLabel.bottomAnchor, constant: 2),
            emailLabel.leadingAnchor.constraint(equalTo: organizerRoleLabel.leadingAnchor),
            emailLabel.trailingAnchor.constraint(lessThanOrEqualTo: organizerRoleLabel.trailingAnchor)
        ])
        organizerEmailLabel = emailLabel
        
        aboutEventLabel.font = UIFont.boldSystemFont(ofSize: 20)
        aboutEventLabel.text = "About Event"
        eventDescriptionLabel.font = UIFont.systemFont(ofSize: 16)
        eventDescriptionLabel.numberOfLines = 0
        
        guestNameLabel.font = UIFont.systemFont(ofSize: 16)
        guestNameLabel.numberOfLines = 0
        
        // Setup category label for About Event section  
        let categoryLabel = UILabel()
        categoryLabel.font = UIFont.systemFont(ofSize: 16)
        categoryLabel.textColor = .black
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        eventDescriptionLabel.superview?.addSubview(categoryLabel)
        categoryDetailLabel = categoryLabel
        
        // Find and deactivate the existing constraint between guestNameLabel and eventDescriptionLabel
        if let superview = guestNameLabel.superview {
            for constraint in superview.constraints {
                // Look for the constraint: guestNameLabel.top = eventDescriptionLabel.bottom + constant
                if let firstItem = constraint.firstItem as? UILabel,
                   let secondItem = constraint.secondItem as? UILabel,
                   firstItem == guestNameLabel,
                   secondItem == eventDescriptionLabel,
                   constraint.firstAttribute == .top,
                   constraint.secondAttribute == .bottom {
                    constraint.isActive = false
                    guestTopToDescriptionConstraint = constraint
                    break
                }
            }
        }
        
        // Create new constraints for category label
        NSLayoutConstraint.activate([
            categoryLabel.topAnchor.constraint(equalTo: eventDescriptionLabel.bottomAnchor, constant: 10),
            categoryLabel.leadingAnchor.constraint(equalTo: eventDescriptionLabel.leadingAnchor),
            categoryLabel.trailingAnchor.constraint(equalTo: eventDescriptionLabel.trailingAnchor)
        ])
        
        // Create new constraint to position guest below category
        let guestTopConstraint = guestNameLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 10)
        guestTopConstraint.isActive = true
        guestTopToCategoryConstraint = guestTopConstraint
        
        durationLabel.font = UIFont.systemFont(ofSize: 16)
        instructionsLabel.font = UIFont.systemFont(ofSize: 16)
        instructionsLabel.numberOfLines = 0
        foodIncludedLabel.font = UIFont.systemFont(ofSize: 16)
        locationTitleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        locationTitleLabel.text = "Location"
        priceLabel.font = UIFont.boldSystemFont(ofSize: 24)

        // --- Ticket Availability section (inserted between About Event and Location) ---
        // Find and store the storyboard constraint: locationTitleLabel.top = foodIncludedLabel.bottom + 20
        if let superview = foodIncludedLabel.superview {
            for constraint in superview.constraints {
                if let first = constraint.firstItem as? UILabel,
                   let second = constraint.secondItem as? UILabel,
                   first === locationTitleLabel,
                   second === foodIncludedLabel,
                   constraint.firstAttribute == .top,
                   constraint.secondAttribute == .bottom {
                    foodToLocationStoryboardConstraint = constraint
                    break
                }
            }
        }

        let ticketTitle = UILabel()
        ticketTitle.font = UIFont.boldSystemFont(ofSize: 20)
        ticketTitle.text = "Ticket Availability"
        ticketTitle.textColor = .black
        ticketTitle.isHidden = true
        ticketTitle.translatesAutoresizingMaskIntoConstraints = false

        let ticketDetail = UILabel()
        ticketDetail.font = UIFont.systemFont(ofSize: 16)
        ticketDetail.textColor = .black
        ticketDetail.numberOfLines = 0
        ticketDetail.isHidden = true
        ticketDetail.translatesAutoresizingMaskIntoConstraints = false

        if let superview = foodIncludedLabel.superview {
            superview.addSubview(ticketTitle)
            superview.addSubview(ticketDetail)

            let locationTopConstraint = locationTitleLabel.topAnchor.constraint(equalTo: ticketDetail.bottomAnchor, constant: 20)
            locationTopFromTicketConstraint = locationTopConstraint
            // Not activated yet — only activated when ticket section is visible

            NSLayoutConstraint.activate([
                ticketTitle.topAnchor.constraint(equalTo: foodIncludedLabel.bottomAnchor, constant: 20),
                ticketTitle.leadingAnchor.constraint(equalTo: foodIncludedLabel.leadingAnchor),
                ticketTitle.trailingAnchor.constraint(equalTo: foodIncludedLabel.trailingAnchor),
                ticketDetail.topAnchor.constraint(equalTo: ticketTitle.bottomAnchor, constant: 8),
                ticketDetail.leadingAnchor.constraint(equalTo: foodIncludedLabel.leadingAnchor),
                ticketDetail.trailingAnchor.constraint(equalTo: foodIncludedLabel.trailingAnchor),
            ])
        }
        ticketAvailabilityTitleLabel = ticketTitle
        ticketAvailabilityDetailLabel = ticketDetail

        // Setup map
        mapView.delegate = self
        mapView.layer.cornerRadius = 12
        mapView.clipsToBounds = true
        mapView.isUserInteractionEnabled = true
        
        // Tap on map → open navigation
        let mapTap = UITapGestureRecognizer(target: self, action: #selector(mapTapped))
        mapTap.delegate = self
        mapView.addGestureRecognizer(mapTap)
        
        // Setup recenter button
        recenterButton.backgroundColor = .white
        recenterButton.setImage(UIImage(systemName: "location.fill"), for: .normal)
        recenterButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        recenterButton.layer.cornerRadius = 20
        recenterButton.layer.shadowColor = UIColor.black.cgColor
        recenterButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        recenterButton.layer.shadowOpacity = 0.2
        recenterButton.layer.shadowRadius = 4
        
        // Setup get tickets button
        getTicketsButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        getTicketsButton.setTitleColor(.white, for: .normal)
        getTicketsButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        getTicketsButton.layer.cornerRadius = 25
        getTicketsButton.setTitle("Get Tickets", for: .normal)
    }

    // Updates only the Ticket Availability section with fresh data — called on every viewWillAppear
    private func refreshTicketAvailability(from event: SupaEvent) {
        var ticketLines: [String] = []
        if let avail = event.availableTickets {
            ticketLines.append(avail > 0 ? "Regular:  \(avail) ticket\(avail == 1 ? "" : "s") available" : "Regular:  Sold Out")
        }
        if event.hasVip == true, let vipAvail = event.vipAvailableTickets {
            ticketLines.append(vipAvail > 0 ? "VIP:  \(vipAvail) ticket\(vipAvail == 1 ? "" : "s") available" : "VIP:  Sold Out")
        }
        if ticketLines.isEmpty {
            ticketAvailabilityTitleLabel?.isHidden = true
            ticketAvailabilityDetailLabel?.isHidden = true
            foodToLocationStoryboardConstraint?.isActive = true
            locationTopFromTicketConstraint?.isActive = false
        } else {
            ticketAvailabilityDetailLabel?.text = ticketLines.joined(separator: "\n")
            ticketAvailabilityTitleLabel?.isHidden = false
            ticketAvailabilityDetailLabel?.isHidden = false
            foodToLocationStoryboardConstraint?.isActive = false
            locationTopFromTicketConstraint?.isActive = true
        }
        // Also pass fresh data to the booking screen guard
        priceLabel.text = "₹ \(event.price)"
    }

    private func populateEventData() {
        guard let event = eventData else { return }
        
        // Set event title
        eventTitleLabel.text = event.title
        
        // Set event date
        if let date = event.date {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy • HH:mm"
            eventDateLabel.text = formatter.string(from: date)
        } else {
            eventDateLabel.text = "TBD"
        }
        
        // Set event location
        if let location = event.location, !location.isEmpty {
            eventLocationLabel.text = location.capitalized
        } else {
            eventLocationLabel.text = "TBD"
        }
        
        // Hide category label (category shown in About Event section only)
        eventCategoryLabel.isHidden = true
        
        // Set event image
        if let imageURLString = event.imageURL, let url = URL(string: imageURLString) {
            Task {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    await MainActor.run { self.eventImageView.image = image }
                }
            }
        } else {
            eventImageView.image = UIImage(named: "party")
        }
        
        // Fetch and set organizer info from Supabase
        if let organiserId = event.organiserId {
            Task {
                do {
                    let profile = try await SupabaseManager.shared.fetchProfile(userId: organiserId)
                    await MainActor.run {
                        self.organizerNameLabel.text = profile.fullName ?? "Organiser"
                        self.organizerRoleLabel.text = "Organizer"
                        self.organizerEmailLabel?.text = profile.email ?? ""
                        
                        // Load avatar if available
                        if let avatarURL = profile.avatarURL, let url = URL(string: avatarURL) {
                            Task {
                                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                                    await MainActor.run {
                                        self.organizerImageView.image = image
                                    }
                                }
                            }
                        } else {
                            self.organizerImageView.image = UIImage(systemName: "person.circle.fill")
                            self.organizerImageView.tintColor = .gray
                        }
                    }
                } catch {
                    print("Error fetching organizer profile: \(error.localizedDescription)")
                    await MainActor.run {
                        self.organizerNameLabel.text = "Organiser"
                        self.organizerRoleLabel.text = "Organizer"
                        self.organizerEmailLabel?.text = ""
                        self.organizerImageView.image = UIImage(systemName: "person.circle.fill")
                        self.organizerImageView.tintColor = .gray
                    }
                }
            }
        } else {
            organizerNameLabel.text = "Organiser"
            organizerRoleLabel.text = "Organizer"
            organizerEmailLabel?.text = ""
            organizerImageView.image = UIImage(systemName: "person.circle.fill")
            organizerImageView.tintColor = .gray
        }
        
        // Set event description
        eventDescriptionLabel.text = event.description ?? "Join us for an unforgettable evening."
        
        // Set category in About Event section
        if let category = event.category, !category.isEmpty {
            categoryDetailLabel?.text = "Category: \(category)"
            categoryDetailLabel?.isHidden = false
            // When category is shown, guest should be below it
            guestTopToDescriptionConstraint?.isActive = false
            guestTopToCategoryConstraint?.isActive = true
        } else {
            categoryDetailLabel?.isHidden = true
            // When category is hidden, guest should be below description
            guestTopToCategoryConstraint?.isActive = false
            guestTopToDescriptionConstraint?.isActive = true
        }
        
        // Set guest name
        if let guestName = event.guestName, !guestName.isEmpty {
            guestNameLabel.text = "Guest: \(guestName)"
            guestNameLabel.isHidden = false
        } else {
            guestNameLabel.isHidden = true
        }
        
        // Set duration if available
        if let duration = event.duration, !duration.isEmpty {
            durationLabel.text = "Duration: \(duration)"
            durationLabel.isHidden = false
        } else {
            durationLabel.isHidden = true
        }
        
        // Set instructions if available
        if let instructions = event.instructions, !instructions.isEmpty {
            instructionsLabel.text = "Instructions: \(instructions)"
            instructionsLabel.isHidden = false
        } else {
            instructionsLabel.isHidden = true
        }
        
        // Set food included info
        if let foodIncluded = event.foodIncluded {
            foodIncludedLabel.text = foodIncluded ? "Food: Included ✓" : "Food: Not Included"
            foodIncludedLabel.isHidden = false
        } else {
            foodIncludedLabel.isHidden = true
        }
        // Set price
        priceLabel.text = "₹ \(event.price)"

        // Populate Ticket Availability section
        var ticketLines: [String] = []
        if let avail = event.availableTickets {
            ticketLines.append(avail > 0 ? "Regular:  \(avail) ticket\(avail == 1 ? "" : "s") available" : "Regular:  Sold Out")
        }
        if event.hasVip == true, let vipAvail = event.vipAvailableTickets {
            ticketLines.append(vipAvail > 0 ? "VIP:  \(vipAvail) ticket\(vipAvail == 1 ? "" : "s") available" : "VIP:  Sold Out")
        }
        if ticketLines.isEmpty {
            ticketAvailabilityTitleLabel?.isHidden = true
            ticketAvailabilityDetailLabel?.isHidden = true
            locationTopFromTicketConstraint?.isActive = false
            foodToLocationStoryboardConstraint?.isActive = true
        } else {
            ticketAvailabilityDetailLabel?.text = ticketLines.joined(separator: "\n")
            ticketAvailabilityTitleLabel?.isHidden = false
            ticketAvailabilityDetailLabel?.isHidden = false
            foodToLocationStoryboardConstraint?.isActive = false
            locationTopFromTicketConstraint?.isActive = true
        }
    }
    
    private func setupMap() {
        guard let event = eventData else { return }
        
        let locationName = event.location ?? "TBD"
        
        // For demo purposes, set a default location (Chandigarh/Mohali)
        // In production, you would geocode the location string
        let coordinate = CLLocationCoordinate2D(latitude: 30.7046, longitude: 76.7179)
        
        // Store the coordinate for recenter functionality
        eventLocationCoordinate = coordinate
        
        // Add annotation
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = locationName
        mapView.addAnnotation(annotation)
        
        // Set region
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 2000, longitudinalMeters: 2000)
        mapView.setRegion(region, animated: false)
        
        // Optionally, geocode the actual location if available
        geocodeLocation(locationName)
    }
    
    private func geocodeLocation(_ locationString: String) {
        let geocoder = CLGeocoder()
        geocoder.geocodeAddressString(locationString) { [weak self] placemarks, error in
            guard let self = self,
                  let placemark = placemarks?.first,
                  let location = placemark.location else {
                return
            }
            
            // Update map with actual location
            let coordinate = location.coordinate
            
            // Store the updated coordinate for recenter functionality
            self.eventLocationCoordinate = coordinate
            
            // Remove old annotations
            self.mapView.removeAnnotations(self.mapView.annotations)
            
            // Add new annotation
            let annotation = MKPointAnnotation()
            annotation.coordinate = coordinate
            annotation.title = locationString
            self.mapView.addAnnotation(annotation)
            
            // Update region
            let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 2000, longitudinalMeters: 2000)
            self.mapView.setRegion(region, animated: true)
        }
    }
    
    private func formatEventDate(_ dateString: String) -> String {
        // Handle ISO date format
        if dateString.contains("T") {
            let formatter = ISO8601DateFormatter()
            if let date = formatter.date(from: dateString) {
                let displayFormatter = DateFormatter()
                displayFormatter.dateFormat = "dd MMMM, yyyy"
                let formattedDate = displayFormatter.string(from: date)
                
                // Add ordinal suffix
                let day = Calendar.current.component(.day, from: date)
                let suffix = getOrdinalSuffix(for: day)
                return formattedDate.replacingOccurrences(of: "\(day)", with: "\(day)\(suffix)")
            }
        }
        
        // Already in display format or custom format
        return dateString
    }
    
    private func getOrdinalSuffix(for day: Int) -> String {
        switch day {
        case 1, 21, 31:
            return "st"
        case 2, 22:
            return "nd"
        case 3, 23:
            return "rd"
        default:
            return "th"
        }
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func recenterButtonTapped(_ sender: UIButton) {
        guard let coordinate = eventLocationCoordinate else { return }
        
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 2000, longitudinalMeters: 2000)
        mapView.setRegion(region, animated: true)
        
        // Animate button to provide feedback
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }
    }

    // MARK: - Map Navigation
    @objc private func mapTapped() {
        openNavigationOptions()
    }

    private func openNavigationOptions() {
        guard let coordinate = eventLocationCoordinate,
              let event = eventData else { return }

        let locationName = event.location ?? "Event Venue"

        let sheet = UIAlertController(
            title: "Get Directions",
            message: "Navigate to \(locationName)",
            preferredStyle: .actionSheet
        )

        // ── Apple Maps ───────────────────────────────────────────────────────
        sheet.addAction(UIAlertAction(title: "Apple Maps", style: .default) { _ in
            let placemark = MKPlacemark(coordinate: coordinate)
            let mapItem   = MKMapItem(placemark: placemark)
            mapItem.name  = locationName
            mapItem.openInMaps(launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault
            ])
        })

        // ── Google Maps (only if installed) ──────────────────────────────────
        let googleMapsURL = URL(string: "comgooglemaps://")!
        if UIApplication.shared.canOpenURL(googleMapsURL) {
            sheet.addAction(UIAlertAction(title: "Google Maps", style: .default) { _ in
                let navURL = URL(string: "comgooglemaps://?daddr=\(coordinate.latitude),\(coordinate.longitude)&directionsmode=driving")!
                UIApplication.shared.open(navURL)
            })
        }

        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        // iPad safe presentation
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = mapView
            popover.sourceRect = CGRect(x: mapView.bounds.midX, y: mapView.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }

        present(sheet, animated: true)
    }

    @IBAction func getTicketsButtonTapped(_ sender: UIButton) {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            showGuestAlert()
            return
        }
        // Segue is handled by storyboard connection
        // Don't call performSegue here to avoid double navigation
    }
    
    private func showGuestAlert() {
        let alert = UIAlertController(title: "Sign In Required", message: "Please sign in to access this feature.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign In", style: .default, handler: { _ in
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate,
               let window = sceneDelegate.window {
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                if let roleVC = storyboard.instantiateInitialViewController() {
                    UserDefaults.standard.removeObject(forKey: "isGuest")
                    UserDefaults.standard.removeObject(forKey: "userEmail")
                    UserDefaults.standard.removeObject(forKey: "userRole")
                    UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
                        window.rootViewController = roleVC
                    }
                }
            }
        }))
        present(alert, animated: true)
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showTicketBooking" {
            if let ticketBookingVC = segue.destination as? TicketBookingViewController {
                ticketBookingVC.eventData = eventData
            }
        }
    }
    
    private func showToast(message: String) {
        let toast = UILabel()
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        toast.textColor = .white
        toast.textAlignment = .center
        toast.font = UIFont.systemFont(ofSize: 14)
        toast.text = message
        toast.layer.cornerRadius = 20
        toast.clipsToBounds = true
        toast.numberOfLines = 0
        
        let toastWidth: CGFloat = 200
        let toastHeight: CGFloat = 40
        toast.frame = CGRect(x: (view.bounds.width - toastWidth) / 2,
                            y: view.bounds.height - 150,
                            width: toastWidth,
                            height: toastHeight)
        toast.alpha = 0
        
        view.addSubview(toast)
        
        UIView.animate(withDuration: 0.3, animations: {
            toast.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, options: [], animations: {
                toast.alpha = 0
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }
    
    // MARK: - Helper Methods
    private func loadImageFromDocuments(fileName: String) -> UIImage? {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        
        if let imageData = try? Data(contentsOf: fileURL) {
            return UIImage(data: imageData)
        }
        
        // Fallback to asset if file doesn't exist
        return UIImage(named: fileName) ?? UIImage(named: "party")
    }
}

// MARK: - MKMapViewDelegate
extension EventDetailViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        let identifier = "EventLocation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView

        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
            annotationView?.markerTintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

            // ── "Get Directions" chevron button inside the pin callout ────────
            let directionsButton = UIButton(type: .detailDisclosure)
            directionsButton.setImage(UIImage(systemName: "arrow.triangle.turn.up.right.circle.fill"), for: .normal)
            directionsButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
            annotationView?.rightCalloutAccessoryView = directionsButton
        } else {
            annotationView?.annotation = annotation
        }

        return annotationView
    }

    // Called when user taps the chevron inside the pin callout
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView,
                 calloutAccessoryControlTapped control: UIControl) {
        openNavigationOptions()
    }
}

// MARK: - UIGestureRecognizerDelegate
extension EventDetailViewController: UIGestureRecognizerDelegate {
    // Allow the tap gesture to fire alongside the map's own gesture recognisers
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        return true
    }
}
