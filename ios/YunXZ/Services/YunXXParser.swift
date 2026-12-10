// 云析 YunX-Z · 原项目 X/Twitter 解析
// 只走 X 自己的公开 syndication 接口，不把登录 Cookie 转发给 syndication 或媒体 CDN。
// 这是云析原有的解析方式；失败时上层会依次回落到 CloudnKit 的 GraphQL 解析与网页嗅探。
import CloudnKit
import Foundation

enum YunXXParser {
    private static let endpoint = "https://cdn.syndication.twimg.com/tweet-result"
    private static let headers: [(String, String)] = [
        ("User-Agent", VideoHTTP.uaChrome),
        ("Referer", "https://x.com/")
    ]

    /// 返回 nil 表示不是本解析器负责的链接，让调用方继续走其它解析器
    static func parse(_ link: DetectedVideoLink) async throws -> VideoParseResult? {
        guard link.platform == .twitter, link.id.allSatisfy(\.isNumber), !link.id.isEmpty else { return nil }

        let url = "\(endpoint)?id=\(link.id)&lang=en&token=0"
        let response = try await HTTPClient.shared.send(.get(url, headers: headers))
        if response.status == 401 {
            throw VideoParseError(.blocked, "这条 X 帖子需要登录，公开接口无法读取")
        }
        guard response.isSuccess else {
            throw VideoParseError(.network, "X 公开接口返回 HTTP \(response.status)")
        }
        guard let json = response.json else {
            throw VideoParseError(.unknown, "X 返回的数据格式已变化，请稍后重试")
        }

        var medias: [VideoMedia] = []
        let details: [JSON] = mediaDetails(json)
        for (index, detail): (Int, JSON) in details.enumerated() {
            let type = detail["type"].string
            if type == "photo" {
                let raw = imageURL(detail["media_url_https"].string)
                guard !raw.isEmpty else { continue }
                let ext = URL(string: raw)?.pathExtension.lowercased()
                let name = "x_\(link.id)_\(index + 1).\(["jpg", "jpeg", "png", "webp"].contains(ext ?? "") ? ext! : "jpg")"
                medias.append(VideoMedia(url: raw, kind: .image, fileName: name,
                                         headers: headersToDict, quality: "原图"))
            } else if type == "video" || type == "animated_gif" {
                let options = variants(detail)
                let mp4 = options.filter { !$0.hls }
                let chosen = mp4.max { lhs, rhs in
                    lhs.bitrate != rhs.bitrate ? lhs.bitrate < rhs.bitrate : lhs.height < rhs.height
                } ?? options.first { $0.hls }
                guard let chosen else { continue }
                let quality = chosen.hls ? "HLS" : (chosen.height > 0 ? "\(chosen.height)P" : "MP4")
                medias.append(VideoMedia(url: chosen.url, kind: .video,
                                         fileName: "x_\(link.id)_\(index + 1).mp4",
                                         isHLS: chosen.hls, headers: headersToDict, quality: quality))
            }
        }
        // 同一条流只留一次
        var seen = Set<String>()
        medias = medias.filter { seen.insert($0.url).inserted }
        guard !medias.isEmpty else {
            throw VideoParseError(.unsupported, "此 X 帖子没有可公开下载的图片或视频；私密 / 登录受限内容、直播及外部视频暂不支持")
        }

        let user = json["user"]
        let text = json["text"].string.isEmpty ? "X 帖子 \(link.id)" : json["text"].string
        let title = String(text.split(separator: "\n").first ?? Substring(text)).prefix(120)
        let timestamp = ISO8601DateFormatter().date(from: json["created_at"].string)?.timeIntervalSince1970 ?? 0
        return VideoParseResult(platform: .twitter, title: String(title),
                                author: user["name"].string,
                                avatar: cdnURL(user["profile_image_url_https"].string),
                                cover: medias.first { $0.kind == .image }?.url ?? "",
                                text: text, timestamp: Int64(timestamp),
                                url: "https://x.com/i/status/\(link.id)", medias: medias)
    }

    private static var headersToDict: [String: String] {
        Dictionary(uniqueKeysWithValues: headers)
    }

    private static func mediaDetails(_ json: JSON) -> [JSON] {
        var result = json["mediaDetails"].array
        if result.isEmpty { result = json["extended_entities"]["media"].array }
        if result.isEmpty {
            let card = json["card"]["binding_values"]["unified_card"]["string_value"].string
            if let unified = JSON(text: card) {
                let entities = unified["media_entities"]
                result = entities.keys.compactMap { entities[$0].isNull ? nil : entities[$0] }
            }
        }
        if result.isEmpty {
            result += json["photos"].array.compactMap { photo in
                JSON.object(["type": "photo", "media_url_https": photo["url"].string])
            }
            let video = json["video"]
            if !video.isNull {
                result.append(JSON.object([
                    "type": "video",
                    "media_url_https": video["poster"].string,
                    "video_info": JSON.object(["variants": video["variants"].raw ?? []])
                ]))
            }
        }
        return result
    }

    private struct Variant {
        let url: String
        let bitrate: Int64
        let height: Int
        let hls: Bool
    }

    private static func variants(_ detail: JSON) -> [Variant] {
        detail["video_info"]["variants"].array.compactMap { item in
            let raw = item["url"].string.isEmpty ? item["src"].string : item["url"].string
            guard let url = URL(string: cdnURL(raw)), url.scheme?.lowercased() == "https" else { return nil }
            let type = item["content_type"].string.isEmpty ? item["type"].string : item["content_type"].string
            let isHLS = type.lowercased() == "application/x-mpegurl" || url.path.lowercased().hasSuffix(".m3u8")
            let isMP4 = type.lowercased() == "video/mp4" || url.path.lowercased().hasSuffix(".mp4")
            guard isHLS || isMP4 else { return nil }
            let height = dimensionHeight(in: url.path)
            return Variant(url: url.absoluteString, bitrate: item["bitrate"].int64, height: height, hls: isHLS)
        }
    }

    private static func dimensionHeight(in path: String) -> Int {
        guard let regex = try? NSRegularExpression(pattern: #"/(\d+)x(\d+)/"#),
              let match = regex.firstMatch(in: path, range: NSRange(path.startIndex..., in: path)),
              match.numberOfRanges >= 3 else { return 0 }
        let values = (1..<3).compactMap { range -> Int? in
            guard let r = Range(match.range(at: range), in: path) else { return nil }
            return Int(path[r])
        }
        return values.min() ?? 0
    }

    private static func cdnURL(_ value: String) -> String {
        let secure = value.hasPrefix("http://") ? "https://" + value.dropFirst(7) : value
        guard let url = URL(string: secure), let host = url.host?.lowercased() else { return "" }
        guard host == "twimg.com" || host.hasSuffix(".twimg.com") else { return "" }
        return url.absoluteString
    }

    private static func imageURL(_ value: String) -> String {
        guard var components = URLComponents(string: cdnURL(value)) else { return "" }
        var items = components.queryItems ?? []
        items.removeAll { $0.name == "format" || $0.name == "name" }
        let ext = (components.url?.pathExtension.lowercased() ?? "jpg")
        let format = ["jpg", "jpeg", "png", "webp"].contains(ext) ? ext : "jpg"
        items.append(URLQueryItem(name: "format", value: format))
        items.append(URLQueryItem(name: "name", value: "orig"))
        components.queryItems = items
        return components.string ?? ""
    }
}
