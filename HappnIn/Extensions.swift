//
//  Extensions.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation
import UIKit
import ObjectiveC

// MARK: - Date Extensions
extension Date {
    
    // Format date to string
    func toString(format: String = "dd MMM yyyy") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
    
    // Get date with time
    func getDateWithTime() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, hh:mm a"
        return formatter.string(from: self)
    }
    
    // Check if date is today
    func isToday() -> Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    // Check if date is in weekend
    func isWeekend() -> Bool {
        let weekday = Calendar.current.component(.weekday, from: self)
        return weekday == 1 || weekday == 7 // Sunday or Saturday
    }
}

// MARK: - String Extensions
extension String {
    
    // Check if string is valid email
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    // Check if string is valid phone number
    func isValidPhoneNumber() -> Bool {
        let phoneRegex = "^[0-9]{10}$"
        let phonePredicate = NSPredicate(format:"SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self)
    }
    
    // Check if password is strong
    func isStrongPassword() -> Bool {
        return self.count >= 6
    }
    
    // Trim whitespace
    func trimmed() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Double Extensions
extension Double {
    
    // Format as currency
    func toCurrencyString() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "₹\(Int(self))"
    }
    
    // Format as price
    func toPriceString() -> String {
        return "₹ \(Int(self))"
    }
}

// MARK: - Int Extensions
extension Int {
    
    // Format as currency
    func toCurrencyString() -> String {
        return "₹ \(self)"
    }
}

// MARK: - UIImage Extensions
extension UIImage {
    
    // Convert to Data
    func toData() -> Data? {
        return self.jpegData(compressionQuality: 0.8)
    }
    
    // Resize image
    func resize(to size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        self.draw(in: CGRect(origin: .zero, size: size))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage
    }
}

// MARK: - UIImageView Extensions
extension UIImageView {
    
    // Load image from URL
    func loadImage(from urlString: String, placeholder: UIImage? = nil) {
        // Set placeholder first
        self.image = placeholder
        
        // Validate URL
        guard let url = URL(string: urlString) else {
            return
        }
        
        // Load image asynchronously
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self,
                  let data = data,
                  error == nil,
                  let image = UIImage(data: data) else {
                return
            }
            
            DispatchQueue.main.async {
                self.image = image
            }
        }.resume()
    }
}

// MARK: - Data Extensions
extension Data {
    
    // Convert to UIImage
    func toImage() -> UIImage? {
        return UIImage(data: self)
    }
}

// MARK: - Array Extensions
extension Array {
    
    // Safe subscript
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - UserDefaults Extensions
extension UserDefaults {
    
    // Save custom object
    func setCustomObject<T: Codable>(_ object: T, forKey key: String) {
        if let encoded = try? JSONEncoder().encode(object) {
            set(encoded, forKey: key)
        }
    }
    
    // Get custom object
    func getCustomObject<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        if let data = data(forKey: key),
           let decoded = try? JSONDecoder().decode(type, from: data) {
            return decoded
        }
        return nil
    }
}

// MARK: - UIViewController Extensions
extension UIViewController {
    
    // Enforce light mode to ignore system dark mode
    func enforceLightMode() {
        if #available(iOS 13.0, *) {
            self.overrideUserInterfaceStyle = .light
        }
    }
    
    // Show alert
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // Show alert with completion
    func showAlert(title: String, message: String, completion: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion()
        })
        present(alert, animated: true)
    }
}

// MARK: - UIColor Extensions
extension UIColor {
    
    // App primary color (purple)
    static var appPrimary: UIColor {
        return UIColor(red: 0.5, green: 0.0, blue: 1.0, alpha: 1.0) // Purple color
    }
    
    // App secondary color
    static var appSecondary: UIColor {
        return UIColor(red: 0.8, green: 0.0, blue: 0.8, alpha: 1.0) // Pink-purple color
    }
}

// MARK: - JSON Helpers
extension JSONDecoder {
    
    /// Decoder configured with ISO8601 dates for all sample JSON files.
    static func appDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

extension JSONEncoder {
    
    /// Encoder configured with ISO8601 dates so saved files stay human readable.
    static func appEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension Bundle {
    
    /// Loads a JSON resource from the app bundle and decodes it into the requested type.
    func decodeJSON<T: Decodable>(_ fileName: String) -> T? {
        guard let url = url(forResource: fileName, withExtension: "json") else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder.appDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Error decoding JSON \(fileName): \(error)")
            return nil
        }
    }
}

extension FileManager {
    
    /// Handy helper to reach the Documents directory path once.
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

// MARK: - UIButton Extensions (Prevent Double Tap)
extension UIButton {
    
    private struct AssociatedKeys {
        static var isTapInProgress = "isTapInProgress"
    }
    
    private var isTapInProgress: Bool {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.isTapInProgress) as? Bool ?? false
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.isTapInProgress, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    /// Prevents double tap by disabling the button temporarily
    func preventDoubleTap(duration: TimeInterval = 0.5) {
        guard !isTapInProgress else { return }
        
        isTapInProgress = true
        self.isUserInteractionEnabled = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.isTapInProgress = false
            self?.isUserInteractionEnabled = true
        }
    }
}
