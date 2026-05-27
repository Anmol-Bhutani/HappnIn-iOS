import UIKit

class NotificationsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    private var notifications: [SupaNotification] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        loadNotifications()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadNotifications()
    }
    
    // MARK: - Setup Methods
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = true
        
        // Register cell
        tableView.register(NotificationCell.self, forCellReuseIdentifier: "NotificationCell")
    }
    
    private func loadNotifications() {
        print("📥 Loading notifications from Supabase...")
        
        Task {
            do {
                let fetched = try await SupabaseManager.shared.fetchNotifications()
                await MainActor.run {
                    self.notifications = fetched
                    self.tableView.reloadData()
                    
                    if self.notifications.isEmpty {
                        self.showEmptyState()
                    } else {
                        self.hideEmptyState()
                    }
                }
            } catch {
                await MainActor.run {
                    print("Error loading notifications: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func showEmptyState() {
        if view.viewWithTag(999) != nil { return }
        
        let containerView = UIView()
        containerView.tag = 999
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)
        
        // Bell icon
        let bellIcon = UIImageView()
        bellIcon.image = UIImage(systemName: "bell.slash")
        bellIcon.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        bellIcon.contentMode = .scaleAspectFit
        bellIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(bellIcon)
        
        // Title label
        let titleLabel = UILabel()
        titleLabel.text = "No Notification Yet !"
        titleLabel.textAlignment = .center
        titleLabel.textColor = .black
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalToConstant: 300),
            
            bellIcon.topAnchor.constraint(equalTo: containerView.topAnchor),
            bellIcon.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            bellIcon.widthAnchor.constraint(equalToConstant: 100),
            bellIcon.heightAnchor.constraint(equalToConstant: 100),
            
            titleLabel.topAnchor.constraint(equalTo: bellIcon.bottomAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }
    
    private func hideEmptyState() {
        view.viewWithTag(999)?.removeFromSuperview()
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension NotificationsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notifications.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationCell", for: indexPath) as! NotificationCell
        let notification = notifications[indexPath.row]
        cell.configure(with: notification)
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - UITableViewDelegate
extension NotificationsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 110
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let notification = notifications[indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
        
        // For all notification types, if there's an eventId, navigate to the ticket detail
        if let eventId = notification.eventId {
            Task {
                do {
                    // Fetch the booking for this event
                    let booking = try await SupabaseManager.shared.fetchBooking(forEventId: eventId)
                    
                    // Navigate to ticket detail on main thread
                    await MainActor.run {
                        let ticketDetailVC = TicketDetailViewController()
                        ticketDetailVC.bookingData = booking
                        navigationController?.pushViewController(ticketDetailVC, animated: true)
                    }
                } catch {
                    await MainActor.run {
                        showAlert(title: "Error", message: "Unable to load ticket details. Please try again.")
                    }
                    print("Error fetching booking: \(error)")
                }
            }
        }
    }
}

// MARK: - NotificationCell
class NotificationCell: UITableViewCell {
    
    private let containerView = UIView()
    private let eventImageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let timeLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        contentView.backgroundColor = .white
        
        // Container
        containerView.backgroundColor = .white
        contentView.addSubview(containerView)
        
        // Event Image
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 12
        eventImageView.backgroundColor = UIColor(white: 0.95, alpha: 1)
        containerView.addSubview(eventImageView)
        
        // Title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 1
        containerView.addSubview(titleLabel)
        
        // Message
        messageLabel.font = UIFont.systemFont(ofSize: 14)
        messageLabel.textColor = .darkGray
        messageLabel.numberOfLines = 2
        containerView.addSubview(messageLabel)
        
        // Time
        timeLabel.font = UIFont.systemFont(ofSize: 12)
        timeLabel.textColor = .gray
        containerView.addSubview(timeLabel)
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            
            eventImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            eventImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            eventImageView.widthAnchor.constraint(equalToConstant: 80),
            eventImageView.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 15),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            
            timeLabel.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 6),
            timeLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 15),
            timeLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10)
        ])
    }
    
    func configure(with notification: SupaNotification) {
        // Set default placeholder
        eventImageView.image = UIImage(named: "party")
        
        // Set title
        titleLabel.text = notification.title
        
        // Set message
        messageLabel.text = notification.message
        
        // Calculate and set time
        if let date = notification.createdAt {
            timeLabel.text = getTimeAgo(from: date)
        }
        
        // Load event image if eventId is available
        if let eventId = notification.eventId {
            Task {
                do {
                    let event = try await SupabaseManager.shared.fetchEvent(byId: eventId)
                    if let imageURL = event.imageURL {
                        await MainActor.run {
                            eventImageView.loadImage(from: imageURL, placeholder: UIImage(named: "party"))
                        }
                    }
                } catch {
                    print("Error loading event image: \(error)")
                }
            }
        }
    }
    
    private func getTimeAgo(from date: Date) -> String {
        let timeInterval = Date().timeIntervalSince(date)
        
        let seconds = Int(timeInterval)
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24
        let weeks = days / 7
        let months = days / 30
        let years = days / 365
        
        if seconds < 60 {
            return "just now"
        } else if minutes < 60 {
            return minutes == 1 ? "1 minute ago" : "\(minutes) minutes ago"
        } else if hours < 24 {
            return hours == 1 ? "1 hour ago" : "\(hours) hours ago"
        } else if days < 7 {
            return days == 1 ? "1 day ago" : "\(days) days ago"
        } else if weeks < 4 {
            return weeks == 1 ? "1 week ago" : "\(weeks) weeks ago"
        } else if months < 12 {
            return months == 1 ? "1 month ago" : "\(months) months ago"
        } else {
            return years == 1 ? "1 year ago" : "\(years) years ago"
        }
    }
}

// MARK: - Notification Helper
extension NotificationsViewController {
    static func addNotification(type: String, title: String, message: String, eventId: String? = nil, image: String = "party") {
        print("Creating notification in Supabase: \(title)")
        
        Task {
            do {
                var eventUUID: UUID? = nil
                if let id = eventId {
                    eventUUID = UUID(uuidString: id)
                }
                
                try await SupabaseManager.shared.createNotification(
                    title: title,
                    message: message,
                    type: type,
                    eventId: eventUUID
                )
            } catch {
                print("Error creating notification: \(error.localizedDescription)")
            }
        }
    }
}
