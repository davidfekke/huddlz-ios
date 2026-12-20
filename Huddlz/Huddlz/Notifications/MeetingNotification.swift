import Foundation
import Observation

struct MeetingNotificationPayload: Equatable, Sendable {
    let huddlID: String

    init?(userInfo: [AnyHashable: Any]) {
        let dictionaries = Self.candidateDictionaries(from: userInfo)
        let types = dictionaries.compactMap { dictionary in
            Self.stringValue(in: dictionary, keys: ["type", "category", "kind", "event", "notification_type"])
        }
        if !types.isEmpty, !types.contains(where: Self.isMeetingType) {
            return nil
        }
        guard let huddlID = dictionaries.compactMap({ dictionary in
            Self.stringValue(in: dictionary, keys: ["huddl_id", "huddlId", "meeting_id", "meetingId", "id"])
        }).first else {
            return nil
        }
        self.huddlID = huddlID
    }

    private static func candidateDictionaries(from userInfo: [AnyHashable: Any]) -> [[String: Any]] {
        var dictionaries: [[String: Any]] = []
        if let root = userInfo as? [String: Any] {
            dictionaries.append(root)
            if let aps = root["aps"] as? [String: Any] { dictionaries.append(aps) }
            if let data = root["data"] as? [String: Any] { dictionaries.append(data) }
            if let payload = root["payload"] as? [String: Any] { dictionaries.append(payload) }
            if let meeting = root["meeting"] as? [String: Any] { dictionaries.append(meeting) }
        }
        return dictionaries
    }

    private static func stringValue(in dictionary: [String: Any], keys: [String]) -> String? {
        for key in keys {
            if let value = dictionary[key] as? String {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return nil
    }

    private static func isMeetingType(_ raw: String) -> Bool {
        let normalized = raw.lowercased().replacingOccurrences(of: "_", with: "").replacingOccurrences(of: "-", with: "")
        return normalized == "meeting" || normalized == "meetings" || normalized == "huddl" || normalized == "huddlzmeeting"
    }
}

struct MeetingNotificationRequest: Equatable {
    let requestID = UUID()
    let huddlID: String
}

@MainActor
@Observable
final class MeetingNotificationStore {
    static let shared = MeetingNotificationStore()

    private(set) var request: MeetingNotificationRequest?

    func enqueue(huddlID: String) {
        let trimmed = huddlID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        request = MeetingNotificationRequest(huddlID: trimmed)
    }

    func consume(_ request: MeetingNotificationRequest) {
        if self.request?.requestID == request.requestID {
            self.request = nil
        }
    }
}
