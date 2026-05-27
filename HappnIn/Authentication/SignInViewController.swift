//
//  SignInViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit
import Supabase

class SignInViewController: UIViewController {

    // UI Elements - all programmatic
    private var backButton: UIButton!
    private var titleLabel: UILabel!
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var emailLabel: UILabel!
    private var emailTextField: UITextField!
    private var passwordLabel: UILabel!
    private var passwordContainer: UIView!
    private var passwordTextField: UITextField!
    private var togglePasswordButton: UIButton!
    private var rememberContainer: UIView!
    private var rememberMeSwitch: UISwitch!
    private var rememberLabel: UILabel!
    private var forgotPasswordButton: UIButton!
    private var signInButton: UIButton!
    private var guestButton: UIButton!
    
    var selectedRole: String = "user" // Default to user
    private var isPasswordVisible = false
    private var scrollViewBottomConstraint: NSLayoutConstraint?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        setupBackButton()
        setupTitleLabel()
        setupScrollView()
        setupUI()
        
        // Load remembered email
        loadRememberedEmail()
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        // Setup keyboard observers
        setupKeyboardObservers()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupBackButton() {
        backButton = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        backButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        backButton.tintColor = .black
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func setupTitleLabel() {
        titleLabel = UILabel()
        titleLabel.text = "Sign in"
        titleLabel.font = .boldSystemFont(ofSize: 36)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20)
        ])
    }
    
    private func setupScrollView() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .onDrag
        scrollView.delegate = self
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            // Bottom constraint will be set in setupUI after buttons are created
            
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupUI() {
        let purpleColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        
        // Email Label
        emailLabel = UILabel()
        emailLabel.text = "Email address"
        emailLabel.font = .systemFont(ofSize: 16)
        emailLabel.textColor = .black
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(emailLabel)
        
        // Email TextField
        emailTextField = createTextField(placeholder: "Enter your email address")
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        emailTextField.autocorrectionType = .no
        emailTextField.textContentType = .username
        emailTextField.delegate = self
        contentView.addSubview(emailTextField)
        
        // Password Label
        passwordLabel = UILabel()
        passwordLabel.text = "Password"
        passwordLabel.font = .systemFont(ofSize: 16)
        passwordLabel.textColor = .black
        passwordLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(passwordLabel)
        
        // Password Container
        passwordContainer = UIView()
        passwordContainer.translatesAutoresizingMaskIntoConstraints = false
        passwordContainer.backgroundColor = .white
        passwordContainer.layer.cornerRadius = 8
        passwordContainer.layer.borderWidth = 1
        passwordContainer.layer.borderColor = UIColor.lightGray.cgColor
        contentView.addSubview(passwordContainer)
        
        // Password TextField
        passwordTextField = UITextField()
        passwordTextField.placeholder = "Enter your password"
        passwordTextField.font = .systemFont(ofSize: 16)
        passwordTextField.textColor = .black
        passwordTextField.isSecureTextEntry = true
        passwordTextField.textContentType = .password
        passwordTextField.delegate = self
        passwordTextField.translatesAutoresizingMaskIntoConstraints = false
        passwordContainer.addSubview(passwordTextField)
        
        // Toggle Password Button
        togglePasswordButton = UIButton(type: .system)
        togglePasswordButton.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        togglePasswordButton.tintColor = .black
        togglePasswordButton.translatesAutoresizingMaskIntoConstraints = false
        togglePasswordButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        passwordContainer.addSubview(togglePasswordButton)
        
        // Remember Me Container
        rememberContainer = UIView()
        rememberContainer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(rememberContainer)
        
        // Remember Me Switch
        rememberMeSwitch = UISwitch()
        rememberMeSwitch.onTintColor = purpleColor
        rememberMeSwitch.translatesAutoresizingMaskIntoConstraints = false
        rememberMeSwitch.addTarget(self, action: #selector(rememberMeToggled), for: .valueChanged)
        rememberContainer.addSubview(rememberMeSwitch)
        
        // Remember Me Label
        rememberLabel = UILabel()
        rememberLabel.text = "Remember me"
        rememberLabel.font = .systemFont(ofSize: 15)
        rememberLabel.textColor = .black
        rememberLabel.translatesAutoresizingMaskIntoConstraints = false
        rememberContainer.addSubview(rememberLabel)
        
        // Forgot Password Button
        forgotPasswordButton = UIButton(type: .system)
        forgotPasswordButton.setTitle("Forgot Password?", for: .normal)
        forgotPasswordButton.titleLabel?.font = .systemFont(ofSize: 15)
        forgotPasswordButton.setTitleColor(purpleColor, for: .normal)
        forgotPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordTapped), for: .touchUpInside)
        rememberContainer.addSubview(forgotPasswordButton)
        
        // Sign In Button - fixed at bottom of screen (outside scroll view)
        signInButton = createButton(title: "Sign in", backgroundColor: purpleColor)
        signInButton.addTarget(self, action: #selector(signInButtonTapped), for: .touchUpInside)
        view.addSubview(signInButton)

        // Guest Button — only for users, not organisers
        let isUser = selectedRole != "organiser"
        if isUser {
            guestButton = createButton(title: "Continue as a guest", backgroundColor: purpleColor)
            guestButton.addTarget(self, action: #selector(signInAsGuestTapped), for: .touchUpInside)
            view.addSubview(guestButton)
        }

        // Constraints
        NSLayoutConstraint.activate([
            emailLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            
            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailTextField.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 10),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            
            passwordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 15),
            
            passwordContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordContainer.topAnchor.constraint(equalTo: passwordLabel.bottomAnchor, constant: 10),
            passwordContainer.heightAnchor.constraint(equalToConstant: 50),
            
            passwordTextField.leadingAnchor.constraint(equalTo: passwordContainer.leadingAnchor, constant: 15),
            passwordTextField.trailingAnchor.constraint(equalTo: togglePasswordButton.leadingAnchor, constant: -5),
            passwordTextField.topAnchor.constraint(equalTo: passwordContainer.topAnchor),
            passwordTextField.bottomAnchor.constraint(equalTo: passwordContainer.bottomAnchor),
            
            togglePasswordButton.trailingAnchor.constraint(equalTo: passwordContainer.trailingAnchor, constant: -10),
            togglePasswordButton.centerYAnchor.constraint(equalTo: passwordContainer.centerYAnchor),
            togglePasswordButton.widthAnchor.constraint(equalToConstant: 30),
            togglePasswordButton.heightAnchor.constraint(equalToConstant: 30),
            
            rememberContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            rememberContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            rememberContainer.topAnchor.constraint(equalTo: passwordContainer.bottomAnchor, constant: 20),
            rememberContainer.heightAnchor.constraint(equalToConstant: 30),
            rememberContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            rememberMeSwitch.leadingAnchor.constraint(equalTo: rememberContainer.leadingAnchor),
            rememberMeSwitch.centerYAnchor.constraint(equalTo: rememberContainer.centerYAnchor),
            
            rememberLabel.leadingAnchor.constraint(equalTo: rememberMeSwitch.trailingAnchor, constant: 10),
            rememberLabel.centerYAnchor.constraint(equalTo: rememberContainer.centerYAnchor),
            
            forgotPasswordButton.trailingAnchor.constraint(equalTo: rememberContainer.trailingAnchor),
            forgotPasswordButton.centerYAnchor.constraint(equalTo: rememberContainer.centerYAnchor),
        ])

        if isUser {
            NSLayoutConstraint.activate([
                guestButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
                guestButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
                guestButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
                guestButton.heightAnchor.constraint(equalToConstant: 50),
                
                signInButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
                signInButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
                signInButton.bottomAnchor.constraint(equalTo: guestButton.topAnchor, constant: -15),
                signInButton.heightAnchor.constraint(equalToConstant: 50),
            ])
        } else {
            NSLayoutConstraint.activate([
                signInButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
                signInButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
                signInButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
                signInButton.heightAnchor.constraint(equalToConstant: 50),
            ])
        }

        // Now that signInButton exists, set the scroll view's bottom constraint
        scrollViewBottomConstraint = scrollView.bottomAnchor.constraint(equalTo: signInButton.topAnchor, constant: -10)
        scrollViewBottomConstraint?.isActive = true
    }
    
    private func createTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        textField.backgroundColor = .white
        textField.layer.cornerRadius = 8
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.lightGray.cgColor
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }
    
    private func createButton(title: String, backgroundColor: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 25
        button.layer.masksToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        let keyboardHeight = keyboardFrame.height
        
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = keyboardHeight - self.view.safeAreaInsets.bottom
            self.scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight - self.view.safeAreaInsets.bottom
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = 0
            self.scrollView.verticalScrollIndicatorInsets.bottom = 0
        }
    }
    
    private func loadRememberedEmail() {
        if let rememberedEmail = UserDefaults.standard.string(forKey: "rememberedEmail") {
            emailTextField.text = rememberedEmail
            rememberMeSwitch.isOn = true
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func backButtonTapped() {
        if let navigationController = navigationController {
            if navigationController.viewControllers.count > 1 {
                navigationController.popViewController(animated: true)
            } else {
                if let roleSelectionVC = storyboard?.instantiateViewController(withIdentifier: "RoleSelection") {
                    navigationController.setViewControllers([roleSelectionVC], animated: true)
                }
            }
        } else {
            dismiss(animated: true, completion: nil)
        }
    }
    
    @objc private func rememberMeToggled() {
        if !rememberMeSwitch.isOn {
            UserDefaults.standard.removeObject(forKey: "rememberedEmail")
        }
    }
    
    @objc private func forgotPasswordTapped() {
        let forgotPasswordVC = ForgotPasswordViewController()
        navigationController?.pushViewController(forgotPasswordVC, animated: true)
    }
    
    @objc private func signInButtonTapped() {
        
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            displayAlert(message: "Please enter both email and password")
            return
        }
        
        showLoading("Signing in...")

        Task {
            do {
                // ── Step 1: Check if this account was deleted ──────────────────
                // We check deleted_accounts first, but we also verify whether the
                // user has re-registered since the deletion.
                // If the email is in the blocklist BUT a profile also exists, it
                // means they signed up again — so we allow them through.
                // Only block when the email is deleted AND has no active profile.
                struct DeletedRecord: Decodable { let email: String }
                let deletedResults: [DeletedRecord] = try await SupabaseManager.shared.client
                    .from("deleted_accounts")
                    .select("email")
                    .eq("email", value: email.lowercased())
                    .execute()
                    .value

                if !deletedResults.isEmpty {
                    // Secondary check: does a profile exist for this email?
                    // If yes → the user re-registered after deleting → allow sign-in.
                    // If no  → account is truly deleted → block sign-in.
                    let existingProfiles: [SupaProfile] = try await SupabaseManager.shared.client
                        .from("profiles")
                        .select("id")
                        .eq("email", value: email.lowercased())
                        .limit(1)
                        .execute()
                        .value

                    if existingProfiles.isEmpty {
                        // Truly deleted and not re-registered — block.
                        await MainActor.run {
                            self.hideLoading()
                            self.displayAlert(message: "This account has been deleted and cannot be used to sign in.")
                        }
                        return
                    }
                    // Profile exists → they re-registered, fall through to sign-in.
                }

                // ── Step 2: Normal Supabase sign-in ───────────────────────────
                try await SupabaseManager.shared.signIn(email: email, password: password)
                
                let profile = try await SupabaseManager.shared.fetchProfile()
                let role = profile.role ?? "user"
                
                await MainActor.run {
                    self.hideLoading()
                    
                    // Save email only if Remember Me is on
                    if self.rememberMeSwitch.isOn {
                        UserDefaults.standard.set(email, forKey: "rememberedEmail")
                    } else {
                        UserDefaults.standard.removeObject(forKey: "rememberedEmail")
                    }
                    
                    UserDefaults.standard.set(email, forKey: "userEmail")
                    UserDefaults.standard.set(role,  forKey: "userRole")
                    UserDefaults.standard.set(profile.fullName, forKey: "userName")
                    UserDefaults.standard.set(true,  forKey: "isLoggedIn")
                    
                    if let sceneDelegate = UIApplication.shared.connectedScenes
                        .first?.delegate as? SceneDelegate {
                        sceneDelegate.navigateToHome(role: role)
                    }
                }
            } catch {
                await MainActor.run {
                    self.hideLoading()
                    self.displayAlert(message: "Sign In Error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    @objc private func signInAsGuestTapped() {
        UserDefaults.standard.set("guest", forKey: "userEmail")
        UserDefaults.standard.set(true, forKey: "isGuest")
        UserDefaults.standard.set(selectedRole, forKey: "userRole")
        
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            sceneDelegate.navigateToHome(role: selectedRole)
        }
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
    
    @objc private func togglePasswordVisibility() {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        
        let imageName = isPasswordVisible ? "eye" : "eye.slash"
        togglePasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    private func displayAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension SignInViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailTextField {
            passwordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}

extension SignInViewController: UIScrollViewDelegate {
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        // Dismiss keyboard when user starts scrolling
        view.endEditing(true)
    }
}
