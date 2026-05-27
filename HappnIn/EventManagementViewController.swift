//
//  EventManagementViewController.swift
//  HappnIn
//

import UIKit

class EventManagementViewController: UIViewController {

    // MARK: - Properties
    var eventData: SupaEvent?

    private let appPurple = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
    private let cardBg    = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)

    // Header
    private let headerView  = UIView()
    private let backButton  = UIButton(type: .system)
    private let titleLabel  = UILabel()
    private let editButton  = UIButton(type: .system)

    // Scroll
    private let scrollView   = UIScrollView()
    private let contentStack = UIStackView()

    // Poster Card
    private let posterCard        = UIView()
    private let posterImageView   = UIImageView()
    private let posterPlaceholder = UIView()

    // Info Card
    private let infoCard        = UIView()
    private let eventTitleLabel = UILabel()
    private let dateLbl         = UILabel()
    private let locationLbl     = UILabel()
    private let categoryLbl     = UILabel()
    private let durationLbl     = UILabel()
    private let priceLbl        = UILabel()
    private let foodLbl         = UILabel()

    // Analytics Card
    private let analyticsCard = UIView()
    private let ticketsLabel  = UILabel()
    private let revenueLabel  = UILabel()

    // About Card
    private let aboutCard         = UIView()
    private let descLabel         = UILabel()
    private let instructionsLabel = UILabel()

    // Footer
    private let footerView   = UIView()
    private let deleteButton = UIButton(type: .custom)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupHeader()
        setupFooter()
        setupScrollView()
        buildPosterCard()
        buildInfoCard()
        buildAnalyticsCard()
        buildAboutCard()
        populateFields()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        populateFields()
        fetchStats()
    }

    // MARK: - Header

    private func setupHeader() {
        headerView.backgroundColor = .white
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)

        let cfg = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        backButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: cfg), for: .normal)
        backButton.tintColor = .black
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        headerView.addSubview(backButton)

        titleLabel.text = "Event Management"
        titleLabel.font = .boldSystemFont(ofSize: 30)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)

        // Small pencil edit button — top right
        let editCfg = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        editButton.setImage(UIImage(systemName: "pencil", withConfiguration: editCfg), for: .normal)
        editButton.tintColor = appPurple
        editButton.translatesAutoresizingMaskIntoConstraints = false
        editButton.addTarget(self, action: #selector(editTapped), for: .touchUpInside)
        headerView.addSubview(editButton)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            backButton.topAnchor.constraint(equalTo: headerView.topAnchor),
            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            editButton.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            editButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            editButton.widthAnchor.constraint(equalToConstant: 44),
            editButton.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -10),
        ])
    }

    // MARK: - Footer

    private func setupFooter() {
        footerView.backgroundColor = .white
        footerView.translatesAutoresizingMaskIntoConstraints = false

        let sep = UIView()
        sep.backgroundColor = .clear
        sep.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(sep)

        deleteButton.setTitle("Delete Event", for: .normal)
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        deleteButton.layer.cornerRadius = 25
        deleteButton.clipsToBounds = true
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        footerView.addSubview(deleteButton)

        view.addSubview(footerView)

        NSLayoutConstraint.activate([
            footerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            sep.topAnchor.constraint(equalTo: footerView.topAnchor),
            sep.leadingAnchor.constraint(equalTo: footerView.leadingAnchor),
            sep.trailingAnchor.constraint(equalTo: footerView.trailingAnchor),
            sep.heightAnchor.constraint(equalToConstant: 1),

            deleteButton.topAnchor.constraint(equalTo: footerView.topAnchor, constant: 12),
            deleteButton.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 40),
            deleteButton.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -40),
            deleteButton.heightAnchor.constraint(equalToConstant: 50),
            deleteButton.bottomAnchor.constraint(equalTo: footerView.bottomAnchor, constant: -12),
        ])
    }

    // MARK: - Scroll View

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerView.topAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 8),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),
        ])
    }

    // MARK: - Poster Card

    private func buildPosterCard() {
        posterCard.backgroundColor = cardBg
        posterCard.layer.cornerRadius = 16
        posterCard.clipsToBounds = true
        posterCard.translatesAutoresizingMaskIntoConstraints = false

        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true
        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        posterCard.addSubview(posterImageView)

        posterPlaceholder.backgroundColor = UIColor(white: 0.88, alpha: 1)
        posterPlaceholder.translatesAutoresizingMaskIntoConstraints = false

        let placeholderIcon = UIImageView(image: UIImage(systemName: "photo"))
        placeholderIcon.tintColor = .lightGray
        placeholderIcon.contentMode = .scaleAspectFit
        placeholderIcon.translatesAutoresizingMaskIntoConstraints = false
        posterPlaceholder.addSubview(placeholderIcon)
        posterCard.addSubview(posterPlaceholder)

        NSLayoutConstraint.activate([
            posterCard.heightAnchor.constraint(equalToConstant: 180),

            posterImageView.topAnchor.constraint(equalTo: posterCard.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: posterCard.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: posterCard.trailingAnchor),
            posterImageView.bottomAnchor.constraint(equalTo: posterCard.bottomAnchor),

            posterPlaceholder.topAnchor.constraint(equalTo: posterCard.topAnchor),
            posterPlaceholder.leadingAnchor.constraint(equalTo: posterCard.leadingAnchor),
            posterPlaceholder.trailingAnchor.constraint(equalTo: posterCard.trailingAnchor),
            posterPlaceholder.bottomAnchor.constraint(equalTo: posterCard.bottomAnchor),

            placeholderIcon.centerXAnchor.constraint(equalTo: posterPlaceholder.centerXAnchor),
            placeholderIcon.centerYAnchor.constraint(equalTo: posterPlaceholder.centerYAnchor),
            placeholderIcon.widthAnchor.constraint(equalToConstant: 48),
            placeholderIcon.heightAnchor.constraint(equalToConstant: 48),
        ])

        contentStack.addArrangedSubview(posterCard)
    }

    // MARK: - Info Card

    private func buildInfoCard() {
        infoCard.backgroundColor = cardBg
        infoCard.layer.cornerRadius = 16
        infoCard.translatesAutoresizingMaskIntoConstraints = false

        eventTitleLabel.font = .boldSystemFont(ofSize: 20)
        eventTitleLabel.textColor = .black
        eventTitleLabel.numberOfLines = 0
        eventTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        infoCard.addSubview(eventTitleLabel)

        let rows: [(UILabel, String)] = [
            (dateLbl,     "calendar"),
            (locationLbl, "location.fill"),
            (categoryLbl, "tag.fill"),
            (durationLbl, "clock.fill"),
            (priceLbl,    "indianrupeesign.circle.fill"),
            (foodLbl,     "fork.knife"),
        ]

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false

        for (lbl, iconName) in rows {
            stack.addArrangedSubview(buildInfoRow(label: lbl, icon: iconName))
        }

        infoCard.addSubview(stack)

        NSLayoutConstraint.activate([
            eventTitleLabel.topAnchor.constraint(equalTo: infoCard.topAnchor, constant: 16),
            eventTitleLabel.leadingAnchor.constraint(equalTo: infoCard.leadingAnchor, constant: 16),
            eventTitleLabel.trailingAnchor.constraint(equalTo: infoCard.trailingAnchor, constant: -16),

            stack.topAnchor.constraint(equalTo: eventTitleLabel.bottomAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: infoCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: infoCard.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: infoCard.bottomAnchor, constant: -16),
        ])

        contentStack.addArrangedSubview(infoCard)
    }

    private func buildInfoRow(label: UILabel, icon: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let cfg = UIImage.SymbolConfiguration(pointSize: 15, weight: .medium)
        let imgView = UIImageView(image: UIImage(systemName: icon, withConfiguration: cfg))
        imgView.tintColor = appPurple
        imgView.contentMode = .scaleAspectFit
        imgView.translatesAutoresizingMaskIntoConstraints = false

        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(white: 0.35, alpha: 1)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(imgView)
        container.addSubview(label)

        NSLayoutConstraint.activate([
            imgView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            imgView.centerYAnchor.constraint(equalTo: label.centerYAnchor),
            imgView.widthAnchor.constraint(equalToConstant: 18),
            imgView.heightAnchor.constraint(equalToConstant: 18),

            label.leadingAnchor.constraint(equalTo: imgView.trailingAnchor, constant: 8),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.topAnchor.constraint(equalTo: container.topAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])

        return container
    }

    // MARK: - Analytics Card

    private func buildAnalyticsCard() {
        analyticsCard.backgroundColor = cardBg
        analyticsCard.layer.cornerRadius = 16
        analyticsCard.translatesAutoresizingMaskIntoConstraints = false

        let sectionTitle = UILabel()
        sectionTitle.text = "Analytics"
        sectionTitle.font = .boldSystemFont(ofSize: 17)
        sectionTitle.textColor = .black
        sectionTitle.translatesAutoresizingMaskIntoConstraints = false
        analyticsCard.addSubview(sectionTitle)

        let hStack = UIStackView()
        hStack.axis = .horizontal
        hStack.distribution = .fillEqually
        hStack.spacing = 12
        hStack.translatesAutoresizingMaskIntoConstraints = false
        analyticsCard.addSubview(hStack)

        hStack.addArrangedSubview(buildStatBox(icon: "ticket.fill",     valueLabel: ticketsLabel, subtitle: "Tickets Booked"))
        hStack.addArrangedSubview(buildStatBox(icon: "indianrupeesign", valueLabel: revenueLabel,  subtitle: "Revenue"))

        NSLayoutConstraint.activate([
            sectionTitle.topAnchor.constraint(equalTo: analyticsCard.topAnchor, constant: 16),
            sectionTitle.leadingAnchor.constraint(equalTo: analyticsCard.leadingAnchor, constant: 16),

            hStack.topAnchor.constraint(equalTo: sectionTitle.bottomAnchor, constant: 12),
            hStack.leadingAnchor.constraint(equalTo: analyticsCard.leadingAnchor, constant: 16),
            hStack.trailingAnchor.constraint(equalTo: analyticsCard.trailingAnchor, constant: -16),
            hStack.bottomAnchor.constraint(equalTo: analyticsCard.bottomAnchor, constant: -16),
        ])

        contentStack.addArrangedSubview(analyticsCard)
    }

    private func buildStatBox(icon: String, valueLabel: UILabel, subtitle: String) -> UIView {
        let box = UIView()
        box.backgroundColor = .white
        box.layer.cornerRadius = 12
        box.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = appPurple
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        valueLabel.text = "-"
        valueLabel.font = .boldSystemFont(ofSize: 24)
        valueLabel.textColor = appPurple
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        let subLbl = UILabel()
        subLbl.text = subtitle
        subLbl.font = .systemFont(ofSize: 12)
        subLbl.textColor = .gray
        subLbl.textAlignment = .center
        subLbl.translatesAutoresizingMaskIntoConstraints = false

        [iconView, valueLabel, subLbl].forEach { box.addSubview($0) }

        NSLayoutConstraint.activate([
            iconView.topAnchor.constraint(equalTo: box.topAnchor, constant: 14),
            iconView.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),

            valueLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 6),
            valueLabel.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -8),

            subLbl.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 4),
            subLbl.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 8),
            subLbl.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -8),
            subLbl.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -14),
        ])

        return box
    }

    // MARK: - About Card

    private func buildAboutCard() {
        aboutCard.backgroundColor = cardBg
        aboutCard.layer.cornerRadius = 16
        aboutCard.translatesAutoresizingMaskIntoConstraints = false

        let sectionTitle = UILabel()
        sectionTitle.text = "About Event"
        sectionTitle.font = .boldSystemFont(ofSize: 17)
        sectionTitle.textColor = .black
        sectionTitle.translatesAutoresizingMaskIntoConstraints = false
        aboutCard.addSubview(sectionTitle)

        descLabel.font = .systemFont(ofSize: 14)
        descLabel.textColor = UIColor(white: 0.35, alpha: 1)
        descLabel.numberOfLines = 0
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        aboutCard.addSubview(descLabel)

        let instrTitle = UILabel()
        instrTitle.text = "Instructions"
        instrTitle.font = .boldSystemFont(ofSize: 15)
        instrTitle.textColor = .black
        instrTitle.translatesAutoresizingMaskIntoConstraints = false
        aboutCard.addSubview(instrTitle)

        instructionsLabel.font = .systemFont(ofSize: 14)
        instructionsLabel.textColor = UIColor(white: 0.35, alpha: 1)
        instructionsLabel.numberOfLines = 0
        instructionsLabel.translatesAutoresizingMaskIntoConstraints = false
        aboutCard.addSubview(instructionsLabel)

        NSLayoutConstraint.activate([
            sectionTitle.topAnchor.constraint(equalTo: aboutCard.topAnchor, constant: 16),
            sectionTitle.leadingAnchor.constraint(equalTo: aboutCard.leadingAnchor, constant: 16),
            sectionTitle.trailingAnchor.constraint(equalTo: aboutCard.trailingAnchor, constant: -16),

            descLabel.topAnchor.constraint(equalTo: sectionTitle.bottomAnchor, constant: 8),
            descLabel.leadingAnchor.constraint(equalTo: aboutCard.leadingAnchor, constant: 16),
            descLabel.trailingAnchor.constraint(equalTo: aboutCard.trailingAnchor, constant: -16),

            instrTitle.topAnchor.constraint(equalTo: descLabel.bottomAnchor, constant: 14),
            instrTitle.leadingAnchor.constraint(equalTo: aboutCard.leadingAnchor, constant: 16),
            instrTitle.trailingAnchor.constraint(equalTo: aboutCard.trailingAnchor, constant: -16),

            instructionsLabel.topAnchor.constraint(equalTo: instrTitle.bottomAnchor, constant: 8),
            instructionsLabel.leadingAnchor.constraint(equalTo: aboutCard.leadingAnchor, constant: 16),
            instructionsLabel.trailingAnchor.constraint(equalTo: aboutCard.trailingAnchor, constant: -16),
            instructionsLabel.bottomAnchor.constraint(equalTo: aboutCard.bottomAnchor, constant: -16),
        ])

        contentStack.addArrangedSubview(aboutCard)
    }

    // MARK: - Populate

    private func populateFields() {
        guard let event = eventData else { return }

        if let urlStr = event.imageURL, let url = URL(string: urlStr) {
            posterPlaceholder.isHidden = true
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                guard let self, let data = data, let img = UIImage(data: data) else { return }
                DispatchQueue.main.async { self.posterImageView.image = img }
            }.resume()
        } else {
            posterPlaceholder.isHidden = false
        }

        eventTitleLabel.text = event.title

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy • HH:mm"
        dateLbl.text = event.date.map { formatter.string(from: $0) } ?? "Date TBD"

        locationLbl.text = event.location?.capitalized ?? "Location TBD"
        categoryLbl.text = event.category ?? "General"
        durationLbl.text = event.duration ?? "-"

        if (event.hasVip ?? false), let vipPrice = event.vipPrice {
            priceLbl.text = "₹\(event.price) regular  ₹\(vipPrice) VIP"
        } else {
            priceLbl.text = "₹\(event.price) per ticket"
        }

        foodLbl.text = (event.foodIncluded ?? false) ? "Food included" : "No food provided"

        descLabel.text = (event.description?.isEmpty == false)
            ? event.description
            : "No description provided."

        instructionsLabel.text = (event.instructions?.isEmpty == false)
            ? event.instructions
            : "No special instructions."
    }

    private func fetchStats() {
        guard let eventId = eventData?.id else { return }
        Task {
            do {
                let bookings = try await SupabaseManager.shared.fetchOrganiserBookings()
                let eventBookings = bookings.filter { $0.eventId == eventId }
                let ticketsSold  = eventBookings.reduce(0) { $0 + $1.numberOfTickets }
                let totalRevenue = eventBookings.reduce(0) { $0 + $1.totalPrice }
                await MainActor.run {
                    self.ticketsLabel.text = "\(ticketsSold)"
                    self.revenueLabel.text = "₹\(totalRevenue)"
                }
            } catch {
                print("Stats fetch error: \(error)")
            }
        }
    }

    // MARK: - Actions

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func editTapped() {
        let editVC = EditEventViewController()
        editVC.eventData = eventData
        editVC.delegate = self
        navigationController?.pushViewController(editVC, animated: true)
    }

    @objc private func deleteTapped() {
        let title = eventData?.title ?? "this event"
        let alert = UIAlertController(
            title: "Delete Event",
            message: "Are you sure you want to delete \"\(title)\"? This action cannot be undone.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.performDelete()
        })
        present(alert, animated: true)
    }

    private func performDelete() {
        guard let event = eventData, let eventId = event.id else { return }

        let loadingAlert = UIAlertController(title: nil, message: "Deleting event...", preferredStyle: .alert)
        let spinner = UIActivityIndicatorView(frame: CGRect(x: 10, y: 5, width: 50, height: 50))
        spinner.hidesWhenStopped = true
        spinner.style = .medium
        spinner.startAnimating()
        loadingAlert.view.addSubview(spinner)
        present(loadingAlert, animated: true)

        Task {
            do {
                try await SupabaseManager.shared.deleteEvent(eventId: eventId)
                await MainActor.run {
                    loadingAlert.dismiss(animated: true) {
                        let success = UIAlertController(
                            title: "Deleted",
                            message: "The event has been successfully deleted.",
                            preferredStyle: .alert
                        )
                        success.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                            self?.navigationController?.popViewController(animated: true)
                        })
                        self.present(success, animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    loadingAlert.dismiss(animated: true) {
                        let errAlert = UIAlertController(
                            title: "Error",
                            message: "Failed to delete event: \(error.localizedDescription)",
                            preferredStyle: .alert
                        )
                        errAlert.addAction(UIAlertAction(title: "OK", style: .default))
                        self.present(errAlert, animated: true)
                    }
                }
            }
        }
    }
}

// MARK: - EditEventDelegate

extension EventManagementViewController: EditEventDelegate {
    func didUpdateEvent(_ event: SupaEvent) {
        self.eventData = event
        DispatchQueue.main.async {
            self.populateFields()
        }
    }
}
