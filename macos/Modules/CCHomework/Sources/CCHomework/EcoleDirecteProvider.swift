import Foundation
import CCCore

/// Stub `HomeworkProviding` for Ecole Directe. The real network/auth
/// implementation is intentionally deferred — the protocol contract is in
/// place so the rest of the app can remain provider-agnostic.
///
/// To implement: hit `https://api.ecoledirecte.com/v3/login.awp` with the
/// student credentials, then `Eleves/{id}/cahierdetexte/{date}.awp` for
/// the daily homework. The response payload should be mapped to
/// `[HomeworkItem]`.
public final class EcoleDirecteProvider: HomeworkProviding, @unchecked Sendable {
    public struct Credentials: Sendable {
        public let username: String 
        public let password: String
        public init(username: String, password: String) {
            self.username = username
            self.password = password
        }
    }

    private let credentials: Credentials

    public init(credentials: Credentials) {
        self.credentials = credentials
    }

    public func pendingHomework(from: Date) async throws -> [HomeworkItem] {
        throw ProviderError.notConfigured(
            "EcoleDirecteProvider not yet implemented — use MockHomeworkProvider for now."
        )
    }
}
