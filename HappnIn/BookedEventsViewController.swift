import UIKit

class BookedEventsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var upcomingButton: UIButton!
    @IBOutlet weak var pastButton: UIButton!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var collectionView: UICollectionView!
    
    // MARK: - Properties
    private var isUpcomingSelected = true
    private var allBookings: [SupaBooking] = []
    private var filteredBookings: [SupaBooking] = []
    private let emptyStateLabel = UILabel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("\n🎬 BookedEventsViewController viewDidLoad called")
        
        setupUI()
        setupCollectionView()
        loadBookedEvents()
        filterEvents()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        print("\n📱 BookedEventsViewController appearing...")
        loadBookedEvents()
        filterEvents()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        // Setup buttons
        upcomingButton.layer.cornerRadius = 25
        upcomingButton.clipsToBounds = true
        pastButton.layer.cornerRadius = 25
        pastButton.clipsToBounds = true
        
        updateButtonStates()
        
        // Setup search field
        searchTextField.layer.cornerRadius = 25
        searchTextField.delegate = self
        
        // Add left padding for text to appear after the icon
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 42, height: 50))
        searchTextField.leftView = paddingView
        searchTextField.leftViewMode = .always
        
        // Setup empty state
        emptyStateLabel.text = "No Events Yet !"
        emptyStateLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        emptyStateLabel.textColor = .gray
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.isHidden = true
        collectionView.addSubview(emptyStateLabel)
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyStateLabel.topAnchor.constraint(equalTo: collectionView.topAnchor, constant: 100)
        ])
    }
    
    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(BookedEventCell.self, forCellWithReuseIdentifier: "BookedEventCell")
        
        // Enable interaction and selection
        collectionView.isUserInteractionEnabled = true
        collectionView.allowsSelection = true
        
        // Enable scrolling even when empty
        collectionView.alwaysBounceVertical = true
        collectionView.keyboardDismissMode = .onDrag
        collectionView.showsVerticalScrollIndicator = true
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        collectionView.collectionViewLayout = layout
        
        // Set minimum content size for better scrolling feel when empty
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 200, right: 0)
    }
    
    private func updateButtonStates() {
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
            if self.isUpcomingSelected {
                self.upcomingButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                self.upcomingButton.setTitleColor(.white, for: .normal)
                self.upcomingButton.layer.borderWidth = 0
                
                self.pastButton.backgroundColor = .white
                self.pastButton.setTitleColor(.black, for: .normal)
                self.pastButton.layer.borderWidth = 1
                self.pastButton.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
            } else {
                self.pastButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
                self.pastButton.setTitleColor(.white, for: .normal)
                self.pastButton.layer.borderWidth = 0
                
                self.upcomingButton.backgroundColor = .white
                self.upcomingButton.setTitleColor(.black, for: .normal)
                self.upcomingButton.layer.borderWidth = 1
                self.upcomingButton.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
            }
            
            // Force layout to update during animation
            self.upcomingButton.layoutIfNeeded()
            self.pastButton.layoutIfNeeded()
        }, completion: nil)
    }
    
    private func loadBookedEvents() {
        print("\n📥 Loading booked events from Supabase...")
        showLoading()
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                let bookings = try await SupabaseManager.shared.fetchBookings()
                print("✅ Fetched \(bookings.count) total bookings")
                
                // Count upcoming vs past
                let currentDate = Date()
                let upcomingCount = bookings.filter { booking in
                    guard let eventDate = booking.event?.date else { return false }
                    return eventDate > currentDate
                }.count
                let pastCount = bookings.count - upcomingCount
                
                print("   📊 Upcoming: \(upcomingCount), Past: \(pastCount)")
                print("   📅 Current date: \(currentDate)")
                
                for (index, booking) in bookings.enumerated() {
                    let eventDate = booking.event?.date
                    let isPast = eventDate.map { $0 <= currentDate } ?? true
                    print("   \(index + 1). \(booking.event?.title ?? "Unknown") - \(eventDate?.description ?? "No date") - \(isPast ? "PAST" : "UPCOMING")")
                }
                
                await MainActor.run {
                    self.allBookings = bookings
                    self.filterEvents()
                }
            } catch {
                await MainActor.run {
                    print("❌ Error loading bookings: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func filterEvents() {
        let currentDate = Date()
        
        filteredBookings = allBookings.filter { booking in
            guard let eventDate = booking.event?.date else { return false }
            
            let isPast = eventDate <= currentDate
            return isUpcomingSelected ? !isPast : isPast
        }.sorted { booking1, booking2 in
            // Sort by booking date in descending order (newest first)
            guard let date1 = booking1.bookingDate, let date2 = booking2.bookingDate else {
                // If booking dates are missing, fallback to event dates
                if let eventDate1 = booking1.event?.date, let eventDate2 = booking2.event?.date {
                    return eventDate1 > eventDate2
                }
                return false
            }
            return date1 > date2
        }
        
        // Show/hide empty state
        emptyStateLabel.isHidden = !filteredBookings.isEmpty
        collectionView.reloadData()
    }
    
    private func downloadTicket(for booking: SupaBooking) {
        guard let bookingId = booking.id?.uuidString else { return }
        
        showLoading()
        
        // Load event image first, then generate PDF
        let imageURL = booking.event?.imageURL ?? ""
        if let url = URL(string: imageURL), !imageURL.isEmpty {
            Task {
                let eventImage = try? await withCheckedThrowingContinuation { (continuation: CheckedContinuation<UIImage?, Error>) in
                    URLSession.shared.dataTask(with: url) { data, _, error in
                        if let error = error {
                            continuation.resume(throwing: error)
                        } else if let data = data, let img = UIImage(data: data) {
                            continuation.resume(returning: img)
                        } else {
                            continuation.resume(returning: nil)
                        }
                    }.resume()
                }
                await MainActor.run {
                    self.hideLoading()
                    self.generateAndSavePDF(for: booking, eventImage: eventImage)
                }
            }
        } else {
            hideLoading()
            generateAndSavePDF(for: booking, eventImage: nil)
        }
    }
    
    private func generateAndSavePDF(for booking: SupaBooking, eventImage: UIImage?) {
        guard let pdfData = TicketPDFGenerator.generateTicketPDF(booking: booking, eventImage: eventImage) else {
            let alert = UIAlertController(title: "Error", message: "Failed to generate ticket PDF.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let eventName = booking.event?.title ?? "Event"
        let bookingId = booking.id?.uuidString.prefix(8) ?? "ticket"
        let sanitized = eventName.replacingOccurrences(of: "[^a-zA-Z0-9]", with: "_", options: .regularExpression)
        let fileName = "HappnIn_Ticket_\(sanitized)_\(bookingId).pdf"
        
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try pdfData.write(to: tempURL)
        } catch {
            let alert = UIAlertController(title: "Error", message: "Failed to save ticket: \(error.localizedDescription)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let picker = UIDocumentPickerViewController(forExporting: [tempURL], asCopy: true)
        picker.delegate = self
        picker.shouldShowFileExtensions = true
        present(picker, animated: true)
    }
    
    // MARK: - IBActions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func upcomingButtonTapped(_ sender: UIButton) {
        guard !isUpcomingSelected else { return }
        isUpcomingSelected = true
        
        // Add a subtle scale animation for feedback
        sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseOut], animations: {
            sender.transform = .identity
        }, completion: nil)
        
        updateButtonStates()
        filterEvents()
    }
    
    @IBAction func pastButtonTapped(_ sender: UIButton) {
        guard isUpcomingSelected else { return }
        isUpcomingSelected = false
        
        // Add a subtle scale animation for feedback
        sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseOut], animations: {
            sender.transform = .identity
        }, completion: nil)
        
        updateButtonStates()
        filterEvents()
    }
}

