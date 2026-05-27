import UIKit
import PDFKit

class TicketPDFGenerator {
    
    // MARK: - PDF Generation
    static func generateTicketPDF(booking: SupaBooking, eventImage: UIImage?) -> Data? {
        guard let event = booking.event else { return nil }
        
        let pageWidth: CGFloat = 595.2   // A4 width in points
        let pageHeight: CGFloat = 841.8  // A4 height in points
        let sideMargin: CGFloat = 36.0
        let contentWidth = pageWidth - (sideMargin * 2)
        
        let pdfMetaData = [
            kCGPDFContextCreator: "HappnIn",
            kCGPDFContextAuthor: "HappnIn App",
            kCGPDFContextTitle: "Ticket - \(event.title)"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let purpleColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
            let darkGray = UIColor.darkGray
            let lightGray = UIColor(white: 0.90, alpha: 1.0)
            
            // ── Header Banner (edge to edge, top of page) ──
            let bannerHeight: CGFloat = 80
            let bannerRect = CGRect(x: 0, y: 0, width: pageWidth, height: bannerHeight)
            purpleColor.setFill()
            UIBezierPath(rect: bannerRect).fill()
            
            let appNameAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            let appName = "HappnIn"
            let appNameSize = appName.size(withAttributes: appNameAttr)
            appName.draw(at: CGPoint(x: sideMargin, y: (bannerHeight - appNameSize.height) / 2), withAttributes: appNameAttr)
            
            let ticketTagAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 15, weight: .semibold),
                .foregroundColor: UIColor.white.withAlphaComponent(0.9)
            ]
            let ticketTag = "E-TICKET"
            let ticketTagSize = ticketTag.size(withAttributes: ticketTagAttr)
            ticketTag.draw(at: CGPoint(x: pageWidth - sideMargin - ticketTagSize.width, y: (bannerHeight - ticketTagSize.height) / 2), withAttributes: ticketTagAttr)
            
            var yPos: CGFloat = bannerHeight + 20
            
            // ── Event Image (aspect-fill, center-cropped) ──
            if let image = eventImage {
                let imageBoxHeight: CGFloat = 260
                let imageRect = CGRect(x: sideMargin, y: yPos, width: contentWidth, height: imageBoxHeight)
                
                // Calculate aspect-fill draw rect
                let drawRect = aspectFillRect(for: image.size, in: imageRect)
                
                let imagePath = UIBezierPath(roundedRect: imageRect, cornerRadius: 14)
                context.cgContext.saveGState()
                imagePath.addClip()
                image.draw(in: drawRect)
                context.cgContext.restoreGState()
                
                yPos += imageBoxHeight + 18
            }
            
