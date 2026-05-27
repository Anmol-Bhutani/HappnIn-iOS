import UIKit

class UserHomeViewController: UIViewController {
    
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var eventsCollectionView: UICollectionView!
    
    // Live events data from Supabase
    private var events: [SupaEvent] = []
    private var filteredEvents: [SupaEvent] = []
    private var favoriteEventIds: Set<UUID> = []
    private var organizerNames: [UUID: String] = [:]
    private var selectedFilter: Int = 1 // 1 = All, 2 = Today, 3 = Weekend
    private weak var filterTabButton: UIButton? // direct ref to the funnel icon tab
    /// Non-nil whenever a custom filter from the Filter screen is active.
    private var activeCustomFilter: (dateRange: (start: Date?, end: Date?), priceRange: (min: Int, max: Int), categories: [String])?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        fetchEventsFromSupabase()
        fetchFavoritesFromSupabase()
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false // Don't block other touch events
        view.addGestureRecognizer(tapGesture)
        
        searchTextField.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload events when returning from create event screen
        fetchEventsFromSupabase()
        fetchFavoritesFromSupabase()
        
        // Re-enable all buttons when returning to screen
        view.subviews.forEach { view in
            if let button = view as? UIButton {
                button.isEnabled = true
            }
            view.subviews.forEach { subview in
                if let button = subview as? UIButton {
                    button.isEnabled = true
                }
                subview.subviews.forEach { deepView in
                    if let button = deepView as? UIButton {
                        button.isEnabled = true
                    }
                }
            }
        }
    }
    
    private func setupUI() {
        // Configure search text field
        searchTextField.layer.cornerRadius = 25
        searchTextField.layer.masksToBounds = true
        
        // Add left padding to search text field
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 45, height: searchTextField.frame.height))
        searchTextField.leftView = paddingView
        searchTextField.leftViewMode = .always
        
        // Register custom cell class programmatically - match Favorites screen
        eventsCollectionView.register(EventCollectionViewCell.self, forCellWithReuseIdentifier: "EventCell")
        
        // Configure collection view
        eventsCollectionView.delegate = self
        eventsCollectionView.dataSource = self
        eventsCollectionView.isUserInteractionEnabled = true
        eventsCollectionView.allowsSelection = true
        eventsCollectionView.keyboardDismissMode = .onDrag
        eventsCollectionView.alwaysBounceVertical = true
        eventsCollectionView.isScrollEnabled = true
        eventsCollectionView.bounces = true
        
        if let layout = eventsCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .vertical
            layout.minimumLineSpacing = 20
            layout.minimumInteritemSpacing = 20
            layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
            
            let width: CGFloat = 362
            let height: CGFloat = 350
            layout.itemSize = CGSize(width: width, height: height)
        }
    }
    
    private func fetchEventsFromSupabase() {
        showLoading()
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                let fetchedEvents = try await SupabaseManager.shared.fetchEvents()
                await MainActor.run {
                    self.events = fetchedEvents
                    self.organizerNames.removeAll()
                    // Re-apply whatever is active: custom filter OR time tab
                    if let f = self.activeCustomFilter {
                        self.applyCustomFilter(dateRange: f.dateRange, priceRange: f.priceRange, categories: f.categories)
                    } else {
                        self.applyTimeFilter()
                    }
                }
                await fetchOrganizerNames(for: fetchedEvents)
            } catch {
                await MainActor.run {
                    print("Error fetching events: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func fetchOrganizerNames(for events: [SupaEvent]) async {
        for event in events {
            guard let eventId = event.id, let organiserId = event.organiserId else { continue }
            
            do {
                let profile = try await SupabaseManager.shared.fetchProfile(userId: organiserId)
                let organizerName = profile.fullName ?? "Organiser"
                print("📋 Event '\(event.title)' (ID: \(eventId)) - Organiser ID: \(organiserId) - Name: \(organizerName)")
                
                await MainActor.run {
                    self.organizerNames[eventId] = organizerName
                    // Reload the specific cell if visible
                    if let index = self.filteredEvents.firstIndex(where: { $0.id == eventId }) {
                        let indexPath = IndexPath(item: index, section: 0)
                        self.eventsCollectionView.reloadItems(at: [indexPath])
                    }
                }
            } catch {
                print("Failed to fetch organizer for event \(eventId): \(error.localizedDescription)")
            }
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func showEmptyState() {
        // Remove any existing empty state
        hideEmptyState()
        
        let emptyLabel = UILabel()
        emptyLabel.text = "No Event Yet!"
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.font = UIFont.systemFont(ofSize: 24, weight: .semibold)
        emptyLabel.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        emptyLabel.tag = 9999
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        eventsCollectionView.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            emptyLabel.centerXAnchor.constraint(equalTo: eventsCollectionView.centerXAnchor),
            emptyLabel.topAnchor.constraint(equalTo: eventsCollectionView.topAnchor, constant: 200),
            emptyLabel.leadingAnchor.constraint(equalTo: eventsCollectionView.leadingAnchor, constant: 40),
            emptyLabel.trailingAnchor.constraint(equalTo: eventsCollectionView.trailingAnchor, constant: -40)
        ])
    }
    
    private func hideEmptyState() {
        eventsCollectionView.subviews.first(where: { $0.tag == 9999 })?.removeFromSuperview()
    }
    
    // Method to open Create Event screen
    func openCreateEventScreen() {
        let createEventVC = CreateEventViewController()
        createEventVC.delegate = self
        navigationController?.pushViewController(createEventVC, animated: true)
    }
    
    @IBAction func profileButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        // Navigate to User Profile screen via segue
        performSegue(withIdentifier: "showUserProfile", sender: self)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            sender.isEnabled = true
        }
    }
    
    @IBAction func heartButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        // Navigate to Favorites screen via segue
        performSegue(withIdentifier: "showFavorites", sender: self)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            sender.isEnabled = true
        }
    }
    
    @IBAction func filterButtonTapped(_ sender: UIButton) {
        // Update filter selection
        let buttons = [sender.superview?.viewWithTag(1), sender.superview?.viewWithTag(2), sender.superview?.viewWithTag(3)]
        
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
            for button in buttons {
                if let btn = button as? UIButton {
                    if btn == sender {
                        btn.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                        btn.setTitleColor(.white, for: .normal)
                        btn.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
                    } else {
                        btn.backgroundColor = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
                        btn.setTitleColor(.black, for: .normal)
                        btn.transform = CGAffineTransform.identity
                    }
                }
            }
            // Reset filter icon to grey using the stored direct reference
            self.filterTabButton?.backgroundColor = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
            self.filterTabButton?.tintColor = .black
        }, completion: { _ in
            UIView.animate(withDuration: 0.15) {
                sender.transform = CGAffineTransform.identity
            }
        })
        
        selectedFilter = sender.tag
        activeCustomFilter = nil   // clear any active custom filter
        applyTimeFilter()
    }
    
    /// Updates the visual state of all filter tab buttons to reflect whether
    /// custom filters from the Filter screen are currently active.
    private func applyTabHighlight(hasActiveFilters: Bool) {
        // filterTabButton is set when the user taps the funnel icon (filterMenuButtonTapped)
        guard let filterBtn = filterTabButton,
              let stack = filterBtn.superview else { return }
        let allBtn     = stack.viewWithTag(1) as? UIButton
        let todayBtn   = stack.viewWithTag(2) as? UIButton
        let weekendBtn = stack.viewWithTag(3) as? UIButton

        UIView.animate(withDuration: 0.3) {
            if hasActiveFilters {
                for btn in [allBtn, todayBtn, weekendBtn] {
                    btn?.backgroundColor = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
                    btn?.setTitleColor(.black, for: .normal)
                    btn?.transform = .identity
                }
                filterBtn.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                filterBtn.tintColor = .white
            } else {
                allBtn?.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                allBtn?.setTitleColor(.white, for: .normal)
                todayBtn?.backgroundColor   = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
                todayBtn?.setTitleColor(.black, for: .normal)
                weekendBtn?.backgroundColor = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
                weekendBtn?.setTitleColor(.black, for: .normal)
                filterBtn.backgroundColor = UIColor(red: 0.96078, green: 0.96078, blue: 0.96078, alpha: 1.0)
                filterBtn.tintColor = .black
                self.selectedFilter = 1
            }
        }
    }
    
    private func applyTimeFilter() {
        let calendar = Calendar.current
        let now = Date()
        
        // First, filter out all expired/past events
        let upcomingEvents = events.filter { event in
            guard let eventDate = event.date else { return false }
            return eventDate > now // Only show events that haven't happened yet
        }
        
        switch selectedFilter {
        case 1: // All (upcoming events only)
            filteredEvents = upcomingEvents
            
        case 2: // Today (only today's upcoming events)
            let today = calendar.startOfDay(for: now)
            filteredEvents = upcomingEvents.filter { event in
                guard let date = event.date else { return false }
                return calendar.isDate(date, inSameDayAs: today)
            }
            
        case 3: // Weekend (only upcoming weekend events)
            filteredEvents = upcomingEvents.filter { event in
                guard let date = event.date else { return false }
                let weekday = calendar.component(.weekday, from: date)
                return weekday == 1 || weekday == 7 // Sunday = 1, Saturday = 7
            }
            
        default:
            filteredEvents = upcomingEvents
        }
        
        // Show/hide empty state based on filtered results
        if filteredEvents.isEmpty {
            showEmptyState()
        } else {
            hideEmptyState()
        }
        
        eventsCollectionView.reloadData()
    }
    
    @IBAction func filterMenuButtonTapped(_ sender: UIButton) {
        filterTabButton = sender   // capture once so highlight works without tag lookup
        performSegue(withIdentifier: "showFilterEvents", sender: self)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showFilterEvents" {
            if let filterVC = segue.destination as? FilterEventsViewController {
                filterVC.delegate = self
            }
        } else if segue.identifier == "showEventDetail" {
            if let eventDetailVC = segue.destination as? EventDetailViewController,
               let indexPath = sender as? IndexPath {
                let event = events[indexPath.item]
                eventDetailVC.eventData = event
            }
        }
    }
    
    private func fetchFavoritesFromSupabase() {
        Task {
            do {
                let favorites = try await SupabaseManager.shared.fetchFavorites()
                await MainActor.run {
                    self.favoriteEventIds = Set(favorites.map { $0.eventId })
                    self.eventsCollectionView.reloadData()
                }
            } catch {
                print("Error fetching favorites: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - UICollectionViewDataSource
extension UserHomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredEvents.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EventCell", for: indexPath)
        let event = filteredEvents[indexPath.item]
        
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
                    // Use a simple image loader or direct load for now
                    // In a real app, use SDWebImage or similar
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
                // Enable interaction on button specifically
                heartButton.isUserInteractionEnabled = true
                
                // Check if event is favorited
                let isFavorite = event.id != nil && favoriteEventIds.contains(event.id!)
                
                // Reset transform to maintain proper heart shape
                heartButton.transform = .identity
                
                // Update heart button appearance
                let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .semibold)
                heartButton.setImage(UIImage(systemName: isFavorite ? "heart.fill" : "heart", withConfiguration: config), for: .normal)
                heartButton.tintColor = isFavorite ? UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0) : UIColor(white: 0.4, alpha: 1.0)
                
                // Remove previous target actions
                heartButton.removeTarget(nil, action: nil, for: .allEvents)
                
                // Add tap action with event handling that stops propagation
                heartButton.tag = indexPath.item
                heartButton.addTarget(self, action: #selector(heartButtonOnCardTapped(_:)), for: .touchUpInside)
            }
        }
        
        // Apply sold-out appearance (must be after all other setup)
        (cell as? EventCollectionViewCell)?.configure(soldOut: isSoldOut(event))

        return cell
    }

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
        guard index < filteredEvents.count else { return }
        
        let event = filteredEvents[index]
        guard let eventId = event.id else { return }
        
        // Toggle favorite status
        let isFavorite = favoriteEventIds.contains(eventId)
        
        Task {
            do {
                if isFavorite {
                    try await SupabaseManager.shared.removeFavorite(eventId: eventId)
                    await MainActor.run {
                        self.favoriteEventIds.remove(eventId)
                        self.updateHeartButton(sender, isFavorite: false)
                        self.showToast(message: "Removed from favorites")
                    }
                } else {
                    try await SupabaseManager.shared.addFavorite(eventId: eventId)
                    await MainActor.run {
                        self.favoriteEventIds.insert(eventId)
                        self.updateHeartButton(sender, isFavorite: true)
                        self.showToast(message: "Added to favorites")
                    }
                }
            } catch {
                await MainActor.run {
                    print("Error toggling favorite: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func updateHeartButton(_ sender: UIButton, isFavorite: Bool) {
        // Update button appearance with animation
        UIView.animate(withDuration: 0.2, animations: {
            sender.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                sender.transform = .identity
            }
        }
        
        // Update button image and color
        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .semibold)
        sender.setImage(UIImage(systemName: isFavorite ? "heart.fill" : "heart", withConfiguration: config), for: .normal)
        sender.tintColor = isFavorite ? UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0) : UIColor(white: 0.4, alpha: 1.0)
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
    
    private func formatDate(_ date: Date) -> String {
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MMM dd, yyyy • HH:mm"
        return displayFormatter.string(from: date)
    }
    
    // Helper function to find views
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
    
    // Load image from documents directory
    private func loadImageFromDocuments(fileName: String) -> UIImage? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        if let image = UIImage(contentsOfFile: fileURL.path) {
            return image
        }
        
        // Fallback to asset if file doesn't exist
        return UIImage(named: "party")
    }
}

