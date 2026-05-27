//
//  OrganiserEventsDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Organiser Event Data Model
struct OrganiserEvent: Codable, Equatable {
    
    // MARK: - Properties
    var eventId: String
    var eventTitle: String
    var organisedBy: String
    var eventDate: Date
    var eventTime: String
    var eventLocation: String
    var eventCategory: EventCategory
    var guestName: String
    var duration: String
    var ticketType: TicketType
    var ticketPrice: Double
    var instructions: String
    var eventDescription: String
    var foodIncluded: Bool
    var eventPoster: Data?
    var ticketsSold: Int
    var revenue: Double
    
    // MARK: - Event Category Enum
    enum EventCategory: String, Codable {
        case music = "Music"
        case art = "Art"
        case food = "Food"
        case sports = "Sports"
    }
    
    // MARK: - Ticket Type Enum
    enum TicketType: String, Codable {
        case regular = "Regular"
        case vip = "VIP"
    }
    
    // MARK: - Initializer
    init(eventId: String = "", eventTitle: String = "", organisedBy: String = "", eventDate: Date = Date(), eventTime: String = "", eventLocation: String = "", eventCategory: EventCategory = .music, guestName: String = "", duration: String = "", ticketType: TicketType = .regular, ticketPrice: Double = 0.0, instructions: String = "", eventDescription: String = "", foodIncluded: Bool = false, eventPoster: Data? = nil, ticketsSold: Int = 0, revenue: Double = 0.0) {
        self.eventId = eventId
        self.eventTitle = eventTitle
        self.organisedBy = organisedBy
        self.eventDate = eventDate
        self.eventTime = eventTime
        self.eventLocation = eventLocation
        self.eventCategory = eventCategory
        self.guestName = guestName
        self.duration = duration
        self.ticketType = ticketType
        self.ticketPrice = ticketPrice
        self.instructions = instructions
        self.eventDescription = eventDescription
        self.foodIncluded = foodIncluded
        self.eventPoster = eventPoster
        self.ticketsSold = ticketsSold
        self.revenue = revenue
    }
    
    // MARK: - Create Event Functionality
    func createEvent() -> OrganiserEvent {
        // Generate event ID
        let newEventId = generateEventId()
        
        var newEvent = self
        newEvent.eventId = newEventId
        newEvent.ticketsSold = 0
        newEvent.revenue = 0.0
        
        return newEvent
    }
    
    // MARK: - Update Event Functionality
    func updateEvent() -> OrganiserEvent {
        // Return updated event
        return self
    }
    
    // MARK: - Get Analytics
    func getAnalytics() -> (ticketsSold: Int, revenue: Double) {
        return (ticketsSold, revenue)
    }
    
    // MARK: - Update Ticket Sales
    func updateTicketSales(ticketsSold: Int) -> OrganiserEvent {
        var updatedEvent = self
        updatedEvent.ticketsSold = ticketsSold
        updatedEvent.revenue = Double(ticketsSold) * ticketPrice
        return updatedEvent
    }
    
    // MARK: - Helper Functions
    private func generateEventId() -> String {
        // Generate unique event ID
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "EV\(timestamp)\(random)"
    }
    
    // MARK: - Equatable
    static func == (lhs: OrganiserEvent, rhs: OrganiserEvent) -> Bool {
        return lhs.eventId == rhs.eventId
    }
}

// MARK: - Organiser Events Manager
struct OrganiserEventsManager {
    
    // MARK: - Properties
    var events: [OrganiserEvent]
    
    // MARK: - Initializer
    init(events: [OrganiserEvent] = OrganiserEventsManager.loadSampleOrganiserEvents()) {
        self.events = events
    }
    
    // MARK: - Create Event
    mutating func createEvent(_ event: OrganiserEvent) {
        let newEvent = event.createEvent()
        events.append(newEvent)
    }
    
    // MARK: - Update Event
    mutating func updateEvent(eventId: String, updatedEvent: OrganiserEvent) {
        if let index = events.firstIndex(where: { $0.eventId == eventId }) {
            events[index] = updatedEvent.updateEvent()
        }
    }
    
    // MARK: - Delete Event
    mutating func deleteEvent(eventId: String) {
        events.removeAll { $0.eventId == eventId }
    }
    
    // MARK: - Get Event by ID
    func getEvent(eventId: String) -> OrganiserEvent? {
        return events.first { $0.eventId == eventId }
    }
    
    // MARK: - Get All Events
    func getAllEvents() -> [OrganiserEvent] {
        return events
    }
    
    // MARK: - Search Events
    func searchEvents(searchText: String) -> [OrganiserEvent] {
        if searchText.isEmpty {
            return events
        }
        return events.filter { event in
            event.eventTitle.localizedCaseInsensitiveContains(searchText) ||
            event.eventLocation.localizedCaseInsensitiveContains(searchText) ||
            event.guestName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // MARK: - Get Total Tickets Sold
    func getTotalTicketsSold() -> Int {
        return events.reduce(0) { $0 + $1.ticketsSold }
    }
    
    // MARK: - Get Total Revenue
    func getTotalRevenue() -> Double {
        return events.reduce(0.0) { $0 + $1.revenue }
    }
    
    // MARK: - Get Total Events Count
    func getTotalEventsCount() -> Int {
        return events.count
    }
    
    // MARK: - Update Event Statistics
    mutating func updateEventStatistics(eventId: String, ticketsSold: Int) {
        if let index = events.firstIndex(where: { $0.eventId == eventId }) {
            events[index] = events[index].updateTicketSales(ticketsSold: ticketsSold)
        }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("organiserEvents")
            .appendingPathExtension("json")
    }
    
    mutating func loadFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            events = Self.loadSampleOrganiserEvents()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode([OrganiserEvent].self, from: storedData) {
            events = decoded
        } else {
            events = Self.loadSampleOrganiserEvents()
        }
    }
    
    func saveToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(events) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func loadSampleOrganiserEvents() -> [OrganiserEvent] {
        Bundle.main.decodeJSON("SampleOrganiserEvents") ?? []
    }
}

