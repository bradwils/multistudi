import Foundation

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
enum DebugRecordValue {
    static func text(_ value: String?) -> String {
        guard let value, !value.isEmpty else { return "—" }
        return value
    }

    static func date(_ value: Date?) -> String {
        value?.formatted(.dateTime.year().month().day().hour().minute().second()) ?? "—"
    }

    static func duration(_ seconds: TimeInterval?) -> String {
        guard let seconds, seconds.isFinite else { return "—" }
        return Duration.seconds(seconds).formatted(.time(pattern: .hourMinuteSecond))
    }

    static func fieldName(_ value: FieldValue) -> String {
        value.definition?.name ?? "Detached field"
    }

    static func fieldContent(_ content: FieldContent) -> String {
        switch content {
        case .text(let value), .dropdown(let value): text(value)
        case .number(let value): String(value)
        case .date(let value): date(value)
        case .time(let value): duration(value)
        }
    }

    static func fieldType(_ content: FieldContent) -> String {
        switch content {
        case .text: "Text"
        case .number: "Number"
        case .date: "Date"
        case .time: "Time"
        case .dropdown: "Dropdown"
        }
    }
}
