//
//  TicketDetailViewController.swift
//  HappnIn
//
//  Created for displaying ticket details
//

import UIKit

class TicketDetailViewController: UIViewController {
    
    // MARK: - Properties
    var bookingData: SupaBooking?
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Header
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    
    // Ticket Container
    private let ticketContainer = UIView()
    private let eventImageView = UIImageView()
    
    // Event Details
    private let eventNameLabel = UILabel()
    private let statusBadge = UILabel()
    
    // Info Stack
    private let dateIcon = UIImageView()
    private let dateLabel = UILabel()
    private let locationIcon = UIImageView()
    private let locationLabel = UILabel()
    
    // Divider
    private let dividerView = UIView()
    
    // Booking Details
    private let bookingIdTitleLabel = UILabel()
    private let bookingIdLabel = UILabel()
    private let bookingDateTitleLabel = UILabel()
    private let bookingDateLabel = UILabel()
    
    // Ticket Info
    private let ticketTypeTitleLabel = UILabel()
    private let ticketTypeLabel = UILabel()
    private let numberOfTicketsTitleLabel = UILabel()
    private let numberOfTicketsLabel = UILabel()
    
    // Price Section
    private let priceDivider = UIView()
    private let totalTitleLabel = UILabel()
    private let totalPriceLabel = UILabel()
    
    // Action Buttons
    private let downloadButton = UIButton(type: .system)
    private let shareButton = UIButton(type: .system)
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateData()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .white
        
