//
//  SettingsViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 10/12/25.
//

import UIKit
import UserNotifications

class SettingsViewController: UIViewController {
    private enum SettingsKeys {
        static let pushNotificationsEnabled = "pushNotificationsEnabled"
        static let emailNotificationsEnabled = "emailNotificationsEnabled"
        static let remindersEnabled = "remindersEnabled"
        static let hasLaunchedBefore = "hasLaunchedBefore"
    }
    
    // MARK: - IBOutlets
    @IBOutlet weak var pushNotificationsSwitch: UISwitch!
    @IBOutlet weak var emailNotificationsSwitch: UISwitch!
    @IBOutlet weak var remindersSwitch: UISwitch!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var resetPasswordButton: UIButton?
    @IBOutlet weak var resetPasswordChevron: UIImageView?
    
    // Container for card styling
    private let settingsCard = UIView()
    private var settingsCardBottomToResetConstraint: NSLayoutConstraint?
    private var settingsCardBottomToRemindersConstraint: NSLayoutConstraint?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSettingsCard()
        setupScrollView()
        loadSettings()
        syncPushToggleWithSystemPermission()
        updateGuestUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateGuestUI()
        // Re-enable all buttons when returning to this screen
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
    
    // MARK: - Setup
    private func setupSettingsCard() {
        // Find the content view in the scroll view
        guard let contentView = scrollView.subviews.first else { return }
        
        // Set background color of the main view (behind the card)
        view.backgroundColor = UIColor(white: 0.98, alpha: 1)
        
        // Configure the card container
        settingsCard.backgroundColor = .white
        settingsCard.layer.cornerRadius = 20
        settingsCard.layer.shadowColor = UIColor.black.cgColor
        settingsCard.layer.shadowOffset = CGSize(width: 0, height: 4)
        settingsCard.layer.shadowRadius = 15
        settingsCard.layer.shadowOpacity = 0.1
        settingsCard.layer.borderWidth = 1
        settingsCard.layer.borderColor = UIColor(white: 0.9, alpha: 1).cgColor
        settingsCard.translatesAutoresizingMaskIntoConstraints = false
        
        // Make content view background transparent  
        contentView.backgroundColor = .clear
        
        // Insert the card as the first subview so it appears behind the settings elements
        contentView.insertSubview(settingsCard, at: 0)
        
        // Find reset row controls in case outlets are not connected
        var fallbackResetPasswordButton: UIButton?
        var fallbackResetPasswordChevron: UIImageView?
        for subview in contentView.subviews {
            if let button = subview as? UIButton, button.titleLabel?.text == "Reset Password" {
                fallbackResetPasswordButton = button
            }
            if let imageView = subview as? UIImageView, imageView != settingsCard {
                fallbackResetPasswordChevron = imageView
            }
        }

        if self.resetPasswordButton == nil {
            self.resetPasswordButton = fallbackResetPasswordButton
        }
        if self.resetPasswordChevron == nil {
            self.resetPasswordChevron = fallbackResetPasswordChevron
        }
        
        // Set constraints for the card to wrap content nicely
        NSLayoutConstraint.activate([
            settingsCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            settingsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            settingsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20)
        ])

        if let resetButton = self.resetPasswordButton {
            settingsCardBottomToResetConstraint = settingsCard.bottomAnchor.constraint(equalTo: resetButton.bottomAnchor, constant: 16)
        }
        settingsCardBottomToRemindersConstraint = settingsCard.bottomAnchor.constraint(equalTo: remindersSwitch.bottomAnchor, constant: 24)

        // Default to full card; updateGuestUI() will switch this for guests.
        settingsCardBottomToResetConstraint?.isActive = true
        if settingsCardBottomToResetConstraint == nil {
            // Hard fallback if reset row wasn't found
            settingsCardBottomToRemindersConstraint?.isActive = true
        }
    }
    private func setupScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
    }
    private func loadSettings() {
        // If this is the first time, set and persist defaults to true
        if !UserDefaults.standard.bool(forKey: SettingsKeys.hasLaunchedBefore) {
            pushNotificationsSwitch.isOn = true
            emailNotificationsSwitch.isOn = true
            remindersSwitch.isOn = true
            UserDefaults.standard.set(true, forKey: SettingsKeys.pushNotificationsEnabled)
            UserDefaults.standard.set(true, forKey: SettingsKeys.emailNotificationsEnabled)
            UserDefaults.standard.set(true, forKey: SettingsKeys.remindersEnabled)
            UserDefaults.standard.set(true, forKey: SettingsKeys.hasLaunchedBefore)
            return
        }

        // Load settings from UserDefaults for normal launches
        pushNotificationsSwitch.isOn = UserDefaults.standard.bool(forKey: SettingsKeys.pushNotificationsEnabled)
        emailNotificationsSwitch.isOn = UserDefaults.standard.bool(forKey: SettingsKeys.emailNotificationsEnabled)
        remindersSwitch.isOn = UserDefaults.standard.bool(forKey: SettingsKeys.remindersEnabled)
    }

    private func updateGuestUI() {
        let isGuest = UserDefaults.standard.bool(forKey: "isGuest")

        resetPasswordButton?.isHidden = isGuest
        resetPasswordButton?.isEnabled = !isGuest
        resetPasswordChevron?.isHidden = isGuest

        // Shrink card when reset row is hidden for guests.
        settingsCardBottomToResetConstraint?.isActive = !isGuest
        settingsCardBottomToRemindersConstraint?.isActive = isGuest

        if isGuest {
            scrollView.layoutIfNeeded()
        }
    }

    private func syncPushToggleWithSystemPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                // If user denied permission at system level, force app toggle OFF to prevent false ON state.
                if settings.authorizationStatus == .denied {
                    self.pushNotificationsSwitch.isOn = false
                    UserDefaults.standard.set(false, forKey: SettingsKeys.pushNotificationsEnabled)
                }
            }
        }
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func pushNotificationsSwitchChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: SettingsKeys.pushNotificationsEnabled)
        
        if sender.isOn {
            // Request notification permission
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
                if granted {
                    UserDefaults.standard.set(true, forKey: SettingsKeys.pushNotificationsEnabled)
                } else {
                    DispatchQueue.main.async {
                        sender.isOn = false
                        UserDefaults.standard.set(false, forKey: SettingsKeys.pushNotificationsEnabled)
                        self.showAlert(title: "Permission Denied", message: "Please enable notifications in Settings app to receive push notifications.")
                    }
                }
            }
        } else {
            // Clear any pending/delivered local notifications when user disables push.
            let center = UNUserNotificationCenter.current()
            center.removeAllPendingNotificationRequests()
            center.removeAllDeliveredNotifications()
        }
    }
    
    @IBAction func emailNotificationsSwitchChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: SettingsKeys.emailNotificationsEnabled)
    }
    
    @IBAction func remindersSwitchChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: SettingsKeys.remindersEnabled)
    }
    
    @IBAction func resetPasswordButtonTapped(_ sender: UIButton) {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            return
        }
        sender.isEnabled = false
        // Navigate to Enter Old Password screen
        if let enterOldPasswordVC = storyboard?.instantiateViewController(withIdentifier: "EnterOldPassword-01-ID") as? EnterOldPasswordViewController {
            navigationController?.pushViewController(enterOldPasswordVC, animated: true)
        } else {
            sender.isEnabled = true
        }
    }
}
