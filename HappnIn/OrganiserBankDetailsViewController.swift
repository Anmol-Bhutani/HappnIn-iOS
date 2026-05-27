//
//  OrganiserBankDetailsViewController.swift
//  HappnIn
//

import UIKit

final class OrganiserBankDetailsViewController: UIViewController, UIScrollViewDelegate, UIGestureRecognizerDelegate {

    private let appPurple = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = .black
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Bank Details"
        lbl.font = UIFont.boldSystemFont(ofSize: 30)
        lbl.textColor = .black
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let footerDivider = UIView()

    private let accountHolderField = UITextField()
    private let bankNameField = UITextField()
    private let accountNumberField = UITextField()
    private let ifscField = UITextField()
    private let upiField = UITextField()
    private let saveButton = UIButton(type: .system)

    private var lastScrollOffsetY: CGFloat = 0
    private var isKeyboardVisible = false
    private var isUserDraggingScroll = false
    private var suppressKeyboardDismiss = false
    private var keyboardDismissTap: UITapGestureRecognizer?
    private var keyboardFrameInView: CGRect = .zero

    private let fieldKeyboardPadding: CGFloat = 12

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
        setupKeyboardHandling()
        loadDetails()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Layout

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .none
        scrollView.alwaysBounceVertical = true
        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = true

        contentView.translatesAutoresizingMaskIntoConstraints = false
        footerDivider.translatesAutoresizingMaskIntoConstraints = false
        footerDivider.backgroundColor = .clear

        saveButton.setTitle("Save Bank Details", for: .normal)
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.backgroundColor = appPurple
        saveButton.layer.cornerRadius = 25
        saveButton.clipsToBounds = true
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        view.addSubview(footerDivider)
        view.addSubview(saveButton)

        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        let intro = UILabel()
        intro.text = "Add the bank account where you want to receive event payouts. These details are saved securely and attached to each payout request."
        intro.font = .systemFont(ofSize: 15)
        intro.textColor = .secondaryLabel
        intro.numberOfLines = 0
        intro.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(intro)

        configureField(accountHolderField, placeholder: "Account holder name (as per bank)")
        configureField(bankNameField, placeholder: "Bank name")
        configureField(accountNumberField, placeholder: "Account number", keyboard: .numberPad)
        configureField(ifscField, placeholder: "IFSC code", autocapitalization: .allCharacters)
        configureField(upiField, placeholder: "UPI ID (optional)")