            // ── Event Title ──
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            let titleStr = event.title
            let titleBounding = (titleStr as NSString).boundingRect(
                with: CGSize(width: contentWidth, height: 70),
                options: .usesLineFragmentOrigin, attributes: titleAttr, context: nil)
            titleStr.draw(with: CGRect(x: sideMargin, y: yPos, width: contentWidth, height: titleBounding.height),
                          options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine],
                          attributes: titleAttr, context: nil)
            yPos += titleBounding.height + 8
            
            // ── Status Badge ──
            let isPast = (event.date ?? Date()) <= Date()
            let statusText = isPast ? "  Completed  " : "  Upcoming  "
            let statusAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
                .foregroundColor: isPast ? UIColor(red: 0.2, green: 0.6, blue: 0.4, alpha: 1.0) : purpleColor
            ]
            let statusSize = statusText.size(withAttributes: statusAttr)
            let badgeBg = isPast ? UIColor(red: 0.85, green: 0.95, blue: 0.9, alpha: 1.0) : purpleColor.withAlphaComponent(0.12)
            let badgeRect = CGRect(x: sideMargin, y: yPos, width: statusSize.width + 12, height: statusSize.height + 8)
            badgeBg.setFill()
            UIBezierPath(roundedRect: badgeRect, cornerRadius: 8).fill()
            statusText.draw(at: CGPoint(x: sideMargin + 6, y: yPos + 4), withAttributes: statusAttr)
            yPos += badgeRect.height + 14
            
            // ── Date & Location ──
            let infoAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: darkGray
            ]
            
            if let eventDate = event.date {
                let formatter = DateFormatter()
                formatter.dateFormat = "EEEE, MMM dd, yyyy • HH:mm"
                let dateStr = "📅  " + formatter.string(from: eventDate)
                dateStr.draw(at: CGPoint(x: sideMargin, y: yPos), withAttributes: infoAttr)
                yPos += 20
            }
            
            if let location = event.location, !location.isEmpty {
                let locStr = "📍  " + location.capitalized
                locStr.draw(at: CGPoint(x: sideMargin, y: yPos), withAttributes: infoAttr)
                yPos += 20
            }
            
            yPos += 8
            
            // ── Divider ──
            drawDivider(at: yPos, margin: sideMargin, width: contentWidth, color: lightGray)
            yPos += 16
            
            // ── Booking Details Section ──
            let sectionTitleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            "Booking Details".draw(at: CGPoint(x: sideMargin, y: yPos), withAttributes: sectionTitleAttr)
            yPos += 26
            
            let labelAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            let valueAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .semibold),
                .foregroundColor: UIColor.black
            ]
            let monoValueAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 11, weight: .medium),
                .foregroundColor: UIColor.black
            ]
            
            let leftColX = sideMargin
            let rightColX = sideMargin + contentWidth / 2
            
            // Row: Booking ID & Booked On
            "Booking ID".draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: labelAttr)
            "Booked On".draw(at: CGPoint(x: rightColX, y: yPos), withAttributes: labelAttr)
            yPos += 16
            
            let bookingIdStr = booking.id?.uuidString ?? "N/A"
            let displayBookingId = bookingIdStr.count > 20 ? String(bookingIdStr.prefix(8)) + "..." + String(bookingIdStr.suffix(8)) : bookingIdStr
            displayBookingId.draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: monoValueAttr)
            
            if let bookingDate = booking.bookingDate {
                let fmt = DateFormatter()
                fmt.dateFormat = "MMM dd, yyyy"
                fmt.string(from: bookingDate).draw(at: CGPoint(x: rightColX, y: yPos), withAttributes: valueAttr)
            }
            yPos += 24
            
            // Row: Ticket Type & Quantity
            "Ticket Type".draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: labelAttr)
            "Quantity".draw(at: CGPoint(x: rightColX, y: yPos), withAttributes: labelAttr)
            yPos += 16
            
            booking.ticketType.draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: valueAttr)
            "\(booking.numberOfTickets)".draw(at: CGPoint(x: rightColX, y: yPos), withAttributes: valueAttr)
            yPos += 26
            
            // ── Divider ──
            drawDivider(at: yPos, margin: sideMargin, width: contentWidth, color: lightGray)
            yPos += 16
            
            // ── Total Amount ──
            let totalLabelAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            let totalValueAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 26, weight: .bold),
                .foregroundColor: purpleColor
            ]
            "Total Amount".draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: totalLabelAttr)
            yPos += 20
            
            "₹\(booking.totalPrice)".draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: totalValueAttr)
            yPos += 40
            
            // ── Divider ──
            drawDivider(at: yPos, margin: sideMargin, width: contentWidth, color: lightGray)
            yPos += 14
            
            // ── Full Booking ID ──
            let fullIdLabelAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            let fullIdValueAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 9, weight: .medium),
                .foregroundColor: UIColor.darkGray
            ]
            "Full Booking ID:".draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: fullIdLabelAttr)
            yPos += 14
            bookingIdStr.draw(at: CGPoint(x: leftColX, y: yPos), withAttributes: fullIdValueAttr)
            yPos += 18

            // ── Payment / Transaction ID ──
            if let paymentId = booking.paymentId,
               !paymentId.isEmpty,
               paymentId != "FREE" {

                let payIdLabelAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10, weight: .regular),
                    .foregroundColor: UIColor.gray
                ]
                let payIdValueAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.monospacedSystemFont(ofSize: 9, weight: .semibold),
                    .foregroundColor: UIColor(red: 0.10, green: 0.55, blue: 0.30, alpha: 1.0)
                ]
                let payIdBadge: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 9, weight: .semibold),
                    .foregroundColor: UIColor(red: 0.10, green: 0.55, blue: 0.30, alpha: 1.0)
                ]

                "Payment ID (Transaction Reference):".draw(
                    at: CGPoint(x: leftColX, y: yPos), withAttributes: payIdLabelAttr)
                yPos += 14

                // Draw green "Paid ✓" pill
                let paidText       = " Paid ✓ "
                let paidSize       = paidText.size(withAttributes: payIdBadge)
                let paidBadgeRect  = CGRect(
                    x: leftColX, y: yPos,
                    width: paidSize.width + 8, height: paidSize.height + 4)
                UIColor(red: 0.88, green: 0.98, blue: 0.91, alpha: 1.0).setFill()
                UIBezierPath(roundedRect: paidBadgeRect, cornerRadius: 5).fill()
                paidText.draw(
                    at: CGPoint(x: leftColX + 4, y: yPos + 2),
                    withAttributes: payIdBadge)

                // Draw payment ID to the right of the badge
                paymentId.draw(
                    at: CGPoint(x: leftColX + paidBadgeRect.width + 8, y: yPos + 2),
                    withAttributes: payIdValueAttr)
                yPos += paidBadgeRect.height + 6
            }
            
            // ── Footer (pinned to bottom edge) ──
            let footerAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            
            // Purple footer bar at very bottom
            let footerBarHeight: CGFloat = 50
            let footerBarRect = CGRect(x: 0, y: pageHeight - footerBarHeight, width: pageWidth, height: footerBarHeight)
            purpleColor.withAlphaComponent(0.08).setFill()
            UIBezierPath(rect: footerBarRect).fill()
            
            drawDivider(at: pageHeight - footerBarHeight, margin: 0, width: pageWidth, color: lightGray)
            
            let footerText = "This is a computer-generated ticket. Please present this at the venue."
            let footerSize = footerText.size(withAttributes: footerAttr)
            footerText.draw(at: CGPoint(x: (pageWidth - footerSize.width) / 2, y: pageHeight - footerBarHeight + 10), withAttributes: footerAttr)
            
            let footerText2 = "Generated by HappnIn App"
            let footerSize2 = footerText2.size(withAttributes: footerAttr)
            footerText2.draw(at: CGPoint(x: (pageWidth - footerSize2.width) / 2, y: pageHeight - footerBarHeight + 26), withAttributes: footerAttr)
        }
        
        return data
    }
    
    // MARK: - Helpers
    
    /// Returns a draw rect that fills the target area while preserving aspect ratio (center-cropped)
    private static func aspectFillRect(for imageSize: CGSize, in targetRect: CGRect) -> CGRect {
        let imageAspect = imageSize.width / imageSize.height
        let targetAspect = targetRect.width / targetRect.height
        
        var drawRect: CGRect
        if imageAspect > targetAspect {
            // Image is wider — fit height, crop sides
            let drawWidth = targetRect.height * imageAspect
            let xOffset = (targetRect.width - drawWidth) / 2
            drawRect = CGRect(x: targetRect.origin.x + xOffset, y: targetRect.origin.y,
                            width: drawWidth, height: targetRect.height)
        } else {
            // Image is taller — fit width, crop top/bottom
            let drawHeight = targetRect.width / imageAspect
            let yOffset = (targetRect.height - drawHeight) / 2
            drawRect = CGRect(x: targetRect.origin.x, y: targetRect.origin.y + yOffset,
                            width: targetRect.width, height: drawHeight)
        }
        return drawRect
    }
    
    private static func drawDivider(at y: CGFloat, margin: CGFloat, width: CGFloat, color: UIColor) {
        color.setFill()
        let rect = CGRect(x: margin, y: y, width: width, height: 1)
        UIBezierPath(rect: rect).fill()
    }
}
