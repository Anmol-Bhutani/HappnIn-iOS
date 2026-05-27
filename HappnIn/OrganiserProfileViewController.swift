//
//  OrganiserProfileViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani
//

import UIKit
import Supabase
import Auth

class OrganiserProfileViewController: UIViewController {

    // MARK: - UI Elements
    private let appPurple = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = .black
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Profile"
        lbl.font = UIFont.boldSystemFont(ofSize: 30)
        lbl.textColor = .black
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        iv.layer.cornerRadius = 70
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let personIconOverlay: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "person.circle", withConfiguration: UIImage.SymbolConfiguration(scale: .large))
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let editProfileButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Edit Profile", for: .normal)
        btn.setTitleColor(.black, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let nameLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.boldSystemFont(ofSize: 23)
        lbl.textColor = .black
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let emailLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 15)
        lbl.textColor = UIColor(white: 0.4, alpha: 1)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private func makeMenuRow(icon: String, title: String) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        let img = UIImage(systemName: icon, withConfiguration: config)?.withRenderingMode(.alwaysOriginal)
            .withTintColor(appPurple)
        btn.setImage(img, for: .normal)
        btn.setTitle("  \(title)", for: .normal)
        btn.setTitleColor(.black, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        btn.contentHorizontalAlignment = .left
        btn.backgroundColor = UIColor(white: 0.975, alpha: 1)
        btn.contentEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 44)
        return btn
    }

    private lazy var eventsAndTicketsButton = makeMenuRow(icon: "ticket", title: "Events")
    private lazy var requestPayoutButton = makeMenuRow(icon: "indianrupeesign.circle", title: "Request Payout")
    private lazy var bankDetailsButton = makeMenuRow(icon: "building.columns", title: "Bank Details")
    private lazy var settingsButton = makeMenuRow(icon: "gearshape", title: "Settings")
    private lazy var helpCentreButton = makeMenuRow(icon: "questionmark.circle", title: "Help Centre")

    private func makeChevron() -> UIImageView {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "chevron.right")?.withTintColor(UIColor(white: 0.6, alpha: 1), renderingMode: .alwaysOriginal)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }

    private lazy var eventsChevron = makeChevron()
    private lazy var payoutChevron = makeChevron()
    private lazy var bankChevron = makeChevron()
    private lazy var settingsChevron = makeChevron()
    private lazy var helpChevron = makeChevron()

    private let menuCardView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(white: 1.0, alpha: 1)
        v.layer.cornerRadius = 12
        v.clipsToBounds = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private func makeSeparator() -> UIView {
        let v = UIView()
        v.backgroundColor = UIColor(white: 0.88, alpha: 1)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }

    private func makePurpleButton(title: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        btn.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        btn.layer.cornerRadius = 25
        btn.clipsToBounds = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        sv.alwaysBounceVertical = true
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let footerDivider: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private lazy var logoutButton = makePurpleButton(title: "Logout")
    private lazy var deleteAccountButton = makePurpleButton(title: "Delete Account")
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupLayout()
        loadOrganiserData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadOrganiserData()
    }

    // MARK: - Layout
    private func setupLayout() {
        let safe = view.safeAreaLayoutGuide

        // ── Fixed header (back button + title) ──────────────────────────────
        view.addSubview(backButton)
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
        ])

        // ── Fixed footer (divider + logout + delete) ─────────────────────────
        view.addSubview(footerDivider)
        view.addSubview(logoutButton)
        view.addSubview(deleteAccountButton)

        NSLayoutConstraint.activate([
            deleteAccountButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 40),
            deleteAccountButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -40),
            deleteAccountButton.heightAnchor.constraint(equalToConstant: 50),
            deleteAccountButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),

            logoutButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 40),
            logoutButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -40),
            logoutButton.heightAnchor.constraint(equalToConstant: 50),
            logoutButton.bottomAnchor.constraint(equalTo: deleteAccountButton.topAnchor, constant: -12),

            footerDivider.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerDivider.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footerDivider.heightAnchor.constraint(equalToConstant: 1),
            footerDivider.bottomAnchor.constraint(equalTo: logoutButton.topAnchor, constant: -16),
        ])

        // ── Scrollable middle content ────────────────────────────────────────
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            scrollView.bottomAnchor.constraint(equalTo: footerDivider.topAnchor),

            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])

        // Build scroll content
        profileImageView.addSubview(personIconOverlay)

        let sep1 = makeSeparator()
        let sep2 = makeSeparator()
        let sep3 = makeSeparator()
        let sep4 = makeSeparator()

        for v in [profileImageView, editProfileButton,
                  nameLabel, emailLabel, menuCardView] as [UIView] {
            contentView.addSubview(v)
        }

        for v in [eventsAndTicketsButton, eventsChevron,
                  sep1,
                  requestPayoutButton, payoutChevron,
                  sep2,
                  bankDetailsButton, bankChevron,
                  sep3,
                  settingsButton, settingsChevron,
                  sep4,
                  helpCentreButton, helpChevron] as [UIView] {
            menuCardView.addSubview(v)
        }

        NSLayoutConstraint.activate([
            // Person icon inside profile image
            personIconOverlay.centerXAnchor.constraint(equalTo: profileImageView.centerXAnchor),
            personIconOverlay.centerYAnchor.constraint(equalTo: profileImageView.centerYAnchor),
            personIconOverlay.widthAnchor.constraint(equalToConstant: 50),
            personIconOverlay.heightAnchor.constraint(equalToConstant: 50),

            // Profile image
            profileImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            profileImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            profileImageView.widthAnchor.constraint(equalToConstant: 140),
            profileImageView.heightAnchor.constraint(equalToConstant: 140),

            // Edit Profile button
            editProfileButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            editProfileButton.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 12),

            // Name label
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            nameLabel.topAnchor.constraint(equalTo: editProfileButton.bottomAnchor, constant: 12),

            // Email label
            emailLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            emailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),

            // Menu card
            menuCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            menuCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            menuCardView.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 24),
            menuCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),

            // Events row
            eventsAndTicketsButton.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor),
            eventsAndTicketsButton.topAnchor.constraint(equalTo: menuCardView.topAnchor),
            eventsAndTicketsButton.heightAnchor.constraint(equalToConstant: 50),
            eventsAndTicketsButton.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor),
            eventsChevron.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            eventsChevron.centerYAnchor.constraint(equalTo: eventsAndTicketsButton.centerYAnchor),
            eventsChevron.widthAnchor.constraint(equalToConstant: 14),
            eventsChevron.heightAnchor.constraint(equalToConstant: 20),

            // Separator 1
            sep1.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor, constant: 16),
            sep1.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            sep1.topAnchor.constraint(equalTo: eventsAndTicketsButton.bottomAnchor),
            sep1.heightAnchor.constraint(equalToConstant: 1),

            // Request Payout row
            requestPayoutButton.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor),
            requestPayoutButton.topAnchor.constraint(equalTo: sep1.bottomAnchor),
            requestPayoutButton.heightAnchor.constraint(equalToConstant: 50),
            requestPayoutButton.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor),
            payoutChevron.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            payoutChevron.centerYAnchor.constraint(equalTo: requestPayoutButton.centerYAnchor),
            payoutChevron.widthAnchor.constraint(equalToConstant: 14),
            payoutChevron.heightAnchor.constraint(equalToConstant: 20),

            // Separator 2
            sep2.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor, constant: 16),
            sep2.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            sep2.topAnchor.constraint(equalTo: requestPayoutButton.bottomAnchor),
            sep2.heightAnchor.constraint(equalToConstant: 1),

            // Bank Details row
            bankDetailsButton.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor),
            bankDetailsButton.topAnchor.constraint(equalTo: sep2.bottomAnchor),
            bankDetailsButton.heightAnchor.constraint(equalToConstant: 50),
            bankDetailsButton.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor),
            bankChevron.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            bankChevron.centerYAnchor.constraint(equalTo: bankDetailsButton.centerYAnchor),
            bankChevron.widthAnchor.constraint(equalToConstant: 14),
            bankChevron.heightAnchor.constraint(equalToConstant: 20),

            // Separator 3
            sep3.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor, constant: 16),
            sep3.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            sep3.topAnchor.constraint(equalTo: bankDetailsButton.bottomAnchor),
            sep3.heightAnchor.constraint(equalToConstant: 1),

            // Settings row
            settingsButton.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor),
            settingsButton.topAnchor.constraint(equalTo: sep3.bottomAnchor),
            settingsButton.heightAnchor.constraint(equalToConstant: 50),
            settingsButton.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor),
            settingsChevron.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            settingsChevron.centerYAnchor.constraint(equalTo: settingsButton.centerYAnchor),
            settingsChevron.widthAnchor.constraint(equalToConstant: 14),
            settingsChevron.heightAnchor.constraint(equalToConstant: 20),

            // Separator 4
            sep4.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor, constant: 16),
            sep4.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            sep4.topAnchor.constraint(equalTo: settingsButton.bottomAnchor),
            sep4.heightAnchor.constraint(equalToConstant: 1),

            // Help Centre row
            helpCentreButton.leadingAnchor.constraint(equalTo: menuCardView.leadingAnchor),
            helpCentreButton.topAnchor.constraint(equalTo: sep4.bottomAnchor),
            helpCentreButton.heightAnchor.constraint(equalToConstant: 50),
            helpCentreButton.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor),
            helpChevron.trailingAnchor.constraint(equalTo: menuCardView.trailingAnchor, constant: -16),
            helpChevron.centerYAnchor.constraint(equalTo: helpCentreButton.centerYAnchor),
            helpChevron.widthAnchor.constraint(equalToConstant: 14),
            helpChevron.heightAnchor.constraint(equalToConstant: 20),

            // Card bottom
            helpCentreButton.bottomAnchor.constraint(equalTo: menuCardView.bottomAnchor),
        ])

        // Wire up actions
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        editProfileButton.addTarget(self, action: #selector(editProfileButtonTapped), for: .touchUpInside)
        eventsAndTicketsButton.addTarget(self, action: #selector(eventsAndTicketsButtonTapped), for: .touchUpInside)
        requestPayoutButton.addTarget(self, action: #selector(requestPayoutButtonTapped), for: .touchUpInside)
        bankDetailsButton.addTarget(self, action: #selector(bankDetailsButtonTapped), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(settingsButtonTapped), for: .touchUpInside)
        helpCentreButton.addTarget(self, action: #selector(helpCentreButtonTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutButtonTapped), for: .touchUpInside)
        deleteAccountButton.addTarget(self, action: #selector(deleteAccountButtonTapped), for: .touchUpInside)
    }

    // MARK: - Data
    private func loadOrganiserData() {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            nameLabel.text = "Guest Organiser"
            emailLabel.text = "Sign in to manage events"
            setupGuestProfileUI()
        } else if let user = SupabaseManager.shared.client.auth.currentUser {
            let metadata = user.userMetadata
            nameLabel.text = metadata["full_name"]?.stringValue ?? "Organiser"
            emailLabel.text = user.email ?? "Unknown Email"
            loadProfilePhoto()
        } else {
            nameLabel.text = "Organiser"
            emailLabel.text = "Not logged in"
        }
    }
    
    private func setupGuestProfileUI() {
        editProfileButton.isHidden = true
        logoutButton.setTitle("Sign In / Sign Up", for: .normal)
        logoutButton.removeTarget(nil, action: nil, for: .allEvents)
        logoutButton.addTarget(self, action: #selector(redirectToSignIn), for: .touchUpInside)
        deleteAccountButton.isHidden = true
    }

    @objc private func redirectToSignIn() {
        UserDefaults.standard.set(false, forKey: "isGuest")
        UserDefaults.standard.removeObject(forKey: "userRole")
        navigateToRoleSelection()
    }

    private func navigateToRoleSelection() {
        if let sceneDelegate = UIApplication.shared.connectedScenes
            .first?.delegate as? SceneDelegate,
           let window = sceneDelegate.window {
            let sb = UIStoryboard(name: "Main", bundle: nil)
            if let roleVC = sb.instantiateInitialViewController() {
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
                    window.rootViewController = roleVC
                }
            }
        }
    }

    // MARK: - Profile Photo
    private func loadProfilePhoto() {
        guard let user = SupabaseManager.shared.client.auth.currentUser else {
            showDefaultProfileIcon()
            return
        }

        let localPhotoKey = "profilePhotoPath_\(user.id)"
        if let photoPath = UserDefaults.standard.string(forKey: localPhotoKey),
           let image = loadProfileImage(photoPath) {
            profileImageView.image = image
            profileImageView.contentMode = .scaleAspectFill
            profileImageView.backgroundColor = .clear
            personIconOverlay.isHidden = true
        } else {
            showDefaultProfileIcon()

            // Try fetching from Supabase if not cached
            guard let urlString = user.userMetadata["avatar_url"]?.stringValue,
                  let photoURL = URL(string: urlString) else { return }

            Task {
                do {
                    let (data, _) = try await URLSession.shared.data(from: photoURL)
                    if let _ = UIImage(data: data) {
                        let fileName = "profilePhoto_\(user.id).jpg"
                        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        try? data.write(to: docs.appendingPathComponent(fileName))
                        UserDefaults.standard.set(fileName, forKey: localPhotoKey)
                        await MainActor.run { self.loadProfilePhoto() }
                    }
                } catch {
                    print("⚠️ Failed to load organiser photo: \(error)")
                }
            }
        }
    }

    private func loadProfileImage(_ fileName: String) -> UIImage? {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let path = docs.appendingPathComponent(fileName).path
        return FileManager.default.fileExists(atPath: path) ? UIImage(contentsOfFile: path) : nil
    }

    private func showDefaultProfileIcon() {
        profileImageView.image = nil
        profileImageView.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        personIconOverlay.isHidden = false
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func editProfileButtonTapped() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let editVC = sb.instantiateViewController(withIdentifier: "EditProfile-01-ID")
        navigationController?.pushViewController(editVC, animated: true)
    }

    @objc private func eventsAndTicketsButtonTapped() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let myEventsVC = sb.instantiateViewController(withIdentifier: "OrganiserMyEvents-01-ID")
        navigationController?.pushViewController(myEventsVC, animated: true)
    }

    @objc private func requestPayoutButtonTapped() {
        navigationController?.pushViewController(RequestPayoutViewController(), animated: true)
    }

    @objc private func bankDetailsButtonTapped() {
        navigationController?.pushViewController(OrganiserBankDetailsViewController(), animated: true)
    }

    @objc private func settingsButtonTapped() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let settingsVC = sb.instantiateViewController(withIdentifier: "SettingsViewController")
        navigationController?.pushViewController(settingsVC, animated: true)
    }

    @objc private func helpCentreButtonTapped() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let helpVC = sb.instantiateViewController(withIdentifier: "HelpCenterViewController")
        navigationController?.pushViewController(helpVC, animated: true)
    }

    @objc private func logoutButtonTapped() {
        let isGuest = UserDefaults.standard.bool(forKey: "isGuest")
        if isGuest {
            UserDefaults.standard.removeObject(forKey: "isGuest")
            UserDefaults.standard.removeObject(forKey: "userEmail")
            UserDefaults.standard.removeObject(forKey: "userRole")
            navigateToRoleSelection()
            return
        }

        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            Task {
                do {
                    try await SupabaseManager.shared.signOut()
                    await MainActor.run {
                        UserDefaults.standard.removeObject(forKey: "isLoggedIn")
                        UserDefaults.standard.removeObject(forKey: "userEmail")
                        UserDefaults.standard.removeObject(forKey: "userRole")
                        self?.navigateToRoleSelection()
                    }
                } catch {
                    await MainActor.run {
                        let errorAlert = UIAlertController(title: "Error", message: "Failed to logout: \(error.localizedDescription)", preferredStyle: .alert)
                        errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                        self?.present(errorAlert, animated: true)
                    }
                }
            }
        })
        present(alert, animated: true)
    }

    @objc private func deleteAccountButtonTapped() {
        let alert = UIAlertController(title: "Delete Account", message: "Are you sure you want to delete your account? This action cannot be undone.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            let confirmAlert = UIAlertController(title: "Final Confirmation", message: "This will permanently delete your account and all associated data.", preferredStyle: .alert)
            confirmAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            confirmAlert.addAction(UIAlertAction(title: "Delete Permanently", style: .destructive) { _ in
                Task {
                    do {
                        try await SupabaseManager.shared.deleteAccount()
                        await MainActor.run {
                            UserDefaults.standard.set(false, forKey: "isLoggedIn")
                            UserDefaults.standard.removeObject(forKey: "userRole")
                            self?.navigateToRoleSelection()
                        }
                    } catch {
                        await MainActor.run {
                            let errorAlert = UIAlertController(title: "Error", message: "Failed to delete account.", preferredStyle: .alert)
                            errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                            self?.present(errorAlert, animated: true)
                        }
                    }
                }
            })
            self?.present(confirmAlert, animated: true)
        })
        present(alert, animated: true)
    }
}
