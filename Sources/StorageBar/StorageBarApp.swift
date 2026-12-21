import AppKit
import SwiftUI

@main
struct StorageBarApp: App {
    var body: some Scene {
        MenuBarExtra("Storage", systemImage: "internaldrive") {
            StorageView()
        }
        .menuBarExtraStyle(.window)
    }
}

struct StorageView: View {
    @State private var drives: [StorageDrive] = []
    @State private var isRefreshing = false
    private let refresh = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    private let workspace = NSWorkspace.shared.notificationCenter

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Storage")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "power")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Quit StorageBar")
                .accessibilityLabel("Quit StorageBar")
            }
            .padding(.horizontal, 4)

            if drives.isEmpty {
                ProgressView("Reading storage…")
                    .controlSize(.small)
                    .frame(maxWidth: .infinity, minHeight: 66)
            } else {
                ScrollView {
                    driveList.padding(2)
                }
                .scrollIndicators(.hidden)
                .frame(height: min(CGFloat(drives.count) * 72 - 6 + 4, 354))
            }
        }
        .padding(12)
        .frame(width: 300)
        .task { await update() }
        .onReceive(refresh) { _ in Task { await update() } }
        .onReceive(workspace.publisher(for: NSWorkspace.didMountNotification)) { _ in
            Task { await update() }
        }
        .onReceive(workspace.publisher(for: NSWorkspace.didUnmountNotification)) { _ in
            Task { await update() }
        }
        .onReceive(workspace.publisher(for: NSWorkspace.didRenameVolumeNotification)) { _ in
            Task { await update() }
        }
    }

    @ViewBuilder
    private var driveList: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: 4) { cards }
        } else {
            cards
        }
    }

    private var cards: some View {
        VStack(spacing: 6) {
            ForEach(drives) { drive in
                DriveRow(drive: drive)
            }
        }
    }

    private func update() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        // Capacity queries can take time on removable or network volumes.
        drives = await Task.detached(priority: .utility) { StorageDrive.readAll() }.value
        isRefreshing = false
    }
}

struct DriveRow: View {
    let drive: StorageDrive
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var usageColor: Color {
        switch drive.reading?.fraction ?? 0 {
        case 0.9...: Color(red: 0.82, green: 0.34, blue: 0.34)
        case 0.75...: Color(red: 0.80, green: 0.57, blue: 0.22)
        default: Color(red: 0.30, green: 0.62, blue: 0.45)
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 13, style: .continuous)
        Group {
            if reduceTransparency {
                content
                    .background(Color(nsColor: .controlBackgroundColor), in: shape)
                    .overlay(shape.strokeBorder(.primary.opacity(0.06), lineWidth: 1))
            } else if #available(macOS 26.0, *) {
                content.glassEffect(.regular, in: shape)
            } else {
                content.background(.regularMaterial, in: shape)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: drive.isStartup ? "internaldrive" : "externaldrive")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(drive.name)
                    .lineLimit(1)
                    .help(drive.name)
                Spacer(minLength: 6)
                if let reading = drive.reading {
                    Text(reading.fraction, format: .percent.precision(.fractionLength(0)))
                        .font(.system(size: 10, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .fixedSize()
                        .accessibilityLabel("\(reading.fraction.formatted(.percent.precision(.fractionLength(0)))) used")
                }
            }
            .font(.system(size: 11, weight: .medium))

            if let reading = drive.reading {
                GeometryReader { geometry in
                    Capsule().fill(.primary.opacity(0.08))
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(LinearGradient(
                                    colors: [usageColor, usageColor.opacity(0.75)],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                                .frame(width: geometry.size.width * reading.fraction)
                        }
                }
                .frame(height: 4)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: reading.fraction)
                .accessibilityHidden(true)
                Text(reading.label)
                    .font(.system(size: 11))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            } else {
                Text("Storage unavailable")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 66)
    }
}
