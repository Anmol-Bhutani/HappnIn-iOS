//
//  OTPVerificationViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit
import Supabase
import Auth
import UserNotifications

class OTPVerificationViewController: UIViewController {

    // UI Elements - all programmatic now
    private var backButton: UIButton!
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var iconImageView: UIImageView!
    private var titleLabel: UILabel!
    private var subtitleLabel: UILabel!
    private var otpStackView: UIStackView!
    private var resendButton: UIButton!
    private var continueButton: UIButton!
    
    var userEmail: String = ""
    private var otpTextFields: [UITextField] = []
    private var fieldPreviousText: [Int: String] = [:] // Track previous text for each field
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        setupBackButton()
        setupScrollView()
        setupUI()
        setupButtons()
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        // Add swipe up gesture to dismiss keyboard
        let swipeUpGesture = UISwipeGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        swipeUpGesture.direction = .up
        scrollView.addGestureRecognizer(swipeUpGesture)
        
        // Add keyboard observers
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        // Auto-focus first field
        if !otpTextFields.isEmpty {
            otpTextFields[0].becomeFirstResponder()
        }
        
        // Show push notification for OTP received
        showOTPReceivedNotification()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Push Notification
    private func showOTPReceivedNotification() {
        // Check if push notifications are enabled
        guard UserDefaults.standard.bool(forKey: "pushNotificationsEnabled") else {
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "OTP Received"
        content.body = "Your verification code has been sent to \(maskEmail(userEmail))"
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("⚠️ Error showing OTP notification: \(error.localizedDescription)")
            }
        }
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
    
