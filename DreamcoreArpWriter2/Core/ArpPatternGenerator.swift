import Foundation

struct MIDIEvent {
    let startTick: Int
    let durationTicks: Int
    let note: UInt8
    let velocity: UInt8
}

struct ArpPatternGenerator {
    static let ticksPerQuarter = 480

    func makeEvents(for index: Int, job: ArpJob) -> [MIDIEvent] {
        let progression = makeProgression(index: index, style: job.style, root: job.rootNote, octave: job.octave)
        let stepsPerBar = 4 * job.notesPerBeat
        let stepTicks = Self.ticksPerQuarter / job.notesPerBeat

        var events: [MIDIEvent] = []
        var absoluteStep = 0

        for bar in 0..<job.barsPerFile {
            let chord = progression[bar % progression.count]
            let pattern = makePattern(style: job.style, chord: chord, bar: bar, stepsPerBar: stepsPerBar)

            for noteNumber in pattern {
                let velocity = velocityFor(style: job.style, step: absoluteStep, base: job.style.defaultVelocity)
                let startTick = absoluteStep * stepTicks
                let duration = max(1, Int(Double(stepTicks) * 0.92))

                events.append(
                    MIDIEvent(
                        startTick: startTick,
                        durationTicks: duration,
                        note: noteNumber,
                        velocity: velocity
                    )
                )

                absoluteStep += 1
            }
        }

        return events
    }

    private func makeProgression(index: Int, style: ArpStyle, root: UInt8, octave: Int) -> [[UInt8]] {
        let base = Int(root) + (octave * 12)

        let i   = minorTriad(base)
        let vi  = majorTriad(base + 8)
        let iii = majorTriad(base + 3)
        let vii = majorTriad(base + 10)
        let iv  = minorTriad(base + 5)
        let v   = minorTriad(base + 7)

        switch style {
        case .dreamcore:
            return [i, vi, iii, vii]
        case .nightcore:
            return [i, v, vi, iii]
        case .liminal:
            return [i, iii, vi, iv]
        case .sparkle:
            return [i, vi, iv, v]
        }
    }

    private func makePattern(style: ArpStyle, chord: [UInt8], bar: Int, stepsPerBar: Int) -> [UInt8] {
        guard chord.count >= 3 else { return Array(repeating: 60, count: stepsPerBar) }

        let c0 = chord[0]
        let c1 = chord[1]
        let c2 = chord[2]
        let c3 = c0 + 12
        let c4 = c1 + 12
        let c5 = c2 + 12

        let dream = [c0, c1, c2, c3, c2, c1, c4, c3]
        let rush  = [c0, c2, c1, c3, c2, c4, c1, c5]
        let haze  = [c0, c3, c1, c2, c1, c3, c2, c4]
        let spark = [c0, c2, c3, c1, c4, c2, c5, c3]

        let source: [UInt8]
        switch style {
        case .dreamcore:
            source = dream
        case .nightcore:
            source = rush
        case .liminal:
            source = haze
        case .sparkle:
            source = spark
        }

        var out: [UInt8] = []
        out.reserveCapacity(stepsPerBar)

        for i in 0..<stepsPerBar {
            let offset = (bar % 2 == 0) ? 0 : 1
            out.append(source[(i + offset) % source.count])
        }

        return out
    }

    private func velocityFor(style: ArpStyle, step: Int, base: UInt8) -> UInt8 {
        let pulse: Int
        switch style {
        case .dreamcore:
            pulse = (step % 4 == 0) ? 8 : 0
        case .nightcore:
            pulse = (step % 2 == 0) ? 10 : 2
        case .liminal:
            pulse = (step % 4 == 0) ? 4 : -2
        case .sparkle:
            pulse = (step % 4 == 1) ? 12 : 0
        }

        let value = max(1, min(127, Int(base) + pulse))
        return UInt8(value)
    }

    private func minorTriad(_ root: Int) -> [UInt8] {
        [
            UInt8(clamping: root),
            UInt8(clamping: root + 3),
            UInt8(clamping: root + 7)
        ]
    }

    private func majorTriad(_ root: Int) -> [UInt8] {
        [
            UInt8(clamping: root),
            UInt8(clamping: root + 4),
            UInt8(clamping: root + 7)
        ]
    }
}
