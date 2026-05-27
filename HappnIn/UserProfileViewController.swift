//
//  UserProfileViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 07/12/25.
//

import UIKit
import Supabase

class UserProfileViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var editProfileButton: UIButton!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var eventsAndTicketsButton: UIButton!
    @IBOutlet weak var favoritesButton: UIButton!
    @IBOutlet weak var settingsButton: UIButton!
    @IBOutlet weak var notificationsButton: UIButton!
    @IBOutlet weak var helpCentreButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var deleteAccountButton: UIButton!
    
    // Optional outlet for person icon overlay (if exists in storyboard)
    @IBOutlet weak var personIconOverlay: UIImageView?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadUserData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload user data and profile photo when returning from Edit Profile
        loadUserData()
        loadProfilePhoto()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // Setup profile image with purple background and circular shape
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
        profileImageView.clipsToBounds = true
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0) // Purple background
        
        // Setup buttons
        logoutButton.layer.cornerRadius = 25
        deleteAccountButton.layer.cornerRadius = 25
    }
    
    private func loadUserData() {
        let isGuest = UserDefaults.standard.bool(forKey: "isGuest")
        
        if isGuest {
            nameLabel.text = "Guest User"
            emailLabel.text = "Sign in to access more features"
            profileImageView.image = nil
            profileImageView.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
            personIconOverlay?.isHidden = false
            
            // Hide Edit Profile for guests
            editProfileButton.isHidden = true
            editProfileButton.isEnabled = false
            
            // Change Logout to Sign In / Sign Up
            logoutButton.setTitle("Sign In / Sign Up", for: .normal)
            
            // Hide Delete Account
            deleteAccountButton.isHidden = true
            return
        }

        // Signed-in users can edit profile
        editProfileButton.isHidden = false
        editProfileButton.isEnabled = true
        
        // Show cached data immediately for perceived speed
        nameLabel.text  = UserDefaults.standard.string(forKey: "userName")  ?? "Loading..."
        emailLabel.text = UserDefaults.standard.string(forKey: "userEmail") ?? "Loading..."
        
        // Load whatever photo is cached right now
        loadProfilePhoto()
        
        showLoading()
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                // Use async user() — works correctly after session restore
                let user = try await SupabaseManager.shared.client.auth.user()
                let email = user.email ?? "user@example.com"
                let name  = user.userMetadata["full_name"]?.stringValue
                          ?? user.userMetadata["name"]?.stringValue
                          ?? "User Name"
                let phone = user.userMetadata["phone"]?.stringValue ?? ""
                
                // Cache for next launch
                UserDefaults.standard.set(name,  forKey: "userName")
                UserDefaults.standard.set(email, forKey: "userEmail")
                UserDefaults.standard.set(phone, forKey: "userPhone")
                
                await MainActor.run {
                    self.nameLabel.text  = name
                    self.emailLabel.text = email
                }
                
                // Fetch latest avatar URL from Supabase metadata
                if let avatarUrlString = user.userMetadata["avatar_url"]?.stringValue,
                   let avatarUrl = URL(string: avatarUrlString) {
                    // Download silently
                    let (data, _) = try await URLSession.shared.data(from: avatarUrl)
                    if UIImage(data: data) != nil {
                        // Update local cache file with user-specific filename
                        let fileName = "profilePhoto_\(user.id).jpg"
                        let localPhotoKey = "profilePhotoPath_\(user.id)"
                        
                        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        let filePath = documentsPath.appendingPathComponent(fileName)
                        try? data.write(to: filePath)
                        UserDefaults.standard.set(fileName, forKey: localPhotoKey)
                        
                        // Reload photo in UI
                        await MainActor.run {
                            self.loadProfilePhoto()
                        }
                    }
                }
            } catch {
                print("⚠️ Could not fetch user: \(error.localizedDescription)")
            }
        }
    }
    
    private func loadProfilePhoto() {
        // Find and show/hide the person icon overlay in the profile image container
        if let containerView = profileImageView.superview {
            for subview in containerView.subviews {
                if let imageView = subview as? UIImageView, imageView != profileImageView {
                    // This is the person icon overlay - always visible, we'll control via code
                    personIconOverlay = imageView
                }
            }
        }
        
        // Clear any subviews or overlays on the imageView itself
        profileImageView.subviews.forEach { $0.removeFromSuperview() }
        
        // Get current user ID for user-specific filename
        guard let user = SupabaseManager.shared.client.auth.currentUser else {
            showDefaultProfileIcon()
            return
        }
        
        let localPhotoKey = "profilePhotoPath_\(user.id)"
        if let photoPath = UserDefaults.standard.string(forKey: localPhotoKey),
           let image = loadProfileImage(photoPath) {
            // Show uploaded photo
            profileImageView.image = image
            profileImageView.contentMode = .scaleAspectFill
            profileImageView.backgroundColor = .clear
            profileImageView.tintColor = nil
            
            // Hide the person icon overlay when photo is loaded
            personIconOverlay?.isHidden = true
            
            print("✓ Profile photo loaded: \(photoPath)")
        } else {
            showDefaultProfileIcon()
        }
    }
    
    private func showDefaultProfileIcon() {
        // Show default purple circle with white person icon
        profileImageView.image = nil
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        
        // Show the person icon overlay when no photo
        personIconOverlay?.isHidden = false
        
        print("ℹ️ No profile photo found, using default")
    }
    
    private func loadProfileImage(_ fileName: String) -> UIImage? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let filePath = documentsPath.appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: filePath.path) {
            return UIImage(contentsOfFile: filePath.path)
        }
        return nil
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func editProfileButtonTapped(_ sender: UIButton) {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            showGuestAlert()
            return
        }
        if let editVC = storyboard?.instantiateViewController(withIdentifier: "EditProfile-01-ID") as? UIViewController {
            navigationController?.pushViewController(editVC, animated: true)
        }
    }
    
    @IBAction func eventsAndTicketsButtonTapped(_ sender: UIButton) {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            showGuestAlert()
            return
        }
        
        // Navigate to Events and Tickets screen
        if let eventsVC = storyboard?.instantiateViewController(withIdentifier: "BookedEvents-01-ID") as? UIViewController {
            navigationController?.pushViewController(eventsVC, animated: true)
        }
    }
    
    @IBAction func favoritesButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        if UserDefaults.standard.bool(forKey: "isGuest") {
            showGuestAlert()
            return
        }
        // Segue is connected in storyboard, no need for programmatic navigation
    }
    
    @IBAction func settingsButtonTapped(_ sender: UIButton) {
        // Navigate to Settings screen
        if let settingsVC = storyboard?.instantiateViewController(withIdentifier: "SettingsViewController") {
            navigationController?.pushViewController(settingsVC, animated: true)
        }
    }
    
    @IBAction func notificationsButtonTapped(_ sender: UIButton) {
        if UserDefaults.standard.bool(forKey: "isGuest") {
            showGuestAlert()
            return
        }
        
        // Navigate to Notifications screen
        if let notifVC = storyboard?.instantiateViewController(withIdentifier: "Notifications-01-ID") {
            navigationController?.pushViewController(notifVC, animated: true)
        }
    }
    
    private func showGuestAlert() {
        let alert = UIAlertController(title: "Sign In Required", message: "Please sign in to access this feature.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign In", style: .default, handler: { _ in
            self.navigateToRoleSelection()
        }))
        present(alert, animated: true)
    }
    
    @IBAction func helpCentreButtonTapped(_ sender: UIButton) {
        // Navigate to Help Centre screen
        if let helpVC = storyboard?.instantiateViewController(withIdentifier: "HelpCenterViewController") {
            navigationController?.pushViewController(helpVC, animated: true)
        }
    }
    
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        let isGuest = UserDefaults.standard.bool(forKey: "isGuest")
        
        if isGuest {
            // Guest just goes back to role selection directly
            UserDefaults.standard.removeObject(forKey: "isGuest")
            UserDefaults.standard.removeObject(forKey: "userEmail")
            UserDefaults.standard.removeObject(forKey: "userRole")
            self.navigateToRoleSelection()
            return
        }
        
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { _ in
            self.showLoading()
            Task {
                defer { Task { @MainActor in self.hideLoading() } }
                // Sign out from Supabase (invalidates the session token)
                try? await SupabaseManager.shared.client.auth.signOut()
                
                // Clear local session state
                UserDefaults.standard.removeObject(forKey: "isLoggedIn")
                UserDefaults.standard.removeObject(forKey: "userEmail")
                UserDefaults.standard.removeObject(forKey: "userRole")
                UserDefaults.standard.removeObject(forKey: "userName")
                UserDefaults.standard.removeObject(forKey: "isGuest")
                
                await MainActor.run {
                    self.navigateToRoleSelection()
                }
            }
        })
        present(alert, animated: true)
    }
    
    private func navigateToRoleSelection() {
        if let sceneDelegate = UIApplication.shared.connectedScenes
            .first?.delegate as? SceneDelegate,
           let window = sceneDelegate.window {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let roleVC = storyboard.instantiateInitialViewController() {
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
                    window.rootViewController = roleVC
                }
            }
        }
    }
    
    @IBAction func deleteAccountButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(
            title: "Delete Account",
            message: "This will permanently delete your account and all your data from our servers. This cannot be undone.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete Forever", style: .destructive) { _ in
            self.showLoading()
            Task {
                defer { Task { @MainActor in self.hideLoading() } }
                do {
                    // Deletes data, adds to blocklist, and removes the auth.users row
                    try await SupabaseManager.shared.deleteAccount()

                    await MainActor.run {
                        // Clear all local data
                        if let domain = Bundle.main.bundleIdentifier {
                            UserDefaults.standard.removePersistentDomain(forName: domain)
                        }
                        if let sceneDelegate = UIApplication.shared.connectedScenes
                            .first?.delegate as? SceneDelegate,
                           let window = sceneDelegate.window {
                            let storyboard = UIStoryboard(name: "Main", bundle: nil)
                            if let roleVC = storyboard.instantiateInitialViewController() {
                                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
                                    window.rootViewController = roleVC
                                }
                            }
                        }
                    }
                } catch {
                    await MainActor.run {
                        self.showAlert(title: "Error", message: "Could not delete account: \(error.localizedDescription)")
                    }
                }
            }
        })
        present(alert, animated: true)
    }
}
