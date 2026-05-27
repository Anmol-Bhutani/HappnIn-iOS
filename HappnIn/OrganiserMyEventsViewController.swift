//
//  OrganiserMyEventsViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 06/12/25.
//

import UIKit
import Supabase

class OrganiserMyEventsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    private var events: [SupaEvent] = []
    private var filteredEvents: [SupaEvent] = []
    private var isSearching = false
    private var bookings: [SupaBooking] = []
    private var isShowingEmptyState = false
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadEvents()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadEvents()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Keep the empty-state header exactly as tall as the table's visible area
        // so the content stays centred regardless of device size
        if isShowingEmptyState,
           let header = tableView.tableHeaderView,
           tableView.bounds.height > 0,
           header.frame.height != tableView.bounds.height {
            header.frame.size.height = tableView.bounds.height
            tableView.tableHeaderView = header   // reassign forces auto-layout update
        }
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1.0)

        // Hide the storyboard's floating magnifying-glass imageView overlaid on the search field
        // (it's a UIImageView sibling — we'll embed our own icon inside the text field instead)
        for subview in view.subviews {
            if let iv = subview as? UIImageView,
               iv.image == UIImage(systemName: "magnifyingglass") {
                iv.isHidden = true
            }
        }

        // Style search text field to match other screens
        searchTextField.layer.cornerRadius = 25
        searchTextField.layer.masksToBounds = true
        searchTextField.backgroundColor = UIColor(white: 0.94, alpha: 1)
        searchTextField.placeholder = "Search events..."
        searchTextField.font = .systemFont(ofSize: 16)
        searchTextField.returnKeyType = .search
        searchTextField.delegate = self

        // Magnifying glass as left view (icon embedded inside the field)
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        let cfg = UIImage.SymbolConfiguration(pointSize: 15, weight: .regular)
        let iconIV = UIImageView(frame: CGRect(x: 12, y: 12, width: 20, height: 20))
        iconIV.image = UIImage(systemName: "magnifyingglass", withConfiguration: cfg)
        iconIV.tintColor = UIColor(white: 0.45, alpha: 1)
        iconIV.contentMode = .scaleAspectFit
        iconContainer.addSubview(iconIV)
        searchTextField.leftView = iconContainer
        searchTextField.leftViewMode = .always

        searchTextField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.alwaysBounceVertical = true
        tableView.keyboardDismissMode = .onDrag
        tableView.register(OrganiserEventCell.self, forCellReuseIdentifier: "OrganiserEventCell")

        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        swipeUp.direction = .up
        view.addGestureRecognizer(swipeUp)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func searchChanged() {
        guard let searchText = searchTextField.text, !searchText.isEmpty else {
            isSearching = false
            filteredEvents = []
            tableView.reloadData()
            return
        }
        
        isSearching = true
        let lowercasedSearch = searchText.lowercased()
        filteredEvents = events.filter { event in
            let title = event.title.lowercased()
            let location = event.location?.lowercased() ?? ""
            return title.contains(lowercasedSearch) || location.contains(lowercasedSearch)
        }
        tableView.reloadData()
    }
    
    // MARK: - Data Loading
    private func loadEvents() {
        Task {
            do {
                let fetchedEvents = try await SupabaseManager.shared.fetchOrganiserEvents()
                let eventIds = fetchedEvents.compactMap { $0.id }
                let fetchedBookings = try await SupabaseManager.shared.fetchBookings(forEventIds: eventIds)
                await MainActor.run {
                    self.events = fetchedEvents
                    self.bookings = fetchedBookings
                    self.updateUI()
                }
            } catch {
                await MainActor.run {
                    print("Error loading events: \(error.localizedDescription)")
                    self.updateUI()
                }
            }
        }
    }
    
    private func updateUI() {
        if events.isEmpty {
            showEmptyState()
        } else {
            hideEmptyState()
            tableView.reloadData()
        }
    }
    
    // MARK: - Empty State
    private func showEmptyState() {
        isShowingEmptyState = true
        tableView.isHidden = false
        tableView.backgroundView = nil
        tableView.reloadData()  // ensure 0 rows so header fills the viewport

        // Use a large initial height; viewDidLayoutSubviews will correct it
        let height = tableView.bounds.height > 0 ? tableView.bounds.height : 600
        let container = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: height))
        container.backgroundColor = .clear

        // Icon
        let iconView = UIImageView()
        iconView.image = UIImage(systemName: "calendar.badge.exclamationmark")
        iconView.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 70),
            iconView.heightAnchor.constraint(equalToConstant: 70)
        ])

        // Title
        let titleLabel = UILabel()
        titleLabel.text = "No Events Created Yet !"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center

        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Events you create will appear here."
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        // Stack
        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.setCustomSpacing(30, after: iconView)
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: -20),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -20)
        ])

        // tableHeaderView lives inside the UIScrollView's content — pulls/drags on it
        // produce the real elastic rubber-band bounce, unlike backgroundView which is static.
        tableView.tableHeaderView = container
    }

    private func hideEmptyState() {
        isShowingEmptyState = false
        tableView.tableHeaderView = nil
        tableView.isHidden = false
    }
}