        for f in [accountHolderField, bankNameField, accountNumberField, ifscField, upiField] {
            contentView.addSubview(f)
        }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),

            // Fixed footer button — stays at bottom; keyboard covers it while typing
            saveButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 40),
            saveButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -40),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),

            footerDivider.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerDivider.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footerDivider.heightAnchor.constraint(equalToConstant: 1),
            footerDivider.bottomAnchor.constraint(equalTo: saveButton.topAnchor, constant: -16),

            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerDivider.topAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            intro.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            intro.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            intro.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            accountHolderField.topAnchor.constraint(equalTo: intro.bottomAnchor, constant: 24),
            accountHolderField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            accountHolderField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            accountHolderField.heightAnchor.constraint(equalToConstant: 48),

            bankNameField.topAnchor.constraint(equalTo: accountHolderField.bottomAnchor, constant: 16),
            bankNameField.leadingAnchor.constraint(equalTo: accountHolderField.leadingAnchor),
            bankNameField.trailingAnchor.constraint(equalTo: accountHolderField.trailingAnchor),
            bankNameField.heightAnchor.constraint(equalToConstant: 48),

            accountNumberField.topAnchor.constraint(equalTo: bankNameField.bottomAnchor, constant: 16),
            accountNumberField.leadingAnchor.constraint(equalTo: accountHolderField.leadingAnchor),
            accountNumberField.trailingAnchor.constraint(equalTo: accountHolderField.trailingAnchor),
            accountNumberField.heightAnchor.constraint(equalToConstant: 48),

            ifscField.topAnchor.constraint(equalTo: accountNumberField.bottomAnchor, constant: 16),
            ifscField.leadingAnchor.constraint(equalTo: accountHolderField.leadingAnchor),
            ifscField.trailingAnchor.constraint(equalTo: accountHolderField.trailingAnchor),
            ifscField.heightAnchor.constraint(equalToConstant: 48),

            upiField.topAnchor.constraint(equalTo: ifscField.bottomAnchor, constant: 16),
            upiField.leadingAnchor.constraint(equalTo: accountHolderField.leadingAnchor),
            upiField.trailingAnchor.constraint(equalTo: accountHolderField.trailingAnchor),
            upiField.heightAnchor.constraint(equalToConstant: 48),
            upiField.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
        ])
    }

    private func configureField(
        _ field: UITextField,
        placeholder: String,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .words
    ) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.font = .systemFont(ofSize: 16)
        field.keyboardType = keyboard
        field.autocapitalizationType = autocapitalization
        field.translatesAutoresizingMaskIntoConstraints = false
        field.delegate = self
    }

    // MARK: - Keyboard

    private func setupKeyboardHandling() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        scrollView.addGestureRecognizer(tap)
        keyboardDismissTap = tap

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Don't steal taps from text fields — only dismiss when tapping empty scroll area
        if touch.view is UITextField { return false }
        return true
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curveValue = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else { return }

        isKeyboardVisible = true
        suppressKeyboardDismiss = true
        keyboardFrameInView = view.convert(frame, from: view.window)

        applyKeyboardScrollInset()

        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: UIView.AnimationOptions(rawValue: curveValue << 16),
            animations: { [weak self] in
                self?.view.layoutIfNeeded()
            },
            completion: { [weak self] _ in
                guard let self,
                      let activeField = self.view.findFirstResponder() as? UITextField else {
                    self?.suppressKeyboardDismiss = false
                    return
                }
                self.scrollActiveFieldIntoView(activeField, animated: true)
            }
        )
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curveValue = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else {
            resetKeyboardScrollInset()
            return
        }

        isKeyboardVisible = false
        keyboardFrameInView = .zero
        suppressKeyboardDismiss = true

        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: UIView.AnimationOptions(rawValue: curveValue << 16),
            animations: { [weak self] in
                self?.resetKeyboardScrollInset()
                self?.view.layoutIfNeeded()
            },
            completion: { [weak self] _ in
                self?.suppressKeyboardDismiss = false
            }
        )
    }

    /// How much of the scroll view is covered by the keyboard (in points).
    private func keyboardOverlapHeight() -> CGFloat {
        guard isKeyboardVisible, keyboardFrameInView != .zero else { return 0 }
        let scrollFrameInView = scrollView.convert(scrollView.bounds, to: view)
        let overlap = scrollFrameInView.maxY - keyboardFrameInView.minY
        return max(0, overlap)
    }

    private func applyKeyboardScrollInset() {
        let overlap = keyboardOverlapHeight()
        scrollView.contentInset.bottom = overlap + fieldKeyboardPadding
        scrollView.verticalScrollIndicatorInsets.bottom = overlap + fieldKeyboardPadding
    }

    private func resetKeyboardScrollInset() {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    /// Scroll the minimum amount so the field sits just above the keyboard — never over-scroll.
    private func scrollActiveFieldIntoView(_ field: UITextField, animated: Bool) {
        applyKeyboardScrollInset()

        let fieldRect = field.convert(field.bounds, to: scrollView)
        let overlap = keyboardOverlapHeight()
        let visibleHeight = scrollView.bounds.height - overlap

        guard visibleHeight > 0 else {
            suppressKeyboardDismiss = false
            return
        }

        var targetOffsetY = scrollView.contentOffset.y

        let fieldTop = fieldRect.minY
        let fieldBottom = fieldRect.maxY
        let visibleTop = scrollView.contentOffset.y
        let visibleBottom = visibleTop + visibleHeight - fieldKeyboardPadding

        if fieldBottom > visibleBottom {
            // Move down just enough so field bottom clears the keyboard
            targetOffsetY = fieldBottom - visibleHeight + fieldKeyboardPadding
        } else if fieldTop < visibleTop + fieldKeyboardPadding {
            // Move up just enough if field is clipped at top
            targetOffsetY = fieldTop - fieldKeyboardPadding
        } else {
            // Already positioned correctly — do not scroll
            suppressKeyboardDismiss = false
            return
        }

        let maxOffsetY = max(
            0,
            scrollView.contentSize.height + scrollView.contentInset.bottom - scrollView.bounds.height
        )
        targetOffsetY = min(max(0, targetOffsetY), maxOffsetY)

        guard abs(targetOffsetY - scrollView.contentOffset.y) > 1 else {
            suppressKeyboardDismiss = false
            return
        }

        suppressKeyboardDismiss = true
        scrollView.setContentOffset(CGPoint(x: 0, y: targetOffsetY), animated: animated)

        let delay = animated ? 0.35 : 0.05
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.suppressKeyboardDismiss = false
        }
    }

    // MARK: - Scroll — dismiss keyboard only on intentional upward user drag

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        isUserDraggingScroll = true
        lastScrollOffsetY = scrollView.contentOffset.y
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { isUserDraggingScroll = false }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        isUserDraggingScroll = false
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard isKeyboardVisible,
              isUserDraggingScroll,
              !suppressKeyboardDismiss else { return }

        let currentY = scrollView.contentOffset.y
        let delta = currentY - lastScrollOffsetY

        // User swiped up (content moves up) → dismiss keyboard
        if delta > 10 {
            view.endEditing(true)
            isUserDraggingScroll = false
        }

        lastScrollOffsetY = currentY
    }

    // MARK: - Data

    private func loadDetails() {
        LoadingOverlay.shared.show(on: view)
        Task {
            defer { Task { @MainActor in LoadingOverlay.shared.hide() } }
            do {
                if let d = try await SupabaseManager.shared.fetchOrganiserBankDetails() {
                    await MainActor.run {
                        accountHolderField.text = d.accountHolderName
                        bankNameField.text = d.bankName
                        accountNumberField.text = d.accountNumber
                        ifscField.text = d.ifscCode
                        upiField.text = d.upiId
                    }
                }
            } catch {
                await MainActor.run {
                    showAlert("Error", error.localizedDescription)
                }
            }
        }
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func saveTapped() {
        guard let holder = accountHolderField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !holder.isEmpty,
              let bank = bankNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !bank.isEmpty,
              let account = accountNumberField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !account.isEmpty,
              let ifsc = ifscField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !ifsc.isEmpty else {
            showAlert("Missing details", "Please fill account holder name, bank name, account number, and IFSC.")
            return
        }

        let details = SupaOrganiserBankDetails(
            id: nil,
            organiserId: nil,
            accountHolderName: holder,
            bankName: bank,
            accountNumber: account,
            ifscCode: ifsc.uppercased(),
            upiId: upiField.text?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty,
            updatedAt: nil
        )

        LoadingOverlay.shared.show(message: "Saving...", on: view)
        Task {
            defer { Task { @MainActor in LoadingOverlay.shared.hide() } }
            do {
                try await SupabaseManager.shared.upsertOrganiserBankDetails(details)
                await MainActor.run {
                    showAlert("Saved", "Bank details saved. You can now request a payout.") { [weak self] in
                        self?.navigationController?.popViewController(animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    showAlert("Error", error.localizedDescription)
                }
            }
        }
    }

    private func showAlert(_ title: String, _ message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion?() })
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension OrganiserBankDetailsViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        guard isKeyboardVisible else { return }
        DispatchQueue.main.async { [weak self] in
            self?.scrollActiveFieldIntoView(textField, animated: true)
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case accountHolderField: bankNameField.becomeFirstResponder()
        case bankNameField: accountNumberField.becomeFirstResponder()
        case accountNumberField: ifscField.becomeFirstResponder()
        case ifscField: upiField.becomeFirstResponder()
        default: textField.resignFirstResponder()
        }
        return true
    }
}

// MARK: - Helpers

private extension UIView {
    func findFirstResponder() -> UIResponder? {
        if isFirstResponder { return self }
        for subview in subviews {
            if let found = subview.findFirstResponder() { return found }
        }
        return nil
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
