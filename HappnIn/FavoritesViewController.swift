import UIKit
import Supabase
import Auth

class FavoritesViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var collectionView: UICollectionView!
    
    // MARK: - Properties
    private var favoriteEvents: [SupaEvent] = []
    private var organizerNames: [UUID: String] = [:] // Maps event ID to organizer name
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        print("💜 FavoritesViewController viewWillAppear - Reloading favorites")
        loadFavoriteEvents()
    }
    
    // MARK: - Setup Methods
    private func setupCollectionView() {
        // Register custom cell class programmatically
        collectionView.register(EventCollectionViewCell.self, forCellWithReuseIdentifier: "EventCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.isUserInteractionEnabled = true
        collectionView.allowsSelection = true
        collectionView.showsVerticalScrollIndicator = true
        collectionView.backgroundColor = .white
        
        // Enable elastic bounce scrolling
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
        
        // Set layout - match User Home screen
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 20
        layout.minimumInteritemSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        
        // Match User Home cell size (362x350)
        let width: CGFloat = 362
        let height: CGFloat = 350
        layout.itemSize = CGSize(width: width, height: height)
        
        collectionView.collectionViewLayout = layout
    }
    
    private func loadFavoriteEvents() {
        print("📥 Loading favorites from Supabase...")
        showLoading()
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                let favorites = try await SupabaseManager.shared.fetchFavorites()
                await MainActor.run {
                    let now = Date()
                    // Filter out expired events - only show upcoming favorites
                    self.favoriteEvents = favorites.compactMap { $0.event }.filter { event in
                        guard let eventDate = event.date else { return false }
                        return eventDate > now // Only show events that haven't happened yet
                    }
                    self.collectionView.reloadData()
                    if self.favoriteEvents.isEmpty {
                        self.showEmptyState()
                    } else {
                        self.hideEmptyState()
                    }
                }
                // Fetch organizer names for all favorite events
                await fetchOrganizerNames(for: self.favoriteEvents)
            } catch {
                await MainActor.run {
                    print("Error loading favorites: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func fetchOrganizerNames(for events: [SupaEvent]) async {
        for event in events {
            guard let eventId = event.id, let organiserId = event.organiserId else { continue }
            
            do {
                let profile = try await SupabaseManager.shared.fetchProfile(userId: organiserId)
                await MainActor.run {
                    self.organizerNames[eventId] = profile.fullName ?? "Organiser"
                    // Reload the specific cell if visible
                    if let index = self.favoriteEvents.firstIndex(where: { $0.id == eventId }) {
                        let indexPath = IndexPath(item: index, section: 0)
                        self.collectionView.reloadItems(at: [indexPath])
                    }
                }
            } catch {
                print("Failed to fetch organizer for event \(eventId): \(error.localizedDescription)")
            }
        }
    }
    
    private func showEmptyState() {
        if view.viewWithTag(999) != nil { return }
        
        // Create scroll view for elastic scrolling
        let scrollView = UIScrollView()
        scrollView.tag = 999
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true // Enable elastic scrolling
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        // Content view inside scroll view
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(containerView)
        
        // Heart icon
        let heartIcon = UIImageView()
        heartIcon.image = UIImage(systemName: "heart.slash")
        heartIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        heartIcon.contentMode = .scaleAspectFit
        heartIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(heartIcon)
        
        // Title label
        let titleLabel = UILabel()
        titleLabel.text = "No Favorites Yet !"
        titleLabel.textAlignment = .center
        titleLabel.textColor = .black
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        // Subtitle label
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Events you save will appear here."
        subtitleLabel.textAlignment = .center
        subtitleLabel.textColor = .gray
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subtitleLabel)
        
        // Explore Events button
        let exploreButton = UIButton(type: .system)
        exploreButton.setTitle("Explore Events", for: .normal)
        exploreButton.setTitleColor(.white, for: .normal)
        exploreButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        exploreButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        exploreButton.layer.cornerRadius = 25
        exploreButton.translatesAutoresizingMaskIntoConstraints = false
        exploreButton.addTarget(self, action: #selector(exploreEventsButtonTapped), for: .touchUpInside)
        containerView.addSubview(exploreButton)
        
        NSLayoutConstraint.activate([
            // ScrollView constraints - fill the collection view area
            scrollView.topAnchor.constraint(equalTo: collectionView.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Container view constraints - same size as scroll view for centering
            containerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            containerView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            containerView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),
            containerView.centerYAnchor.constraint(equalTo: scrollView.centerYAnchor),
            
            // Content layout - center the title label (middle element), others positioned relative to it
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -40),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            
            heartIcon.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -30),
            heartIcon.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            heartIcon.widthAnchor.constraint(equalToConstant: 100),
            heartIcon.heightAnchor.constraint(equalToConstant: 100),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            subtitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            
            exploreButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 30),
            exploreButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            exploreButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            exploreButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func hideEmptyState() {
        view.viewWithTag(999)?.removeFromSuperview()
    }
    
    @objc private func exploreEventsButtonTapped() {
        // Navigate to User Home screen
        if let userHomeVC = storyboard?.instantiateViewController(withIdentifier: "UserHome-01-ID") {
            navigationController?.pushViewController(userHomeVC, animated: true)
        }
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension FavoritesViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return favoriteEvents.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // Use the same cell identifier as User Home screen
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EventCell", for: indexPath)
        
        // Ensure cell doesn't block touches
        cell.isUserInteractionEnabled = true
        cell.contentView.isUserInteractionEnabled = true
        
        let event = favoriteEvents[indexPath.item]
        
        // Configure cell using same method as User Home
        configureEventCell(cell, with: event, at: indexPath)
        
        return cell
    }
    
    private func configureEventCell(_ cell: UICollectionViewCell, with event: SupaEvent, at indexPath: IndexPath) {
        // Extract event data
        let eventName = event.title
        let organiserName = event.id != nil ? organizerNames[event.id!] ?? "Organiser" : "Organiser"
        let eventDate = event.date
        let eventLocation = event.location ?? ""
        let imageURL = event.imageURL
        
        // Format date for display
        let displayDate = eventDate != nil ? formatDate(eventDate!) : ""
        
        // Configure cell with event data
        if let cardView = cell.contentView.subviews.first {
            // CardView should allow button interaction but not intercept cell taps
            cardView.isUserInteractionEnabled = true
            
            // Find and configure event image
            if let imageView = findView(in: cardView, withAccessibilityIdentifier: "eventImage") as? UIImageView {
                if let urlString = imageURL, let url = URL(string: urlString) {
                    Task {
                        if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                            await MainActor.run { imageView.image = image }
                        }
                    }
                } else {
                    imageView.image = UIImage(named: "party")
                }
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                imageView.isUserInteractionEnabled = false  // Don't block touches
            }
            
            // Find and configure event title
            if let titleLabel = findView(in: cardView, withAccessibilityIdentifier: "eventTitle") as? UILabel {
                titleLabel.text = eventName
                titleLabel.isUserInteractionEnabled = false  // Don't block touches
            }
            
            // Find and configure organiser label
            if let organiserLabel = findView(in: cardView, withAccessibilityIdentifier: "eventOrganiser") as? UILabel {
                organiserLabel.text = "By \(organiserName)"
                organiserLabel.isUserInteractionEnabled = false  // Don't block touches
            }
            
            // Find and configure date label
            if let dateLabel = findView(in: cardView, withAccessibilityIdentifier: "dateLabel") as? UILabel {
                dateLabel.text = displayDate
                dateLabel.isUserInteractionEnabled = false  // Don't block touches
            }
            
            // Find and configure location label
            if let locationLabel = findView(in: cardView, withAccessibilityIdentifier: "locationLabel") as? UILabel {
                locationLabel.text = eventLocation.capitalized
                locationLabel.isUserInteractionEnabled = false  // Don't block touches
            }
            
            // Find and configure heart/favorite button
            if let heartButton = findView(in: cardView, withAccessibilityIdentifier: "heartButton") as? UIButton {
                // Match User Home screen styling EXACTLY
                // Reset transform to maintain proper heart shape
                heartButton.transform = .identity
                
                // Update heart button appearance
                let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .semibold)
                heartButton.setImage(UIImage(systemName: "heart.fill", withConfiguration: config), for: .normal)
                heartButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                
                // Remove previous target actions
                heartButton.removeTarget(nil, action: nil, for: .allEvents)
                
                // Add tap action
                heartButton.tag = indexPath.item
                heartButton.addTarget(self, action: #selector(heartButtonOnCardTapped(_:)), for: .touchUpInside)
            }
        }

        // Apply sold-out overlay — must be called AFTER all other cell setup,
        // exactly like UserHomeViewController does it.
        (cell as? EventCollectionViewCell)?.configure(soldOut: isSoldOut(event))
    }

    /// Returns true when every available ticket type for an event is sold out.
    /// Mirrors the identical helper in UserHomeViewController.
    private func isSoldOut(_ event: SupaEvent) -> Bool {
        // No ticket tracking configured → never show as sold out
        guard let total = event.totalTickets, total > 0 else { return false }
        let regularSoldOut = (event.availableTickets ?? 1) <= 0
        if event.hasVip == true, let vipTotal = event.vipTotalTickets, vipTotal > 0 {
            return regularSoldOut && (event.vipAvailableTickets ?? 1) <= 0
        }
        return regularSoldOut
    }
    
    @objc private func heartButtonOnCardTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index < favoriteEvents.count else { return }
        
        toggleFavorite(at: IndexPath(item: index, section: 0))
    }
    
    private func findView(in view: UIView, withAccessibilityIdentifier identifier: String) -> UIView? {
        if view.accessibilityIdentifier == identifier {
            return view
        }
        for subview in view.subviews {
            if let found = findView(in: subview, withAccessibilityIdentifier: identifier) {
                return found
            }
        }
        return nil
    }
    
    private func loadImageFromDocuments(fileName: String) -> UIImage? {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        
        if let imageData = try? Data(contentsOf: fileURL) {
            return UIImage(data: imageData)
        }
        
        return UIImage(named: fileName) ?? UIImage(named: "party")
    }
    
    private func formatDate(_ date: Date) -> String {
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MMM dd, yyyy • HH:mm"
        return displayFormatter.string(from: date)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension FavoritesViewController: UICollectionViewDelegateFlowLayout {

    /// Prevent tapping sold-out cells — mirrors UserHomeViewController behaviour.
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        guard indexPath.item < favoriteEvents.count else { return false }
        return !isSoldOut(favoriteEvents[indexPath.item])
    }

    /// Prevent highlight (press effect) on sold-out cells as well.
    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        guard indexPath.item < favoriteEvents.count else { return false }
        return !isSoldOut(favoriteEvents[indexPath.item])
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let event = favoriteEvents[indexPath.item]

        // Extra guard: never navigate from a sold-out card.
        guard !isSoldOut(event) else { return }

        if let eventDetailVC = storyboard?.instantiateViewController(withIdentifier: "EventDetail-01-ID") as? EventDetailViewController {
            eventDetailVC.eventData = event
            navigationController?.pushViewController(eventDetailVC, animated: true)
        }
    }
}

