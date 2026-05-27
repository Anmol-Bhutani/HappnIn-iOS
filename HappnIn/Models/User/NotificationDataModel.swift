//
//  NotificationDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - User Notification Data Model
struct UserNotification: Codable, Equatable {
    
    // MARK: - Properties
    var notificationId: String
    var eventId: String
    var eventImage: Data?
    var notificationTitle: String
    var notificationMessage: String
    var notificationTime: Date
    var isRead: Bool
    var notificationType: NotificationType

    // MARK: - Coding Keys
    enum CodingKeys: String, CodingKey {
        case notificationId
        case eventId
        case eventImage
        case notificationTitle
        case notificationMessage
        case notificationTime
        case isRead
        case notificationType
    }

    // MARK: - Flexible Date Decoding
    private static func decodeDate(from container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) throws -> Date {
        if let seconds = try? container.decode(Double.self, forKey: key) {
            return Date(timeIntervalSince1970: seconds)
        }
        if let millis = try? container.decode(Int.self, forKey: key) {
            // Heuristic: treat large ints as milliseconds
            if millis > 10_000_000_000 { return Date(timeIntervalSince1970: Double(millis) / 1000.0) }
            return Date(timeIntervalSince1970: Double(millis))
        }
        if let isoString = try? container.decode(String.self, forKey: key) {
            let iso = ISO8601DateFormatter()
            if let d = iso.date(from: isoString) { return d }
            let df = DateFormatter()
            df.locale = Locale(identifier: "en_US_POSIX")
            df.timeZone = TimeZone(secondsFromGMT: 0)
            // Try common formats
            let formats = [
                "yyyy-MM-dd'T'HH:mm:ssXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX",
                "yyyy-MM-dd HH:mm:ss",
                "yyyy-MM-dd"
            ]
            for f in formats {
                df.dateFormat = f
                if let d = df.date(from: isoString) { return d }
            }
        }
        // Fallback to now if missing or unrecognized
        return Date()
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.notificationId = (try? container.decode(String.self, forKey: .notificationId)) ?? ""
        self.eventId = (try? container.decode(String.self, forKey: .eventId)) ?? ""

        // Decode eventImage from Data or Base64 String
        if let data = try? container.decode(Data.self, forKey: .eventImage) {
            self.eventImage = data
        } else if let base64 = try? container.decode(String.self, forKey: .eventImage),
                  let data = Data(base64Encoded: base64) {
            self.eventImage = data
        } else {
            self.eventImage = nil
        }

        self.notificationTitle = (try? container.decode(String.self, forKey: .notificationTitle)) ?? ""
        self.notificationMessage = (try? container.decode(String.self, forKey: .notificationMessage)) ?? ""
        self.notificationTime = try Self.decodeDate(from: container, forKey: .notificationTime)
        self.isRead = (try? container.decode(Bool.self, forKey: .isRead)) ?? false
        self.notificationType = (try? container.decode(NotificationType.self, forKey: .notificationType)) ?? .eventUpdate
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(notificationId, forKey: .notificationId)
        try container.encode(eventId, forKey: .eventId)
        try container.encodeIfPresent(eventImage, forKey: .eventImage)
        try container.encode(notificationTitle, forKey: .notificationTitle)
        try container.encode(notificationMessage, forKey: .notificationMessage)
        try container.encode(notificationTime.timeIntervalSince1970, forKey: .notificationTime)
        try container.encode(isRead, forKey: .isRead)
        try container.encode(notificationType, forKey: .notificationType)
    }
    
    // MARK: - Notification Type Enum
    enum NotificationType: String, Codable {
        case bookingConfirmed = "Booking Confirmed"
        case ticketReady = "Ticket Ready"
        case eventUpdate = "Event Update"
        case newEvent = "New Event"
        case eventReminder = "Event Reminder"
    }
    
    // MARK: - Initializer
    init(notificationId: String = "", eventId: String = "", eventImage: Data? = nil, notificationTitle: String = "", notificationMessage: String = "", notificationTime: Date = Date(), isRead: Bool = false, notificationType: NotificationType = .eventUpdate) {
        self.notificationId = notificationId
        self.eventId = eventId
        self.eventImage = eventImage
        self.notificationTitle = notificationTitle
        self.notificationMessage = notificationMessage
        self.notificationTime = notificationTime
        self.isRead = isRead
        self.notificationType = notificationType
    }
    
    // MARK: - Mark as Read
    func markAsRead() -> UserNotification {
        var updatedNotification = self
        updatedNotification.isRead = true
        return updatedNotification
    }
    
    // MARK: - Get Time String
    func getTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        
        let calendar = Calendar.current
        if calendar.isDateInToday(notificationTime) {
            return formatter.string(from: notificationTime)
        } else if calendar.isDateInYesterday(notificationTime) {
            return "Yesterday"
        } else {
            formatter.dateStyle = .short
            return formatter.string(from: notificationTime)
        }
    }
    
    // MARK: - Equatable
    static func == (lhs: UserNotification, rhs: UserNotification) -> Bool {
        return lhs.notificationId == rhs.notificationId
    }
}

// MARK: - Notification Manager
struct NotificationManager {
    
    // MARK: - Properties
    var notifications: [UserNotification]
    
    // MARK: - Initializer
    init(notifications: [UserNotification] = NotificationManager.loadSampleNotifications()) {
        self.notifications = notifications
    }
    
    // MARK: - Add Notification
    mutating func addNotification(_ notification: UserNotification) {
        notifications.insert(notification, at: 0) // Add at beginning
    }
    
    // MARK: - Get All Notifications
    func getAllNotifications() -> [UserNotification] {
        return notifications
    }
    
    // MARK: - Get Unread Notifications
    func getUnreadNotifications() -> [UserNotification] {
        return notifications.filter { !$0.isRead }
    }
    
    // MARK: - Get Unread Count
    func getUnreadCount() -> Int {
        return notifications.filter { !$0.isRead }.count
    }
    
    // MARK: - Mark Notification as Read
    mutating func markAsRead(notificationId: String) {
        if let index = notifications.firstIndex(where: { $0.notificationId == notificationId }) {
            notifications[index] = notifications[index].markAsRead()
        }
    }
    
    // MARK: - Mark All as Read
    mutating func markAllAsRead() {
        for index in notifications.indices {
            notifications[index] = notifications[index].markAsRead()
        }
    }
    
    // MARK: - Delete Notification
    mutating func deleteNotification(notificationId: String) {
        notifications.removeAll { $0.notificationId == notificationId }
    }
    
    // MARK: - Get Notifications by Type
    func getNotificationsByType(_ type: UserNotification.NotificationType) -> [UserNotification] {
        return notifications.filter { $0.notificationType == type }
    }
    
    // MARK: - Sort Notifications by Time (newest first)
    func getSortedNotifications() -> [UserNotification] {
        return notifications.sorted { $0.notificationTime > $1.notificationTime }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("userNotifications")
            .appendingPathExtension("json")
    }
    
    mutating func loadFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            notifications = Self.loadSampleNotifications()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode([UserNotification].self, from: storedData) {
            notifications = decoded
        } else {
            notifications = Self.loadSampleNotifications()
        }
    }
    
    func saveToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(notifications) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func loadSampleNotifications() -> [UserNotification] {
        Bundle.main.decodeJSON("SampleNotifications") ?? []
    }
}

