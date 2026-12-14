// XmasMode.swift · xmas-mode SwiftUI v1.0.0 · MIT License
//
// Christmas decorations for a SwiftUI app (iOS 16+, macOS 13+, visionOS):
// falling snow, a string of lights, snow caps on your views, a Santa hat and
// a settings toggle. One file, no dependencies, no assets. It only shows
// between Dec 1 and Jan 6 and never blocks taps.
//
//   WindowGroup { ContentView().xmasMode() }           // snow + lights over the app
//   Image("logo").xmasHat()                            // Santa hat on a view
//   CardView().xmasSnowCap(cornerRadius: 16)           // snow resting on top
//   Form { XmasModeToggle() }                          // on/off switch for users
//
// Preview on any date: add the launch argument `-xmasMode on` (or `off`) in the
// scheme, or call `.xmasMode(force: true)` in a #Preview.

import SwiftUI

// MARK: - Season & switches

private extension Calendar {
    static var xmasLocal: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent
        return calendar
    }
}

// Observe the day even while decorations are hidden, including after suspension.
private struct Seasonal<Content: View>: View {
    let season: XmasSeason
    let force: Bool?
    @ViewBuilder let content: () -> Content
    @Environment(\.scenePhase) private var phase
    @State private var date = Date()

    var body: some View {
        Group {
            if XmasMode.isInSeason(season, force: force, date: date) { content() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in date = Date() }
        .modifier(OnBecomeActive(phase: phase) { date = Date() })
    }
}

// `onChange(of:)` changed signature in iOS 17 / macOS 14; use the new one when available.
private struct OnBecomeActive: ViewModifier {
    let phase: ScenePhase
    let action: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 17, macOS 14, tvOS 17, watchOS 10, visionOS 1, *) {
            content.onChange(of: phase) { _, new in if new == .active { action() } }
        } else {
            content.onChange(of: phase) { new in if new == .active { action() } }
        }
    }
}

struct XmasSeason: Sendable {
    var startMonth = 12, startDay = 1
    var endMonth = 1, endDay = 6      // inclusive, wraps over New Year

    static let standard = XmasSeason()

    func contains(_ date: Date = Date(), calendar: Calendar = .xmasLocal) -> Bool {
        let c = calendar.dateComponents([.month, .day], from: date)
        let now = (c.month ?? 1) * 100 + (c.day ?? 1)
        let s = startMonth * 100 + startDay, e = endMonth * 100 + endDay
        return s <= e ? (now >= s && now <= e) : (now >= s || now <= e)
    }
}

enum XmasMode {
    /// UserDefaults key for the user's choice (default: on).
    static let enabledKey = "xmasModeEnabled"

    /// `-xmasMode on|off` launch argument, for screenshots and testing.
    static var launchOverride: Bool? {
        switch UserDefaults.standard.string(forKey: "xmasMode")?.lowercased() {
        case "on", "1", "true", "yes": return true
        case "off", "0", "false", "no": return false
        default: return nil
        }
    }

    static func isInSeason(_ season: XmasSeason = .standard, force: Bool? = nil, date: Date = Date()) -> Bool {
        force ?? launchOverride ?? season.contains(date)
    }
}

enum XmasIntensity: Sendable {
    case light, medium, heavy
    var flakeCount: Int {
        switch self { case .light: 60; case .medium: 120; case .heavy: 220 }
    }
}

// MARK: - Root modifier

extension View {
    /// Snow and a string of lights over this view (usually the root view).
    func xmasMode(
        intensity: XmasIntensity = .medium,
        snow: Bool = true,
        lights: Bool = true,
        season: XmasSeason = .standard,
        force: Bool? = nil
    ) -> some View {
        modifier(XmasModeModifier(intensity: intensity, snow: snow, lights: lights, season: season, force: force))
    }

    /// A Santa hat on the top-left corner of this view. It scales with the view's height.
    func xmasHat(season: XmasSeason = .standard, force: Bool? = nil) -> some View {
        modifier(XmasHatModifier(season: season, force: force))
    }

    /// Snow resting on top of this view.
    func xmasSnowCap(cornerRadius: CGFloat = 12, season: XmasSeason = .standard, force: Bool? = nil) -> some View {
        modifier(XmasCapModifier(cornerRadius: cornerRadius, season: season, force: force))
    }
}

