import Foundation
import Testing
@testable import Huddlz

struct MeetingNotificationBehaviorTests {
    @Test("A meeting push payload routes with a huddl ID")
    func routesMeetingPayload() {
        let payload = MeetingNotificationPayload(userInfo: [
            "type": "meeting",
            "data": ["huddl_id": "coffee"]
        ])

        #expect(payload?.huddlID == "coffee")
    }

    @Test("A non-meeting push payload is ignored")
    func ignoresNonMeetingPayload() {
        let payload = MeetingNotificationPayload(userInfo: [
            "type": "group",
            "data": ["huddl_id": "coffee"]
        ])

        #expect(payload == nil)
    }

    @Test("A meeting category in aps routes to the meeting screen")
    func routesMeetingCategoryPayload() {
        let payload = MeetingNotificationPayload(userInfo: [
            "aps": ["category": "meeting"],
            "huddlId": "hike"
        ])

        #expect(payload?.huddlID == "hike")
    }
}
