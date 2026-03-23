import Foundation

enum MIDIWriterError: Error {
    case invalidTrackLength
}

struct MIDIFileWriter {
    let ticksPerQuarter: UInt16 = 480

    func writeMIDIFile(
        to url: URL,
        tempoBPM: Int,
        events: [MIDIEvent]
    ) throws {
        let header = makeHeaderChunk(format: 0, tracks: 1, division: ticksPerQuarter)
        let track = try makeTrackChunk(tempoBPM: tempoBPM, events: events)

        var fileData = Data()
        fileData.append(header)
        fileData.append(track)

        try fileData.write(to: url)
    }

    private func makeHeaderChunk(format: UInt16, tracks: UInt16, division: UInt16) -> Data {
        var data = Data()
        data.appendASCII("MThd")
        data.appendUInt32BE(6)
        data.appendUInt16BE(format)
        data.appendUInt16BE(tracks)
        data.appendUInt16BE(division)
        return data
    }

    private func makeTrackChunk(tempoBPM: Int, events: [MIDIEvent]) throws -> Data {
        var body = Data()

        // Tempo meta event at delta 0
        body.appendVariableLengthQuantity(0)
        body.append(0xFF)
        body.append(0x51)
        body.append(0x03)

        let mpqn = max(1, 60_000_000 / max(1, tempoBPM))
        body.appendUInt24BE(UInt32(mpqn))

        struct TimedMessage {
            let tick: Int
            let bytes: [UInt8]
        }

        var messages: [TimedMessage] = []

        for event in events {
            let noteOn: [UInt8] = [0x90, event.note, event.velocity]
            let noteOff: [UInt8] = [0x80, event.note, 0x00]

            messages.append(TimedMessage(tick: event.startTick, bytes: noteOn))
            messages.append(TimedMessage(tick: event.startTick + event.durationTicks, bytes: noteOff))
        }

        messages.sort {
            if $0.tick == $1.tick {
                // note off before note on at same time
                return $0.bytes[0] < $1.bytes[0]
            }
            return $0.tick < $1.tick
        }

        var lastTick = 0
        for message in messages {
            let delta = max(0, message.tick - lastTick)
            body.appendVariableLengthQuantity(delta)
            body.append(contentsOf: message.bytes)
            lastTick = message.tick
        }

        // End of track
        body.appendVariableLengthQuantity(0)
        body.append(0xFF)
        body.append(0x2F)
        body.append(0x00)

        guard body.count <= Int(UInt32.max) else {
            throw MIDIWriterError.invalidTrackLength
        }

        var track = Data()
        track.appendASCII("MTrk")
        track.appendUInt32BE(UInt32(body.count))
        track.append(body)
        return track
    }
}

private extension Data {
    mutating func appendASCII(_ string: String) {
        append(contentsOf: string.utf8)
    }

    mutating func appendUInt16BE(_ value: UInt16) {
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8(value & 0xFF))
    }

    mutating func appendUInt24BE(_ value: UInt32) {
        append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8(value & 0xFF))
    }

    mutating func appendUInt32BE(_ value: UInt32) {
        append(UInt8((value >> 24) & 0xFF))
        append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8(value & 0xFF))
    }

    mutating func appendVariableLengthQuantity(_ value: Int) {
        var buffer = [UInt8](repeating: 0, count: 5)
        var val: Int = Swift.max(0, value)
        var index = 4

        buffer[index] = UInt8(val & 0x7F)
        val >>= 7

        while val > 0 {
            index -= 1
            buffer[index] = UInt8((val & 0x7F) | 0x80)
            val >>= 7
        }

        append(contentsOf: buffer[index...4])
    }
}
