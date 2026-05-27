//
//  HomeScreenDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Organiser Home Screen Statistics Data Model
struct OrganiserHomeStatistics: Codable {
    
    // MARK: - Properties
    var totalTicketsSold: Int
    var totalRevenue: Double
    var totalEvents: Int
    
    // MARK: - Initializer
    init(totalTicketsSold: Int = 0, totalRevenue: Double = 0.0, totalEvents: Int = 0) {
        self.totalTicketsSold = totalTicketsSold
        self.totalRevenue = totalRevenue
        self.totalEvents = totalEvents
    }
    
    // MARK: - Update Statistics
    mutating func updateStatistics(ticketsSold: Int, revenue: Double, events: Int) {
        self.totalTicketsSold = ticketsSold
        self.totalRevenue = revenue
        self.totalEvents = events
    }
    
    // MARK: - Get Statistics
    func getStatistics() -> (ticketsSold: Int, revenue: Double, events: Int) {
        return (totalTicketsSold, totalRevenue, totalEvents)
    }
}

// MARK: - Organiser Home Screen Manager
struct OrganiserHomeScreenManager: Codable {
    
    // MARK: - Properties
    var statistics: OrganiserHomeStatistics
    var recentEvents: [OrganiserEvent]
    
    // MARK: - Initializer
    init(statistics: OrganiserHomeStatistics = OrganiserHomeStatistics(),
         recentEvents: [OrganiserEvent] = Array(OrganiserEventsManager.loadSampleOrganiserEvents().prefix(2))) {
        self.statistics = statistics
        self.recentEvents = recentEvents
    }
    
    // MARK: - Update Statistics from Events
    mutating func updateStatisticsFromEvents(events: [OrganiserEvent]) {
        let ticketsSold = events.reduce(0) { $0 + $1.ticketsSold }
        let revenue = events.reduce(0.0) { $0 + $1.revenue }
        let totalEvents = events.count
        
        statistics.updateStatistics(ticketsSold: ticketsSold, revenue: revenue, events: totalEvents)
    }
    
    // MARK: - Get Statistics
    func getStatistics() -> (ticketsSold: Int, revenue: Double, events: Int) {
        return statistics.getStatistics()
    }
    
    // MARK: - Get Recent Events
    func getRecentEvents(limit: Int = 2) -> [OrganiserEvent] {
        // Return most recent events, sorted by date
        let sortedEvents = recentEvents.sorted { $0.eventDate > $1.eventDate }
        return Array(sortedEvents.prefix(limit))
    }
    
    // MARK: - Update Recent Events
    mutating func updateRecentEvents(_ events: [OrganiserEvent]) {
        recentEvents = events
    }
    
    // MARK: - Add Recent Event
    mutating func addRecentEvent(_ event: OrganiserEvent) {
        recentEvents.insert(event, at: 0) // Add at beginning
        // Keep only recent events (limit to 2 for display)
        if recentEvents.count > 2 {
            recentEvents = Array(recentEvents.prefix(2))
        }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("organiserHome")
            .appendingPathExtension("json")
    }
    
    mutating func loadFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            loadSampleData()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode(OrganiserHomeScreenManager.self, from: storedData) {
            self = decoded
        } else {
            loadSampleData()
        }
    }
    
    func saveToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(self) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    mutating func loadSampleData() {
        let sampleEvents = OrganiserEventsManager.loadSampleOrganiserEvents()
        updateStatisticsFromEvents(events: sampleEvents)
        recentEvents = Array(sampleEvents.prefix(2))
    }
}



