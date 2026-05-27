import Foundation
import Supabase
import Auth

class SupabaseManager {
    static let shared = SupabaseManager()
    
    // 🔥 Supabase Project Credentials
    private let supabaseURL = URL(string: "https://hnddgwnbjtatmzkihhft.supabase.co")!
    private let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhuZGRnd25ianRhdG16a2loaGZ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMzMDk2MTYsImV4cCI6MjA4ODg4NTYxNn0.aSxGcDROwv2SPRhRgx61V8LwrzkhV8m0MtyYPsixLTU"
    
    let client: SupabaseClient
    
    private init() {
        self.client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseAnonKey)
    }
    
    // MARK: - Auth Helpers
    
    // Sign Up with full name and role metadata
    @discardableResult
    func signUp(email: String, password: String, fullName: String, phoneNumber: String, role: String) async throws -> AuthResponse {
        let metadata: [String: AnyJSON] = [
            "full_name": .string(fullName),
            "email": .string(email),
            "phone": .string(phoneNumber),
            "role": .string(role)
        ]
        
        return try await client.auth.signUp(
            email: email,
            password: password,
            data: metadata
        )
    }
    
    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }
    
    func verifyOTP(email: String, token: String, type: EmailOTPType) async throws {
        try await client.auth.verifyOTP(email: email, token: token, type: type)
    }

    /// Resend an email OTP for signup or recovery flows.
    /// `type` should be a `ResendEmailType` such as `.signup` or `.recovery`.
    func resendOTP(email: String, type: ResendEmailType) async throws {
        try await client.auth.resend(email: email, type: type)
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    // MARK: - Database Helpers
    
    // Fetch profile to get role and name
    func fetchProfile() async throws -> SupaProfile {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("profiles")
            .select()
            .eq("id", value: user.id)
            .single()
            .execute()
            .value
    }
    
    // Fetch profile by userId
    func fetchProfile(userId: UUID) async throws -> SupaProfile {
        return try await client
            .from("profiles")
            .select()
            .eq("id", value: userId)
            .single()
            .execute()
            .value
    }
    
    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }
    
    func updatePassword(newPassword: String) async throws {
        try await client.auth.update(
            user: UserAttributes(password: newPassword)
        )
    }
    
    func fetchEvents() async throws -> [SupaEvent] {
        return try await client
            .from("events")
            .select()
            .order("date", ascending: true)
            .execute()
            .value
    }
    
    func fetchEvent(byId eventId: UUID) async throws -> SupaEvent {
        return try await client
            .from("events")
            .select()
            .eq("id", value: eventId)
            .single()
            .execute()
            .value
    }
    
    func fetchOrganiserEvents() async throws -> [SupaEvent] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("events")
            .select()
            .eq("organiser_id", value: user.id)
            .order("date", ascending: false)
            .execute()
            .value
    }
    
    func fetchOrganiserBookings() async throws -> [SupaBooking] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        // Fetch bookings for all events owned by this organiser
        return try await client
            .from("bookings")
            .select("*, event:events!inner(*)")
            .eq("event.organiser_id", value: user.id)
            .execute()
            .value
    }

    /// Fetch bookings for a specific set of event IDs.
    /// Used to compute organiser metrics (tickets sold, revenue) and per-event counts.
    func fetchBookings(forEventIds eventIds: [UUID]) async throws -> [SupaBooking] {
        guard !eventIds.isEmpty else { return [] }
        return try await client
            .from("bookings")
            .select("*, event:events(*)")
            .in("event_id", values: eventIds)
            .execute()
            .value
    }
    
    func createEvent(event: SupaEvent) async throws -> SupaEvent {
        return try await client
            .from("events")
            .insert(event)
            .select()
            .single()
            .execute()
            .value
    }
    
    func updateEvent(event: SupaEvent) async throws -> SupaEvent {
        guard let eventId = event.id else {
            throw NSError(domain: "SupabaseManager", code: 400, userInfo: [NSLocalizedDescriptionKey: "Event ID is required for update"])
        }
        return try await client
            .from("events")
            .update(event)
            .eq("id", value: eventId)
            .select()
            .single()
            .execute()
            .value
    }
    
    func deleteEvent(eventId: UUID) async throws {
        try await client
            .from("events")
            .delete()
            .eq("id", value: eventId)
            .execute()
    }
    
    func deleteAccount() async throws {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }

        let userEmail = user.email ?? ""

        // 1. Mark email as deleted (blocks future sign-in attempts to orphan accounts)
        if !userEmail.isEmpty {
            struct DeleteEntry: Encodable { let email: String }
            try? await client
                .from("deleted_accounts")
                .insert(DeleteEntry(email: userEmail))
                .execute()
        }

        // 2. Explicitly clean up user data (events cascade handles organiser events)
        try? await client.from("bookings").delete().eq("user_id", value: user.id).execute()
        try? await client.from("favorites").delete().eq("user_id", value: user.id).execute()
        try? await client.from("profiles").delete().eq("id", value: user.id).execute()

        // 3. Delete the auth.users row via SECURITY DEFINER postgres function.
        //    This requires running the SQL in SUPABASE_COMPLETE_SETUP.sql section 7.
        //    Once the function exists, this fully removes the user so they can re-register.
        try await client.rpc("delete_user").execute()

        // 4. Clear the local Supabase session from the iOS Keychain.
        //    The auth.users row no longer exists on the server, but the SDK still
        //    holds a cached session token (valid until expiry). Without this call,
        //    SceneDelegate.checkSessionAndNavigate() would find the stale token and
        //    navigate straight to the dashboard on the next app launch.
        //    We use try? because the server rejects the call (user already deleted)
        //    but the SDK still wipes the local keychain entry — which is all we need.
        try? await client.auth.signOut()
    }
    
    func uploadImage(data: Data, fileName: String, bucket: String = "event-images") async throws -> String {
        try await client.storage
            .from(bucket)
            .upload(
                fileName,
                data: data,
                options: FileOptions(contentType: "image/jpeg")
            )
        
        let url = try client.storage
            .from(bucket)
            .getPublicURL(path: fileName)
        
        return url.absoluteString
    }
    
    // MARK: - Bookings
    
    func createBooking(booking: SupaBooking) async throws -> SupaBooking {
        return try await client
            .from("bookings")
            .insert(booking)
            .select()
            .single()
            .execute()
            .value
    }
    
    func fetchBookings() async throws -> [SupaBooking] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("bookings")
            .select("*, event:events(*)")
            .eq("user_id", value: user.id)
            .execute()
            .value
    }
    
    func fetchBooking(forEventId eventId: UUID) async throws -> SupaBooking {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        let bookings: [SupaBooking] = try await client
            .from("bookings")
            .select("*, event:events(*)")
            .eq("user_id", value: user.id)
            .eq("event_id", value: eventId)
            .order("booking_date", ascending: false)
            .limit(1)
            .execute()
            .value
        
        guard let booking = bookings.first else {
            throw NSError(domain: "SupabaseManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "Booking not found"])
        }
        
        return booking
    }
    
    // MARK: - Favorites
    
    func fetchFavorites() async throws -> [SupaFavorite] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("favorites")
            .select("*, event:events(*)")
            .eq("user_id", value: user.id)
            .execute()
            .value
    }
    
    func addFavorite(eventId: UUID) async throws {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        let favorite = SupaFavorite(id: nil, userId: user.id, eventId: eventId)
        try await client
            .from("favorites")
            .insert(favorite)
            .execute()
    }
    
    func removeFavorite(eventId: UUID) async throws {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: user.id)
            .eq("event_id", value: eventId)
            .execute()
    }
    
    // MARK: - Notifications
    
    func fetchNotifications() async throws -> [SupaNotification] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("notifications")
            .select()
            .eq("user_id", value: user.id)
            .not("event_id", operator: .is, value: "null")
            .order("created_at", ascending: false)
            .execute()
            .value
    }
    
    func createNotification(title: String, message: String, type: String, eventId: UUID? = nil) async throws {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        let notification = SupaNotification(
            id: nil,
            userId: user.id,
            eventId: eventId,
            title: title,
            message: message,
            type: type,
            isRead: false,
            createdAt: nil
        )
        try await client
            .from("notifications")
            .insert(notification)
            .execute()
    }

    // MARK: - Ticket Availability

    /// Atomically decrements available ticket count after a successful booking.
    /// Uses a SECURITY DEFINER RPC so regular users (non-organisers) can update
    /// the ticket counts even though RLS otherwise blocks user UPDATE on events.
    func decrementAvailableTickets(eventId: UUID, ticketType: String, count: Int) async throws {
        let params: [String: AnyJSON] = [
            "p_event_id": .string(eventId.uuidString),
            "p_ticket_type": .string(ticketType),
            "p_count": .double(Double(count))
        ]
        try await client
            .rpc("decrement_available_tickets", params: params)
            .execute()
    }

    // MARK: - Organiser Payouts

    private let platformCommissionPercent: Double = 10

    func fetchOrganiserBankDetails() async throws -> SupaOrganiserBankDetails? {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        let rows: [SupaOrganiserBankDetails] = try await client
            .from("organiser_bank_details")
            .select()
            .eq("organiser_id", value: user.id)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    func upsertOrganiserBankDetails(_ details: SupaOrganiserBankDetails) async throws {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        var payload = details
        payload.organiserId = user.id

        if let existing = try await fetchOrganiserBankDetails(), existing.id != nil {
            try await client
                .from("organiser_bank_details")
                .update(payload)
                .eq("organiser_id", value: user.id)
                .execute()
        } else {
            try await client
                .from("organiser_bank_details")
                .insert(payload)
                .execute()
        }
    }

    func getPayoutPreview() async throws -> PayoutPreview {
        let params: [String: AnyJSON] = [
            "p_commission_percent": .double(platformCommissionPercent)
        ]
        return try await client
            .rpc("get_payout_preview", params: params)
            .execute()
            .value
    }

    func submitPayoutRequest() async throws -> PayoutSubmitResult {
        let params: [String: AnyJSON] = [
            "p_commission_percent": .double(platformCommissionPercent)
        ]
        return try await client
            .rpc("submit_payout_request", params: params)
            .execute()
            .value
    }

    func fetchPayoutRequests() async throws -> [SupaPayoutRequest] {
        guard let user = client.auth.currentUser else {
            throw NSError(domain: "SupabaseManager", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        return try await client
            .from("payout_requests")
            .select()
            .eq("organiser_id", value: user.id)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}


