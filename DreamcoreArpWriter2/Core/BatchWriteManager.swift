import Foundation

@MainActor
final class BatchWriteManager: ObservableObject {
    @Published var isWriting = false
    @Published var statusMessage = "Ready"
    @Published var lastOutputPath = ""

    private let generator = ArpPatternGenerator()
    private let writer = MIDIFileWriter()

    func write(job: ArpJob) {
        isWriting = true
        statusMessage = "Writing \(job.fileCount) MIDI files..."

        do {
            try FileManager.default.createDirectory(
                at: job.outputDirectory,
                withIntermediateDirectories: true
            )

            for i in 0..<job.fileCount {
                let events = generator.makeEvents(for: i, job: job)
                let name = fileName(for: i, style: job.style)
                let url = job.outputDirectory.appendingPathComponent(name)

                try writer.writeMIDIFile(
                    to: url,
                    tempoBPM: job.tempo,
                    events: events
                )

                lastOutputPath = url.path
            }

            statusMessage = "Done. Wrote \(job.fileCount) file(s)."
        } catch {
            statusMessage = "Error: \(error.localizedDescription)"
        }

        isWriting = false
    }

    private func fileName(for index: Int, style: ArpStyle) -> String {
        let padded = String(format: "%04d", index + 1)
        return "\(style.rawValue)_arp_\(padded).mid"
    }
}