private struct XmasModeModifier: ViewModifier {
    var intensity: XmasIntensity
    var snow: Bool
    var lights: Bool
    var season: XmasSeason
    var force: Bool?
    @AppStorage(XmasMode.enabledKey) private var enabled = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay {
            if enabled {
                Seasonal(season: season, force: force) {
                    ZStack(alignment: .top) {
                        if snow && !reduceMotion {
                            SnowfallView(intensity: intensity).ignoresSafeArea()
                        }
                        if lights {
                            GarlandView(animated: !reduceMotion)
                                .frame(height: 30)
                                .frame(maxHeight: .infinity, alignment: .top)
                        }
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .transition(.opacity)
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: enabled)
    }
}

private struct XmasHatModifier: ViewModifier {
    var season: XmasSeason
    var force: Bool?
    @AppStorage(XmasMode.enabledKey) private var enabled = true

    func body(content: Content) -> some View {
        content.overlay(alignment: .topLeading) {
            if enabled {
                Seasonal(season: season, force: force) {
                    GeometryReader { geo in
                        let size = min(72, max(20, geo.size.height * 0.95))
                        SantaHatView()
                            .frame(width: size, height: size * 0.92)
                            .rotationEffect(.degrees(-16))
                            .offset(x: -size * 0.3, y: -size * 0.58)
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
        }
    }
}

private struct XmasCapModifier: ViewModifier {
    var cornerRadius: CGFloat
    var season: XmasSeason
    var force: Bool?
    @AppStorage(XmasMode.enabledKey) private var enabled = true

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if enabled {
                Seasonal(season: season, force: force) {
                    GeometryReader { geo in
                        let h = min(14, max(8, geo.size.width * 0.055))
                        let inset = min(geo.size.width / 4, max(0, cornerRadius) * 0.62)
                        SnowCapShape(seed: UInt64(geo.size.width.rounded()) &* 2_654_435_761)
                            .fill(LinearGradient(colors: [.white, Color(white: 0.97), Color(red: 0.83, green: 0.88, blue: 0.94)],
                                                 startPoint: .top, endPoint: .bottom))
                            .overlay(
                                SnowCapShape(seed: UInt64(geo.size.width.rounded()) &* 2_654_435_761)
                                    .stroke(Color(red: 0.47, green: 0.58, blue: 0.71).opacity(0.5), lineWidth: 0.8)
                            )
                            .shadow(color: Color(red: 0.12, green: 0.2, blue: 0.3).opacity(0.25), radius: 1.5, y: 1.5)
                            .frame(width: geo.size.width - 2 * inset, height: h + 7)
                            .offset(x: inset, y: -h)
                    }
                    .frame(height: 0, alignment: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
        }
    }
}

// MARK: - Settings toggle

/// Drop into a Form or settings screen. Hidden outside the season.
struct XmasModeToggle: View {
    var title: LocalizedStringKey = "Christmas decorations"
    var season: XmasSeason = .standard
    var force: Bool? = nil
    @AppStorage(XmasMode.enabledKey) private var enabled = true

    var body: some View {
        Seasonal(season: season, force: force) {
            Toggle(isOn: $enabled) { Label(title, systemImage: "snowflake") }
        }
    }
}

// MARK: - Snow

/// Falling snow drawn in one Canvas. Positions are a pure function of time,
/// so there is no per-frame state to update.
struct SnowfallView: View {
    var intensity: XmasIntensity = .medium
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let flakes = Flake.field(count: intensity.flakeCount)
        let light = scheme == .light
        let fill = light ? Color(red: 0.76, green: 0.83, blue: 0.91) : .white
        let edge = Color(red: 0.35, green: 0.45, blue: 0.59).opacity(0.45)

        TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
            Canvas { ctx, size in
                let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
                let travelY = size.height + 20, travelX = size.width + 20
                let wind = sin(t / 7) * 14
                for f in flakes {
                    let y = (f.y0 * travelY + f.speed * t).truncatingRemainder(dividingBy: travelY) - 10
                    let sway = cos(t * f.freq + f.phase) * f.amp
                    var x = (f.x0 * travelX + f.drift * t + sway + wind * (0.4 + f.z)).truncatingRemainder(dividingBy: travelX)
                    if x < 0 { x += travelX }
                    x -= 10
                    let rect = CGRect(x: x - f.r, y: y - f.r, width: f.r * 2, height: f.r * 2)
                    ctx.opacity = f.alpha
                    ctx.fill(Path(ellipseIn: rect), with: .color(fill))
                    if light && f.r > 1.8 { ctx.stroke(Path(ellipseIn: rect), with: .color(edge), lineWidth: 0.6) }
                }
            }
        }
    }

    struct Flake: Sendable {
        var x0, y0, z, r, speed, amp, freq, phase, drift, alpha: Double

        static func field(count: Int) -> [Flake] {
            var g = SeededRandom(seed: 0x5eed_c0de)
            return (0..<count).map { _ in
                let z = g.next()
                return Flake(
                    x0: g.next(), y0: g.next(), z: z,
                    r: 0.9 + z * 2.6,
                    speed: 22 + z * 58,
                    amp: 6 + g.next() * 18,
                    freq: 0.4 + g.next() * 0.8,
                    phase: g.next() * .pi * 2,
                    drift: (g.next() - 0.5) * 8,
                    alpha: 0.35 + z * 0.6
                )
            }
        }
    }
}

// MARK: - Lights

struct GarlandView: View {
    var animated = true
    static let colors: [Color] = [
        Color(red: 1, green: 0.23, blue: 0.23), Color(red: 1, green: 0.79, blue: 0.2),
        Color(red: 0.18, green: 0.82, blue: 0.42), Color(red: 0.23, green: 0.63, blue: 1),
        Color(red: 1, green: 0.44, blue: 0.82), Color(red: 1, green: 0.54, blue: 0.16),
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: !animated)) { timeline in
            Canvas { ctx, size in
                let t = animated ? timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600) : 0
                let spans = max(2, Int((size.width / (size.width < 600 ? 90 : 130)).rounded()))
                let span = size.width / CGFloat(spans)
                let sag = min(14, span * 0.14)

                var wire = Path()
                wire.move(to: CGPoint(x: 0, y: 1))
                for i in 0..<spans {
                    let x0 = CGFloat(i) * span
                    wire.addQuadCurve(to: CGPoint(x: x0 + span, y: 1), control: CGPoint(x: x0 + span / 2, y: 1 + sag * 2))
                }
                ctx.stroke(wire, with: .color(Color(red: 0.12, green: 0.23, blue: 0.16)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))

                let perSpan = span < 110 ? 2 : 3
                var n = 0
                for i in 0..<spans {
                    for k in 1...perSpan {
                        let p = CGFloat(k) / CGFloat(perSpan + 1)
                        let x = CGFloat(i) * span + span * p
                        let y = 1 + 2 * (1 - p) * p * sag * 2
                        let color = Self.colors[n % Self.colors.count]
                        let glow = animated ? 0.65 + 0.35 * sin(t * 2.6 + Double(n) * 0.9) : 1
                        ctx.fill(Path(roundedRect: CGRect(x: x - 2.2, y: y, width: 4.4, height: 4), cornerRadius: 1),
                                 with: .color(Color(red: 0.23, green: 0.29, blue: 0.25)))
                        let bulb = Path(ellipseIn: CGRect(x: x - 4, y: y + 3, width: 8, height: 12))
                        ctx.drawLayer { layer in
                            layer.opacity = glow
                            layer.addFilter(.shadow(color: color, radius: 4))
                            layer.fill(bulb, with: .color(color))
                            layer.fill(Path(ellipseIn: CGRect(x: x - 2.2, y: y + 5, width: 2.6, height: 3.6)),
                                       with: .color(.white.opacity(0.7)))
                        }
                        n += 1
                    }
                }
            }
        }
    }
}

// MARK: - Hat

/// A Santa hat drawn in a 100 × 92 box, scaled to its frame.
struct SantaHatView: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 100, y: size.height / 92)
            var cone = Path()
            cone.move(to: CGPoint(x: 12, y: 70))
            cone.addCurve(to: CGPoint(x: 62, y: 8), control1: CGPoint(x: 16, y: 40), control2: CGPoint(x: 34, y: 12))
            cone.addCurve(to: CGPoint(x: 96, y: 30), control1: CGPoint(x: 78, y: 6), control2: CGPoint(x: 92, y: 14))
            cone.addCurve(to: CGPoint(x: 92, y: 50), control1: CGPoint(x: 98, y: 38), control2: CGPoint(x: 96, y: 46))
            cone.addCurve(to: CGPoint(x: 72, y: 38), control1: CGPoint(x: 88, y: 40), control2: CGPoint(x: 80, y: 34))
            cone.addCurve(to: CGPoint(x: 66, y: 70), control1: CGPoint(x: 64, y: 42), control2: CGPoint(x: 62, y: 56))
            cone.closeSubpath()

            var shine = Path()
            shine.move(to: CGPoint(x: 30, y: 66))
            shine.addCurve(to: CGPoint(x: 64, y: 16), control1: CGPoint(x: 34, y: 44), control2: CGPoint(x: 46, y: 24))
            shine.addCurve(to: CGPoint(x: 46, y: 66), control1: CGPoint(x: 54, y: 28), control2: CGPoint(x: 46, y: 46))
            shine.closeSubpath()

            let fur = Color.white, furShade = Color(red: 0.87, green: 0.9, blue: 0.95)
            ctx.drawLayer { layer in
                layer.addFilter(.shadow(color: .black.opacity(0.25), radius: 2, y: 2))
                layer.fill(cone, with: .color(Color(red: 0.84, green: 0.15, blue: 0.18)))
                layer.fill(shine, with: .color(Color(red: 1, green: 0.35, blue: 0.37).opacity(0.55)))
                layer.fill(Path(roundedRect: CGRect(x: 4, y: 64, width: 72, height: 20), cornerRadius: 10), with: .color(fur))
                layer.fill(Path(roundedRect: CGRect(x: 4, y: 76, width: 72, height: 8), cornerRadius: 4), with: .color(furShade))
                layer.fill(Path(ellipseIn: CGRect(x: 82, y: 43, width: 18, height: 18)), with: .color(fur))
                layer.fill(Path(ellipseIn: CGRect(x: 88, y: 50, width: 10, height: 10)), with: .color(furShade))
            }
        }
    }
}

