//
//  BookedEventsDataModel.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import Foundation

// MARK: - Booked Event Data Model
struct BookedEvent: Codable, Equatable {
    
    // MARK: - Properties
    var bookingId: String
    var eventId: String
    var eventName: String
    var eventImage: Data?
    var eventDate: Date
    var eventTime: String
    var eventLocation: String
    var ticketType: TicketType
    var numberOfTickets: Int
    var ticketPrice: Double
    var totalPrice: Double
    var status: EventStatus
    var eTicketData: Data? // PDF data for e-ticket
    
    // MARK: - Ticket Type Enum
    enum TicketType: String, Codable {
        case regular = "Regular"
        case vip = "VIP"
    }
    
    // MARK: - Event Status Enum
    enum EventStatus: String, Codable {
        case upcoming = "Upcoming"
        case completed = "Completed"
    }
    
    // MARK: - Initializer
    init(bookingId: String = "", eventId: String = "", eventName: String = "", eventImage: Data? = nil, eventDate: Date = Date(), eventTime: String = "", eventLocation: String = "", ticketType: TicketType = .regular, numberOfTickets: Int = 1, ticketPrice: Double = 0.0, totalPrice: Double = 0.0, status: EventStatus = .upcoming, eTicketData: Data? = nil) {
        self.bookingId = bookingId
        self.eventId = eventId
        self.eventName = eventName
        self.eventImage = eventImage
        self.eventDate = eventDate
        self.eventTime = eventTime
        self.eventLocation = eventLocation
        self.ticketType = ticketType
        self.numberOfTickets = numberOfTickets
        self.ticketPrice = ticketPrice
        self.totalPrice = totalPrice
        self.status = status
        self.eTicketData = eTicketData
    }
    
    // MARK: - Confirm Booking Functionality
    func confirmBooking() -> BookedEvent {
        // Generate booking ID
        let newBookingId = generateBookingId()
        
        // Calculate total price
        let calculatedTotalPrice = Double(numberOfTickets) * ticketPrice
        
        // Determine status based on date
        let currentDate = Date()
        let eventStatus: EventStatus = eventDate > currentDate ? .upcoming : .completed
        
        var confirmedBooking = self
        confirmedBooking.bookingId = newBookingId
        confirmedBooking.totalPrice = calculatedTotalPrice
        confirmedBooking.status = eventStatus
        
        return confirmedBooking
    }
    
    // MARK: - Download E-Ticket Functionality
    func downloadETicket() -> Data? {
        // Generate PDF data for e-ticket
        return generateETicketPDF()
    }
    
    // MARK: - Select Number of Tickets
    func selectNumberOfTickets(count: Int) -> BookedEvent {
        var updatedBooking = self
        updatedBooking.numberOfTickets = count
        updatedBooking.totalPrice = Double(count) * ticketPrice
        return updatedBooking
    }
    
    // MARK: - Select Ticket Type
    func selectTicketType(type: TicketType) -> BookedEvent {
        var updatedBooking = self
        updatedBooking.ticketType = type
        // Update price based on ticket type if needed
        return updatedBooking
    }
    
    // MARK: - Helper Functions
    private func generateBookingId() -> String {
        // Generate unique booking ID
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "BK\(timestamp)\(random)"
    }
    
    private func generateETicketPDF() -> Data? {
        // Placeholder for PDF generation
        // In real app, this would generate a PDF with booking details
        return nil
    }
    
    // MARK: - Equatable
    static func == (lhs: BookedEvent, rhs: BookedEvent) -> Bool {
        return lhs.bookingId == rhs.bookingId
    }
}

// MARK: - Booked Events Manager
struct BookedEventsManager {
    
    // MARK: - Properties
    var bookedEvents: [BookedEvent]
    
    // MARK: - Initializer
    init(bookedEvents: [BookedEvent] = BookedEventsManager.loadSampleBookedEvents()) {
        self.bookedEvents = bookedEvents
    }
    
    // MARK: - Add Booked Event
    mutating func addBookedEvent(_ event: BookedEvent) {
        bookedEvents.append(event)
    }
    
    // MARK: - Get Upcoming Events
    func getUpcomingEvents() -> [BookedEvent] {
        let currentDate = Date()
        return bookedEvents.filter { $0.eventDate > currentDate && $0.status == .upcoming }
    }
    
    // MARK: - Get Past Events
    func getPastEvents() -> [BookedEvent] {
        let currentDate = Date()
        return bookedEvents.filter { $0.eventDate <= currentDate || $0.status == .completed }
    }
    
    // MARK: - Search Events
    func searchEvents(searchText: String) -> [BookedEvent] {
        if searchText.isEmpty {
            return bookedEvents
        }
        return bookedEvents.filter { $0.eventName.localizedCaseInsensitiveContains(searchText) }
    }
    
    // MARK: - Get Event by Booking ID
    func getEvent(bookingId: String) -> BookedEvent? {
        return bookedEvents.first { $0.bookingId == bookingId }
    }
    
    // MARK: - JSON Helpers
    private var archiveURL: URL {
        FileManager.documentsDirectory
            .appendingPathComponent("bookedEvents")
            .appendingPathExtension("json")
    }
    
    mutating func loadFromDisk() {
        guard let storedData = try? Data(contentsOf: archiveURL) else {
            bookedEvents = Self.loadSampleBookedEvents()
            return
        }
        
        let decoder = JSONDecoder.appDecoder()
        if let decoded = try? decoder.decode([BookedEvent].self, from: storedData) {
            bookedEvents = decoded
        } else {
            bookedEvents = Self.loadSampleBookedEvents()
        }
    }
    
    func saveToDisk() {
        let encoder = JSONEncoder.appEncoder()
        if let data = try? encoder.encode(bookedEvents) {
            try? data.write(to: archiveURL, options: .noFileProtection)
        }
    }
    
    static func loadSampleBookedEvents() -> [BookedEvent] {
        Bundle.main.decodeJSON("SampleBookedEvents") ?? []
    }
}