// MARK: - UICollectionViewDelegate
extension UserHomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print("🔵 User Home - Event tapped at index: \(indexPath.item)")
        
        // Deselect the cell
        collectionView.deselectItem(at: indexPath, animated: true)
        
        // Navigate to event detail screen programmatically
        let event = filteredEvents[indexPath.item]
        print("🔵 Event data: \(event)")
        
        // Try storyboard instantiation first
        if let eventDetailVC = storyboard?.instantiateViewController(withIdentifier: "EventDetail-01-ID") as? EventDetailViewController {
            print("✅ Event Detail VC instantiated successfully from storyboard")
            eventDetailVC.eventData = event
            
            if let navController = navigationController {
                print("✅ Pushing to Event Detail")
                navController.pushViewController(eventDetailVC, animated: true)
            } else {
                print("❌ No navigation controller found, trying present")
                present(eventDetailVC, animated: true)
            }
        } else {
            print("❌ Failed to instantiate EventDetailViewController with storyboard ID")
            
            // Try direct instantiation as fallback
            let eventDetailVC = EventDetailViewController()
            eventDetailVC.eventData = event
            
            if let navController = navigationController {
                navController.pushViewController(eventDetailVC, animated: true)
            } else {
                present(eventDetailVC, animated: true)
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        guard indexPath.item < filteredEvents.count else { return false }
        return !isSoldOut(filteredEvents[indexPath.item])
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        guard indexPath.item < filteredEvents.count else { return false }
        return !isSoldOut(filteredEvents[indexPath.item])
    }
}



