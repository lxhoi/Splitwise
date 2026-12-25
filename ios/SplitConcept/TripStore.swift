import Foundation
import Observation
import TripLedger

/// Holds the trip and saves it on the device. There is no backend.
@MainActor @Observable
final class TripStore {
    let me = SampleTrip.me
    let people = SampleTrip.people
    private(set) var entries: [Entry]
    /// Message for the last change, shown with Undo until the next one or a timeout.
    private(set) var notice: String?

    @ObservationIgnored private var previous: [Entry]?
    @ObservationIgnored private var dismissal: Task<Void, Never>?
    @ObservationIgnored private let file: URL

    init(file: URL = .documentsDirectory.appending(path: "trip.json")) {
        self.file = file
        let saved = try? JSONDecoder().decode([Entry].self, from: Data(contentsOf: file))
        entries = saved ?? SampleTrip.entries
    }

    var ledger: Ledger { Ledger(entries: entries, people: people.map(\.id)) }
    var others: [Person] { people.filter { $0.id != me } }
    func name(_ id: String) -> String { people.first { $0.id == id }?.name ?? id }

    func add(_ entry: Entry, notice: String) { change(to: entries + [entry], notice: notice) }
    func reset() { change(to: SampleTrip.entries, notice: "Sample trip restored") }

    func undo() {
        guard let previous else { return }
        entries = previous
        clearNotice()
        save()
    }

    private func change(to new: [Entry], notice: String) {
        previous = entries
        entries = new
        self.notice = notice
        save()
        dismissal?.cancel()
        dismissal = Task { [weak self] in
            try? await Task.sleep(for: .seconds(8))
            if !Task.isCancelled { self?.clearNotice() }
        }
    }

    private func clearNotice() {
        dismissal?.cancel()
        notice = nil
        previous = nil
    }

    private func save() {
        do { try JSONEncoder().encode(entries).write(to: file, options: .atomic) }
        catch { notice = "Couldn’t save on this device" }
    }
}
