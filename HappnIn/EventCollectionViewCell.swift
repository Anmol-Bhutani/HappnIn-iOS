import UIKit

class EventCollectionViewCell: UICollectionViewCell {
    
    private let cardView = UIView()
    private let eventImageView = UIImageView()
    private let titleLabel = UILabel()
    private let organiserLabel = UILabel()
    private let dateIconView = UIImageView()
    private let dateLabel = UILabel()
    private let locationIconView = UIImageView()
    private let locationLabel = UILabel()
    let heartButton = UIButton(type: .system)

    // Sold-out overlay
    private let soldOutOverlayView = UIView()
    private let soldOutBannerView = UIView()
    private let soldOutLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    private func setupCell() {
        // Card view
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 20
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 8
        cardView.accessibilityIdentifier = "cardView"
        contentView.addSubview(cardView)
        
        // Event image
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 20
        eventImageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        eventImageView.accessibilityIdentifier = "eventImage"
        cardView.addSubview(eventImageView)
        
        // Title label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textColor = .white
        titleLabel.accessibilityIdentifier = "eventTitle"
        eventImageView.addSubview(titleLabel)
        
        // Organiser label
        organiserLabel.translatesAutoresizingMaskIntoConstraints = false
        organiserLabel.font = UIFont.systemFont(ofSize: 16)
        organiserLabel.textColor = .white
        organiserLabel.accessibilityIdentifier = "eventOrganiser"
        eventImageView.addSubview(organiserLabel)
        
        // Calendar icon
        dateIconView.translatesAutoresizingMaskIntoConstraints = false
        dateIconView.image = UIImage(systemName: "calendar")
        dateIconView.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        dateIconView.contentMode = .scaleAspectFit
        cardView.addSubview(dateIconView)
        
        // Date label
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = UIFont.systemFont(ofSize: 16)
        dateLabel.textColor = .black
        dateLabel.accessibilityIdentifier = "dateLabel"
        cardView.addSubview(dateLabel)
        
        // Location icon
        locationIconView.translatesAutoresizingMaskIntoConstraints = false
        locationIconView.image = UIImage(systemName: "location.fill")
        locationIconView.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        locationIconView.contentMode = .scaleAspectFit
        cardView.addSubview(locationIconView)
        
        // Location label
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.font = UIFont.systemFont(ofSize: 16)
        locationLabel.textColor = .black
        locationLabel.accessibilityIdentifier = "locationLabel"
        cardView.addSubview(locationLabel)
        
        // Heart button - match User Home screen exactly
        heartButton.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        heartButton.setImage(UIImage(systemName: "heart.fill", withConfiguration: config), for: .normal)
        heartButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        heartButton.accessibilityIdentifier = "heartButton"
        cardView.addSubview(heartButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            // Card view
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            // Event image
            eventImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
            eventImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            eventImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            eventImageView.heightAnchor.constraint(equalToConstant: 250),
            
            // Title label
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: -60),
            titleLabel.bottomAnchor.constraint(equalTo: organiserLabel.topAnchor, constant: -5),
            
            // Organiser label
            organiserLabel.leadingAnchor.constraint(equalTo: eventImageView.leadingAnchor, constant: 20),
            organiserLabel.trailingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: -60),
            organiserLabel.bottomAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: -20),
            
            // Calendar icon
            dateIconView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            dateIconView.topAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: 15),
            dateIconView.widthAnchor.constraint(equalToConstant: 20),
            dateIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // Date label
            dateLabel.leadingAnchor.constraint(equalTo: dateIconView.trailingAnchor, constant: 8),
            dateLabel.centerYAnchor.constraint(equalTo: dateIconView.centerYAnchor),
            dateLabel.trailingAnchor.constraint(lessThanOrEqualTo: heartButton.leadingAnchor, constant: -10),
            
            // Location icon
            locationIconView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            locationIconView.topAnchor.constraint(equalTo: dateIconView.bottomAnchor, constant: 8),
            locationIconView.widthAnchor.constraint(equalToConstant: 20),
            locationIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // Location label
            locationLabel.leadingAnchor.constraint(equalTo: locationIconView.trailingAnchor, constant: 8),
            locationLabel.centerYAnchor.constraint(equalTo: locationIconView.centerYAnchor),
            locationLabel.trailingAnchor.constraint(lessThanOrEqualTo: heartButton.leadingAnchor, constant: -10),
            
            // Heart button
            heartButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            heartButton.centerYAnchor.constraint(equalTo: dateLabel.centerYAnchor, constant: 15),
            heartButton.widthAnchor.constraint(equalToConstant: 28),
            heartButton.heightAnchor.constraint(equalToConstant: 28)
        ])

        // --- Sold-out overlay (covers entire card, washes out colors) ---
        soldOutOverlayView.translatesAutoresizingMaskIntoConstraints = false
        soldOutOverlayView.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        soldOutOverlayView.layer.cornerRadius = 20
        soldOutOverlayView.isHidden = true
        soldOutOverlayView.isUserInteractionEnabled = false
        cardView.addSubview(soldOutOverlayView)

        // --- Sold-out banner (dark pill centered on image) ---
        soldOutBannerView.translatesAutoresizingMaskIntoConstraints = false
        soldOutBannerView.backgroundColor = UIColor.black.withAlphaComponent(0.72)
        soldOutBannerView.layer.cornerRadius = 18
        soldOutBannerView.layer.borderWidth = 1.5
        soldOutBannerView.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        soldOutBannerView.isHidden = true
        soldOutBannerView.isUserInteractionEnabled = false
        cardView.addSubview(soldOutBannerView)

        soldOutLabel.translatesAutoresizingMaskIntoConstraints = false
        soldOutLabel.text = "All Tickets Sold!"
        soldOutLabel.font = UIFont.boldSystemFont(ofSize: 17)
        soldOutLabel.textColor = .white
        soldOutLabel.textAlignment = .center
        soldOutBannerView.addSubview(soldOutLabel)

        NSLayoutConstraint.activate([
            soldOutOverlayView.topAnchor.constraint(equalTo: cardView.topAnchor),
            soldOutOverlayView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            soldOutOverlayView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            soldOutOverlayView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),

            soldOutBannerView.centerXAnchor.constraint(equalTo: eventImageView.centerXAnchor),
            soldOutBannerView.centerYAnchor.constraint(equalTo: eventImageView.centerYAnchor),
            soldOutBannerView.leadingAnchor.constraint(greaterThanOrEqualTo: cardView.leadingAnchor, constant: 24),
            soldOutBannerView.trailingAnchor.constraint(lessThanOrEqualTo: cardView.trailingAnchor, constant: -24),

            soldOutLabel.topAnchor.constraint(equalTo: soldOutBannerView.topAnchor, constant: 14),
            soldOutLabel.bottomAnchor.constraint(equalTo: soldOutBannerView.bottomAnchor, constant: -14),
            soldOutLabel.leadingAnchor.constraint(equalTo: soldOutBannerView.leadingAnchor, constant: 24),
            soldOutLabel.trailingAnchor.constraint(equalTo: soldOutBannerView.trailingAnchor, constant: -24),
        ])
    }

    /// Call this after configuring all other cell content.
    func configure(soldOut: Bool) {
        soldOutOverlayView.isHidden = !soldOut
        soldOutBannerView.isHidden = !soldOut
        // Gray out the accent icons when sold out
        let accentColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        dateIconView.tintColor = soldOut ? .systemGray : accentColor
        locationIconView.tintColor = soldOut ? .systemGray : accentColor
        heartButton.isUserInteractionEnabled = !soldOut
    }
}
