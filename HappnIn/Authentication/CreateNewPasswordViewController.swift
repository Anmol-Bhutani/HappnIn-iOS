import UIKit

class CreateNewPasswordViewController: UIViewController {
    private var backButton: UIButton!
    private var titleLabel: UILabel!
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var subtitleLabel: UILabel!
    private var passwordLabel: UILabel!
    private var passwordContainer: UIView!
    private var passwordTextField: UITextField!
    private var confirmPasswordLabel: UILabel!
    private var confirmPasswordContainer: UIView!
    private var confirmPasswordTextField: UITextField!
    private var passwordEyeButton: UIButton!
    private var confirmPasswordEyeButton: UIButton!
    private var continueButton: UIButton!

    var userEmail: String = ""

    private var isPasswordVisible = false
    private var isConfirmPasswordVisible = false

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)

        setupBackButton()
        setupTitleLabel()
        setupScrollView()
        setupUI()
        updateSubtitleWithEmail()

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)

        passwordTextField.delegate = self
        confirmPasswordTextField.delegate = self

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

    private func setupTitleLabel() {
        titleLabel = UILabel()
        titleLabel.text = "Create New Password"
        titleLabel.font = .boldSystemFont(ofSize: 36)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 0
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
        view.addSubview(scrollView)

        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -96),

            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func setupUI() {
        let purpleColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

        subtitleLabel = UILabel()
        subtitleLabel.text = "Create a strong password to secure your account and continue safely."
        subtitleLabel.font = .systemFont(ofSize: 15)
        subtitleLabel.textColor = UIColor(red: 0.45, green: 0.45, blue: 0.45, alpha: 1)
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(subtitleLabel)

        passwordLabel = UILabel()
        passwordLabel.text = "New password"
        passwordLabel.font = .systemFont(ofSize: 16)
        passwordLabel.textColor = .black
        passwordLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(passwordLabel)

        passwordContainer = makePasswordContainer()
        contentView.addSubview(passwordContainer)

        passwordTextField = makeSecureTextField(placeholder: "Enter your new password")
        passwordContainer.addSubview(passwordTextField)

        passwordEyeButton = makeEyeButton(action: #selector(togglePasswordVisibility))
        passwordContainer.addSubview(passwordEyeButton)

        confirmPasswordLabel = UILabel()
        confirmPasswordLabel.text = "Confirm password"
        confirmPasswordLabel.font = .systemFont(ofSize: 16)
        confirmPasswordLabel.textColor = .black
        confirmPasswordLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(confirmPasswordLabel)

        confirmPasswordContainer = makePasswordContainer()
        contentView.addSubview(confirmPasswordContainer)

        confirmPasswordTextField = makeSecureTextField(placeholder: "Re-enter your new password")
        confirmPasswordContainer.addSubview(confirmPasswordTextField)

        confirmPasswordEyeButton = makeEyeButton(action: #selector(toggleConfirmPasswordVisibility))
        confirmPasswordContainer.addSubview(confirmPasswordEyeButton)
        confirmPasswordTextField.returnKeyType = .done

        continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue", for: .normal)
        continueButton.backgroundColor = purpleColor
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        continueButton.layer.cornerRadius = 25
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(confirmResetPasswordTapped), for: .touchUpInside)
        view.addSubview(continueButton)

        NSLayoutConstraint.activate([
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            subtitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),

            passwordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 34),

            passwordContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            passwordContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            passwordContainer.topAnchor.constraint(equalTo: passwordLabel.bottomAnchor, constant: 10),
            passwordContainer.heightAnchor.constraint(equalToConstant: 50),

            passwordTextField.leadingAnchor.constraint(equalTo: passwordContainer.leadingAnchor, constant: 15),
            passwordTextField.trailingAnchor.constraint(equalTo: passwordEyeButton.leadingAnchor, constant: -8),
            passwordTextField.topAnchor.constraint(equalTo: passwordContainer.topAnchor),
            passwordTextField.bottomAnchor.constraint(equalTo: passwordContainer.bottomAnchor),

            passwordEyeButton.trailingAnchor.constraint(equalTo: passwordContainer.trailingAnchor, constant: -12),
            passwordEyeButton.centerYAnchor.constraint(equalTo: passwordContainer.centerYAnchor),
            passwordEyeButton.widthAnchor.constraint(equalToConstant: 24),
            passwordEyeButton.heightAnchor.constraint(equalToConstant: 24),

            confirmPasswordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            confirmPasswordLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            confirmPasswordLabel.topAnchor.constraint(equalTo: passwordContainer.bottomAnchor, constant: 18),

            confirmPasswordContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 30),
            confirmPasswordContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -30),
            confirmPasswordContainer.topAnchor.constraint(equalTo: confirmPasswordLabel.bottomAnchor, constant: 10),
            confirmPasswordContainer.heightAnchor.constraint(equalToConstant: 50),

            confirmPasswordTextField.leadingAnchor.constraint(equalTo: confirmPasswordContainer.leadingAnchor, constant: 15),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: confirmPasswordEyeButton.leadingAnchor, constant: -8),
            confirmPasswordTextField.topAnchor.constraint(equalTo: confirmPasswordContainer.topAnchor),
            confirmPasswordTextField.bottomAnchor.constraint(equalTo: confirmPasswordContainer.bottomAnchor),

            confirmPasswordEyeButton.trailingAnchor.constraint(equalTo: confirmPasswordContainer.trailingAnchor, constant: -12),
            confirmPasswordEyeButton.centerYAnchor.constraint(equalTo: confirmPasswordContainer.centerYAnchor),
            confirmPasswordEyeButton.widthAnchor.constraint(equalToConstant: 24),
            confirmPasswordEyeButton.heightAnchor.constraint(equalToConstant: 24),

            contentView.bottomAnchor.constraint(equalTo: confirmPasswordContainer.bottomAnchor, constant: 30),

            continueButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 30),
            continueButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -30),
            continueButton.heightAnchor.constraint(equalToConstant: 50),
            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -26)
        ])
    }

    private func makePasswordContainer() -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .white
        container.layer.cornerRadius = 8
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.lightGray.cgColor
        return container
    }

    private func makeSecureTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(white: 0.62, alpha: 1.0)]
        )
        textField.isSecureTextEntry = true
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        textField.backgroundColor = .clear
        textField.borderStyle = .none
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.textContentType = .newPassword
        textField.returnKeyType = .next
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }

    private func makeEyeButton(action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = .black
        button.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        button.contentHorizontalAlignment = .right
        button.contentVerticalAlignment = .center
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    private func updateSubtitleWithEmail() {
        let maskedEmail = maskEmail(userEmail)
        subtitleLabel.text = "Set a new password for your account (\(maskedEmail))"
    }

    private func maskEmail(_ email: String) -> String {
        guard !email.isEmpty else { return "" }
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

    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func togglePasswordVisibility() {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        passwordEyeButton.setImage(UIImage(systemName: isPasswordVisible ? "eye" : "eye.slash"), for: .normal)
    }

    @objc private func toggleConfirmPasswordVisibility() {
        isConfirmPasswordVisible.toggle()
        confirmPasswordTextField.isSecureTextEntry = !isConfirmPasswordVisible
        confirmPasswordEyeButton.setImage(UIImage(systemName: isConfirmPasswordVisible ? "eye" : "eye.slash"), for: .normal)
    }

    @objc private func confirmResetPasswordTapped() {
        let password = passwordTextField.text ?? ""
        let confirmPassword = confirmPasswordTextField.text ?? ""

        guard !password.isEmpty, !confirmPassword.isEmpty else {
            displayAlert(message: "Please fill in all fields")
            return
        }

        guard password == confirmPassword else {
            displayAlert(message: "Passwords do not match")
            return
        }

        showLoading("Updating password...")

        Task {
            do {
                try await SupabaseManager.shared.updatePassword(newPassword: password)

                await MainActor.run {
                    self.hideLoading()
                    let alert = UIAlertController(title: "Success", message: "Your password has been updated successfully", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                        self.navigateToHome()
                    })
                    self.present(alert, animated: true)
                }
            } catch {
                await MainActor.run {
                    self.hideLoading()
                    self.displayAlert(message: "Failed to update password: \(error.localizedDescription)")
                }
            }
        }
    }

    private func navigateToHome() {
        let selectedRole = UserDefaults.standard.string(forKey: "userRole") ?? "user"
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let identifier = selectedRole == "user" ? "UserHome-01-ID" : "OrganiserHome-01-ID"
        let homeVC = storyboard.instantiateViewController(withIdentifier: identifier)
        navigationController?.setViewControllers([homeVC], animated: true)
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

    private func displayAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

extension CreateNewPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == passwordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            confirmResetPasswordTapped()
        }
        return true
    }
}
