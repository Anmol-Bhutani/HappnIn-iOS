//
//  EditProfileViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 07/12/25.
//

import UIKit
import Supabase
import Auth

class EditProfileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var personIconImageView: UIImageView!
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var removePhotoButton: UIButton!
    @IBOutlet weak var fullNameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadUserData()
        setupKeyboardHandling()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // Setup profile image
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
        profileImageView.clipsToBounds = true
        
        // Setup camera button
        cameraButton.layer.cornerRadius = cameraButton.frame.width / 2
        cameraButton.clipsToBounds = true
        
        // Setup remove button
        removePhotoButton.layer.cornerRadius = removePhotoButton.frame.width / 2
        removePhotoButton.clipsToBounds = true
        removePhotoButton.isHidden = true // Initially hidden
        
        // Setup text fields
        setupTextField(fullNameTextField)
        setupTextField(emailTextField)
        setupTextField(phoneTextField)
        
        // Setup save button
        saveButton.layer.cornerRadius = 25
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupTextField(_ textField: UITextField) {
        textField.layer.cornerRadius = 8
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.lightGray.cgColor
        
        // Add left padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: textField.frame.height))
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }
    
    private func loadUserData() {
        showLoading()
        
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                // Use async user() — works correctly after session restore
                let user = try await SupabaseManager.shared.client.auth.user()
                let name  = user.userMetadata["full_name"]?.stringValue ?? ""
                let email = user.email ?? ""
                let phone = user.userMetadata["phone"]?.stringValue ?? ""
                
                await MainActor.run {
                    self.fullNameTextField.text  = name
                    self.emailTextField.text     = email
                    self.phoneTextField.text     = phone
                }
                
                // 1. Check local cache first (user-specific filename)
                let localPhotoKey = "profilePhotoPath_\(user.id)"
                let fileName = "profilePhoto_\(user.id).jpg"
                if let photoPath = UserDefaults.standard.string(forKey: localPhotoKey),
                   let cachedImage = loadProfileImage(photoPath) {
                    await MainActor.run {
                        self.profileImageView.image = cachedImage
                        self.personIconImageView.isHidden = true
                        self.removePhotoButton.isHidden = false
                    }
                }
                
                // 2. Fetch latest avatar URL from Supabase metadata
                if let avatarUrlString = user.userMetadata["avatar_url"]?.stringValue,
                   let avatarUrl = URL(string: avatarUrlString) {
                    // Download and cache
                    let (data, _) = try await URLSession.shared.data(from: avatarUrl)
                    if let newImage = UIImage(data: data) {
                        await MainActor.run {
                            self.profileImageView.image = newImage
                            self.personIconImageView.isHidden = true
                            self.removePhotoButton.isHidden = false
                        }
                        // Update local cache file with user-specific filename
                        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        let filePath = documentsPath.appendingPathComponent(fileName)
                        try? data.write(to: filePath)
                        UserDefaults.standard.set(fileName, forKey: localPhotoKey)
                    }
                }
            } catch {
                print("⚠️ Could not fetch user data: \(error.localizedDescription)")
            }
        }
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
    
    @IBAction func cameraButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Change Profile Picture", message: "Choose an option", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Camera", style: .default) { _ in self.openCamera() })
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in self.openPhotoLibrary() })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        guard let name  = fullNameTextField.text, !name.isEmpty,
              let email = emailTextField.text,  !email.isEmpty,
              let phone = phoneTextField.text,  !phone.isEmpty else {
            showAlert(message: "Please fill all fields")
            return
        }
        
        showLoading()
        
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                // Update Supabase user metadata
                let metadata: [String: AnyJSON] = [
                    "full_name": .string(name),
                    "phone":     .string(phone)
                ]
                try await SupabaseManager.shared.client.auth.update(
                    user: UserAttributes(data: metadata)
                )
                
                // Cache locally
                UserDefaults.standard.set(name,  forKey: "userName")
                UserDefaults.standard.set(email, forKey: "userEmail")
                UserDefaults.standard.set(phone, forKey: "userPhone")
                
                await MainActor.run {
                    self.showAlert(message: "Profile updated successfully!") {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    self.showAlert(message: "Failed to update: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Image Picker
    private func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = .camera
            picker.allowsEditing = true
            present(picker, animated: true)
        }
    }
    
    private func openPhotoLibrary() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        var finalImage: UIImage?
        
        if let editedImage = info[.editedImage] as? UIImage {
            finalImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            finalImage = originalImage
        }
        
        picker.dismiss(animated: true)
        
        if let image = finalImage {
            profileImageView.image = image
            personIconImageView.isHidden = true
            removePhotoButton.isHidden = false
            
            showLoading()
            Task {
                defer { Task { @MainActor in self.hideLoading() } }
                await saveProfileImage(image)
            }
        }
    }
    
    private func saveProfileImage(_ image: UIImage) async {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        
        do {
            // Get current user ID for user-specific filename
            let user = try await SupabaseManager.shared.client.auth.user()
            let fileName = "profilePhoto_\(user.id).jpg"
            let localPhotoKey = "profilePhotoPath_\(user.id)"
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let filePath = documentsPath.appendingPathComponent(fileName)
            
            // 1. Save locally for caching with user-specific filename
            try data.write(to: filePath)
            UserDefaults.standard.set(fileName, forKey: localPhotoKey)
            
            // 2. Upload to Supabase and update user metadata
            // Make name unique so the CDN doesn't cache the old image
            let uniqueId = UUID().uuidString
            let supabaseFileName = "\(user.id)/\(uniqueId).jpg"
            
            // Upload to avatars bucket
            let avatarUrl = try await SupabaseManager.shared.uploadImage(data: data, fileName: supabaseFileName, bucket: "avatars")
            
            // Update auth metadata
            let metadata: [String: AnyJSON] = ["avatar_url": .string(avatarUrl)]
            try await SupabaseManager.shared.client.auth.update(user: UserAttributes(data: metadata))
            
            print("✓ Profile photo uploaded and metadata updated: \(avatarUrl)")
            
            await MainActor.run {
                self.showAlert(title: "Success", message: "Profile photo updated successfully!")
            }
        } catch {
            print("❌ Failed to save profile photo: \(error.localizedDescription)")
            await MainActor.run {
                self.showAlert(message: "Failed to upload photo: \(error.localizedDescription)")
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
    @IBAction func removePhotoButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Remove Photo", message: "Are you sure you want to remove your profile photo?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Remove", style: .destructive) { _ in
            self.removeProfilePhoto()
        })
        
        present(alert, animated: true)
    }
    
    private func removeProfilePhoto() {
        showLoading()
        
        Task {
            defer { Task { @MainActor in self.hideLoading() } }
            do {
                // Get current user ID for user-specific filename
                let user = try await SupabaseManager.shared.client.auth.user()
                let fileName = "profilePhoto_\(user.id).jpg"
                let localPhotoKey = "profilePhotoPath_\(user.id)"
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let filePath = documentsPath.appendingPathComponent(fileName)
                
                // 1. Delete local file with user-specific filename
                try? FileManager.default.removeItem(at: filePath)
                UserDefaults.standard.removeObject(forKey: localPhotoKey)
                
                // 2. Remove from Supabase metadata
                let metadata: [String: AnyJSON] = ["avatar_url": .null]
                try await SupabaseManager.shared.client.auth.update(user: UserAttributes(data: metadata))
                
                // 3. Update UI
                await MainActor.run {
                    self.profileImageView.image = nil
                    self.personIconImageView.isHidden = false
                    self.removePhotoButton.isHidden = true
                    self.showAlert(message: "Profile photo removed successfully!")
                }
                
                print("✓ Profile photo removed successfully")
            } catch {
                print("❌ Failed to remove profile photo: \(error.localizedDescription)")
                await MainActor.run {
                    self.showAlert(message: "Failed to remove photo: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Keyboard Handling
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        
        let keyboardHeight = keyboardFrame.height
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardHeight, right: 0)
        
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
        
        // Scroll to active text field if it's hidden by keyboard
        var activeField: UITextField?
        if fullNameTextField.isFirstResponder {
            activeField = fullNameTextField
        } else if emailTextField.isFirstResponder {
            activeField = emailTextField
        } else if phoneTextField.isFirstResponder {
            activeField = phoneTextField
        }
        
        if let activeField = activeField {
            let rect = activeField.convert(activeField.bounds, to: scrollView)
            scrollView.scrollRectToVisible(rect, animated: true)
        }
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
    }
    
    // MARK: - Helper
    private func showAlert(message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}
