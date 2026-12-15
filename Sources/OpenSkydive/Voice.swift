// AVAudioEngine capture lifecycle adapted from UllrAI/SayKuku (Apache-2.0).
import AVFoundation
import Speech

/// Audio buffers pass directly from the engine's serial tap to Speech.
private final class AudioSink: @unchecked Sendable {
    private let lock = NSLock()
    private var request: SFSpeechAudioBufferRecognitionRequest?

    func switchTo(_ next: SFSpeechAudioBufferRecognitionRequest?) {
        lock.withLock {
            request?.endAudio()
            request = next
        }
    }

    func install(_ input: AVAudioInputNode, format: AVAudioFormat) {
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [self] buffer, _ in
            lock.withLock { request?.append(buffer) }
        }
    }
}

@MainActor
@Observable
final class Voice {
    private(set) var connecting = false
    private(set) var listening = false
    private(set) var partial = ""
    var active: Bool { listening || connecting }
    private var recognizer: SFSpeechRecognizer?
    private var engine: AVAudioEngine?
    private let sink = AudioSink()
    private var task: SFSpeechRecognitionTask?
    private var silence: Task<Void, Never>?
    private var generation = 0
    var onSpeech: (String, Bool) -> Void = { _, _ in }
    var onFailure: (String) -> Void = { _ in }

    func start(locale: String) {
        guard !active else { return }
        generation += 1
        connecting = true
        Task { [generation] in
            let mic = await AVAudioApplication.requestRecordPermission()
            guard generation == self.generation else { return }
            guard mic else { return fail(t("Allow Microphone access in Settings.", "请在系统设置中允许使用麦克风。")) }
            let status = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { @Sendable status in continuation.resume(returning: status) }
            }
            guard generation == self.generation else { return }
            guard status == .authorized else {
                return fail(t("Allow Speech Recognition in Settings.", "请在系统设置中允许语音识别。"))
            }
            guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: locale)),
                recognizer.isAvailable, recognizer.supportsOnDeviceRecognition
            else {
                return fail(
                    t(
                        "On-device speech unavailable. Check your dictation language or type.",
                        "本机语音识别不可用，请检查听写语言或改用文字。"))
            }
            begin(recognizer)
        }
    }

    private func begin(_ recognizer: SFSpeechRecognizer) {
        self.recognizer = recognizer
        let audio = AVAudioEngine()
        let input = audio.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.channelCount > 0, format.sampleRate > 0 else { return fail(t("No microphone found.", "未找到麦克风。")) }
        sink.install(input, format: format)
        engine = audio
        audio.prepare()
        do { try audio.start() } catch {
            return fail(t("Microphone unavailable. Check the input device.", "麦克风不可用，请检查输入设备。"))
        }
        connecting = false
        listening = true
        recognize(recognizer)
    }

    private func recognize(_ recognizer: SFSpeechRecognizer) {
        generation += 1
        silence?.cancel()
        task?.cancel()
        partial = ""
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        sink.switchTo(request)
        task = recognizer.recognitionTask(with: request) { @Sendable [weak self, generation] result, error in
            let value = result?.bestTranscription.formattedString ?? ""
            let final = result?.isFinal == true
            let failed = error != nil
            Task { @MainActor in
                guard let self, self.generation == generation else { return }
                if failed { return self.fail(t("Voice paused. Reconnect or type.", "语音已断开，可重新连接或打字。")) }
                if final { return self.finish(value) }
                guard !value.isEmpty, value != self.partial else { return }
                self.partial = value
                self.onSpeech(value, false)
                self.silence?.cancel()
                self.silence = Task {
                    try? await Task.sleep(for: .milliseconds(1250))
                    guard !Task.isCancelled, generation == self.generation else { return }
                    self.finish(value)
                }
            }
        }
    }

    private func finish(_ value: String) {
        guard let recognizer else { return }
        recognize(recognizer)
        if !value.isEmpty { onSpeech(value, true) }
    }

    private func fail(_ reason: String) {
        stop()
        onFailure(reason)
    }

    func stop() {
        generation += 1
        silence?.cancel()
        silence = nil
        sink.switchTo(nil)
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        engine = nil
        recognizer = nil
        task?.cancel()
        task = nil
        partial = ""
        connecting = false
        listening = false
    }
}