    private func setupScrollView() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .onDrag
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
            
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupUI() {
        // Icon ImageView
        iconImageView = UIImageView(image: UIImage(systemName: "envelope.open"))
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        iconImageView.contentMode = .scaleAspectFit
        contentView.addSubview(iconImageView)
        
        // Title Label
        titleLabel = UILabel()
        titleLabel.text = "Check Your Mailbox"
        titleLabel.font = .boldSystemFont(ofSize: 36)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        // Subtitle Label
        subtitleLabel = UILabel()
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        updateSubtitleWithEmail()
        contentView.addSubview(subtitleLabel)
        
        // OTP Stack View
        otpStackView = UIStackView()
        otpStackView.axis = .horizontal
        otpStackView.distribution = .fillEqually
        otpStackView.spacing = 10
        otpStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(otpStackView)
        
        // Create 8 OTP text fields
        for i in 0..<8 {
            let textField = createOTPTextField(tag: i)
            otpTextFields.append(textField)
            otpStackView.addArrangedSubview(textField)
        }
        
        NSLayoutConstraint.activate([
            iconImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            iconImageView.widthAnchor.constraint(equalToConstant: 60),
            iconImageView.heightAnchor.constraint(equalToConstant: 60),
            
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 30),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            
            otpStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            otpStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            otpStackView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
            otpStackView.heightAnchor.constraint(equalToConstant: 70),
            otpStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }
    
    private func createOTPTextField(tag: Int) -> UITextField {
        let textField = OTPTextField()
        textField.otpDelegate = self
        textField.tag = tag
        textField.delegate = self
        textField.backgroundColor = UIColor(red: 0.949, green: 0.949, blue: 0.949, alpha: 1)
        textField.layer.cornerRadius = 12
        textField.textAlignment = .center
        textField.font = .systemFont(ofSize: 22, weight: .semibold)
        textField.textColor = .black
        textField.keyboardType = .numberPad
        textField.textContentType = .oneTimeCode
        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }
    
    private func setupButtons() {
        // Resend OTP Button
        resendButton = UIButton(type: .system)
        resendButton.setTitle("Resend OTP", for: .normal)
        resendButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        resendButton.setTitleColor(.white, for: .normal)
        resendButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        resendButton.layer.cornerRadius = 25
        resendButton.layer.masksToBounds = true
        resendButton.translatesAutoresizingMaskIntoConstraints = false
        resendButton.addTarget(self, action: #selector(resendOTPTapped), for: .touchUpInside)
        view.addSubview(resendButton)
        
        // Continue Button
        continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue", for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        continueButton.layer.cornerRadius = 25
        continueButton.layer.masksToBounds = true
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        view.addSubview(continueButton)
        
        NSLayoutConstraint.activate([
            resendButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            resendButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
            resendButton.heightAnchor.constraint(equalToConstant: 50),
            scrollView.bottomAnchor.constraint(equalTo: resendButton.topAnchor, constant: -20),
            
            continueButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            continueButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
            continueButton.topAnchor.constraint(equalTo: resendButton.bottomAnchor, constant: 20),
            continueButton.heightAnchor.constraint(equalToConstant: 50),
            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -26)
        ])
    }
    
    private func updateSubtitleWithEmail() {
        if !userEmail.isEmpty {
            let maskedEmail = maskEmail(userEmail)
            subtitleLabel.text = "please enter the 8 digit OTP that we sent to your email (\(maskedEmail))"
        }
    }
    
    private func maskEmail(_ email: String) -> String {
        guard let atIndex = email.firstIndex(of: "@") else { return email }
        let localPart = email[..<atIndex]
        let domainPart = email[atIndex...]
        
        if localPart.count <= 2 {
            return "\(localPart)\(domainPart)"
        }
        
        let firstChar = localPart.first!
        let lastChar = localPart.last!
        let maskedPart = String(repeating: "*", count: localPart.count - 2)
        
        return "\(firstChar)\(maskedPart)\(lastChar)\(domainPart)"
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        let keyboardHeight = keyboardFrame.height
        
        UIView.animate(withDuration: duration) {
            // Adjust scroll view bottom inset
            self.scrollView.contentInset.bottom = keyboardHeight - self.view.safeAreaInsets.bottom
            self.scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight - self.view.safeAreaInsets.bottom
            
            // Calculate if OTP fields are covered by keyboard and scroll only if needed
            if let otpStackView = self.otpStackView {
                let otpFrameInView = otpStackView.convert(otpStackView.bounds, to: self.view)
                let keyboardY = self.view.frame.height - keyboardHeight
                let bottomGap: CGFloat = 20 // Small gap between OTP fields and keyboard
                
                // Only scroll if OTP fields would be covered by keyboard
                if otpFrameInView.maxY + bottomGap > keyboardY {
                    let offsetNeeded = (otpFrameInView.maxY + bottomGap) - keyboardY
                    let newOffset = self.scrollView.contentOffset.y + offsetNeeded
                    self.scrollView.setContentOffset(CGPoint(x: 0, y: newOffset), animated: false)
                }
            }
        }
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = 0
            self.scrollView.verticalScrollIndicatorInsets.bottom = 0
        }
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        let tag = textField.tag
        let previousText = fieldPreviousText[tag] ?? ""
        
        // Handle pasted 8-digit code
        if text.count == 8 {
            for (index, char) in text.enumerated() {
                if index < otpTextFields.count {
                    otpTextFields[index].text = String(char)
                    fieldPreviousText[index] = String(char)
                }
            }
            fieldPreviousText[tag] = text
            otpTextFields.last?.becomeFirstResponder()
            return
        }
        
        // Ensure only 1 digit per field - if user somehow enters multiple, trim it
        if text.count > 1 {
            textField.text = String(text.prefix(1))
            fieldPreviousText[tag] = String(text.prefix(1))
            return
        }
        
        // FORWARD: Field received a digit - move to next field
        if text.count == 1 && previousText.count == 0 {
            if tag < otpTextFields.count - 1 {
                DispatchQueue.main.async {
                    self.otpTextFields[tag + 1].becomeFirstResponder()
                }
            }
            fieldPreviousText[tag] = text
            return
        }
        
        // BACKWARD: Field became empty (user deleted the character)
        // Update tracking so next delete press will trigger continuous backward movement
        if text.count == 0 && previousText.count == 1 {
            fieldPreviousText[tag] = ""
            return
        }
        
        // Update tracking for any other changes
        fieldPreviousText[tag] = text
    }
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func resendOTPTapped() {
        // Clear all OTP fields and tracking
        for textField in otpTextFields {
            textField.text = ""
        }
        fieldPreviousText.removeAll() // Clear tracking dictionary
        if !otpTextFields.isEmpty {
            otpTextFields[0].becomeFirstResponder()
        }

        guard !userEmail.isEmpty else {
            displayAlert(message: "Missing email for OTP resend")
            return
        }

        // Show loading overlay while resending
        showLoading("Resending OTP...")

        Task {
            // Determine whether this is a signup confirmation or password recovery flow
            let isRecoveryFlow = self.navigationController?.viewControllers.contains(where: { $0 is ForgotPasswordViewController }) ?? false

            do {
                if isRecoveryFlow {
                    // For password recovery, Supabase recommends calling resetPasswordForEmail again
                    try await SupabaseManager.shared.resetPassword(email: self.userEmail)
                } else {
                    // For signup confirmation, use the resend endpoint with .signup
                    try await SupabaseManager.shared.resendOTP(email: self.userEmail, type: .signup)
                }

                await MainActor.run {
                    self.hideLoading()
                    let message = isRecoveryFlow
                        ? "We have sent a new password reset email/OTP to \(self.maskEmail(self.userEmail))."
                        : "We have sent a new verification email/OTP to \(self.maskEmail(self.userEmail))."

                    let alert = UIAlertController(title: "OTP Sent", message: message, preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
            } catch {
                await MainActor.run {
                    self.hideLoading()
                    self.displayAlert(message: "Failed to resend OTP: \(error.localizedDescription)")
                }
            }
        }
    }
    
    @objc private func continueButtonTapped() {
        let otp = otpTextFields.compactMap { $0.text }.joined()
        guard otp.count == 8 else {
            displayAlert(message: "Please enter the 8-digit code")
            return
        }
        
        // Show loading overlay
        showLoading("Verifying...")

        Task {
            do {
                // Determine if this is a signup verification or password reset verification
                let otpType: EmailOTPType = (self.navigationController?.viewControllers.contains(where: { $0 is ForgotPasswordViewController }) ?? false) ? .recovery : .signup
                
                try await SupabaseManager.shared.verifyOTP(email: userEmail, token: otp, type: otpType)
                
                await MainActor.run {
                    self.hideLoading()
                    if otpType == .recovery {
                        self.navigateToCreateNewPassword()
                    } else {
                        // Success! User is signed in. Navigate to Role-based Home.
                        self.navigateToFinalScreen()
                    }
                }
            } catch {
                await MainActor.run {
                    self.hideLoading()
                    self.displayAlert(message: "Verification failed: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func navigateToFinalScreen() {
        // Fetch role from profile (via Supabase or local cache if we saved it during signup)
        // For now, using the role stored in UserDefaults during role selection
        let selectedRole = UserDefaults.standard.string(forKey: "selectedRole") ?? "user"
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let identifier = selectedRole == "user" ? "UserHome-01-ID" : "OrganiserHome-01-ID"
        let homeVC = storyboard.instantiateViewController(withIdentifier: identifier)
        
        UserDefaults.standard.set(true, forKey: "isLoggedIn")
        UserDefaults.standard.set(userEmail, forKey: "userEmail")
        UserDefaults.standard.set(selectedRole, forKey: "userRole")
        
        navigationController?.setViewControllers([homeVC], animated: true)
    }
    
    private func navigateToCreateNewPassword() {
        let newPasswordVC = CreateNewPasswordViewController()
        newPasswordVC.userEmail = userEmail
        navigationController?.pushViewController(newPasswordVC, animated: true)
    }
    
    private func displayAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

extension OTPVerificationViewController: UITextFieldDelegate {

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""

        if string.isEmpty {
            // Field has content → let the system (super.deleteBackward) erase the digit normally.
            // Field is empty   → return false; OTPTextField.deleteBackward handles the cascade.
            return !currentText.isEmpty
        }

        // Only allow a single decimal digit when the field is still empty.
        let allowedCharacters = CharacterSet.decimalDigits
        let characterSet = CharacterSet(charactersIn: string)
        return allowedCharacters.isSuperset(of: characterSet) && currentText.isEmpty
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 0.1)
        fieldPreviousText[textField.tag] = textField.text ?? ""
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor(red: 0.949, green: 0.949, blue: 0.949, alpha: 1.0)
    }
}

// MARK: - OTPTextFieldDelegate
extension OTPVerificationViewController: OTPTextFieldDelegate {
    /// Called by OTPTextField.deleteBackward() when the field is already empty.
    func otpTextFieldDidDeleteBackwardOnEmpty(_ field: OTPTextField) {
        let tag = field.tag
        guard tag > 0 else { return }

        let previousField = otpTextFields[tag - 1]

        // Clear the previous field's content so the next delete will cascade further.
        previousField.text = ""
        fieldPreviousText[tag - 1] = ""

        // Move focus — the previous field is now empty, so the NEXT delete
        // will again trigger this delegate and keep cascading leftward.
        previousField.becomeFirstResponder()
    }
}

// MARK: - OTPTextField (custom subclass to intercept deleteBackward)
protocol OTPTextFieldDelegate: AnyObject {
    /// Fired when the user presses ⌫ on a field that is already empty.
    func otpTextFieldDidDeleteBackwardOnEmpty(_ field: OTPTextField)
}

final class OTPTextField: UITextField {
    weak var otpDelegate: OTPTextFieldDelegate?

    override func deleteBackward() {
        let wasEmpty = text?.isEmpty ?? true
        // Let the system delete whatever character is present (if any).
        super.deleteBackward()
        // If the field was already empty before the keypress, notify the parent
        // so it can clear the previous field and move the cursor there.
        if wasEmpty {
            otpDelegate?.otpTextFieldDidDeleteBackwardOnEmpty(self)
        }
    }
}
