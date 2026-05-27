//
//  UserAndOrganiserDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Common Data Model for User and Organiser
struct UserAndOrganiserDataModel: Codable {
    
    // MARK: - Properties
    var fullName: String
    var emailAddress: String
    var phoneNumber: String
    var password: String
    var confirmPassword: String
    var profilePhoto: Data?
    var userType: UserType
    
    // MARK: - User Type Enum
    enum UserType: String, Codable {
        case user
        case organiser
        case guest
    }
    
    // MARK: - Initializer
    init(fullName: String = "", emailAddress: String = "", phoneNumber: String = "", password: String = "", confirmPassword: String = "", profilePhoto: Data? = nil, userType: UserType = .user) {
        self.fullName = fullName
        self.emailAddress = emailAddress
        self.phoneNumber = phoneNumber
        self.password = password
        self.confirmPassword = confirmPassword
        self.profilePhoto = profilePhoto
        self.userType = userType
    }
    
    // MARK: - Create Account Functionality
    func createAccount() -> Bool {
        // Check if all required fields are filled
        if fullName.isEmpty || emailAddress.isEmpty || phoneNumber.isEmpty || password.isEmpty || confirmPassword.isEmpty {
            return false
        }
        
        // Check if password and confirm password match
        if password != confirmPassword {
            return false
        }
        
        // Check if password is strong enough (minimum 6 characters)
        if password.count < 6 {
            return false
        }
        
        // Check if email is valid
        if !isValidEmail(emailAddress) {
            return false
        }
        
        return true
    }
    
    // MARK: - Sign In Functionality
    func signIn(email: String, password: String, rememberMe: Bool) -> Bool {
        // Check if email and password match
        if email == emailAddress && password == self.password {
            // If remember me is checked, save credentials
            if rememberMe {
                saveCredentials(email: email, password: password)
            }
            return true
        }
        return false
    }
    
    // MARK: - Sign In with Apple Functionality
    func signInWithApple() -> Bool {
        // Placeholder for Apple Sign In
        return true
    }
    
//    // MARK: - Sign In with Google Functionality
//    func signInWithGoogle() -> Bool {
//        // Placeholder for Google Sign In
//        return true
//    }
    
    // MARK: - Sign In as Guest Functionality
    func signInAsGuest() -> Bool {
        // Set user type to guest
        var guestAccount = self
        guestAccount.userType = .guest
        return true
    }
    
    // MARK: - Forgot Password Functionality
    func forgotPassword(email: String) -> Bool {
        // Check if email exists
        if email == emailAddress {
            // Send verification code to email
            sendVerificationCode(to: email)
            return true
        }
        return false
    }
    
    // MARK: - Verify OTP Functionality
    func verifyOTP(otp: String) -> Bool {
        // Check if OTP is valid (4 digits)
        if otp.count == 4 && otp.allSatisfy({ $0.isNumber }) {
            return true
        }
        return false
    }
    
    // MARK: - Reset Password Functionality
    func resetPassword(newPassword: String, confirmNewPassword: String) -> Bool {
        // Check if passwords match
        if newPassword == confirmNewPassword && newPassword.count >= 6 {
            return true
        }
        return false
    }
    
    // MARK: - Update Profile Functionality
    mutating func updateProfile(fullName: String, emailAddress: String, phoneNumber: String, profilePhoto: Data?) {
        self.fullName = fullName
        self.emailAddress = emailAddress
        self.phoneNumber = phoneNumber
        if let photo = profilePhoto {
            self.profilePhoto = photo
        }
    }
    
    // MARK: - Helper Functions
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func saveCredentials(email: String, password: String) {
        // Save credentials to UserDefaults
        UserDefaults.standard.set(email, forKey: "savedEmail")
        UserDefaults.standard.set(password, forKey: "savedPassword")
    }
    
    private func sendVerificationCode(to email: String) {
        // Placeholder for sending verification code
        // In real app, this would send an email with OTP
    }
    
    // MARK: - JSON Helpers
    private static var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("accounts")
            .appendingPathExtension("json")
    }
    
    static func loadAccountsFromDisk() -> [UserAndOrganiserDataModel] {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            return []
        }
        let decoder = JSONDecoder.appDecoder()
        return (try? decoder.decode([UserAndOrganiserDataModel].self, from: storedData)) ?? []
    }
    
    static func saveAccountsToDisk(_ accounts: [UserAndOrganiserDataModel]) {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(accounts) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func sampleUserAccount() -> UserAndOrganiserDataModel {
        Bundle.main.decodeJSON("SampleUserAccount") ?? UserAndOrganiserDataModel()
    }
    
    static func sampleOrganiserAccount() -> UserAndOrganiserDataModel {
        Bundle.main.decodeJSON("SampleOrganiserAccount") ?? UserAndOrganiserDataModel(userType: .organiser)
    }
}