// MARK: - Snow cap

/// A bumpy mound of snow with small drips, fitted to the rect width.
struct SnowCapShape: Shape {
    var seed: UInt64

    func path(in rect: CGRect) -> Path {
        var g = SeededRandom(seed: seed | 1)
        let w = rect.width, base = rect.height - 4
        let bumps = max(2, Int((w / 22).rounded()))
        let step = w / CGFloat(bumps)
        var p = Path()
        p.move(to: CGPoint(x: 0, y: base))
        p.addCurve(to: CGPoint(x: step * 0.5, y: base * 0.2),
                   control1: CGPoint(x: 0, y: base * 0.5), control2: CGPoint(x: step * 0.25, y: base * 0.22))
        for i in 1..<bumps {
            let x = step * (CGFloat(i) + 0.5)
            let y = base * (0.05 + g.next() * 0.35)
            p.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: x - step * 0.5, y: base * (-0.05 + g.next() * 0.3)))
        }
        p.addCurve(to: CGPoint(x: w, y: base),
                   control1: CGPoint(x: w - step * 0.25, y: base * 0.22), control2: CGPoint(x: w, y: base * 0.5))
        let drips = max(1, Int((w / 60).rounded()))
        for k in stride(from: drips - 1, through: 0, by: -1) {
            let dx = w / CGFloat(drips) * CGFloat(k)
            let dy = base + (k % 2 == 1 ? 2.5 + g.next() * 3 : 0.5)
            p.addQuadCurve(to: CGPoint(x: dx, y: dy), control: CGPoint(x: dx + w / CGFloat(drips) / 2, y: base + 1))
        }
        p.closeSubpath()
        return p
    }
}

// MARK: - Utilities

/// Small xorshift generator so shapes keep the same look across redraws.
struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed }
    mutating func next() -> Double {
        state ^= state << 13; state ^= state >> 7; state ^= state << 17
        return Double(state % 1_000_000) / 1_000_000
    }
}

#Preview("xmas-mode") {
    NavigationStack {
        List {
            Section {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 10).fill(.blue.gradient)
                        .frame(width: 44, height: 44).xmasHat(force: true)
                    Text("Preview").font(.title2.bold())
                }
                .padding(.vertical, 8)
            }
            Section { XmasModeToggle(force: true) }
        }
        .navigationTitle("Settings")
    }
    .xmasMode(force: true)
}
