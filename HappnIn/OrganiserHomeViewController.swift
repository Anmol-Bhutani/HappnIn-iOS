//
//  OrganiserHomeViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 07/12/25.
//

import UIKit

class OrganiserHomeViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var profileButton: UIButton!
    @IBOutlet weak var ticketsSoldLabel: UILabel!
    @IBOutlet weak var revenueLabel: UILabel!
    @IBOutlet weak var totalEventsLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var seeAllButton: UIButton!
    @IBOutlet weak var createEventButton: UIButton!
    
    // MARK: - Properties
    private var events: [SupaEvent] = []
    private var displayedEvents: [SupaEvent] = []
    private var bookings: [SupaBooking] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1.0)
        
        // Style the profile button
        profileButton.tintColor = .black
        
        // Style the dashboard cards
        let purple = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 1.0)
        
        let card1 = ticketsSoldLabel.superview!
        let card2 = revenueLabel.superview!
        let card3 = totalEventsLabel.superview!
        
        for card in [card1, card2, card3] {
            card.backgroundColor = .white
            card.layer.cornerRadius = 16
            card.layer.shadowColor = purple.withAlphaComponent(0.15).cgColor
            card.layer.shadowOffset = CGSize(width: 0, height: 4)
            card.layer.shadowRadius = 12
            card.layer.shadowOpacity = 1.0
            card.layer.borderWidth = 0
            card.layer.masksToBounds = false
        }
        
        // Force all three cards to equal width programmatically
        card2.widthAnchor.constraint(equalTo: card1.widthAnchor).isActive = true
        card3.widthAnchor.constraint(equalTo: card1.widthAnchor).isActive = true
        
        // Ensure value labels don't truncate
        for label in [ticketsSoldLabel, revenueLabel, totalEventsLabel] as [UILabel] {
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.5
        }
        
        // Ensure all subtitle labels display fully without truncation
        for card in [card1, card2, card3] {
            for subview in card.subviews {
                if let label = subview as? UILabel,
                   label !== ticketsSoldLabel && label !== revenueLabel && label !== totalEventsLabel {
                    label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
                    label.adjustsFontSizeToFitWidth = true
                    label.minimumScaleFactor = 0.8
                }
            }
        }
        
        // Setup create event button with gradient
        createEventButton.layer.cornerRadius = 30
        createEventButton.layer.shadowColor = purple.cgColor
        createEventButton.layer.shadowOffset = CGSize(width: 0, height: 6)
        createEventButton.layer.shadowRadius = 12
        createEventButton.layer.shadowOpacity = 0.4
        
        // Style "See All" button
        seeAllButton.setTitleColor(purple, for: .normal)
        seeAllButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.register(OrganiserHomeEventCell.self, forCellReuseIdentifier: "OrganiserHomeEventCell")
        tableView.isScrollEnabled = true
        tableView.alwaysBounceVertical = true
        
        // Remove any fixed-height constraint and pin table to safe area bottom
        for constraint in tableView.constraints {
            if constraint.firstAttribute == .height {
                constraint.isActive = false
            }
        }
        if let superview = tableView.superview {
            for constraint in superview.constraints {
                if (constraint.firstItem as? UITableView) === tableView && constraint.firstAttribute == .height {
                    constraint.isActive = false
                }
            }
        }
        tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor).isActive = true
    }
    
    // MARK: - Data Loading
    private func loadData() {
        showLoading()
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                let fetchedEvents = try await SupabaseManager.shared.fetchOrganiserEvents()
                let eventIds = fetchedEvents.compactMap { $0.id }
                let fetchedBookings = try await SupabaseManager.shared.fetchBookings(forEventIds: eventIds)
                await MainActor.run {
                    self.events = fetchedEvents
                    self.bookings = fetchedBookings
                    self.displayedEvents = Array(self.events.prefix(3))
                    self.updateDashboard()
                    self.tableView.reloadData()
                }
            } catch {
                await MainActor.run {
                    print("Error loading organiser data: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func updateDashboard() {
        let totalRevenue = bookings.reduce(0) { $0 + $1.totalPrice }
        let totalTickets = bookings.reduce(0) { $0 + $1.numberOfTickets }
        
        ticketsSoldLabel.text = "\(totalTickets)"
        revenueLabel.text = "\(totalRevenue)"
        totalEventsLabel.text = "\(events.count)"
    }
    
    // MARK: - Actions
    @IBAction func profileButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        let profileVC = OrganiserProfileViewController()
        navigationController?.pushViewController(profileVC, animated: true)
    }
    
    @IBAction func seeAllButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        performSegue(withIdentifier: "showOrganiserMyEvents", sender: self)
    }
    
    @IBAction func createEventButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        let vc = CreateEventViewController()
        vc.delegate = self
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension OrganiserHomeViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayedEvents.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrganiserHomeEventCell", for: indexPath) as! OrganiserHomeEventCell
        let event = displayedEvents[indexPath.row]
        let eventBookings = bookings.filter { $0.eventId == event.id }
        let ticketsSold = eventBookings.reduce(0) { $0 + $1.numberOfTickets }
        cell.configure(with: event, ticketsSold: ticketsSold)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension OrganiserHomeViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 110
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        tableView.isUserInteractionEnabled = false
        let event = displayedEvents[indexPath.row]

        let eventMgmtVC = EventManagementViewController()
        eventMgmtVC.eventData = event
        navigationController?.pushViewController(eventMgmtVC, animated: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            tableView.isUserInteractionEnabled = true
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // No active segues — navigation handled programmatically
    }
}

// MARK: - OrganiserHomeEventCell
class OrganiserHomeEventCell: UITableViewCell {
    
    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 14
        v.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 8
        v.layer.shadowOpacity = 1.0
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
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
        
        contentView.addSubview(cardView)
        cardView.addSubview(eventImageView)
        cardView.addSubview(titleLabel)
        cardView.addSubview(dateIcon)
        cardView.addSubview(dateLabel)
        cardView.addSubview(locationIcon)
        cardView.addSubview(locationLabel)
        cardView.addSubview(ticketsBadge)
        ticketsBadge.addSubview(ticketsLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            eventImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            eventImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            eventImageView.widthAnchor.constraint(equalToConstant: 70),
            eventImageView.heightAnchor.constraint(equalToConstant: 70),
            
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            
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
        
        if let date = event.date {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy • HH:mm"
            dateLabel.text = formatter.string(from: date)
        }
        
        locationLabel.text = (event.location ?? "").capitalized
        ticketsLabel.text = "\(ticketsSold) Tickets Sold"
        
        if let urlString = event.imageURL, let url = URL(string: urlString) {
            Task {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    await MainActor.run { self.eventImageView.image = image }
                }
            }
        } else {
            eventImageView.image = UIImage(named: "party")
        }
    }
}

// MARK: - CreateEventDelegate
extension OrganiserHomeViewController: CreateEventDelegate {
    func didCreateEvent(_ event: SupaEvent) {
        // Refresh the events list to include the newly created event
        loadData()
    }
}
