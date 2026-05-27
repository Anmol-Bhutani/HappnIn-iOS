//
//  UserDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - User Data Model
struct UserDataModel: Codable {
    
    // MARK: - Properties
    var userAccount: UserAndOrganiserDataModel
    var bookedEvents: [BookedEvent]
    var favoriteEvents: [FavoriteEvent]
    var notifications: [UserNotification]
    
    // MARK: - Initializer
    init(userAccount: UserAndOrganiserDataModel = UserAndOrganiserDataModel(), bookedEvents: [BookedEvent] = [], favoriteEvents: [FavoriteEvent] = [], notifications: [UserNotification] = []) {
        self.userAccount = userAccount
        self.bookedEvents = bookedEvents
        self.favoriteEvents = favoriteEvents
        self.notifications = notifications
    }
    
    // MARK: - Get User Profile
    func getUserProfile() -> (name: String, email: String, photo: Data?) {
        return (userAccount.fullName, userAccount.emailAddress, userAccount.profilePhoto)
    }
    
    // MARK: - Update User Profile
    mutating func updateUserProfile(fullName: String, emailAddress: String, phoneNumber: String, profilePhoto: Data?) {
        userAccount.updateProfile(fullName: fullName, emailAddress: emailAddress, phoneNumber: phoneNumber, profilePhoto: profilePhoto)
    }
    
    // MARK: - Add Booked Event
    mutating func addBookedEvent(_ event: BookedEvent) {
        bookedEvents.append(event)
    }
    
    // MARK: - Get Upcoming Events
    func getUpcomingEvents() -> [BookedEvent] {
        let currentDate = Date()
        return bookedEvents.filter { $0.eventDate > currentDate }
    }
    
    // MARK: - Get Past Events
    func getPastEvents() -> [BookedEvent] {
        let currentDate = Date()
        return bookedEvents.filter { $0.eventDate <= currentDate }
    }
    
    // MARK: - Search Booked Events
    func searchBookedEvents(searchText: String) -> [BookedEvent] {
        if searchText.isEmpty {
            return bookedEvents
        }
        return bookedEvents.filter { $0.eventName.localizedCaseInsensitiveContains(searchText) }
    }
    
    // MARK: - Add Favorite Event
    mutating func addFavoriteEvent(_ event: FavoriteEvent) {
        if !favoriteEvents.contains(where: { $0.eventId == event.eventId }) {
            favoriteEvents.append(event)
        }
    }
    
    // MARK: - Remove Favorite Event
    mutating func removeFavoriteEvent(eventId: String) {
        favoriteEvents.removeAll { $0.eventId == eventId }
    }
    
    // MARK: - Check if Event is Favorite
    func isEventFavorite(eventId: String) -> Bool {
        return favoriteEvents.contains(where: { $0.eventId == eventId })
    }
    
    // MARK: - Get All Notifications
    func getAllNotifications() -> [UserNotification] {
        return notifications
    }
    
    // MARK: - Add Notification
    mutating func addNotification(_ notification: UserNotification) {
        notifications.insert(notification, at: 0) // Add at beginning
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("userData")
            .appendingPathExtension("json")
    }
    
    mutating func loadUserData() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            loadSampleData()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode(UserDataModel.self, from: storedData) {
            self = decoded
        } else {
            loadSampleData()
        }
    }
    
    func saveUserData() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(self) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    mutating func loadSampleData() {
        userAccount = UserAndOrganiserDataModel.sampleUserAccount()
        bookedEvents = BookedEventsManager.loadSampleBookedEvents()
        favoriteEvents = FavoritesManager.loadSampleFavoriteEvents()
        notifications = NotificationManager.loadSampleNotifications()
    }
}

