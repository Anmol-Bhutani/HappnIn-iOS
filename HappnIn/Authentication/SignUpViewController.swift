//
//  SignUpViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit
import Supabase
import Auth

class SignUpViewController: UIViewController {

    private var backButton: UIButton!
    private var scrollView: UIScrollView!
    private var bottomBackgroundView: UIView!
    
    private var titleLabel: UILabel!
    private var fullNameTextField: UITextField!
    private var emailTextField: UITextField!
    private var phoneNumberTextField: UITextField!
    private var passwordTextField: UITextField!
    private var confirmPasswordTextField: UITextField!
    private var passwordEyeButton: UIButton!
    private var confirmPasswordEyeButton: UIButton!
    private var signInLabel: UILabel!
    private var signInButton: UIButton!
    private var signUpButton: UIButton!

    // Inline email error
    private var emailErrorLabel: UILabel!

    var selectedRole: String = "user" // Default to user
    private var isPasswordVisible = false
    private var isConfirmPasswordVisible = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        // Setup back button and scroll view first
        setupBackButton()
        setupScrollView()
        
        // Setup UI programmatically
        setupTitleLabel()
        setupScrollViewContent()
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        // Setup keyboard notifications
        setupKeyboardObservers()
    }
    
    private func setupBackButton() {
        backButton = UIButton(type: .system)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure chevron.left with System Regular 18.0
        let imageConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        let chevronImage = UIImage(systemName: "chevron.left", withConfiguration: imageConfig)
        backButton.setImage(chevronImage, for: .normal)
        backButton.tintColor = .black
        backButton.addTarget(self, action: #selector(backButtonTapped(_:)), for: .touchUpInside)
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func setupScrollView() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .onDrag
        scrollView.backgroundColor = .white
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 115),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -120)
        ])
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        let keyboardHeight = keyboardFrame.height
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardHeight, right: 0)
        
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset = contentInsets
            self.scrollView.scrollIndicatorInsets = contentInsets
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset = .zero
            self.scrollView.scrollIndicatorInsets = .zero
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupTitleLabel() {
        titleLabel = UILabel()
        titleLabel.text = "Create your\naccount"
        titleLabel.font = .systemFont(ofSize: 36, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.backgroundColor = .clear // Ensure no background
        
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -30),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20)
        ])
    }
    
   private func setupScrollViewContent() {
        // Clear existing content
        scrollView.subviews.forEach { $0.removeFromSuperview() }
        
        // Enable scrolling
        scrollView.isScrollEnabled = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.bounces = true
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Full Name
        let fullNameLabel = createLabel(text: "Full Name")
        fullNameTextField = createTextField(placeholder: "Enter your full name")
        fullNameTextField.textContentType = .name
        fullNameTextField.autocapitalizationType = .sentences
        
        // Email
        let emailLabel = createLabel(text: "Email address")
        emailTextField = createTextField(placeholder: "Enter your email address")
        emailTextField.textContentType = .emailAddress
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        emailTextField.addTarget(self, action: #selector(emailFieldDidChange), for: .editingChanged)

        // Inline email error label (hidden by default)
        emailErrorLabel = UILabel()
        emailErrorLabel.text = ""
        emailErrorLabel.font = .systemFont(ofSize: 13, weight: .medium)
        emailErrorLabel.textColor = UIColor(red: 0.87, green: 0.20, blue: 0.27, alpha: 1)
        emailErrorLabel.numberOfLines = 0
        emailErrorLabel.isHidden = true
        emailErrorLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(emailErrorLabel)
        
        // Phone
        let phoneLabel = createLabel(text: "Phone Number")
        phoneNumberTextField = createTextField(placeholder: "Enter your phone number")
        phoneNumberTextField.textContentType = .telephoneNumber
        phoneNumberTextField.keyboardType = .phonePad
        
        // Password
        let passwordLabel = createLabel(text: "Password")
        let passwordContainer = createPasswordContainer(isConfirm: false)
        
        // Confirm Password
        let confirmPasswordLabel = createLabel(text: "Confirm Password")
        let confirmPasswordContainer = createPasswordContainer(isConfirm: true)
        
        // Sign in link
        signInLabel = UILabel()
        signInLabel.text = "Already have an account? "
        signInLabel.font = .systemFont(ofSize: 16)
        signInLabel.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
        signInLabel.translatesAutoresizingMaskIntoConstraints = false
        
        signInButton = UIButton(type: .system)
        signInButton.setTitle("Sign in", for: .normal)
        signInButton.titleLabel?.font = .systemFont(ofSize: 16)
        signInButton.setTitleColor(UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1), for: .normal)
        signInButton.translatesAutoresizingMaskIntoConstraints = false
        signInButton.addTarget(self, action: #selector(signInButtonTapped), for: .touchUpInside)
        
        // Sign Up Button
        signUpButton = UIButton(type: .system)
        signUpButton.setTitle("Sign Up", for: .normal)
        signUpButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        signUpButton.setTitleColor(.white, for: .normal)
        signUpButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        signUpButton.layer.cornerRadius = 25
        signUpButton.translatesAutoresizingMaskIntoConstraints = false
        signUpButton.addTarget(self, action: #selector(signUpButtonTapped), for: .touchUpInside)
        
        // Add form fields to content view, buttons to main view
        [fullNameLabel, fullNameTextField, emailLabel, emailTextField, phoneLabel, phoneNumberTextField,
         passwordLabel, passwordContainer, confirmPasswordLabel, confirmPasswordContainer].forEach { contentView.addSubview($0) }
        
        // Create bottom background view for fixed elements
        bottomBackgroundView = UIView()
        bottomBackgroundView.backgroundColor = .white
        bottomBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomBackgroundView)
        
        // Add Sign In link and Sign Up button to main view (fixed at bottom)
        view.addSubview(signInLabel)
        view.addSubview(signInButton)
        view.addSubview(signUpButton)
        
        // Bring fixed elements to front
        view.bringSubviewToFront(bottomBackgroundView)
        view.bringSubviewToFront(signInLabel)
        view.bringSubviewToFront(signInButton)
        view.bringSubviewToFront(signUpButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Full Name Field - proper gap from title
            fullNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            fullNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            fullNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 30),
            
            fullNameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            fullNameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            fullNameTextField.topAnchor.constraint(equalTo: fullNameLabel.bottomAnchor, constant: 10),
            fullNameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Email Field
            emailLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailLabel.topAnchor.constraint(equalTo: fullNameTextField.bottomAnchor, constant: 25),

            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailTextField.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 10),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),

            emailErrorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailErrorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailErrorLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 6),

            // Phone Field
            phoneLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            phoneLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            phoneLabel.topAnchor.constraint(equalTo: emailErrorLabel.bottomAnchor, constant: 14),
            
            phoneNumberTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            phoneNumberTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            phoneNumberTextField.topAnchor.constraint(equalTo: phoneLabel.bottomAnchor, constant: 10),
            phoneNumberTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Password Field
            passwordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordLabel.topAnchor.constraint(equalTo: phoneNumberTextField.bottomAnchor, constant: 25),
            
            passwordContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordContainer.topAnchor.constraint(equalTo: passwordLabel.bottomAnchor, constant: 10),
            passwordContainer.heightAnchor.constraint(equalToConstant: 50),
            
            // Confirm Password Field
            confirmPasswordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            confirmPasswordLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            confirmPasswordLabel.topAnchor.constraint(equalTo: passwordContainer.bottomAnchor, constant: 25),
            
            confirmPasswordContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            confirmPasswordContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            confirmPasswordContainer.topAnchor.constraint(equalTo: confirmPasswordLabel.bottomAnchor, constant: 10),
            confirmPasswordContainer.heightAnchor.constraint(equalToConstant: 50),
            confirmPasswordContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
        
        // Bottom background view to prevent scroll content showing through
        NSLayoutConstraint.activate([
            bottomBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBackgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomBackgroundView.topAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])
        
        // Fixed bottom elements (Sign In link and Sign Up button)
        NSLayoutConstraint.activate([
            // Sign In Link - centered, fixed at bottom
            signInLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -25),
            signInLabel.bottomAnchor.constraint(equalTo: signUpButton.topAnchor, constant: -20),
            
            signInButton.leadingAnchor.constraint(equalTo: signInLabel.trailingAnchor),
            signInButton.centerYAnchor.constraint(equalTo: signInLabel.centerYAnchor),
            
            // Sign Up Button - fixed at bottom
            signUpButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            signUpButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
            signUpButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            signUpButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        // Set text field delegates
        [fullNameTextField, emailTextField, phoneNumberTextField, passwordTextField, confirmPasswordTextField].forEach {
            $0?.delegate = self
        }
    }
    
    private func createLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 16)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    private func createTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        textField.layer.borderColor = UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1).cgColor
        textField.layer.borderWidth = 1.0
        textField.layer.cornerRadius = 8
        textField.backgroundColor = .white
        
        // Add padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
        textField.rightViewMode = .always
        
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }
    
    private func createPasswordContainer(isConfirm: Bool) -> UIView {
        let container = UIView()
        container.layer.borderColor = UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1).cgColor
        container.layer.borderWidth = 1.0
        container.layer.cornerRadius = 8
        container.backgroundColor = .white
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let textField = UITextField()
        textField.placeholder = isConfirm ? "Confirm your password" : "Enter your password"
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        textField.isSecureTextEntry = true
        textField.textContentType = .newPassword
        
        // Add padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        
        let eyeButton = UIButton(type: .system)
        eyeButton.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        eyeButton.tintColor = .black
        eyeButton.translatesAutoresizingMaskIntoConstraints = false
        eyeButton.addTarget(self, action: isConfirm ? #selector(toggleConfirmPasswordVisibility) : #selector(togglePasswordVisibility), for: .touchUpInside)
        
        container.addSubview(textField)
        container.addSubview(eyeButton)
        
        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            textField.trailingAnchor.constraint(equalTo: eyeButton.leadingAnchor, constant: -5),
            textField.topAnchor.constraint(equalTo: container.topAnchor),
            textField.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            
            eyeButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -10),
            eyeButton.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            eyeButton.widthAnchor.constraint(equalToConstant: 30),
            eyeButton.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        if isConfirm {
            confirmPasswordTextField = textField
            confirmPasswordEyeButton = eyeButton
        } else {
            passwordTextField = textField
            passwordEyeButton = eyeButton
        }
        
        return container
    }
    
    @objc private func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func togglePasswordVisibility() {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        let imageName = isPasswordVisible ? "eye" : "eye.slash"
        passwordEyeButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @objc private func toggleConfirmPasswordVisibility() {
        isConfirmPasswordVisible.toggle()
        confirmPasswordTextField.isSecureTextEntry = !isConfirmPasswordVisible
        let imageName = isConfirmPasswordVisible ? "eye" : "eye.slash"
        confirmPasswordEyeButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @objc private func signInButtonTapped() {
        // Navigate to SignIn programmatically
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let signInVC = SignInViewController()
        if true {
            signInVC.selectedRole = selectedRole
            navigationController?.pushViewController(signInVC, animated: true)
        }
    }
    
    // MARK: - Email field live-clear
    @objc private func emailFieldDidChange() {
        // As soon as the user edits the email, clear any existing error state.
        clearEmailError()
    }

    // MARK: - Inline email error helpers
    private func showEmailError(_ message: String) {
        emailErrorLabel.text = message
        emailErrorLabel.isHidden = false
        // Red border on the field
        emailTextField.layer.borderColor = UIColor(red: 0.87, green: 0.20, blue: 0.27, alpha: 1).cgColor
        emailTextField.layer.borderWidth = 1.5
        // Shake the field to draw attention
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.timingFunction = CAMediaTimingFunction(name: .linear)
        shake.duration = 0.45
        shake.values = [0, -10, 10, -8, 8, -5, 5, 0]
        emailTextField.layer.add(shake, forKey: "shake")
    }

    private func clearEmailError() {
        emailErrorLabel.isHidden = true
        emailErrorLabel.text = ""
        emailTextField.layer.borderColor = UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1).cgColor
        emailTextField.layer.borderWidth = 1.0
    }

    @objc private func signUpButtonTapped() {
        view.endEditing(true)

        guard let fullName = fullNameTextField.text, !fullName.isEmpty,
              let email = emailTextField.text, !email.isEmpty,
              let phoneNumber = phoneNumberTextField.text, !phoneNumber.isEmpty,
              let password = passwordTextField.text, !password.isEmpty,
              let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            displayAlert(message: "Please fill in all fields")
            return
        }

        guard password == confirmPassword else {
            displayAlert(message: "Passwords do not match")
            return
        }

        // Show loading overlay while we check + register
        showLoading("Creating account...")

        Task {
            do {
                // ── Step 1: Check if this email is already registered ──────────────
                let existingProfiles: [SupaProfile] = try await SupabaseManager.shared.client
                    .from("profiles")
                    .select("id")
                    .eq("email", value: email.lowercased())
                    .limit(1)
                    .execute()
                    .value

                if !existingProfiles.isEmpty {
                    await MainActor.run {
                        self.hideLoading()
                        self.showEmailError("This email is already registered. Please sign in or use a different email address.")
                        // Scroll email field into view
                        self.scrollView.scrollRectToVisible(
                            self.emailTextField.convert(self.emailTextField.bounds, to: self.scrollView),
                            animated: true
                        )
                    }
                    return
                }

                // ── Step 2: Attempt sign-up ────────────────────────────────────────
                let response = try await SupabaseManager.shared.signUp(
                    email: email,
                    password: password,
                    fullName: fullName,
                    phoneNumber: phoneNumber,
                    role: selectedRole
                )

                // Remove from deleted_accounts blocklist so re-registered users can sign in.
                // Use lowercased email to match how deleteAccount() inserts it
                // (Supabase normalises auth.users.email to lowercase).
                try? await SupabaseManager.shared.client
                    .from("deleted_accounts")
                    .delete()
                    .eq("email", value: email.lowercased())
                    .execute()

                await MainActor.run {
                    self.hideLoading()
                    if response.session != nil {
                        if self.selectedRole == "organiser" {
                            self.navigateToOrganiserHome()
                        } else {
                            self.navigateToUserHome()
                        }
                    } else {
                        self.navigateToOTPVerification(email: email)
                    }
                }

            } catch {
                await MainActor.run {
                    self.hideLoading()
                    // If Supabase itself reports an email-already-exists error, show it inline.
                    let msg = error.localizedDescription.lowercased()
                    if msg.contains("already registered") || msg.contains("already exists") ||
                       msg.contains("user already") || msg.contains("email taken") {
                        self.showEmailError("This email is already registered. Please sign in or use a different email address.")
                        self.scrollView.scrollRectToVisible(
                            self.emailTextField.convert(self.emailTextField.bounds, to: self.scrollView),
                            animated: true
                        )
                    } else {
                        self.displayAlert(title: "Sign Up Error", message: error.localizedDescription)
                    }
                }
            }
        }
    }
    
    private func navigateToOTPVerification(email: String) {
        let otpVC = OTPVerificationViewController()
        otpVC.userEmail = email
        navigationController?.pushViewController(otpVC, animated: true)
    }
    
    private func navigateToUserHome() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let userHomeVC = storyboard.instantiateViewController(withIdentifier: "UserHome-01-ID")
        navigationController?.pushViewController(userHomeVC, animated: true)
    }
    
    private func navigateToOrganiserHome() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let organiserHomeVC = storyboard.instantiateViewController(withIdentifier: "OrganiserHome-01-ID")
        navigationController?.pushViewController(organiserHomeVC, animated: true)
    }
    
    private func displayAlert(title: String? = nil, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension SignUpViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case fullNameTextField:
            emailTextField.becomeFirstResponder()
        case emailTextField:
            phoneNumberTextField.becomeFirstResponder()
        case phoneNumberTextField:
            passwordTextField.becomeFirstResponder()
        case passwordTextField:
            confirmPasswordTextField.becomeFirstResponder()
        case confirmPasswordTextField:
            textField.resignFirstResponder()
        default:
            textField.resignFirstResponder()
        }
        return true
    }
}
