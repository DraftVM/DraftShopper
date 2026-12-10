import Foundation
import os

/// Faults planted for an agent eval (DraftVM's device skill eval), off unless a launch argument turns them on, so the
/// app as shipped behaves the same. `simctl launch <udid> <bundle id> -evalCrash orderDetail -evalOrderFails YES`.
enum EvalFaults {
    static let log = Logger(subsystem: "com.draftvm.DraftShopper", category: "eval")

    /// `-evalCrash orderDetail`: opening any order's detail crashes the app, with the reason in the log first.
    static var crashesOrderDetail: Bool { UserDefaults.standard.string(forKey: "evalCrash") == "orderDetail" }

    /// `-evalOrderFails YES`: placing an order still shows its confirmation, while the log says the server refused it.
    static var orderSyncFails: Bool { UserDefaults.standard.bool(forKey: "evalOrderFails") }

    static func crashOpeningOrder(_ number: String) -> Never {
        log.fault("order detail \(number, privacy: .public): the delivery estimate is missing for this order's carrier")
        fatalError("OrderDetailView: delivery estimate missing for order \(number)")
    }

    static func reportOrderSyncFailure(_ number: String) {
        log.error("order sync failed: POST /v1/orders for \(number, privacy: .public) answered HTTP 500 Internal Server Error; the order was not sent to the store")
    }
}
