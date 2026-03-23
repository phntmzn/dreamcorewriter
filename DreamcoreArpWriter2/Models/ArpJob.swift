import Foundation

struct ArpJob {
    let outputDirectory: URL
    let fileCount: Int
    let barsPerFile: Int
    let tempo: Int
    let style: ArpStyle
    let rootNote: UInt8
    let octave: Int
    let notesPerBeat: Int

    init(
        outputDirectory: URL,
        fileCount: Int,
        barsPerFile: Int,
        tempo: Int,
        style: ArpStyle,
        rootNote: UInt8,
        octave: Int,
        notesPerBeat: Int
    ) {
        self.outputDirectory = outputDirectory
        self.fileCount = max(1, fileCount)
        self.barsPerFile = max(1, barsPerFile)
        self.tempo = max(30, tempo)
        self.style = style
        self.rootNote = rootNote
        self.octave = octave
        self.notesPerBeat = max(1, notesPerBeat)
    }
}
