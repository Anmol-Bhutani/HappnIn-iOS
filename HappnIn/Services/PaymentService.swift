//
//  PaymentService.swift
//  HappnIn
//
//  Central service that handles all Cashfree payment logic.
//  — Creates Cashfree orders via the Supabase Edge Function (Secret Key stays server-side)
//  — Verifies payment status server-side after checkout completes
//  — Provides the Cashfree environment flag for TicketBookingViewController
//

import Foundation
import Supabase
import Auth

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Configuration
// ─────────────────────────────────────────────────────────────────────────────

// Cashfree environment flag lives in TicketBookingViewController.swift (needs CashfreePG SDK).

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Data Models
// ─────────────────────────────────────────────────────────────────────────────

/// Details held in memory while the Cashfree payment sheet is open.
struct PendingBookingPayload {
    let eventId:           UUID
    let eventTitle:        String
    let ticketType:        String
    let numberOfTickets:   Int
    let totalPrice:        Int    // in rupees
    let cashfreeOrderId:   String
    let paymentSessionId:  String
}

/// Decoded response from the `create-cashfree-order` Edge Function.
struct CashfreeOrderResponse: Decodable {
    let orderId:          String
    let paymentSessionId: String
    let amount:           Double   // rupees
    let currency:         String
}

/// Decoded success response from the `verify-cashfree-payment` Edge Function.
struct VerifiedPaymentResponse: Decodable {
    let success:    Bool
    let bookingId:  String
    let paymentId:  String
    let orderId:    String
    let totalPrice: Int
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Private Request / Error Types
// ─────────────────────────────────────────────────────────────────────────────

private struct CreateOrderRequest: Encodable {
    let amount:          Int    // rupees (same as totalPrice for Cashfree)
    let eventId:         String
    let numberOfTickets: Int
    let ticketType:      String
    let totalPrice:      Int    // rupees
}

private struct VerifyPaymentRequest: Encodable {
    let orderId:         String
    let eventId:         String
    let ticketType:      String
    let numberOfTickets: Int
    let totalPrice:      Int
}

private struct EdgeFunctionError: Decodable {
    let error: String
}

/// Typed errors thrown by PaymentService methods.
enum PaymentError: LocalizedError {
    case noSession
    case orderCreationFailed(String)
    case verificationFailed(String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .noSession:
            return "You are not signed in. Please sign in and try again."
        case .orderCreationFailed(let msg):
            return "Could not initiate payment: \(msg)"
        case .verificationFailed(let msg):
            return "Payment verification failed: \(msg)"
        case .invalidResponse:
            return "Received an invalid response from the server. Please try again."
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - PaymentService
// ─────────────────────────────────────────────────────────────────────────────

final class PaymentService {

    static let shared = PaymentService()
    private init() {}

    private let supabaseURLString = "https://hnddgwnbjtatmzkihhft.supabase.co"
    private let supabaseAnonKey   = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhuZGRnd25ianRhdG16a2loaGZ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMzMDk2MTYsImV4cCI6MjA4ODg4NTYxNn0.aSxGcDROwv2SPRhRgx61V8LwrzkhV8m0MtyYPsixLTU"

    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Step 1: Create Cashfree Order (server-side)
    // ─────────────────────────────────────────────────────────────────────────

    /// Calls the `create-cashfree-order` Supabase Edge Function.
    /// Returns the Cashfree `order_id` and `payment_session_id` for the iOS SDK.
    func createOrder(
        amountInRupees: Int,
        eventId: UUID,
        numberOfTickets: Int,
        ticketType: String
    ) async throws -> CashfreeOrderResponse {

        let accessToken = try await currentAccessToken()

        let body = CreateOrderRequest(
            amount:          amountInRupees,
            eventId:         eventId.uuidString,
            numberOfTickets: numberOfTickets,
            ticketType:      ticketType,
            totalPrice:      amountInRupees
        )

        let data = try await invokeEdgeFunction(
            name:        "create-cashfree-order",
            body:        body,
            accessToken: accessToken
        )

        return try decodeResponse(CashfreeOrderResponse.self, from: data, functionName: "create-cashfree-order")
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Step 2: Verify Payment & Confirm Booking (server-side)
    // ─────────────────────────────────────────────────────────────────────────

    /// Calls the `verify-cashfree-payment` Supabase Edge Function.
    ///
    /// The Edge Function:
    ///   1. Fetches order status from Cashfree (must be PAID).
    ///   2. Only if paid: creates the booking row, decrements tickets,
    ///      records a payment audit entry, and inserts an in-app notification.
    func verifyPayment(
        orderId:         String,
        eventId:         UUID,
        ticketType:      String,
        numberOfTickets: Int,
        totalPrice:      Int
    ) async throws -> VerifiedPaymentResponse {

        let accessToken = try await currentAccessToken()

        let body = VerifyPaymentRequest(
            orderId:         orderId,
            eventId:         eventId.uuidString,
            ticketType:      ticketType,
            numberOfTickets: numberOfTickets,
            totalPrice:      totalPrice
        )

        let data = try await invokeEdgeFunction(
            name:        "verify-cashfree-payment",
            body:        body,
            accessToken: accessToken
        )

        return try decodeResponse(VerifiedPaymentResponse.self, from: data, functionName: "verify-cashfree-payment")
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Private Helpers
    // ─────────────────────────────────────────────────────────────────────────

    private func currentAccessToken() async throws -> String {
        do {
            let session = try await SupabaseManager.shared.client.auth.session
            return session.accessToken
        } catch {
            throw PaymentError.noSession
        }
    }

    private func invokeEdgeFunction<T: Encodable>(
        name: String,
        body: T,
        accessToken: String
    ) async throws -> Data {

        guard let url = URL(string: "\(supabaseURLString)/functions/v1/\(name)") else {
            throw PaymentError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(supabaseAnonKey,          forHTTPHeaderField: "apikey")
        request.setValue("application/json",       forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
        request.httpBody = try encoder.encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw PaymentError.invalidResponse
        }

        guard http.statusCode == 200 else {
            let rawString = String(data: data, encoding: .utf8) ?? "No response body"
            let errorMessage: String

            if let errorBody = try? JSONDecoder().decode(EdgeFunctionError.self, from: data) {
                errorMessage = errorBody.error
            } else if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let msg = dict["message"] as? String {
                errorMessage = msg
            } else {
                errorMessage = "HTTP \(http.statusCode) - \(rawString)"
            }

            if name.contains("verify") {
                throw PaymentError.verificationFailed(errorMessage)
            } else {
                throw PaymentError.orderCreationFailed(errorMessage)
            }
        }

        return data
    }

    private func decodeResponse<T: Decodable>(_ type: T.Type, from data: Data, functionName: String) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("⚠️ PaymentService: Failed to decode \(functionName) response — \(error)")
            throw PaymentError.invalidResponse
        }
    }
}
