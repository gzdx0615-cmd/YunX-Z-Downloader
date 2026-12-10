// 云析 YunX-Z · 更新检查（源自 Cloudn，已改为只跟踪云析 iOS 发布线）
import Foundation

/// 新版本信息（来自 GitHub Releases）
public struct AppRelease: Equatable, Sendable, Identifiable {
    public var id: String { tag }
    /// 纯数字版本号（2.0.0）
    public let version: String
    /// 完整标签（去掉 ios-v 前缀，保留 -beta.1 之类的后缀）：「忽略此版本」按它记
    public let tag: String
    public let name: String
    public let notes: String
    public let pageURL: String
    /// 未签名 IPA 的下载地址（没有附件为空）
    public let ipaURL: String
    public let publishedAt: String
    /// 预发布版（iOS 端全部走 prerelease，避免和 macOS 发布线混淆）
    public let isPrerelease: Bool
    /// IPA 附件大小（字节）；没有附件为 0
    public var ipaSize: Int64 = 0
}

/// 检查更新：读取云析仓库的 iOS 发布标签（ios-v*），与当前版本号比较。
/// 同一仓库还有 macOS 的 v* 发布线，这里按前缀严格过滤，绝不混进来。
public enum UpdateChecker {
    public static let repository = "gzdx0615-cmd/YunX-Z-Downloader"
    /// iOS 端发布标签前缀
    public static let tagPrefix = "ios-v"
    /// 侧载源固定路径（Release 是 prerelease，不能用 releases/latest）
    public static let sourcePath = "ios/altstore.json"

    /// 有更新返回新版本，已是最新返回 nil。
    /// includePrerelease 对 iOS 端无实际作用：iOS 发布全部是 prerelease，始终纳入比较。
    public static func check(current: String, includePrerelease: Bool = true, client: HTTPClient = .shared,
                             apiBase: String = "https://api.github.com") async throws -> AppRelease? {
        let headers = [("Accept", "application/vnd.github+json"), ("User-Agent", "YunX-Z-iOS")]
        // releases/latest 只返回正式版，会跳过 iOS 的 prerelease；始终取列表自己挑
        let r = try await client.send(.get("\(apiBase)/repos/\(repository)/releases?per_page=30", headers: headers))
        guard r.isSuccess, let json = r.json, json.isArray else {
            if r.status == 404 { return nil }
            throw CloudnError("检查更新失败（HTTP \(r.status)）")
        }
        let releases = json.array
            .filter { !$0["draft"].bool }
            .filter { $0["tag_name"].string.hasPrefix(tagPrefix) }
            .map(parse)
        guard let release = newest(releases) else { return nil }
        guard isNewer(release.version, than: current) else { return nil }
        return release
    }

    /// 版本号最大的一个（同数字时正式版优先于预发布版）
    static func newest(_ releases: [AppRelease]) -> AppRelease? {
        releases.filter { !$0.version.isEmpty }
            .max { isNewer($1.version, than: $0.version) }
    }

    static func parse(_ json: JSON) -> AppRelease {
        let tag = json["tag_name"].string
        let asset = json["assets"].array.first { $0["name"].string.lowercased().hasSuffix(".ipa") }
        let ipa = asset?["browser_download_url"].string ?? ""
        return AppRelease(version: normalize(tag), tag: stripPrefix(tag), name: json["name"].string.nilIfBlank ?? tag,
                          notes: json["body"].string, pageURL: json["html_url"].string, ipaURL: ipa,
                          publishedAt: json["published_at"].string, isPrerelease: json["prerelease"].bool,
                          ipaSize: asset?["size"].int64 ?? 0)
    }

    /// 去掉 ios-v / v 前缀
    static func stripPrefix(_ tag: String) -> String {
        var s = tag.trimmed
        if s.hasPrefix(tagPrefix) { s.removeFirst(tagPrefix.count) }
        else if s.first == "v" || s.first == "V" { s.removeFirst() }
        return s
    }

    /// 纯版本号：去掉前缀与 -beta 之类的后缀
    static func normalize(_ tag: String) -> String {
        let s = stripPrefix(tag)
        return String(s.prefix { $0.isNumber || $0 == "." })
    }

    /// 按数字段逐段比较（2.10.0 > 2.9.3，缺的段按 0）；数字相同时正式版高于预发布版，
    /// 两个预发布版按后缀里的数字比较（2.0.0-beta.2 > 2.0.0-beta.1）
    public static func isNewer(_ candidate: String, than current: String) -> Bool {
        let a = normalize(candidate).split(separator: ".").map { Int($0) ?? 0 }
        let b = normalize(current).split(separator: ".").map { Int($0) ?? 0 }
        guard !a.isEmpty else { return false }
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0
            let y = i < b.count ? b[i] : 0
            if x != y { return x > y }
        }
        let sa = suffix(candidate), sb = suffix(current)
        switch (sa.isEmpty, sb.isEmpty) {
        case (true, false): return true
        case (false, true), (true, true): return false
        case (false, false):
            let na = sa.split { !$0.isNumber }.compactMap { Int($0) }
            let nb = sb.split { !$0.isNumber }.compactMap { Int($0) }
            return nb.lexicographicallyPrecedes(na)
        }
    }

    /// 版本号后面的预发布后缀（-beta.1），没有为空串
    static func suffix(_ tag: String) -> String {
        let s = stripPrefix(tag)
        return String(s.drop { $0.isNumber || $0 == "." })
    }
}
