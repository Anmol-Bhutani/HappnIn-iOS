//
//  HomeScreenDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Event Data Model for Home Screen
struct Event: Codable, Equatable {
    
    // MARK: - Properties
    var eventId: String
    var eventName: String
    var organiserName: String
    var eventImage: Data?
    var eventDate: Date
    var eventTime: String
    var eventLocation: String
    var eventCategory: EventCategory
    var ticketPrice: Double
    var isFavorite: Bool
    var eventDescription: String
    var organiserPhoto: Data?
    
    // MARK: - Event Category Enum
    enum EventCategory: String, Codable, CaseIterable {
        case music = "Music"
        case art = "Art"
        case food = "Food"
        case sports = "Sports"
        case all = "All"
    }
    
    // MARK: - Initializer
    init(eventId: String = "", eventName: String = "", organiserName: String = "", eventImage: Data? = nil, eventDate: Date = Date(), eventTime: String = "", eventLocation: String = "", eventCategory: EventCategory = .all, ticketPrice: Double = 0.0, isFavorite: Bool = false, eventDescription: String = "", organiserPhoto: Data? = nil) {
        self.eventId = eventId
        self.eventName = eventName
        self.organiserName = organiserName
        self.eventImage = eventImage
        self.eventDate = eventDate
        self.eventTime = eventTime
        self.eventLocation = eventLocation
        self.eventCategory = eventCategory
        self.ticketPrice = ticketPrice
        self.isFavorite = isFavorite
        self.eventDescription = eventDescription
        self.organiserPhoto = organiserPhoto
    }
    
    // MARK: - Toggle Favorite
    func toggleFavorite() -> Event {
        var updatedEvent = self
        updatedEvent.isFavorite = !isFavorite
        return updatedEvent
    }
    
    // MARK: - Equatable
    static func == (lhs: Event, rhs: Event) -> Bool {
        return lhs.eventId == rhs.eventId
    }
}

// MARK: - Filter Options Data Model
struct FilterOptions: Codable {
    
    // MARK: - Properties
    var selectedDates: [Date]
    var minPrice: Double
    var maxPrice: Double
    var selectedCategories: [Event.EventCategory]
    
    // MARK: - Initializer
    init(selectedDates: [Date] = [], minPrice: Double = 0.0, maxPrice: Double = 10000.0, selectedCategories: [Event.EventCategory] = []) {
        self.selectedDates = selectedDates
        self.minPrice = minPrice
        self.maxPrice = maxPrice
        self.selectedCategories = selectedCategories
    }
    
    // MARK: - Reset Filters
    func resetFilters() -> FilterOptions {
        return FilterOptions()
    }
    
    // MARK: - Apply Filters
    func applyFilters() -> FilterOptions {
        return self
    }
}

// MARK: - Home Screen Manager
struct HomeScreenManager {
    
    // MARK: - Properties
    var allEvents: [Event]
    var filterOptions: FilterOptions
    
    // MARK: - Initializer
    init(allEvents: [Event] = HomeScreenManager.loadSampleEvents(), filterOptions: FilterOptions = FilterOptions()) {
        self.allEvents = allEvents
        self.filterOptions = filterOptions
    }
    
    // MARK: - Get All Events
    func getAllEvents() -> [Event] {
        return allEvents
    }
    
    // MARK: - Get Today's Events
    func getTodayEvents() -> [Event] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return allEvents.filter { event in
            let eventDate = Calendar.current.startOfDay(for: event.eventDate)
            return eventDate >= today && eventDate < tomorrow
        }
    }
    
    // MARK: - Get Weekend Events
    func getWeekendEvents() -> [Event] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        
        // Calculate days until next Saturday
        let daysUntilSaturday = (7 - weekday) % 7
        let saturday = calendar.date(byAdding: .day, value: daysUntilSaturday, to: today)!
        let sunday = calendar.date(byAdding: .day, value: 1, to: saturday)!
        let monday = calendar.date(byAdding: .day, value: 1, to: sunday)!
        
        return allEvents.filter { event in
            let eventDate = Calendar.current.startOfDay(for: event.eventDate)
            return eventDate >= saturday && eventDate < monday
        }
    }
    
    // MARK: - Search Events
    func searchEvents(searchText: String) -> [Event] {
        if searchText.isEmpty {
            return allEvents
        }
        return allEvents.filter { event in
            event.eventName.localizedCaseInsensitiveContains(searchText) ||
            event.organiserName.localizedCaseInsensitiveContains(searchText) ||
            event.eventLocation.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // MARK: - Filter Events
    func filterEvents() -> [Event] {
        var filteredEvents = allEvents
        
        // Filter by dates
        if !filterOptions.selectedDates.isEmpty {
            filteredEvents = filteredEvents.filter { event in
                let eventDate = Calendar.current.startOfDay(for: event.eventDate)
                return filterOptions.selectedDates.contains { selectedDate in
                    Calendar.current.startOfDay(for: selectedDate) == eventDate
                }
            }
        }
        
        // Filter by price
        filteredEvents = filteredEvents.filter { event in
            event.ticketPrice >= filterOptions.minPrice && event.ticketPrice <= filterOptions.maxPrice
        }
        
        // Filter by categories
        if !filterOptions.selectedCategories.isEmpty {
            filteredEvents = filteredEvents.filter { event in
                filterOptions.selectedCategories.contains(event.eventCategory)
            }
        }
        
        return filteredEvents
    }
    
    // MARK: - Get Event by ID
    func getEvent(eventId: String) -> Event? {
        return allEvents.first { $0.eventId == eventId }
    }
    
    // MARK: - Toggle Favorite
    mutating func toggleFavorite(eventId: String) {
        if let index = allEvents.firstIndex(where: { $0.eventId == eventId }) {
            allEvents[index] = allEvents[index].toggleFavorite()
        }
    }
    
    // MARK: - Reset Filters
    mutating func resetFilters() {
        filterOptions = filterOptions.resetFilters()
    }
    
    // MARK: - Update Filter Options
    mutating func updateFilterOptions(_ options: FilterOptions) {
        filterOptions = options
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("homeEvents")
            .appendingPathExtension("json")
    }
    
    mutating func loadEventsFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            allEvents = Self.loadSampleEvents()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode([Event].self, from: storedData) {
            allEvents = decoded
        } else {
            allEvents = Self.loadSampleEvents()
        }
    }
    
    func saveEventsToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(allEvents) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func loadSampleEvents() -> [Event] {
        Bundle.main.decodeJSON("SampleEvents") ?? []
    }
}

