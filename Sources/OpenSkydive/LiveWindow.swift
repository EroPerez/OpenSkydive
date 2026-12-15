import CoreImage
import ScreenCaptureKit

/// Only the latest complete frame crosses from ScreenCaptureKit to the coordinator.
final class LiveWindow: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private let queue = DispatchQueue(label: "run.openskydive.frames", qos: .userInitiated)
    private let renderer = CIContext(options: [.cacheIntermediates: false])
    private var latest: CVPixelBuffer?
    private var closed = false
    @MainActor private var stream: SCStream?

    @MainActor func start(_ target: WindowTarget) async throws {
        try target.check()
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        try Task.checkCancellation()
        guard
            let window = content.windows.first(where: {
                $0.windowID == target.id && $0.owningApplication?.processID == target.pid
            })
        else { throw Problem.changed }
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let config = SCStreamConfiguration()
        let scale = min(CGFloat(filter.pointPixelScale), 1600 / max(target.frame.width, target.frame.height))
        config.width = Int((target.frame.width * scale).rounded())
        config.height = Int((target.frame.height * scale).rounded())
        config.ignoreShadowsSingleWindow = true
        config.showsCursor = false
        config.queueDepth = 3
        config.minimumFrameInterval = CMTime(value: 1, timescale: 8)
        let stream = SCStream(filter: filter, configuration: config, delegate: self)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        try target.check()
        self.stream = stream
        try await stream.startCapture()
        if Task.isCancelled || self.stream == nil {
            try? await stream.stopCapture()
            throw CancellationError()
        }
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sample: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sample.isValid,
            let info = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: false)
                as? [[SCStreamFrameInfo: Any]],
            let raw = info.first?[.status] as? Int, let status = SCFrameStatus(rawValue: raw),
            status != .idle
        else { return }
        lock.withLock {
            guard !closed else { return }
            latest = status == .complete ? sample.imageBuffer : nil
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) { clear() }

    private func clear() {
        lock.withLock {
            closed = true
            latest = nil
        }
    }

    @MainActor func stop() {
        clear()
        stream?.stopCapture(completionHandler: nil)
        stream = nil
    }

    func image() async throws -> Data {
        for _ in 0..<30 {
            try Task.checkCancellation()
            let buffer = try lock.withLock {
                if closed { throw Problem.changed }
                return latest
            }
            if let buffer {
                let image = CIImage(cvPixelBuffer: buffer)
                if let data = renderer.jpegRepresentation(
                    of: image, colorSpace: CGColorSpaceCreateDeviceRGB(),
                    options: [
                        CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String):
                            0.82
                    ])
                {
                    return data
                }
            }
            try await Task.sleep(for: .milliseconds(60))
        }
        throw Problem(t("No frame received. Check Screen Recording and relaunch.", "无法获取画面，请检查录屏权限并重新启动。"))
    }
}