// MARK: - UITextFieldDelegate
extension UserHomeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Get the updated text
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        // Perform search with updated text
        performSearch(with: updatedText)
        
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        // Reload all events when search is cleared
        fetchEventsFromSupabase()
        return true
    }
    
    private func performSearch(with searchText: String) {
        if searchText.isEmpty {
            applyTimeFilter()
            return
        }

        let now = Date()

        // Always search within upcoming events only — same rule as applyTimeFilter.
        let upcomingEvents = events.filter { event in
            guard let eventDate = event.date else { return false }
            return eventDate > now
        }

        filteredEvents = upcomingEvents.filter { event in
            event.title.lowercased().contains(searchText.lowercased())
        }

        if filteredEvents.isEmpty {
            showEmptyState()
        } else {
            hideEmptyState()
        }

        eventsCollectionView.reloadData()
    }
}

// MARK: - CreateEventDelegate
extension UserHomeViewController: CreateEventDelegate {
    func didCreateEvent(_ event: SupaEvent) {
        // Add the newly created event at the beginning of the array
        events.insert(event, at: 0)
        
        // Reapply filters to include the new event
        applyTimeFilter()
        
        // Scroll to top to show the new event if it's in filtered results
        if !filteredEvents.isEmpty {
            eventsCollectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: true)
        }
        