        // Setup Back Button
        let backConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        backButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: backConfig), for: .normal)
        backButton.tintColor = .black
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        view.addSubview(backButton)
        
        // Setup Share Button
        let shareConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        shareButton.setImage(UIImage(systemName: "square.and.arrow.up", withConfiguration: shareConfig), for: .normal)
        shareButton.tintColor = .black
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        view.addSubview(shareButton)
        
        // Setup Title
        titleLabel.text = "Ticket Details"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 30)
        titleLabel.textColor = .black
        view.addSubview(titleLabel)
        
        // Setup ScrollView
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.backgroundColor = .white
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Setup Content View
        contentView.backgroundColor = .white
        
        // Setup Ticket Container
        ticketContainer.backgroundColor = .white
        ticketContainer.layer.cornerRadius = 0
        contentView.addSubview(ticketContainer)
        
        // Setup Event Image
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 16
        eventImageView.backgroundColor = UIColor(white: 0.95, alpha: 1)
        ticketContainer.addSubview(eventImageView)
        
        // Setup Event Name
        eventNameLabel.font = UIFont.boldSystemFont(ofSize: 24)
        eventNameLabel.textColor = .black
        eventNameLabel.numberOfLines = 2
        ticketContainer.addSubview(eventNameLabel)
        
        // Setup Status Badge
        statusBadge.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        statusBadge.textAlignment = .center
        statusBadge.layer.cornerRadius = 10
        statusBadge.clipsToBounds = true
        statusBadge.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 0.15)
        statusBadge.textColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        ticketContainer.addSubview(statusBadge)
        
        // Setup Date Icon
        dateIcon.image = UIImage(systemName: "calendar")
        dateIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        dateIcon.contentMode = .scaleAspectFit
        ticketContainer.addSubview(dateIcon)
        
        // Setup Date Label
        dateLabel.font = UIFont.systemFont(ofSize: 15)
        dateLabel.textColor = .darkGray
        dateLabel.numberOfLines = 1
        ticketContainer.addSubview(dateLabel)
        
        // Setup Location Icon
        locationIcon.image = UIImage(systemName: "location.fill")
        locationIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        locationIcon.contentMode = .scaleAspectFit
        ticketContainer.addSubview(locationIcon)
        
        // Setup Location Label
        locationLabel.font = UIFont.systemFont(ofSize: 15)
        locationLabel.textColor = .darkGray
        locationLabel.numberOfLines = 2
        ticketContainer.addSubview(locationLabel)
        
        // Setup Divider
        dividerView.backgroundColor = UIColor(white: 0.9, alpha: 1)
        ticketContainer.addSubview(dividerView)
        
        // Setup Booking ID Title
        bookingIdTitleLabel.text = "Booking ID"
        bookingIdTitleLabel.font = UIFont.systemFont(ofSize: 13)
        bookingIdTitleLabel.textColor = .gray
        ticketContainer.addSubview(bookingIdTitleLabel)
        
        // Setup Booking ID
        bookingIdLabel.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .medium)
        bookingIdLabel.textColor = .black
        bookingIdLabel.lineBreakMode = .byTruncatingMiddle
        ticketContainer.addSubview(bookingIdLabel)
        
        // Setup Booking Date Title
        bookingDateTitleLabel.text = "Booked On"
        bookingDateTitleLabel.font = UIFont.systemFont(ofSize: 13)
        bookingDateTitleLabel.textColor = .gray
        ticketContainer.addSubview(bookingDateTitleLabel)
        
        // Setup Booking Date
        bookingDateLabel.font = UIFont.systemFont(ofSize: 14)
        bookingDateLabel.textColor = .darkGray
        ticketContainer.addSubview(bookingDateLabel)
        
        // Setup Ticket Type Title
        ticketTypeTitleLabel.text = "Ticket Type"
        ticketTypeTitleLabel.font = UIFont.systemFont(ofSize: 13)
        ticketTypeTitleLabel.textColor = .gray
        ticketContainer.addSubview(ticketTypeTitleLabel)
        
        // Setup Ticket Type
        ticketTypeLabel.font = UIFont.boldSystemFont(ofSize: 16)
        ticketTypeLabel.textColor = .black
        ticketContainer.addSubview(ticketTypeLabel)
        
        // Setup Number of Tickets Title
        numberOfTicketsTitleLabel.text = "Quantity"
        numberOfTicketsTitleLabel.font = UIFont.systemFont(ofSize: 13)
        numberOfTicketsTitleLabel.textColor = .gray
        ticketContainer.addSubview(numberOfTicketsTitleLabel)
        
        // Setup Number of Tickets
        numberOfTicketsLabel.font = UIFont.boldSystemFont(ofSize: 16)
        numberOfTicketsLabel.textColor = .black
        ticketContainer.addSubview(numberOfTicketsLabel)
        
        // Setup Price Divider
        priceDivider.backgroundColor = UIColor(white: 0.9, alpha: 1)
        ticketContainer.addSubview(priceDivider)
        
        // Setup Total Title
        totalTitleLabel.text = "Total Amount"
        totalTitleLabel.font = UIFont.systemFont(ofSize: 14)
        totalTitleLabel.textColor = .gray
        ticketContainer.addSubview(totalTitleLabel)
        
        // Setup Total Price
        totalPriceLabel.font = UIFont.boldSystemFont(ofSize: 28)
        totalPriceLabel.textColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        ticketContainer.addSubview(totalPriceLabel)
        
        // Setup Download Button
        downloadButton.setTitle("Download Ticket", for: .normal)
        downloadButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        downloadButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        downloadButton.setTitleColor(.white, for: .normal)
        downloadButton.layer.cornerRadius = 25
        downloadButton.addTarget(self, action: #selector(downloadButtonTapped), for: .touchUpInside)
        view.addSubview(downloadButton)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        backButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        ticketContainer.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        eventNameLabel.translatesAutoresizingMaskIntoConstraints = false
        statusBadge.translatesAutoresizingMaskIntoConstraints = false
        dateIcon.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        locationIcon.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        bookingIdTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        bookingIdLabel.translatesAutoresizingMaskIntoConstraints = false
        bookingDateTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        bookingDateLabel.translatesAutoresizingMaskIntoConstraints = false
        ticketTypeTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        ticketTypeLabel.translatesAutoresizingMaskIntoConstraints = false
        numberOfTicketsTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        numberOfTicketsLabel.translatesAutoresizingMaskIntoConstraints = false
        priceDivider.translatesAutoresizingMaskIntoConstraints = false
        totalTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        totalPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        downloadButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Back Button
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Share Button
            shareButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            shareButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            shareButton.widthAnchor.constraint(equalToConstant: 44),
            shareButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Title
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: downloadButton.topAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Ticket Container
            ticketContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 0),
            ticketContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            ticketContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            
            // Event Image
            eventImageView.topAnchor.constraint(equalTo: ticketContainer.topAnchor, constant: 0),
            eventImageView.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            eventImageView.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            eventImageView.heightAnchor.constraint(equalToConstant: 380),
            
            // Event Name
            eventNameLabel.topAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: 16),
            eventNameLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            eventNameLabel.trailingAnchor.constraint(equalTo: statusBadge.leadingAnchor, constant: -10),
            
            // Status Badge
            statusBadge.centerYAnchor.constraint(equalTo: eventNameLabel.centerYAnchor),
            statusBadge.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            statusBadge.widthAnchor.constraint(equalToConstant: 95),
            statusBadge.heightAnchor.constraint(equalToConstant: 28),
            
            // Date Icon
            dateIcon.topAnchor.constraint(equalTo: eventNameLabel.bottomAnchor, constant: 12),
            dateIcon.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            dateIcon.widthAnchor.constraint(equalToConstant: 20),
            dateIcon.heightAnchor.constraint(equalToConstant: 20),
            
            // Date Label
            dateLabel.centerYAnchor.constraint(equalTo: dateIcon.centerYAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: dateIcon.trailingAnchor, constant: 10),
            dateLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Location Icon
            locationIcon.topAnchor.constraint(equalTo: dateIcon.bottomAnchor, constant: 10),
            locationIcon.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            locationIcon.widthAnchor.constraint(equalToConstant: 20),
            locationIcon.heightAnchor.constraint(equalToConstant: 20),
            
            // Location Label
            locationLabel.centerYAnchor.constraint(equalTo: locationIcon.centerYAnchor),
            locationLabel.leadingAnchor.constraint(equalTo: locationIcon.trailingAnchor, constant: 10),
            locationLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Divider
            dividerView.topAnchor.constraint(equalTo: locationIcon.bottomAnchor, constant: 16),
            dividerView.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            dividerView.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            dividerView.heightAnchor.constraint(equalToConstant: 1),
            
            // Booking ID Title
            bookingIdTitleLabel.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 16),
            bookingIdTitleLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            
            // Booking ID
            bookingIdLabel.topAnchor.constraint(equalTo: bookingIdTitleLabel.bottomAnchor, constant: 4),
            bookingIdLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            bookingIdLabel.trailingAnchor.constraint(lessThanOrEqualTo: ticketContainer.centerXAnchor, constant: -8),
            
            // Booking Date Title
            bookingDateTitleLabel.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 16),
            bookingDateTitleLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Booking Date
            bookingDateLabel.topAnchor.constraint(equalTo: bookingDateTitleLabel.bottomAnchor, constant: 4),
            bookingDateLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Ticket Type Title
            ticketTypeTitleLabel.topAnchor.constraint(equalTo: bookingIdLabel.bottomAnchor, constant: 16),
            ticketTypeTitleLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            
            // Ticket Type
            ticketTypeLabel.topAnchor.constraint(equalTo: ticketTypeTitleLabel.bottomAnchor, constant: 4),
            ticketTypeLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            
            // Number of Tickets Title
            numberOfTicketsTitleLabel.topAnchor.constraint(equalTo: bookingDateLabel.bottomAnchor, constant: 16),
            numberOfTicketsTitleLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Number of Tickets
            numberOfTicketsLabel.topAnchor.constraint(equalTo: numberOfTicketsTitleLabel.bottomAnchor, constant: 4),
            numberOfTicketsLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            
            // Price Divider
            priceDivider.topAnchor.constraint(equalTo: ticketTypeLabel.bottomAnchor, constant: 16),
            priceDivider.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            priceDivider.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            priceDivider.heightAnchor.constraint(equalToConstant: 1),
            
            // Total Title
            totalTitleLabel.topAnchor.constraint(equalTo: priceDivider.bottomAnchor, constant: 16),
            totalTitleLabel.leadingAnchor.constraint(equalTo: ticketContainer.leadingAnchor, constant: 16),
            
            // Total Price
            totalPriceLabel.centerYAnchor.constraint(equalTo: totalTitleLabel.centerYAnchor),
            totalPriceLabel.trailingAnchor.constraint(equalTo: ticketContainer.trailingAnchor, constant: -16),
            totalPriceLabel.bottomAnchor.constraint(equalTo: ticketContainer.bottomAnchor, constant: -16),
            
            // Download Button
            downloadButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            downloadButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            downloadButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            downloadButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Ticket Container Bottom
            ticketContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Populate Data
    private func populateData() {
        guard let booking = bookingData, let event = booking.event else { return }
        
        // Set event image
        let imageURL = event.imageURL ?? ""
        if let url = URL(string: imageURL) {
            Task {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    await MainActor.run { self.eventImageView.image = image }
                }
            }
        } else {
            eventImageView.image = UIImage(named: imageURL.isEmpty ? "party" : imageURL)
        }
        
        if eventImageView.image == nil {
            eventImageView.image = UIImage(named: "party")
        }
        
        // Set event name
        eventNameLabel.text = event.title
        
        // Set status badge
        if let eventDate = event.date {
            let isPast = eventDate <= Date()
            if isPast {
                statusBadge.text = "Completed"
                statusBadge.backgroundColor = UIColor(red: 0.8, green: 0.95, blue: 0.9, alpha: 1.0)
                statusBadge.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.5, alpha: 1.0)
            } else {
                statusBadge.text = "Upcoming"
                statusBadge.backgroundColor = UIColor(red: 0.8, green: 0.95, blue: 0.9, alpha: 1.0)
                statusBadge.textColor = UIColor(red: 0.2, green: 0.7, blue: 0.5, alpha: 1.0)
            }
            
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy • HH:mm"
            dateLabel.text = formatter.string(from: eventDate)
        }
        
        // Set location
        locationLabel.text = (event.location ?? "").capitalized
        
        // Set booking details
        bookingIdLabel.text = booking.id?.uuidString ?? ""
        
        if let bookingDate = booking.bookingDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy"
            bookingDateLabel.text = formatter.string(from: bookingDate)
        }
        
        // Set ticket info
        ticketTypeLabel.text = booking.ticketType
        numberOfTicketsLabel.text = "\(booking.numberOfTickets)"
        
        // Set price
        totalPriceLabel.text = "₹\(booking.totalPrice)"
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func downloadButtonTapped() {
        guard let booking = bookingData else { return }
        
        // Show loading indicator on button
        let originalTitle = downloadButton.title(for: .normal)
        downloadButton.setTitle("Generating...", for: .normal)
        downloadButton.isEnabled = false
        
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
                    self.downloadButton.setTitle(originalTitle, for: .normal)
                    self.downloadButton.isEnabled = true
                    self.saveTicketPDF(for: booking, eventImage: eventImage)
                }
            }
        } else {
            downloadButton.setTitle(originalTitle, for: .normal)
            downloadButton.isEnabled = true
            saveTicketPDF(for: booking, eventImage: nil)
        }
    }
    
    private func saveTicketPDF(for booking: SupaBooking, eventImage: UIImage?) {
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
    
    @objc private func shareButtonTapped() {
        guard let booking = bookingData else { return }
        
        // Disable button while generating
        shareButton.isEnabled = false
        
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
                    self.shareButton.isEnabled = true
                    self.sharePDF(for: booking, eventImage: eventImage)
                }
            }
        } else {
            shareButton.isEnabled = true
            sharePDF(for: booking, eventImage: nil)
        }
    }
    
    private func sharePDF(for booking: SupaBooking, eventImage: UIImage?) {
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
            let alert = UIAlertController(title: "Error", message: "Failed to prepare ticket for sharing.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let activityVC = UIActivityViewController(
            activityItems: [tempURL],
            applicationActivities: nil
        )
        
        // For iPad
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = shareButton
            popover.sourceRect = shareButton.bounds
        }
        
        present(activityVC, animated: true, completion: nil)
    }
    
    // MARK: - Helper Methods
    private func loadImageFromDocuments(fileName: String) -> UIImage? {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        
        if let imageData = try? Data(contentsOf: fileURL) {
            return UIImage(data: imageData)
        }
        
        return UIImage(named: fileName) ?? UIImage(named: "party")
    }
}

// MARK: - UIDocumentPickerDelegate
extension TicketDetailViewController: UIDocumentPickerDelegate {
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
