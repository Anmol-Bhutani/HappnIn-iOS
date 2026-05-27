//
//  GuestProfileViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 07/12/25.
//

import UIKit

class GuestProfileViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var guestLabel: UILabel!
    @IBOutlet weak var eventsAndTicketsButton: UIButton!
    @IBOutlet weak var favoritesButton: UIButton!
    @IBOutlet weak var settingsButton: UIButton!
    @IBOutlet weak var notificationsButton: UIButton!
    @IBOutlet weak var helpCentreButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var deleteAccountButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // Setup profile image
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
        profileImageView.clipsToBounds = true
        
        // Setup buttons
        logoutButton.layer.cornerRadius = 25
        deleteAccountButton.layer.cornerRadius = 25
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func eventsAndTicketsButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        // Navigate to Events and Tickets screen
        if let eventsVC = storyboard?.instantiateViewController(withIdentifier: "BookedEvents-01-ID") as? UIViewController {
            navigationController?.pushViewController(eventsVC, animated: true)
        } else {
            sender.isEnabled = true
        }
    }
    
    @IBAction func favoritesButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        // Navigate to Favorites screen
        if let favVC = storyboard?.instantiateViewController(withIdentifier: "Favorites-01-ID") as? UIViewController {
            navigationController?.pushViewController(favVC, animated: true)
        }
    }
    
    @IBAction func settingsButtonTapped(_ sender: UIButton) {
        // Navigate to Settings screen
        print("Settings tapped")
    }
    
    @IBAction func notificationsButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        // Navigate to Notifications screen
        if let notifVC = storyboard?.instantiateViewController(withIdentifier: "Notifications-01-ID") as? UIViewController {
            navigationController?.pushViewController(notifVC, animated: true)
        } else {
            sender.isEnabled = true
        }
    }
    
    @IBAction func helpCentreButtonTapped(_ sender: UIButton) {
        // Navigate to Help Centre screen
        print("Help Centre tapped")
    }
    
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { _ in
            // Clear session data
            UserDefaults.standard.removeObject(forKey: "isLoggedIn")
            UserDefaults.standard.removeObject(forKey: "userEmail")
            UserDefaults.standard.removeObject(forKey: "userRole")
            UserDefaults.standard.removeObject(forKey: "isGuest")
            
            // Navigate to Sign In with Role Selection in stack
            if let roleSelectionVC = self.storyboard?.instantiateViewController(withIdentifier: "RoleSelection-01-ID") {
                let signInVC = SignInViewController()
                signInVC.selectedRole = "guest"
                self.navigationController?.setViewControllers([roleSelectionVC, signInVC], animated: true)
            }
        })
        present(alert, animated: true)
    }
    
    @IBAction func deleteAccountButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Delete Account", message: "Are you sure you want to delete your account? This action cannot be undone.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            // Clear all user data
            UserDefaults.standard.removeObject(forKey: "isLoggedIn")
            UserDefaults.standard.removeObject(forKey: "userEmail")
            UserDefaults.standard.removeObject(forKey: "userRole")
            UserDefaults.standard.removeObject(forKey: "isGuest")
            
            // Navigate to Sign In with Role Selection in stack
            if let roleSelectionVC = self.storyboard?.instantiateViewController(withIdentifier: "RoleSelection") {
                let signInVC = SignInViewController()
                signInVC.selectedRole = "guest"
                self.navigationController?.setViewControllers([roleSelectionVC, signInVC], animated: true)
            }
        })
        present(alert, animated: true)
    }
}
