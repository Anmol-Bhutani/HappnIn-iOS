//
//  OrganiserDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Organiser Data Model
struct OrganiserDataModel: Codable {
    
    // MARK: - Properties
    var organiserAccount: UserAndOrganiserDataModel
    var createdEvents: [OrganiserEvent]
    var totalTicketsSold: Int
    var totalRevenue: Double
    var totalEvents: Int
    
    // MARK: - Initializer
    init(organiserAccount: UserAndOrganiserDataModel = UserAndOrganiserDataModel(), createdEvents: [OrganiserEvent] = [], totalTicketsSold: Int = 0, totalRevenue: Double = 0.0, totalEvents: Int = 0) {
        self.organiserAccount = organiserAccount
        self.createdEvents = createdEvents
        self.totalTicketsSold = totalTicketsSold
        self.totalRevenue = totalRevenue
        self.totalEvents = totalEvents
    }
    
    // MARK: - Get Organiser Profile
    func getOrganiserProfile() -> (name: String, email: String, photo: Data?) {
        return (organiserAccount.fullName, organiserAccount.emailAddress, organiserAccount.profilePhoto)
    }
    
    // MARK: - Update Organiser Profile
    mutating func updateOrganiserProfile(fullName: String, emailAddress: String, phoneNumber: String, profilePhoto: Data?) {
        organiserAccount.updateProfile(fullName: fullName, emailAddress: emailAddress, phoneNumber: phoneNumber, profilePhoto: profilePhoto)
    }
    
    // MARK: - Create Event
    mutating func createEvent(_ event: OrganiserEvent) {
        createdEvents.append(event)
        totalEvents += 1
    }
    
    // MARK: - Update Event
    mutating func updateEvent(eventId: String, updatedEvent: OrganiserEvent) {
        if let index = createdEvents.firstIndex(where: { $0.eventId == eventId }) {
            createdEvents[index] = updatedEvent
        }
    }
    
    // MARK: - Delete Event
    mutating func deleteEvent(eventId: String) {
        if let index = createdEvents.firstIndex(where: { $0.eventId == eventId }) {
            let event = createdEvents[index]
            // Update statistics
            totalTicketsSold -= event.ticketsSold
            totalRevenue -= event.revenue
            totalEvents -= 1
            createdEvents.remove(at: index)
        }
    }
    
    // MARK: - Get Event by ID
    func getEvent(eventId: String) -> OrganiserEvent? {
        return createdEvents.first { $0.eventId == eventId }
    }
    
    // MARK: - Search Events
    func searchEvents(searchText: String) -> [OrganiserEvent] {
        if searchText.isEmpty {
            return createdEvents
        }
        return createdEvents.filter { $0.eventTitle.localizedCaseInsensitiveContains(searchText) }
    }
    
    // MARK: - Get Home Screen Statistics
    func getHomeStatistics() -> (ticketsSold: Int, revenue: Double, totalEvents: Int) {
        // Calculate from all events
        let ticketsSold = createdEvents.reduce(0) { $0 + $1.ticketsSold }
        let revenue = createdEvents.reduce(0.0) { $0 + $1.revenue }
        let totalEvents = createdEvents.count
        
        return (ticketsSold, revenue, totalEvents)
    }
    
    // MARK: - Get Recent Events (for home screen)
    func getRecentEvents(limit: Int = 2) -> [OrganiserEvent] {
        // Return most recent events, sorted by date
        let sortedEvents = createdEvents.sorted { $0.eventDate > $1.eventDate }
        return Array(sortedEvents.prefix(limit))
    }
    
    // MARK: - Update Event Statistics
    mutating func updateEventStatistics(eventId: String, ticketsSold: Int, revenue: Double) {
        if let index = createdEvents.firstIndex(where: { $0.eventId == eventId }) {
            let oldTicketsSold = createdEvents[index].ticketsSold
            let oldRevenue = createdEvents[index].revenue
            
            createdEvents[index].ticketsSold = ticketsSold
            createdEvents[index].revenue = revenue
            
            // Update total statistics
            totalTicketsSold = totalTicketsSold - oldTicketsSold + ticketsSold
            totalRevenue = totalRevenue - oldRevenue + revenue
        }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("organiserData")
            .appendingPathExtension("json")
    }
    
    mutating func loadOrganiserData() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            loadSampleData()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode(OrganiserDataModel.self, from: storedData) {
            self = decoded
        } else {
            loadSampleData()
        }
    }
    
    func saveOrganiserData() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(self) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    mutating func loadSampleData() {
        organiserAccount = UserAndOrganiserDataModel.sampleOrganiserAccount()
        createdEvents = OrganiserEventsManager.loadSampleOrganiserEvents()
        let stats = getHomeStatistics()
        totalTicketsSold = stats.ticketsSold
        totalRevenue = stats.revenue
        totalEvents = stats.totalEvents
    }
}