// MARK: - UITableViewDataSource
extension OrganiserMyEventsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredEvents.count : events.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrganiserEventCell", for: indexPath) as! OrganiserEventCell
        let event = isSearching ? filteredEvents[indexPath.row] : events[indexPath.row]
        let eventBookings = bookings.filter { $0.eventId == event.id }
        let ticketsSold = eventBookings.reduce(0) { $0 + $1.numberOfTickets }
        cell.configure(with: event, ticketsSold: ticketsSold)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension OrganiserMyEventsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 122
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let event = isSearching ? filteredEvents[indexPath.row] : events[indexPath.row]
        
        let eventMgmtVC = EventManagementViewController()
        eventMgmtVC.eventData = event
        navigationController?.pushViewController(eventMgmtVC, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension OrganiserMyEventsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - OrganiserEventCell
class OrganiserEventCell: UITableViewCell {
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 14
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 1.0
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let eventImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.backgroundColor = UIColor(red: 0.94, green: 0.94, blue: 0.96, alpha: 1.0)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dateIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "calendar")
        imageView.tintColor = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 0.7)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let locationIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "location.fill")
        imageView.tintColor = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 0.7)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let locationLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let ticketsBadge: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 0.1)
        v.layer.cornerRadius = 10
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let ticketsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        label.textColor = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCell() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(eventImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(dateIcon)
        containerView.addSubview(dateLabel)
        containerView.addSubview(locationIcon)
        containerView.addSubview(locationLabel)
        containerView.addSubview(ticketsBadge)
        ticketsBadge.addSubview(ticketsLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            eventImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            eventImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            eventImageView.widthAnchor.constraint(equalToConstant: 70),
            eventImageView.heightAnchor.constraint(equalToConstant: 70),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            dateIcon.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            dateIcon.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            dateIcon.widthAnchor.constraint(equalToConstant: 13),
            dateIcon.heightAnchor.constraint(equalToConstant: 13),
            
            dateLabel.centerYAnchor.constraint(equalTo: dateIcon.centerYAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: dateIcon.trailingAnchor, constant: 4),
            
            locationIcon.topAnchor.constraint(equalTo: dateIcon.bottomAnchor, constant: 5),
            locationIcon.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            locationIcon.widthAnchor.constraint(equalToConstant: 13),
            locationIcon.heightAnchor.constraint(equalToConstant: 13),
            
            locationLabel.centerYAnchor.constraint(equalTo: locationIcon.centerYAnchor),
            locationLabel.leadingAnchor.constraint(equalTo: locationIcon.trailingAnchor, constant: 4),
            
            ticketsBadge.topAnchor.constraint(equalTo: locationIcon.bottomAnchor, constant: 6),
            ticketsBadge.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            ticketsBadge.heightAnchor.constraint(equalToConstant: 20),
            
            ticketsLabel.topAnchor.constraint(equalTo: ticketsBadge.topAnchor, constant: 3),
            ticketsLabel.bottomAnchor.constraint(equalTo: ticketsBadge.bottomAnchor, constant: -3),
            ticketsLabel.leadingAnchor.constraint(equalTo: ticketsBadge.leadingAnchor, constant: 8),
            ticketsLabel.trailingAnchor.constraint(equalTo: ticketsBadge.trailingAnchor, constant: -8)
        ])
    }
    
    func configure(with event: SupaEvent, ticketsSold: Int) {
        titleLabel.text = event.title
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy • HH:mm"
        if let eventDate = event.date {
            dateLabel.text = formatter.string(from: eventDate)
        } else {
            dateLabel.text = "TBD"
        }
        
        locationLabel.text = event.location?.capitalized ?? ""
        ticketsLabel.text = "\(ticketsSold) Tickets Sold"
        
        if let imageURLString = event.imageURL, let url = URL(string: imageURLString) {
            Task {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    await MainActor.run {
                        self.eventImageView.image = image
                    }
                }
            }
        } else {
            eventImageView.image = UIImage(named: "party")
        }
    }
}
