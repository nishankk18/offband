import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Fits a chat into the small window of the on-device model, which shares one budget between what it
/// reads and what it writes. Pure, unit-tested.
enum OnDevicePrompt {
    /// Tokens held back for the reply.
    static let replyTokens = 900

    /// Characters of input to offer a model with `contextTokens` of window.
    // shortcut: 3 characters per token is an estimate, replace with measured counts if a platform lacks tokenCount.
    static func characterBudget(contextTokens: Int) -> Int {
        max(1500, (contextTokens - replyTokens) * 3)
    }

    /// `s` cut to `limit` characters by dropping its middle. The head and the tail both survive because
    /// the first turn carries the data summary at its head and the question at its tail.
    static func clip(_ s: String, to limit: Int) -> String {
        guard s.count > limit else { return s }
        let marker = "\n[…]\n"
        let room = limit - marker.count
        guard room > 0 else { return String(s.prefix(max(0, limit))) }
        let tail = room / 3
        return s.prefix(room - tail) + marker + s.suffix(tail)
    }

    /// The system prompt, the earlier turns and the newest message, cut to about `budget` characters.
    /// The newest message and the first turn are kept (the first carries the data summary); the turns
    /// between them are dropped oldest first.
    static func fit(system: String,
                    messages: [(role: ChatMessage.Role, content: String)],
                    budget: Int) -> (instructions: String, prompt: String) {
        guard let last = messages.last else { return (clip(system, to: budget), "") }
        let sys = clip(system, to: budget / 3)
        var left = budget - sys.count
        let earlier = Array(messages.dropLast())
        guard !earlier.isEmpty else { return (sys, clip(last.content, to: left)) }

        let header = "\n\nConversation so far:\n"
        left -= header.count
        let prompt = clip(last.content, to: max(0, left / 2))
        left -= prompt.count

        func line(_ m: (role: ChatMessage.Role, content: String), limit: Int) -> String {
            let who = m.role == .user ? "User: " : "Coach: "
            return who + clip(m.content, to: max(0, limit - who.count - 1)) + "\n"
        }
        var kept: [(index: Int, text: String)] = []
        let first = line(earlier[0], limit: max(0, left * 2 / 3))
        kept.append((0, first))
        left -= first.count
        for i in stride(from: earlier.count - 1, to: 0, by: -1) {
            let text = line(earlier[i], limit: .max)
            guard text.count <= left else { break }
            kept.append((i, text))
            left -= text.count
        }
        let history = kept.sorted { $0.index < $1.index }.map(\.text).joined()
        return (sys + header + history, prompt)
    }
}

/// Whether Apple's on-device model can be used on this device right now.
enum OnDeviceModel {
    /// Why it cannot be used, in words for the wearer, or nil when it can.
    static var unavailableReason: String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available:
                return nil
            case .unavailable(.deviceNotEligible):
                return "This device does not support Apple Intelligence, so it has no on-device model."
            case .unavailable(.appleIntelligenceNotEnabled):
                return "Turn on Apple Intelligence in Settings to use the on-device model."
            case .unavailable(.modelNotReady):
                return "The on-device model is still downloading. Try again in a little while."
            case .unavailable:
                return "The on-device model is not available right now."
            }
        }
        #endif
        return "The on-device model needs iOS 26 or macOS 26, or later."
    }
}

/// Coach provider backed by the model built into the device (Apple's Foundation Models framework).
/// Makes no network request and uses no key; `key`, `model` and `session` are ignored.
struct OnDeviceClient: AIProviderClient {

    func send(
        key: String,
        model: String,
        systemPrompt: String,
        messages: [(role: ChatMessage.Role, content: String)],
        session: URLSession
    ) async throws -> String {
        var reply = ""
        try await stream(key: key, model: model, systemPrompt: systemPrompt, messages: messages,
                         session: session, onDelta: { reply += $0 })
        let text = reply.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw AICoachError.emptyReply("The on-device model returned an empty reply.") }
        return text
    }

    func stream(
        key: String,
        model: String,
        systemPrompt: String,
        messages: [(role: ChatMessage.Role, content: String)],
        session: URLSession,
        onDelta: (String) -> Void
    ) async throws {
        if let reason = OnDeviceModel.unavailableReason { throw AICoachError.emptyReply(reason) }
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            try await generate(systemPrompt: systemPrompt, messages: messages, onDelta: onDelta)
        }
        #endif
    }

    func fetchModels(key: String, session: URLSession) async throws -> [String] {
        [AIProvider.onDeviceModelLabel]
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, macOS 26.0, *)
    private func generate(
        systemPrompt: String,
        messages: [(role: ChatMessage.Role, content: String)],
        onDelta: (String) -> Void
    ) async throws {
        let model = SystemLanguageModel.default
        var budget = OnDevicePrompt.characterBudget(contextTokens: model.contextSize)
        var fitted = OnDevicePrompt.fit(system: systemPrompt, messages: messages, budget: budget)
        if #available(iOS 26.4, macOS 26.4, *) {
            // Measure instead of trusting the estimate: shrink until the input leaves room for the reply.
            let room = model.contextSize - OnDevicePrompt.replyTokens
            for _ in 0..<3 {
                guard let used = try? await model.tokenCount(for: fitted.instructions + "\n" + fitted.prompt),
                      used > room else { break }
                budget = budget * room / used * 9 / 10
                fitted = OnDevicePrompt.fit(system: systemPrompt, messages: messages, budget: budget)
            }
        }

        let session = LanguageModelSession(model: model, instructions: fitted.instructions)
        let options = GenerationOptions(maximumResponseTokens: OnDevicePrompt.replyTokens)
        var sent = 0
        do {
            // Each snapshot is the whole reply so far, so only its new tail is passed on.
            for try await snapshot in session.streamResponse(to: fitted.prompt, options: options) {
                let text = snapshot.content
                guard text.count > sent else { continue }
                onDelta(String(text.dropFirst(sent)))
                sent = text.count
            }
        } catch {
            throw AICoachError.emptyReply("The on-device model could not answer: \(error.localizedDescription)")
        }
    }
    #endif
}
