import SwiftUI
import AppKit

struct GeneratorView: View {
    @StateObject private var manager = BatchWriteManager()

    @State private var selectedStyle: ArpStyle = .dreamcore
    @State private var outputPath: String = FileManager.default.homeDirectoryForCurrentUser.path
    @State private var fileCount: Int = 25
    @State private var barsPerFile: Int = 8
    @State private var tempo: Int = 120
    @State private var rootNote: UInt8 = 6   // F#
    @State private var octave: Int = 4
    @State private var notesPerBeat: Int = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dreamcore Arp Writer")
                .font(.largeTitle)
                .bold()

            GroupBox("Style") {
                Picker("Arp Style", selection: $selectedStyle) {
                    ForEach(ArpStyle.allCases) { style in
                        Text(style.displayName).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedStyle) { _, newValue in
                    tempo = newValue.defaultTempo
                }
            }

            GroupBox("Output") {
                HStack {
                    TextField("Output Folder", text: $outputPath)
                    Button("Choose…") {
                        chooseFolder()
                    }
                }
            }

            GroupBox("Batch Settings") {
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
                    NumberInputRow(title: "Files", value: $fileCount, range: 1...5000)
                    NumberInputRow(title: "Bars Per File", value: $barsPerFile, range: 1...128)
                    NumberInputRow(title: "Tempo", value: $tempo, range: 30...240, suffix: "BPM")
                    NumberInputRow(title: "Octave", value: $octave, range: 0...8)
                    NumberInputRow(title: "Notes Per Beat", value: $notesPerBeat, range: 1...8)
                }
            }

            GroupBox("Root") {
                Picker("Root Note", selection: $rootNote) {
                    Text("C").tag(UInt8(0))
                    Text("C#").tag(UInt8(1))
                    Text("D").tag(UInt8(2))
                    Text("D#").tag(UInt8(3))
                    Text("E").tag(UInt8(4))
                    Text("F").tag(UInt8(5))
                    Text("F#").tag(UInt8(6))
                    Text("G").tag(UInt8(7))
                    Text("G#").tag(UInt8(8))
                    Text("A").tag(UInt8(9))
                    Text("A#").tag(UInt8(10))
                    Text("B").tag(UInt8(11))
                }
                .pickerStyle(.menu)
            }

            HStack {
                Button {
                    writeFiles()
                } label: {
                    Text(manager.isWriting ? "Writing..." : "Write MIDI Files")
                }
                .disabled(manager.isWriting)

                Text(manager.statusMessage)
                    .foregroundStyle(.secondary)
            }

            if !manager.lastOutputPath.isEmpty {
                GroupBox("Last File") {
                    Text(manager.lastOutputPath)
                        .font(.system(size: 12, design: .monospaced))
                        .textSelection(.enabled)
                }
            }

            Spacer()
        }
        .padding(20)
        .frame(minWidth: 640, minHeight: 460)
    }

    private func writeFiles() {
        let folderURL = URL(fileURLWithPath: outputPath, isDirectory: true)

        let job = ArpJob(
            outputDirectory: folderURL,
            fileCount: fileCount,
            barsPerFile: barsPerFile,
            tempo: tempo,
            style: selectedStyle,
            rootNote: rootNote,
            octave: octave,
            notesPerBeat: notesPerBeat
        )

        manager.write(job: job)
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true

        if panel.runModal() == .OK, let url = panel.url {
            outputPath = url.path
        }
    }
}

private struct NumberInputRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var suffix: String?

    var body: some View {
        GridRow {
            Text(title)

            HStack(spacing: 8) {
                TextField(title, value: $value, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 90)
                    .multilineTextAlignment(.trailing)
                    .onChange(of: value) { _, newValue in
                        value = min(max(newValue, range.lowerBound), range.upperBound)
                    }

                if let suffix {
                    Text(suffix)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