        let eventName = event.title
        print("New event created: \(eventName)")
    }
}

// MARK: - FilterEventsDelegate
extension UserHomeViewController: FilterEventsDelegate {
    func didApplyFilters(dateRange: (start: Date?, end: Date?), priceRange: (min: Int, max: Int), categories: [String]) {
        let hasActiveFilters = dateRange.start != nil
            || dateRange.end != nil
            || priceRange.min > 0
            || priceRange.max < 10000
            || !categories.isEmpty
        
        applyTabHighlight(hasActiveFilters: hasActiveFilters)
        
        if !hasActiveFilters {
            activeCustomFilter = nil
            applyTimeFilter()
            return
        }
        
        activeCustomFilter = (dateRange: dateRange, priceRange: priceRange, categories: categories)
        applyCustomFilter(dateRange: dateRange, priceRange: priceRange, categories: categories)
    }
    
    private func applyCustomFilter(dateRange: (start: Date?, end: Date?), priceRange: (min: Int, max: Int), categories: [String]) {
        let now = Date()
        var filtered = events.filter { event in
            guard let eventDate = event.date else { return false }
            return eventDate > now
        }
        
        if let startDate = dateRange.start {
            let cal = Calendar.current
            filtered = filtered.filter { event in
                guard let date = event.date else { return false }
                if let endDate = dateRange.end {
                    let dayStart = cal.startOfDay(for: startDate)
                    let dayEnd   = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: endDate))!
                    return date >= dayStart && date < dayEnd
                } else {
                    return cal.isDate(date, inSameDayAs: startDate)
                }
            }
        }
        
        filtered = filtered.filter { event in
            return event.price >= priceRange.min && event.price <= priceRange.max
        }
        
        if !categories.isEmpty {
            filtered = filtered.filter { event in
                guard let category = event.category else { return false }
                return categories.contains(where: { $0.caseInsensitiveCompare(category) == .orderedSame })
            }
        }
        
        filteredEvents = filtered
        
        if filteredEvents.isEmpty {
            showEmptyState()
        } else {
            hideEmptyState()
        }
        
        eventsCollectionView.reloadData()
    }
}
