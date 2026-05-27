# HappnIn App Architecture Analysis

This document provides a comprehensive overview of the `HappnIn` application, detailing its architecture, user roles, data flows, and core functionalities.

## 1. Project Overview
`HappnIn` is an iOS application designed for event discovery, booking, and management. It supports two primary user roles: **General Users** and **Event Organisers**.

### Technical Stack
- **Language**: Swift
- **Framework**: UIKit
- **Architecture**: MVC (Model-View-Controller) with Storyboards
- **Persistence**: `UserDefaults` (active state/session), JSON files (sample/seed data), and File System (`Documents` directory for images).
- **Core Frameworks**: Foundation, UIKit, MapKit, CoreLocation, MessageUI.

---

## 2. User Roles & Authentication

### User Roles
- **User**: Can browse events, book tickets, manage favorites, and view booked tickets.
- **Organiser**: Can create events, manage their events (edit/delete), and view sales analytics (revenue, tickets sold).

### Authentication Flow
1. **Role Selection**: Handled by `RoleSelectionViewController`, persisting the choice in `UserDefaults`.
2. **Sign Up**: Managed by `SignUpViewController`. Validates details, checks password strength, and persists account data.
3. **Sign In**: Managed by `SignInViewController`. Supports credential recovery and role-based redirection.
4. **Session Management**: Login status and roles are tracked via `UserDefaults` keys (`isLoggedIn`, `selectedRole`).

---

## 3. Data Models & Intelligence

### Core Models
- **`UserAndOrganiserDataModel`**: Shared base model for account properties (email, password, role).
- **`UserDataModel`**: Specifically tracks user-level data like `BookedEvents`, `FavoriteEvents`, and `Notifications`.
- **`OrganiserDataModel`**: Manages organiser-specific metrics like `ticketsSold`, `revenue`, and `totalEvents`.

### Data Strategy
- **Sample Data**: Located in `SampleData/` as JSON files (`SampleEvents.json`, `SampleUserAccount.json`, etc.). These act as seeds or fallbacks.
- **Dynamic Data**: Bookings and new events are stored as `[[String: Any]]` arrays in `UserDefaults` for simplicity in this version.
- **Media**: Uploaded event images are saved to the app's `Documents` directory with uniquely generated filenames.

---

## 4. Feature Flows

### User Journey
1. **Discovery**: `UserHomeViewController` offers event browsing with search and date filtering (Today, Weekend, All).
2. **Event Details**: `EventDetailViewController` shows descriptions, organiser info, and maps.
3. **Booking**: `TicketBookingViewController` handles ticket count, type selection (Regular/VIP), and price calculation.
4. **Tickets**: `BookedEventsViewController` categorises tickets into "Upcoming" and "Past". `TicketDetailViewController` provides shareable/downloadable ticket details.

### Organiser Journey
1. **Dashboard**: `OrganiserHomeViewController` displays real-time stats and Recent Events.
2. **Event Creation**: `CreateEventViewController` provides a form for event metadata and image uploading.
3. **Management**: `EventManagementViewController` allows organisers to track sales per event and initiate Edits or Deletions.

---

## 5. UI & UX Patterns
- **Theming**: Consistent use of a purple accent color (`#B039FF`) and rounded corners (typically radius 25 or 12).
- **Interactions**: Custom "prevent double-tap" extensions on `UIButton` to handle asynchronous actions.
- **Feedback**: Extensive use of `UIAlertController` for confirmations and a custom Toast implementation for non-disruptive feedback.
- **Navigation**: Mix of Storyboard Segues and programmatic navigation via `instantiateViewController`.

---

## 6. Utilities & Extensions
The `Extensions.swift` file is a central hub for:
- **Date Formatting**: Converting strings to user-friendly formats and checking "Today/Weekend" status.
- **Validation**: Regex-based email and phone number validation.
- **Formatting**: Currency (₹) and price string helpers.
- **UI Persistence**: `UserDefaults` helpers for `Codable` objects.

---

## 7. Analysis Conclusion
The application is well-structured for a feature-rich MVP. It leverages local persistence effectively to provide a responsive offline-first experience. The separation of user roles is clear, and the data flow between event creation (Organiser) and discovery/booking (User) is logically connected through shared `UserDefaults` keys and JSON schemas.
