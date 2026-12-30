import Foundation

public enum ArchiveOps {
    /// Zips files and folders using the system's built-in coordinator (works on iOS too).
    public static func zip(_ urls: [URL], options: Options) throws -> URL {
        guard let first = urls.first else { throw MorphError("Nothing to zip") }
        let fm = FileManager.default
        let isSingleFolder = urls.count == 1 && FileKind(url: first) == .folder
        let base = urls.count == 1 ? first.deletingPathExtension().lastPathComponent : "Archive"
        // Always zip a staged copy without symbolic links: the system zipper fails on any link, and following one
        // would pull files from outside the folder into the archive. On APFS the copies are clones, so this is cheap.
        let tmp = try Output.temporaryDirectory()
        defer { try? fm.removeItem(at: tmp) }
        let staging = tmp.appendingPathComponent(base)
        if isSingleFolder {
            try copySkippingLinks(first, to: staging)
        } else {
            try fm.createDirectory(at: staging, withIntermediateDirectories: true)
            for url in urls where !isLink(url) {
                try copySkippingLinks(url, to: Output.unique(in: staging, base: url.deletingPathExtension().lastPathComponent, ext: url.pathExtension))
            }
        }

        let out = Output.unique(in: options.outputDirectory ?? first.deletingLastPathComponent(), base: base, ext: "zip")
        var coordinatorError: NSError?
        var copyError: Error?
        NSFileCoordinator().coordinate(readingItemAt: staging, options: .forUploading, error: &coordinatorError) { zipped in
            do { try fm.copyItem(at: zipped, to: out) } catch { copyError = error }
        }
        if let error = coordinatorError ?? copyError { throw error }
        return out
    }

    static func isLink(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true
    }

    /// Copies a file or folder tree, leaving out symbolic links at any depth.
    static func copySkippingLinks(_ source: URL, to dest: URL) throws {
        let fm = FileManager.default
        guard (try source.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else { return try fm.copyItem(at: source, to: dest) }
        try fm.createDirectory(at: dest, withIntermediateDirectories: true)
        for child in try fm.contentsOfDirectory(at: source, includingPropertiesForKeys: [.isSymbolicLinkKey, .isDirectoryKey]) where !isLink(child) {
            try copySkippingLinks(child, to: dest.appendingPathComponent(child.lastPathComponent))
        }
    }

    #if os(macOS)
    public static func tarGz(_ urls: [URL], options: Options) async throws -> URL {
        guard let first = urls.first else { throw MorphError("Nothing to archive") }
        let parent = first.deletingLastPathComponent()
        let base = urls.count == 1 ? first.deletingPathExtension().lastPathComponent : "Archive"
        let out = Output.unique(in: options.outputDirectory ?? parent, base: base, ext: "tar.gz")
        try await ExternalTool.run(URL(fileURLWithPath: "/usr/bin/tar"),
                                   // "--" so a folder named like an option ("--version") is archived, not obeyed.
                                   ["-czf", out.path, "-C", parent.path, "--"] + urls.map(\.lastPathComponent))
        return out
    }

    /// bsdtar handles zip, tar, gz, bz2, xz, 7z and rar.
    public static func extract(_ url: URL, options: Options) async throws -> URL {
        var base = url.deletingPathExtension()
        if base.pathExtension == "tar" { base = base.deletingPathExtension() }
        let folder = Output.unique(in: options.outputDirectory ?? url.deletingLastPathComponent(), base: base.lastPathComponent, ext: "")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        do {
            try await ExternalTool.run(URL(fileURLWithPath: "/usr/bin/tar"), ["-xf", url.path, "-C", folder.path])
        } catch {
            try? FileManager.default.removeItem(at: folder)
            throw error
        }
        return folder
    }
    #endif

    /// For iPhone, which has no tar binary: zip, tar, tar.gz and gz are read here. Entries that would land outside the
    /// folder ("../" or absolute paths) are skipped.
    public static func extractInApp(_ url: URL, options: Options) throws -> URL {
        let name = url.lastPathComponent.lowercased()
        var base = url.deletingPathExtension()
        if base.pathExtension.lowercased() == "tar" { base = base.deletingPathExtension() }
        let folder = Output.unique(in: options.outputDirectory ?? url.deletingLastPathComponent(), base: base.lastPathComponent, ext: "")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        do {
            let data = try Data(contentsOf: url, options: .mappedIfSafe)
            switch true {
            case name.hasSuffix(".zip"): try unzip(data, into: folder)
            case name.hasSuffix(".tar"): try untar(data, into: folder)
            case name.hasSuffix(".tar.gz"), name.hasSuffix(".tgz"): try untar(gunzip(data), into: folder)
            case name.hasSuffix(".gz"): try gunzip(data).write(to: folder.appendingPathComponent(url.deletingPathExtension().lastPathComponent))
            default: throw MorphError("iPhone can't open .\(url.pathExtension) archives")
            }
        } catch {
            try? FileManager.default.removeItem(at: folder)
            throw error is MorphError ? error : MorphError("Couldn't extract \(url.lastPathComponent): \(error.localizedDescription)")
        }
        return folder
    }

    /// Where an entry goes, or nil when its path would escape [folder].
    static func target(_ entry: String, in folder: URL) -> URL? {
        guard !entry.hasPrefix("/") else { return nil }
        let url = folder.appendingPathComponent(entry).standardizedFileURL
        return url.path.hasPrefix(folder.standardizedFileURL.path + "/") ? url : nil
    }

    static func write(_ bytes: Data, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try bytes.write(to: url)
    }

    /// Raw DEFLATE, which is what Apple calls zlib.
    static func inflate(_ data: Data) throws -> Data { try (data as NSData).decompressed(using: .zlib) as Data }

    // shortcut: no zip64 or encrypted zips, add them if people send archives over 4 GB or with passwords.
    static func unzip(_ data: Data, into folder: URL) throws {
        let d = [UInt8](data)
        func u16(_ i: Int) -> Int { Int(d[i]) | Int(d[i + 1]) << 8 }
        func u32(_ i: Int) -> Int { u16(i) | u16(i + 2) << 16 }
        // End of central directory: the last "PK\5\6" within the final 64 KB (the comment can be up to that long).
        guard d.count >= 22, let end = stride(from: d.count - 22, through: max(0, d.count - 65_557), by: -1).first(where: { u32($0) == 0x0605_4b50 })
        else { throw MorphError("This isn't a zip file") }
        var p = u32(end + 16)
        for _ in 0..<u16(end + 10) {
            guard p + 46 <= d.count, u32(p) == 0x0201_4b50 else { throw MorphError("This zip is damaged") }
            let flags = u16(p + 8), method = u16(p + 10), size = u32(p + 20), nameLength = u16(p + 28)
            let local = u32(p + 42)
            let entry = String(decoding: d[(p + 46)..<(p + 46 + nameLength)], as: UTF8.self)
            p += 46 + nameLength + u16(p + 30) + u16(p + 32)
            if flags & 1 != 0 { throw MorphError("This zip has a password") }
            if size == 0xFFFF_FFFF || local == 0xFFFF_FFFF { throw MorphError("This zip is too big for iPhone") }
            guard let out = target(entry, in: folder) else { continue }
            if entry.hasSuffix("/") { try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true); continue }
            let start = local + 30 + u16(local + 26) + u16(local + 28)
            guard start + size <= d.count else { throw MorphError("This zip is damaged") }
            let raw = data.subdata(in: (data.startIndex + start)..<(data.startIndex + start + size))
            switch method {
            case 0: try write(raw, to: out)
            case 8: try write(size == 0 ? Data() : inflate(raw), to: out)
            default: throw MorphError("This zip uses a compression iPhone can't read")
            }
        }
    }