// MARK: - Favorite Management
extension FavoritesViewController {
    private func toggleFavorite(at indexPath: IndexPath) {
        guard let eventId = favoriteEvents[indexPath.item].id else { return }
        
        Task {
            do {
                try await SupabaseManager.shared.removeFavorite(eventId: eventId)
                
                await MainActor.run {
                    self.favoriteEvents.remove(at: indexPath.item)
                    self.collectionView.deleteItems(at: [indexPath])
                    self.showToast(message: "Removed from favorites")
                    
                    if self.favoriteEvents.isEmpty {
                        self.showEmptyState()
                    }
                }
            } catch {
                await MainActor.run {
                    print("Error removing favorite: \(error.localizedDescription)")
                }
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
        toast.alpha = 0
        toast.layer.cornerRadius = 20
        toast.clipsToBounds = true
        
        let toastWidth: CGFloat = 200
        let toastHeight: CGFloat = 40
        toast.frame = CGRect(x: (view.bounds.width - toastWidth) / 2,
                            y: view.bounds.height - 120,
                            width: toastWidth,
                            height: toastHeight)
        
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
}

// MARK: - FavoriteEventCell
class FavoriteEventCell: UICollectionViewCell {
    
    private let containerView = UIView()
    private let eventImageView = UIImageView()
    private let gradientView = UIView()
    private let titleLabel = UILabel()
    private let organizerLabel = UILabel()
    private let dateIcon = UIImageView()
    private let dateLabel = UILabel()
    private let locationIcon = UIImageView()
    private let locationLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    
    var onFavoriteTap: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        // Container
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 20
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 8
        contentView.addSubview(containerView)
        
        // Event Image
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 20
        containerView.addSubview(eventImageView)
        
        // Gradient
        gradientView.layer.cornerRadius = 20
        containerView.addSubview(gradientView)
        
        // Title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 22)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2
        containerView.addSubview(titleLabel)
        
        // Organizer
        organizerLabel.font = UIFont.systemFont(ofSize: 14)
        organizerLabel.textColor = .white.withAlphaComponent(0.9)
        containerView.addSubview(organizerLabel)
        
        // Date container
        let dateContainer = UIView()
        dateContainer.backgroundColor = .white
        dateContainer.layer.cornerRadius = 12
        containerView.addSubview(dateContainer)
        
        dateIcon.image = UIImage(systemName: "calendar")
        dateIcon.tintColor = .black
        dateIcon.contentMode = .scaleAspectFit
        dateContainer.addSubview(dateIcon)
        
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        dateLabel.textColor = .black
        dateContainer.addSubview(dateLabel)
        
        dateContainer.translatesAutoresizingMaskIntoConstraints = false
        dateIcon.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            dateContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            dateContainer.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -15),
            dateContainer.heightAnchor.constraint(equalToConstant: 30),
            
            dateIcon.leadingAnchor.constraint(equalTo: dateContainer.leadingAnchor, constant: 8),
            dateIcon.centerYAnchor.constraint(equalTo: dateContainer.centerYAnchor),
            dateIcon.widthAnchor.constraint(equalToConstant: 16),
            dateIcon.heightAnchor.constraint(equalToConstant: 16),
            
            dateLabel.leadingAnchor.constraint(equalTo: dateIcon.trailingAnchor, constant: 6),
            dateLabel.centerYAnchor.constraint(equalTo: dateContainer.centerYAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: dateContainer.trailingAnchor, constant: -8)
        ])
        
