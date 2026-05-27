//
//  FavoritesDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Favorite Event Data Model
struct FavoriteEvent: Codable, Equatable {
    
    // MARK: - Properties
    var eventId: String
    var eventName: String
    var eventImage: Data?
    var eventDate: Date
    var eventTime: String
    var eventLocation: String
    var organiserName: String
    var isFavorite: Bool
    
    // MARK: - Initializer
    init(eventId: String = "", eventName: String = "", eventImage: Data? = nil, eventDate: Date = Date(), eventTime: String = "", eventLocation: String = "", organiserName: String = "", isFavorite: Bool = true) {
        self.eventId = eventId
        self.eventName = eventName
        self.eventImage = eventImage
        self.eventDate = eventDate
        self.eventTime = eventTime
        self.eventLocation = eventLocation
        self.organiserName = organiserName
        self.isFavorite = isFavorite
    }
    
    // MARK: - Toggle Favorite Functionality
    func toggleFavorite() -> FavoriteEvent {
        var updatedEvent = self
        updatedEvent.isFavorite = !isFavorite
        return updatedEvent
    }
    
    // MARK: - Remove from Favorites
    func removeFromFavorites() -> FavoriteEvent {
        var updatedEvent = self
        updatedEvent.isFavorite = false
        return updatedEvent
    }
    
    // MARK: - Add to Favorites
    func addToFavorites() -> FavoriteEvent {
        var updatedEvent = self
        updatedEvent.isFavorite = true
        return updatedEvent
    }
    
    // MARK: - Equatable
    static func == (lhs: FavoriteEvent, rhs: FavoriteEvent) -> Bool {
        return lhs.eventId == rhs.eventId
    }
}

// MARK: - Favorites Manager
struct FavoritesManager {
    
    // MARK: - Properties
    var favoriteEvents: [FavoriteEvent]
    
    // MARK: - Initializer
    init(favoriteEvents: [FavoriteEvent] = FavoritesManager.loadSampleFavoriteEvents()) {
        self.favoriteEvents = favoriteEvents
    }
    
    // MARK: - Add Favorite Event
    mutating func addFavoriteEvent(_ event: FavoriteEvent) {
        // Check if event already exists
        if !favoriteEvents.contains(where: { $0.eventId == event.eventId }) {
            favoriteEvents.append(event)
        }
    }
    
    // MARK: - Remove Favorite Event
    mutating func removeFavoriteEvent(eventId: String) {
        favoriteEvents.removeAll { $0.eventId == eventId }
    }
    
    // MARK: - Toggle Favorite Event
    mutating func toggleFavoriteEvent(eventId: String) {
        if let index = favoriteEvents.firstIndex(where: { $0.eventId == eventId }) {
            favoriteEvents[index] = favoriteEvents[index].toggleFavorite()
            // If not favorite, remove from list
            if !favoriteEvents[index].isFavorite {
                favoriteEvents.remove(at: index)
            }
        }
    }
    
    // MARK: - Check if Event is Favorite
    func isEventFavorite(eventId: String) -> Bool {
        return favoriteEvents.contains(where: { $0.eventId == eventId && $0.isFavorite })
    }
    
    // MARK: - Get All Favorites
    func getAllFavorites() -> [FavoriteEvent] {
        return favoriteEvents.filter { $0.isFavorite }
    }
    
    // MARK: - Get Favorite Count
    func getFavoriteCount() -> Int {
        return favoriteEvents.filter { $0.isFavorite }.count
    }
    
    // MARK: - Check if Favorites is Empty
    func isEmpty() -> Bool {
        return favoriteEvents.isEmpty || favoriteEvents.allSatisfy { !$0.isFavorite }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("favoriteEvents")
            .appendingPathExtension("json")
    }
    
    mutating func loadFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            favoriteEvents = Self.loadSampleFavoriteEvents()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode([FavoriteEvent].self, from: storedData) {
            favoriteEvents = decoded
        } else {
            favoriteEvents = Self.loadSampleFavoriteEvents()
        }
    }
    
    func saveToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(favoriteEvents) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func loadSampleFavoriteEvents() -> [FavoriteEvent] {
        Bundle.main.decodeJSON("SampleFavoriteEvents") ?? []
    }
}