// MARK: - UICollectionViewDataSource
extension BookedEventsViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredBookings.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BookedEventCell", for: indexPath) as! BookedEventCell
        let booking = filteredBookings[indexPath.item]
        cell.configure(with: booking, isUpcoming: isUpcomingSelected)
        cell.onTicketDownload = { [weak self] in
            self?.downloadTicket(for: booking)
        }
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension BookedEventsViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.bounds.width - 40
        return CGSize(width: width, height: 230)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let booking = filteredBookings[indexPath.item]
        
        let ticketDetailVC = TicketDetailViewController()
        ticketDetailVC.bookingData = booking
        navigationController?.pushViewController(ticketDetailVC, animated: true)
    }
    
    private func formatEventDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy • HH:mm"
        return formatter.string(from: date)
    }
    
    // MARK: - UIScrollViewDelegate
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        // Dismiss keyboard when user starts scrolling
        searchTextField.resignFirstResponder()
        view.endEditing(true)
    }
}

// MARK: - UITextFieldDelegate
extension BookedEventsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - UIDocumentPickerDelegate
extension BookedEventsViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        let alert = UIAlertController(
            title: "Ticket Saved",
            message: "Your ticket PDF has been saved to Files successfully.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - BookedEventCell
class BookedEventCell: UICollectionViewCell {
    
    private let containerView = UIView()
    private let eventImageView = UIImageView()
    private let titleLabel = UILabel()
    private let statusLabel = UILabel()
    private let paymentBadgeLabel = UILabel()  // "Paid ✓" / "Free ✓" badge
    private let dateIcon = UIImageView()
    private let dateLabel = UILabel()
    private let locationIcon = UIImageView()
    private let locationLabel = UILabel()
    private let bookingIdLabel = UILabel()
    private let bookingIdValueLabel = UILabel()
    private let ticketTypeLabel = UILabel()
    private let priceLabel = UILabel()
    private let paymentIdLabel = UILabel()     // compact payment ID line under price
    private let ticketButton = UIButton()
    
    var onTicketDownload: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        // Container
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 20
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 15
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(white: 0.9, alpha: 1).cgColor
        contentView.addSubview(containerView)
        
        // Event Image
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 16
        eventImageView.backgroundColor = UIColor(white: 0.9, alpha: 1)
        eventImageView.layer.borderWidth = 0
        containerView.addSubview(eventImageView)
        
        // Title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.numberOfLines = 1
        containerView.addSubview(titleLabel)
        
        // Status
        statusLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        statusLabel.textAlignment = .center
        statusLabel.layer.cornerRadius = 8
        statusLabel.clipsToBounds = true
        containerView.addSubview(statusLabel)
        
        // Date Icon
        dateIcon.image = UIImage(systemName: "calendar")
        dateIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        dateIcon.contentMode = .scaleAspectFit
        containerView.addSubview(dateIcon)
        
        // Date Label
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        dateLabel.textColor = .darkGray
        containerView.addSubview(dateLabel)
        
        // Location Icon
        locationIcon.image = UIImage(systemName: "location.fill")
        locationIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        locationIcon.contentMode = .scaleAspectFit
        containerView.addSubview(locationIcon)
        
        // Location Label
        locationLabel.font = UIFont.systemFont(ofSize: 14)
        locationLabel.textColor = .darkGray
        containerView.addSubview(locationLabel)
        
        // Booking ID Label
        bookingIdLabel.text = "Booking ID:"
        bookingIdLabel.font = UIFont.systemFont(ofSize: 13)
        bookingIdLabel.textColor = .gray
        containerView.addSubview(bookingIdLabel)
        
        // Booking ID Value
        bookingIdValueLabel.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        bookingIdValueLabel.textColor = .darkGray
        bookingIdValueLabel.lineBreakMode = .byTruncatingMiddle
        containerView.addSubview(bookingIdValueLabel)
        
        // Ticket Type
        ticketTypeLabel.font = UIFont.systemFont(ofSize: 14)
        ticketTypeLabel.textColor = .darkGray
        containerView.addSubview(ticketTypeLabel)
        
        // Price
        priceLabel.font = UIFont.boldSystemFont(ofSize: 16)
        priceLabel.textColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        containerView.addSubview(priceLabel)

        // Payment ID (small monospaced label under price)
        paymentIdLabel.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .regular)
        paymentIdLabel.textColor = UIColor.systemGray2
        paymentIdLabel.numberOfLines = 1
        paymentIdLabel.lineBreakMode = .byTruncatingTail
        containerView.addSubview(paymentIdLabel)

        // Payment badge ("Paid ✓")
        paymentBadgeLabel.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        paymentBadgeLabel.textAlignment = .center
        paymentBadgeLabel.layer.cornerRadius = 8
        paymentBadgeLabel.clipsToBounds = true
        containerView.addSubview(paymentBadgeLabel)
        
        // Ticket Button
        ticketButton.setTitle("Ticket", for: .normal)
        ticketButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        ticketButton.setTitleColor(.white, for: .normal)
        ticketButton.layer.cornerRadius = 18
        ticketButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        
        // Add download icon
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        let downloadIcon = UIImage(systemName: "arrow.down.circle", withConfiguration: config)
        ticketButton.setImage(downloadIcon, for: .normal)
        ticketButton.tintColor = .white
        ticketButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)
        ticketButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
        
        ticketButton.addTarget(self, action: #selector(ticketButtonTapped), for: .touchUpInside)
        containerView.addSubview(ticketButton)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        paymentBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        dateIcon.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        locationIcon.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        bookingIdLabel.translatesAutoresizingMaskIntoConstraints = false
        bookingIdValueLabel.translatesAutoresizingMaskIntoConstraints = false
        ticketTypeLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        paymentIdLabel.translatesAutoresizingMaskIntoConstraints = false
        ticketButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            eventImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            eventImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            eventImageView.widthAnchor.constraint(equalToConstant: 100),
            eventImageView.heightAnchor.constraint(equalToConstant: 100),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            statusLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            statusLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            statusLabel.widthAnchor.constraint(equalToConstant: 85),
            statusLabel.heightAnchor.constraint(equalToConstant: 22),

            // Payment badge sits to the right of the status badge
            paymentBadgeLabel.centerYAnchor.constraint(equalTo: statusLabel.centerYAnchor),
            paymentBadgeLabel.leadingAnchor.constraint(equalTo: statusLabel.trailingAnchor, constant: 6),
            paymentBadgeLabel.heightAnchor.constraint(equalToConstant: 22),
            paymentBadgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),

            dateIcon.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            dateIcon.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            dateIcon.widthAnchor.constraint(equalToConstant: 16),
            dateIcon.heightAnchor.constraint(equalToConstant: 16),

            dateLabel.centerYAnchor.constraint(equalTo: dateIcon.centerYAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: dateIcon.trailingAnchor, constant: 6),

            locationIcon.topAnchor.constraint(equalTo: dateIcon.bottomAnchor, constant: 6),
            locationIcon.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            locationIcon.widthAnchor.constraint(equalToConstant: 16),
            locationIcon.heightAnchor.constraint(equalToConstant: 16),

            locationLabel.centerYAnchor.constraint(equalTo: locationIcon.centerYAnchor),
            locationLabel.leadingAnchor.constraint(equalTo: locationIcon.trailingAnchor, constant: 6),

            bookingIdLabel.topAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: 10),
            bookingIdLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),

            bookingIdValueLabel.centerYAnchor.constraint(equalTo: bookingIdLabel.centerYAnchor),
            bookingIdValueLabel.leadingAnchor.constraint(equalTo: bookingIdLabel.trailingAnchor, constant: 4),
            bookingIdValueLabel.trailingAnchor.constraint(lessThanOrEqualTo: ticketButton.leadingAnchor, constant: -8),

            ticketButton.centerYAnchor.constraint(equalTo: bookingIdLabel.centerYAnchor),
            ticketButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            ticketButton.widthAnchor.constraint(equalToConstant: 90),
            ticketButton.heightAnchor.constraint(equalToConstant: 36),

            ticketTypeLabel.topAnchor.constraint(equalTo: bookingIdLabel.bottomAnchor, constant: 8),
            ticketTypeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),

            priceLabel.topAnchor.constraint(equalTo: ticketTypeLabel.bottomAnchor, constant: 4),
            priceLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),

            // Payment ID shown as tiny subtitle under price
            paymentIdLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 2),
            paymentIdLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            paymentIdLabel.trailingAnchor.constraint(equalTo: ticketButton.leadingAnchor, constant: -8),
            paymentIdLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with booking: SupaBooking, isUpcoming: Bool) {
        let event = booking.event

        // Event image
        let imageURL = event?.imageURL ?? ""
        if !imageURL.isEmpty, URL(string: imageURL) != nil {
            eventImageView.loadImage(from: imageURL, placeholder: UIImage(named: "party"))
        } else {
            eventImageView.image = UIImage(named: "party")
        }

        // Title
        titleLabel.text = event?.title ?? "Event"

        // Status badge (Upcoming / Completed)
        statusLabel.text            = isUpcoming ? "  Upcoming  " : "  Completed  "
        statusLabel.backgroundColor = UIColor(red: 0.8,  green: 0.95, blue: 0.9,  alpha: 1.0)
        statusLabel.textColor       = UIColor(red: 0.2,  green: 0.7,  blue: 0.5,  alpha: 1.0)

        // Payment badge — green "Paid ✓" / teal "Free ✓"
        let isFree = booking.totalPrice == 0
        if isFree {
            paymentBadgeLabel.text            = "  Free ✓  "
            paymentBadgeLabel.backgroundColor = UIColor(red: 0.85, green: 0.96, blue: 0.88, alpha: 1.0)
            paymentBadgeLabel.textColor       = UIColor(red: 0.15, green: 0.60, blue: 0.40, alpha: 1.0)
        } else {
            paymentBadgeLabel.text            = "  Paid ✓  "
            paymentBadgeLabel.backgroundColor = UIColor(red: 0.88, green: 0.98, blue: 0.91, alpha: 1.0)
            paymentBadgeLabel.textColor       = UIColor(red: 0.10, green: 0.55, blue: 0.30, alpha: 1.0)
        }

        // Date
        if let date = event?.date {
            let formatter        = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy • HH:mm"
            dateLabel.text       = formatter.string(from: date)
        }

        // Location
        locationLabel.text = (event?.location ?? "").capitalized

        // Booking ID
        bookingIdValueLabel.text = booking.id?.uuidString ?? ""

        // Ticket type + count
        ticketTypeLabel.text = "\(booking.ticketType) • \(booking.numberOfTickets) Ticket\(booking.numberOfTickets > 1 ? "s" : "")"

        // Price
        priceLabel.text = isFree ? "Free" : "₹\(booking.totalPrice)"

        // Payment ID (compact, monospaced, truncated if long)
        if let pid = booking.paymentId, !pid.isEmpty, pid != "FREE" {
            paymentIdLabel.text      = "Txn: \(pid)"
            paymentIdLabel.isHidden  = false
        } else {
            paymentIdLabel.isHidden  = true
        }
    }
    
    @objc private func ticketButtonTapped() {
        onTicketDownload?()
    }
    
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
