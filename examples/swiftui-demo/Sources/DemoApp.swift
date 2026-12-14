import SwiftUI

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup {
            WorkoutPreview().xmasMode(intensity: .light, force: true)
        }
    }
}

private struct WorkoutPreview: View {
    @State private var settings = false
    private let orange = Color(red: 1, green: 0.40, blue: 0.05)
    private let site = URL(string: "https://coachkova.com/")!

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                HStack(spacing: 10) {
                    Image("Kova").resizable().frame(width: 40, height: 40)
                        .clipShape(.rect(cornerRadius: 10)).xmasHat(force: true)
                    Text("CoachKova").font(.title2.bold())
                    Spacer()
                    Button { settings = true } label: {
                        Image(systemName: "slider.horizontal.3").frame(width: 44, height: 44)
                            .background(.thinMaterial, in: Circle())
                    }
                    .accessibilityLabel("Display settings")
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("CAMERA COACH").font(.caption.bold()).tracking(2).foregroundStyle(orange)
                    Text("BENT-OVER ROW").font(.system(size: 36, weight: .black).italic())
                        .minimumScaleFactor(0.65).lineLimit(1)
                }
                // A still from CoachKova's App Store gallery. No camera permission needed.
                Color.black.aspectRatio(0.98, contentMode: .fit)
                    .overlay {
                        GeometryReader { frame in
                            Image("Camera").resizable().scaledToFit()
                                .frame(width: frame.size.width, height: frame.size.width * 2868 / 1320)
                                .offset(y: -frame.size.width * 0.28)
                                .accessibilityLabel("CoachKova tracking a dumbbell row")
                        }
                    }
                    .clipShape(.rect(cornerRadius: 28))
                    .xmasSnowCap(cornerRadius: 28, force: true)
                HStack {
                    Label("3 sets", systemImage: "repeat")
                    Spacer()
                    Label("10 reps", systemImage: "dumbbell.fill")
                    Spacer()
                    Label("60s rest", systemImage: "timer")
                }.font(.subheadline.bold()).foregroundStyle(.secondary)
                Link(destination: site) {
                    Text("Explore CoachKova  ↗").font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(orange, in: Capsule()).foregroundStyle(.black)
                }
                .xmasSnowCap(cornerRadius: 28, force: true)
            }
            .padding(.horizontal, 22).padding(.top, 48).padding(.bottom, 32)
            .frame(maxWidth: 480)
        }
        .background(Color(uiColor: .systemBackground))
        .sheet(isPresented: $settings) {
            Form { XmasModeToggle(force: true) }
                .presentationDetents([.medium])
        }
    }
}
