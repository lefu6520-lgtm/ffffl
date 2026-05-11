//
//  Theme.swift
//  StrongReminder
//
//  Central design tokens. Keep this the single source of truth for colors,
//  spacing, corner radius, typography. UI layers should only reference Theme.*
//  and never hardcode values.
//

import SwiftUI

enum Theme {

    // MARK: - Color

    enum Colors {
        /// Primary accent — used for "strong alert" semantics (calls, alarms).
        static let accent       = Color(hex: 0xFF4E45)
        /// Softer accent for backgrounds / badges.
        static let accentSoft   = Color(hex: 0xFFE4E2)
        /// Secondary accent for wallet / finance domain.
        static let wallet       = Color(hex: 0x4C6EF5)
        static let walletSoft   = Color(hex: 0xE7EDFF)

        static let success      = Color(hex: 0x2FB673)
        static let warning      = Color(hex: 0xF5A524)

        /// Canvas background behind cards.
        static let canvas       = Color(uiColor: .systemGroupedBackground)
        /// Card / cell fill.
        static let surface      = Color(uiColor: .secondarySystemGroupedBackground)

        static let textPrimary   = Color.primary
        static let textSecondary = Color.secondary
    }

    // MARK: - Metric

    enum Metrics {
        static let cardRadius: CGFloat    = 16
        static let controlRadius: CGFloat = 12
        static let hPadding: CGFloat      = 16
        static let vSpacing: CGFloat      = 12
        static let iconBadgeSize: CGFloat = 36
    }

    // MARK: - Typography

    enum Typography {
        static let cardTitle   = Font.system(.headline, design: .rounded).weight(.semibold)
        static let cardCaption = Font.system(.subheadline, design: .rounded)
        static let bigNumber   = Font.system(.largeTitle, design: .rounded).weight(.bold)
    }
}

// MARK: - Hex init

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >>  8) & 0xFF) / 255
        let b = Double( hex        & 0xFF) / 255
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
