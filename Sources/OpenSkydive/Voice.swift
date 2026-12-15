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
    private(set) var held = false
    private(set) var finishing = false
    var active: Bool { listening || connecting || finishing }
    private var holdTimeout: Task<Void, Never>?
    private var completed = ""
    private var recognizer: SFSpeechRecognizer?
    private var engine: AVAudioEngine?
    private let sink = AudioSink()
    private var task: SFSpeechRecognitionTask?
    private var silence: Task<Void, Never>?
    private var generation = 0
    var onSpeech: (String, Bool) -> Void = { _, _ in }
    var onFailure: (String) -> Void = { _ in }

    func start(locale: String, hold: Bool = false) {
        guard !active else { return }
        generation += 1
        held = hold
        connecting = true
        Task { [generation] in
            guard generation == self.generation else { return }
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
        if held {
            holdTimeout = Task {
                try? await Task.sleep(for: .seconds(60))
                guard !Task.isCancelled else { return }
                fail(t("Recording limit reached. Try a shorter request.", "录音超时，请用更短的指令重试。"))
            }
        }
    }

    func release() {
        guard held, !finishing else { return }
        guard listening else { return fail(t("Hold again when ready.", "准备好后请再次按住说话。")) }
        finishing = true
        stopInput()
        holdTimeout?.cancel()
        holdTimeout = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            fail(t("Couldn’t finish transcription. Try again.", "未能完成转写，请重试。"))
        }
    }

    private func recognize(_ recognizer: SFSpeechRecognizer) {
        generation += 1
        silence?.cancel()
        task?.cancel()
        partial = completed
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
                if final { return self.finish(value) }
                if failed { return self.fail(t("Voice paused. Reconnect or type.", "语音已断开，可重新连接或打字。")) }
                let transcript = self.completed + value
                guard !value.isEmpty, transcript != self.partial else { return }
                self.partial = transcript
                self.onSpeech(transcript, false)
                guard !self.held else { return }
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
        if held {
            let text = (completed + value).trimmingCharacters(in: .whitespacesAndNewlines)
            if finishing {
                guard !text.isEmpty else { return fail(t("No speech detected.", "没有听清，请重试。")) }
                stop()
                onSpeech(text, true)
            } else {
                // A recognizer can close a segment before the user releases the shortcut.
                completed = text.isEmpty ? "" : text + " "
                recognize(recognizer)
            }
            return
        }
        recognize(recognizer)
        if !value.isEmpty { onSpeech(value, true) }
    }

    private func fail(_ reason: String) {
        stop()
        onFailure(reason)
    }

    private func stopInput() {
        sink.switchTo(nil)
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        engine = nil
        listening = false
    }

    func stop() {
        generation += 1
        silence?.cancel()
        silence = nil
        holdTimeout?.cancel()
        holdTimeout = nil
        held = false
        finishing = false
        completed = ""
        stopInput()
        recognizer = nil
        task?.cancel()
        task = nil
        partial = ""
        connecting = false
    }
}