    static func gunzip(_ data: Data) throws -> Data {
        let d = [UInt8](data)
        guard d.count > 18, d[0] == 0x1f, d[1] == 0x8b, d[2] == 8 else { throw MorphError("This isn't a gzip file") }
        let flags = d[3]
        var p = 10
        if flags & 4 != 0 { p += 2 + (Int(d[p]) | Int(d[p + 1]) << 8) }      // extra field
        if flags & 8 != 0 { while p < d.count, d[p] != 0 { p += 1 }; p += 1 } // file name
        if flags & 16 != 0 { while p < d.count, d[p] != 0 { p += 1 }; p += 1 } // comment
        if flags & 2 != 0 { p += 2 }                                          // header CRC
        guard p < d.count - 8 else { throw MorphError("This gzip file is damaged") }
        return try inflate(data.subdata(in: (data.startIndex + p)..<(data.endIndex - 8)))
    }

    /// POSIX and GNU tar: 512-byte headers, ustar prefixes and GNU long names.
    static func untar(_ data: Data, into folder: URL) throws {
        let d = [UInt8](data)
        func field(_ at: Int, _ length: Int) -> String {
            String(decoding: d[at..<(at + length)].prefix { $0 != 0 }, as: UTF8.self).trimmingCharacters(in: .whitespaces)
        }
        var p = 0
        var longName: String?
        while p + 512 <= d.count, d[p..<(p + 512)].contains(where: { $0 != 0 }) {
            let size = Int(field(p + 124, 12), radix: 8) ?? 0
            let type = d[p + 156]
            let prefix = field(p + 257, 5) == "ustar" ? field(p + 345, 155) : ""
            let entry = longName ?? [prefix, field(p, 100)].filter { !$0.isEmpty }.joined(separator: "/")
            longName = nil
            let body = p + 512
            guard body + size <= d.count else { throw MorphError("This tar file is damaged") }
            switch type {
            case UInt8(ascii: "L"): longName = String(decoding: d[body..<(body + size)].prefix { $0 != 0 }, as: UTF8.self)
            case UInt8(ascii: "5"): if let out = target(entry, in: folder) { try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true) }
            case UInt8(ascii: "0"), 0, UInt8(ascii: "7"):
                if let out = target(entry, in: folder) { try write(data.subdata(in: (data.startIndex + body)..<(data.startIndex + body + size)), to: out) }
            default: break // links and devices are skipped
            }
            p = body + (size + 511) / 512 * 512
        }
    }
}