        // Location container
        let locationContainer = UIView()
        locationContainer.backgroundColor = .white
        locationContainer.layer.cornerRadius = 12
        containerView.addSubview(locationContainer)
        
        locationIcon.image = UIImage(systemName: "location.fill")
        locationIcon.tintColor = .black
        locationIcon.contentMode = .scaleAspectFit
        locationContainer.addSubview(locationIcon)
        
        locationLabel.font = UIFont.systemFont(ofSize: 12)
        locationLabel.textColor = .black
        locationContainer.addSubview(locationLabel)
        
        locationContainer.translatesAutoresizingMaskIntoConstraints = false
        locationIcon.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            locationContainer.leadingAnchor.constraint(equalTo: dateContainer.trailingAnchor, constant: 8),
            locationContainer.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -15),
            locationContainer.heightAnchor.constraint(equalToConstant: 30),
            
            locationIcon.leadingAnchor.constraint(equalTo: locationContainer.leadingAnchor, constant: 8),
            locationIcon.centerYAnchor.constraint(equalTo: locationContainer.centerYAnchor),
            locationIcon.widthAnchor.constraint(equalToConstant: 16),
            locationIcon.heightAnchor.constraint(equalToConstant: 16),
            
            locationLabel.leadingAnchor.constraint(equalTo: locationIcon.trailingAnchor, constant: 6),
            locationLabel.centerYAnchor.constraint(equalTo: locationContainer.centerYAnchor),
            locationLabel.trailingAnchor.constraint(equalTo: locationContainer.trailingAnchor, constant: -8)
        ])
        
        // Favorite Button
        favoriteButton.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        favoriteButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        favoriteButton.backgroundColor = .white
        favoriteButton.layer.cornerRadius = 20
        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)
        containerView.addSubview(favoriteButton)
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        organizerLabel.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            eventImageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            eventImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            eventImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            eventImageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            gradientView.topAnchor.constraint(equalTo: containerView.topAnchor),
            gradientView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            gradientView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: favoriteButton.leadingAnchor, constant: -10),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            
            organizerLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            organizerLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            organizerLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            
            favoriteButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            favoriteButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            favoriteButton.widthAnchor.constraint(equalToConstant: 40),
            favoriteButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    func configure(with event: [String: Any]) {
        // Set image
        if let imageName = event["image"] as? String {
            eventImageView.image = UIImage(named: imageName)
        }
        
        // Set title
        titleLabel.text = event["eventName"] as? String ?? ""
        
        // Set organizer
        let organizer = event["organiserName"] as? String ?? event["organiser"] as? String ?? ""
        organizerLabel.text = "by\(organizer)"
        
        // Set date
        if let dateString = event["eventDate"] as? String {
            dateLabel.text = formatDate(dateString)
        }
        
        // Set location
        locationLabel.text = (event["eventLocation"] as? String ?? "").capitalized
        
        // Add gradient
        addGradient()
    }
    
    private func addGradient() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.gradientView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            
            let gradientLayer = CAGradientLayer()
            gradientLayer.frame = self.gradientView.bounds
            gradientLayer.colors = [
                UIColor.black.withAlphaComponent(0.7).cgColor,
                UIColor.clear.cgColor,
                UIColor.black.withAlphaComponent(0.5).cgColor
            ]
            gradientLayer.locations = [0.0, 0.3, 1.0]
            gradientLayer.cornerRadius = 20
            self.gradientView.layer.insertSublayer(gradientLayer, at: 0)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if gradientView.layer.sublayers?.isEmpty ?? true {
            addGradient()
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        // If already in display format, return as is
        if !dateString.contains("T") {
            // Extract just "Dec 15, 2025"
            if let range = dateString.range(of: " • ") {
                return String(dateString[..<range.lowerBound])
            }
            return dateString
        }
        
        // Parse ISO8601 format
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "MMM dd, yyyy"
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
    
    @objc private func favoriteButtonTapped() {
        // Animate button
        UIView.animate(withDuration: 0.2, animations: {
            self.favoriteButton.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.favoriteButton.transform = .identity
            }
        }
        
        onFavoriteTap?()
    }
}
