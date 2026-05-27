import Foundation
import Supabase

// MARK: - Supabase Specific Models
// Prefixed with 'Supa' to avoid conflicts with existing local UI models or system types

struct SupaProfile: Codable {
    let id: UUID
    let fullName: String?
    let email: String?
    let phone: String?
    let role: String?
    let avatarURL: String?
    
    enum CodingKeys: String, CodingKey {
        case id, role, phone, email
        case fullName = "full_name"
        case avatarURL = "avatar_url"
    }
}

struct SupaEvent: Codable {
    var id: UUID?
    var organiserId: UUID?
    var title: String
    var description: String?
    var date: Date?
    var location: String?
    var price: Int          // regular ticket price
    var imageURL: String?
    var category: String?
    var duration: String?
    var instructions: String?
    var foodIncluded: Bool?
    var ticketType: String?
    var guestName: String?
    var vipPrice: Int?      // nil = no VIP tickets for this event
    var hasVip: Bool?       // true if VIP tickets are available
    var totalTickets: Int?          // total regular tickets set by organiser
    var availableTickets: Int?      // remaining regular tickets
    var vipTotalTickets: Int?       // total VIP tickets (nil if no VIP)
    var vipAvailableTickets: Int?   // remaining VIP tickets

    enum CodingKeys: String, CodingKey {
        case id, title, description, date, location, price
        case organiserId = "organiser_id"
        case imageURL = "image_url"
        case category, duration, instructions
        case foodIncluded = "food_included"
        case ticketType = "ticket_type"
        case guestName = "guest_name"
        case vipPrice = "vip_price"
        case hasVip = "has_vip"
        case totalTickets = "total_tickets"
        case availableTickets = "available_tickets"
        case vipTotalTickets = "vip_total_tickets"
        case vipAvailableTickets = "vip_available_tickets"
    }
}

struct SupaBooking: Codable {
    var id: UUID?
    var userId: UUID?
    var eventId: UUID
    var ticketType: String
    var numberOfTickets: Int
    var totalPrice: Int
    var bookingDate: Date?
    var event: SupaEvent?

    // MARK: - Payment fields (Cashfree)
    var paymentStatus: String?       // "pending" | "paid" | "failed" | "refunded"
    var paymentOrderId: String?      // Cashfree order_id
    var paymentId: String?           // Cashfree cf_payment_id (or "FREE")
    var paymentSignature: String?    // unused for Cashfree

    enum CodingKeys: String, CodingKey {
        case id, event
        case userId           = "user_id"
        case eventId          = "event_id"
        case ticketType       = "ticket_type"
        case numberOfTickets  = "number_of_tickets"
        case totalPrice       = "total_price"
        case bookingDate      = "booking_date"
        case paymentStatus    = "payment_status"
        case paymentOrderId   = "razorpay_order_id"
        case paymentId        = "razorpay_payment_id"
        case paymentSignature = "razorpay_signature"
    }
}

struct SupaFavorite: Codable {
    var id: UUID?
    var userId: UUID?
    var eventId: UUID
    var event: SupaEvent?
    
    enum CodingKeys: String, CodingKey {
        case id, event
        case userId = "user_id"
        case eventId = "event_id"
    }
}

struct SupaNotification: Codable {
    var id: UUID?
    var userId: UUID?
    var eventId: UUID?
    var title: String
    var message: String
    var type: String
    var isRead: Bool
    var createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, title, message, type
        case userId = "user_id"
        case eventId = "event_id"
        case isRead = "is_read"
        case createdAt = "created_at"
    }
}

// MARK: - Payout Models

struct SupaOrganiserBankDetails: Codable {
    var id: UUID?
    var organiserId: UUID?
    var accountHolderName: String
    var bankName: String
    var accountNumber: String
    var ifscCode: String
    var upiId: String?
    var updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case organiserId = "organiser_id"
        case accountHolderName = "account_holder_name"
        case bankName = "bank_name"
        case accountNumber = "account_number"
        case ifscCode = "ifsc_code"
        case upiId = "upi_id"
        case updatedAt = "updated_at"
    }
}

struct PayoutEventBreakdownItem: Codable {
    let eventId: UUID
    let eventTitle: String
    let ticketsSold: Int
    let revenue: Int

    enum CodingKeys: String, CodingKey {
        case eventId = "event_id"
        case eventTitle = "event_title"
        case ticketsSold = "tickets_sold"
        case revenue
    }
}

struct PayoutPreview: Codable {
    let totalGrossEarnings: Int
    let alreadyRequestedGross: Int
    let availableGross: Int
    let commissionPercent: Double
    let commissionAmount: Int
    let netAmount: Int
    let hasBankDetails: Bool
    let hasPendingRequest: Bool
    let canSubmit: Bool
    let eventBreakdown: [PayoutEventBreakdownItem]

    enum CodingKeys: String, CodingKey {
        case totalGrossEarnings = "total_gross_earnings"
        case alreadyRequestedGross = "already_requested_gross"
        case availableGross = "available_gross"
        case commissionPercent = "commission_percent"
        case commissionAmount = "commission_amount"
        case netAmount = "net_amount"
        case hasBankDetails = "has_bank_details"
        case hasPendingRequest = "has_pending_request"
        case canSubmit = "can_submit"
        case eventBreakdown = "event_breakdown"
    }
}

struct PayoutSubmitResult: Codable {
    let success: Bool
    let requestId: UUID
    let requestRef: String
    let grossAmount: Int
    let commissionAmount: Int
    let netAmount: Int
    let status: String

    enum CodingKeys: String, CodingKey {
        case success
        case requestId = "request_id"
        case requestRef = "request_ref"
        case grossAmount = "gross_amount"
        case commissionAmount = "commission_amount"
        case netAmount = "net_amount"
        case status
    }
}

struct SupaPayoutRequest: Codable {
    var id: UUID?
    var requestRef: String
    var organiserId: UUID?
    var grossAmount: Int
    var commissionPercent: Double
    var commissionAmount: Int
    var netAmount: Int
    var status: String
    var eventBreakdown: [PayoutEventBreakdownItem]?
    var adminNote: String?
    var utrReference: String?
    var createdAt: Date?
    var paidAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, status
        case requestRef = "request_ref"
        case organiserId = "organiser_id"
        case grossAmount = "gross_amount"
        case commissionPercent = "commission_percent"
        case commissionAmount = "commission_amount"
        case netAmount = "net_amount"
        case eventBreakdown = "event_breakdown"
        case adminNote = "admin_note"
        case utrReference = "utr_reference"
        case createdAt = "created_at"
        case paidAt = "paid_at"
    }
}
