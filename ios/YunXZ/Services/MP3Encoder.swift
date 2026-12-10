// 云析 YunX-Z · 真正 MP3 编码
// iOS 自带 AVAssetExportSession 只支持 AAC/M4A，不能写 MP3。这里先把音轨解码为 PCM，
// 再用 LAME（LGPL）编码成标准 MP3。输出的是真 MP3 文件，不是改后缀的 AAC。
import AVFoundation
import Foundation
import LAME

enum MP3EncodeError: LocalizedError {
    case noAudioTrack
    case cannotCreatePCM
    case lameInitFailed

    var errorDescription: String? {
        switch self {
        case .noAudioTrack: return "源文件没有可编码的音频轨"
        case .cannotCreatePCM: return "无法建立 PCM 缓冲区"
        case .lameInitFailed: return "MP3 编码器初始化失败"
        }
    }
}

enum MP3Encoder {
    /// 把视频或音频文件转成 MP3；输出路径与输入同目录，扩展名改为 .mp3
    static func encode(source: URL, bitrate: Int) async throws -> URL {
        let asset = AVURLAsset(url: source)
        let tracks = try await asset.loadTracks(withMediaType: .audio)
        guard let track = tracks.first else { throw MP3EncodeError.noAudioTrack }

        let output = source.deletingPathExtension().appendingPathExtension("mp3")
        let temp = output.deletingLastPathComponent()
            .appendingPathComponent(".\(UUID().uuidString).mp3", isDirectory: false)
        try? FileManager.default.removeItem(at: temp)

        // 先导出为 M4A：AVFoundation 负责解码各种容器与编码，避免自己处理视频时间戳
        let m4a = source.deletingLastPathComponent().appendingPathComponent(".\(UUID().uuidString).m4a", isDirectory: false)
        defer { try? FileManager.default.removeItem(at: m4a); try? FileManager.default.removeItem(at: temp) }
        guard let export = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            throw MP3EncodeError.cannotCreatePCM
        }
        export.outputURL = m4a
        export.outputFileType = .m4a
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            export.exportAsynchronously { cont.resume() }
        }
        guard export.status == .completed else {
            throw export.error ?? MP3EncodeError.cannotCreatePCM
        }

        let file = try AVAudioFile(forReading: m4a, commonFormat: .pcmFormatInt16, interleaved: true)
        let format = file.processingFormat
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1152) else {
            throw MP3EncodeError.cannotCreatePCM
        }
        guard let gfp = lame_init() else { throw MP3EncodeError.lameInitFailed }
        lame_set_in_samplerate(gfp, Int32(format.sampleRate))
        lame_set_num_channels(gfp, Int32(format.channelCount))
        lame_set_brate(gfp, Int32(bitrate))
        lame_set_quality(gfp, 2)
        _ = lame_init_params(gfp)

        let mp3Buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 8192)
        defer { mp3Buffer.deinitialize(count: 8192); mp3Buffer.deallocate(); lame_close(gfp) }
        var data = Data()
        while true {
            do {
                try file.read(into: buffer)
            } catch {
                break   // 读到结尾
            }
            let frames = Int(buffer.frameLength)
            if frames == 0 { break }
            guard let pcm = buffer.int16ChannelData?[0] else { continue }
            let written = lame_encode_buffer_interleaved(gfp, pcm, Int32(frames), mp3Buffer, 8192)
            if written > 0 { data.append(mp3Buffer, count: Int(written)) }
        }
        let flushed = lame_encode_flush(gfp, mp3Buffer, 8192)
        if flushed > 0 { data.append(mp3Buffer, count: Int(flushed)) }
        guard !data.isEmpty else { throw MP3EncodeError.cannotCreatePCM }
        try data.write(to: temp, options: .atomic)
        if source != output { try? FileManager.default.removeItem(at: output) }
        try FileManager.default.replaceItemAt(output, withItemAt: temp)
        if source != output { try? FileManager.default.removeItem(at: source) }
        return output
    }
}
