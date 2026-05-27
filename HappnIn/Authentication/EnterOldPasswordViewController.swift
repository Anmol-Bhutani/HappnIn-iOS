//
//  EnterOldPasswordViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 9/12/2025.
//

import UIKit

class EnterOldPasswordViewController: UIViewController, UIGestureRecognizerDelegate {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var oldPasswordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var toggleOldPasswordButton: UIButton!
    @IBOutlet weak var toggleConfirmPasswordButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var oldPasswordContainer: UIView!
    @IBOutlet weak var confirmPasswordContainer: UIView!
    
    // MARK: - Properties
    private var isOldPasswordVisible = false
    private var isConfirmPasswordVisible = false
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKeyboardDismissal()
        setupKeyboardObservers()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    private func setupUI() {
        // Set secure text entry
        oldPasswordTextField?.isSecureTextEntry = true
        confirmPasswordTextField?.isSecureTextEntry = true
        
        // Set placeholders for text fields
        oldPasswordTextField?.placeholder = "Enter your old password"
        confirmPasswordTextField?.placeholder = "Confirm your old password"
        
        // Set placeholder color to match Sign In screen
        oldPasswordTextField?.attributedPlaceholder = NSAttributedString(
            string: "Enter your old password",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        confirmPasswordTextField?.attributedPlaceholder = NSAttributedString(
            string: "Confirm your old password",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        
        // Add left padding to text fields for proper placeholder spacing
        oldPasswordTextField?.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
        oldPasswordTextField?.leftViewMode = .always
        confirmPasswordTextField?.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
        confirmPasswordTextField?.leftViewMode = .always
        
        // Set initial eye button images
        toggleOldPasswordButton?.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        toggleConfirmPasswordButton?.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        
        // Set button tint colors
        toggleOldPasswordButton?.tintColor = .black
        toggleConfirmPasswordButton?.tintColor = .black
        backButton?.tintColor = .black
        
        // Set continue button corner radius
        continueButton?.layer.cornerRadius = 25
        continueButton?.clipsToBounds = true
        
        // Set border styling for password containers - Match Sign In screen
        if let container = oldPasswordContainer {
            setupContainerBorder(container)
        }
        if let container = confirmPasswordContainer {
            setupContainerBorder(container)
        }
    }
    
    private func setupContainerBorder(_ container: UIView) {
        // Match Sign In screen styling
        container.layer.cornerRadius = 8
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.lightGray.cgColor
        container.clipsToBounds = true
    }
    
    private func setupKeyboardDismissal() {
        // Add pan gesture to detect swipe up and dismiss keyboard
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        panGesture.delegate = self
        view.addGestureRecognizer(panGesture)
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let scrollView = scrollView else { return }
        
        let keyboardHeight = keyboardFrame.height
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardHeight, right: 0)
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
        
        // Scroll to the active text field if it's the confirm password field
        if confirmPasswordTextField.isFirstResponder {
            // Get the text field's position in the view
            let textFieldFrame = confirmPasswordTextField.convert(confirmPasswordTextField.bounds, to: view)
            let textFieldBottom = textFieldFrame.maxY
            
            // Calculate the visible area (screen height - keyboard height)
            let visibleHeight = view.frame.height - keyboardHeight
            
            // Only scroll if the text field would be covered by keyboard
            if textFieldBottom > visibleHeight - 20 {
                // Calculate how much to scroll: just enough to show the field above keyboard with small padding
                let scrollAmount = textFieldBottom - visibleHeight + 20
                scrollView.setContentOffset(CGPoint(x: 0, y: scrollAmount), animated: true)
            }
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView?.contentInset = .zero
        scrollView?.scrollIndicatorInsets = .zero
    }
    
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        if gesture.state == .ended {
            let velocity = gesture.velocity(in: view)
            // Check if swipe is upward (negative y velocity) and significant
            if velocity.y < -500 {
                dismissKeyboard()
            }
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - UIGestureRecognizerDelegate
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    // MARK: - IBActions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func toggleOldPasswordVisibility(_ sender: UIButton) {
        isOldPasswordVisible.toggle()
        oldPasswordTextField.isSecureTextEntry = !isOldPasswordVisible
        
        let imageName = isOldPasswordVisible ? "eye" : "eye.slash"
        toggleOldPasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @IBAction func toggleConfirmPasswordVisibility(_ sender: UIButton) {
        isConfirmPasswordVisible.toggle()
        confirmPasswordTextField.isSecureTextEntry = !isConfirmPasswordVisible
        
        let imageName = isConfirmPasswordVisible ? "eye" : "eye.slash"
        toggleConfirmPasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @IBAction func continueButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        // Validate passwords
        guard let oldPassword = oldPasswordTextField.text, !oldPassword.isEmpty else {
            showAlert(message: "Please enter your old password")
            sender.isEnabled = true
            return
        }
        
        guard let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            showAlert(message: "Please confirm your old password")
            sender.isEnabled = true
            return
        }
        
        guard oldPassword == confirmPassword else {
            showAlert(message: "Passwords do not match")
            sender.isEnabled = true
            return
        }
        
        // Navigate to Create New Password screen (programmatic VC)
        let createNewPasswordVC = CreateNewPasswordViewController()
        createNewPasswordVC.userEmail = UserDefaults.standard.string(forKey: "userEmail") ?? ""
        navigationController?.pushViewController(createNewPasswordVC, animated: true)
    }
    
    // MARK: - Helper Methods
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
