//
//  ForgotPasswordViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit
import Supabase

class ForgotPasswordViewController: UIViewController {

    private var backButton: UIButton!
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var iconImageView: UIImageView!
    private var titleLabel: UILabel!
    private var subtitleLabel: UILabel!
    private var emailTextField: UITextField!
    private var continueButton: UIButton!
    private var emailErrorLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)

        setupBackButton()
        setupScrollView()
        setupUI()

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)

        emailTextField.delegate = self

        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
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

    private func setupScrollView() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .onDrag
        view.addSubview(scrollView)

        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 8),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -96),

            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.heightAnchor)
        ])
    }

    private func setupUI() {
        let purpleColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

        iconImageView = UIImageView(image: UIImage(systemName: "envelope"))
        iconImageView.tintColor = purpleColor
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(iconImageView)

        titleLabel = UILabel()
        titleLabel.text = "Forgot Your\nPassword?"
        titleLabel.font = .boldSystemFont(ofSize: 50)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)

        subtitleLabel = UILabel()
        subtitleLabel.text = "please enter your email address account to\nsend the OTP verification to reset your\npassword"
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = UIColor(red: 0.45, green: 0.45, blue: 0.45, alpha: 1)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(subtitleLabel)

        emailTextField = UITextField()
        emailTextField.attributedPlaceholder = NSAttributedString(
            string: "Enter your email address",
            attributes: [.foregroundColor: UIColor(white: 0.62, alpha: 1.0)]
        )
        emailTextField.backgroundColor = .white
        emailTextField.borderStyle = .none
        emailTextField.layer.cornerRadius = 8
        emailTextField.layer.borderWidth = 1.0
        emailTextField.layer.borderColor = UIColor.lightGray.cgColor
        emailTextField.font = .systemFont(ofSize: 16)
        emailTextField.textColor = UIColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1)
        emailTextField.autocapitalizationType = .none
        emailTextField.keyboardType = .emailAddress
        emailTextField.returnKeyType = .done
        emailTextField.autocorrectionType = .no
        emailTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
        emailTextField.leftViewMode = .always
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.addTarget(self, action: #selector(emailFieldDidChange), for: .editingChanged)
        contentView.addSubview(emailTextField)

        // Inline error label (hidden by default)
        emailErrorLabel = UILabel()
        emailErrorLabel.text = ""
        emailErrorLabel.font = .systemFont(ofSize: 13, weight: .medium)
        emailErrorLabel.textColor = UIColor(red: 0.87, green: 0.20, blue: 0.27, alpha: 1)
        emailErrorLabel.numberOfLines = 0
        emailErrorLabel.isHidden = true
        emailErrorLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(emailErrorLabel)

        continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue", for: .normal)
        continueButton.backgroundColor = purpleColor
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        continueButton.layer.cornerRadius = 25
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        view.addSubview(continueButton)

        NSLayoutConstraint.activate([
            iconImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 100),
            iconImageView.widthAnchor.constraint(equalToConstant: 48),
            iconImageView.heightAnchor.constraint(equalToConstant: 48),

            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 28),

            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 36),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -36),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),

            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailTextField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 52),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),

            emailErrorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            emailErrorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            emailErrorLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 8),

            contentView.bottomAnchor.constraint(greaterThanOrEqualTo: emailErrorLabel.bottomAnchor, constant: 30),

            continueButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 30),
            continueButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -30),
            continueButton.heightAnchor.constraint(equalToConstant: 50),
            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -26)
        ])
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardHeight = keyboardFrame.height
        scrollView.contentInset.bottom = keyboardHeight + 20
        scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight + 20
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Email live-clear
    @objc private func emailFieldDidChange() {
        clearEmailError()
    }

    // MARK: - Inline error helpers
    private func showEmailError(_ message: String) {
        emailErrorLabel.text = message
        emailErrorLabel.isHidden = false
        emailTextField.layer.borderColor = UIColor(red: 0.87, green: 0.20, blue: 0.27, alpha: 1).cgColor
        emailTextField.layer.borderWidth = 1.5
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.timingFunction = CAMediaTimingFunction(name: .linear)
        shake.duration = 0.45
        shake.values = [0, -10, 10, -8, 8, -5, 5, 0]
        emailTextField.layer.add(shake, forKey: "shake")
    }

    private func clearEmailError() {
        emailErrorLabel.isHidden = true
        emailErrorLabel.text = ""
        emailTextField.layer.borderColor = UIColor.lightGray.cgColor
        emailTextField.layer.borderWidth = 1.0
    }

    @objc private func continueButtonTapped() {
        view.endEditing(true)

        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !email.isEmpty else {
            showEmailError("Please enter your email address.")
            return
        }

        guard isValidEmail(email) else {
            showEmailError("Please enter a valid email address.")
            return
        }

        showLoading("Checking account...")

        Task {
            do {
                // ── Step 1: Verify the email exists in our profiles table ──────────
                let matches: [SupaProfile] = try await SupabaseManager.shared.client
                    .from("profiles")
                    .select("id")
                    .eq("email", value: email.lowercased())
                    .limit(1)
                    .execute()
                    .value

                guard !matches.isEmpty else {
                    await MainActor.run {
                        self.hideLoading()
                        self.showEmailError("No account found with this email address. Please check and try again.")
                    }
                    return
                }

                // ── Step 2: Email exists — send the reset OTP ─────────────────────
                try await SupabaseManager.shared.resetPassword(email: email)

                await MainActor.run {
                    self.hideLoading()
                    self.navigateToOTPVerification(email: email)
                }

            } catch {
                await MainActor.run {
                    self.hideLoading()
                    self.showAlert(message: "Something went wrong. Please try again.")
                }
            }
        }
    }

    private func navigateToOTPVerification(email: String) {
        let otpVC = OTPVerificationViewController()
        otpVC.userEmail = email
        navigationController?.pushViewController(otpVC, animated: true)
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension ForgotPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
