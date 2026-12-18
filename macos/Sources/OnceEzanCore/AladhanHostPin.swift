import Foundation

/// Refuses any redirect that leaves the prayer-time server or drops encryption.
final class AladhanHostPin: NSObject, URLSessionTaskDelegate {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest
    ) async -> URLRequest? {
        AladhanClient.isTrusted(request.url) ? request : nil
    }
}
