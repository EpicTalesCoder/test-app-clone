// Evidence: analysis/metadata/api-endpoints.txt (hsk-v2.migii.net, mytest.eupgroup.net, toeic.migii.net, topik-api.migii.net, hanzii, mazii, dunno, jaemy)
// Port of AlamofireHelper / DetailWordSearchVC / DialogTraTuVC

import Foundation

actor MigiiAPIClient {
    static let shared = MigiiAPIClient()

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 8
        cfg.timeoutIntervalForResource = 12
        return URLSession(configuration: cfg)
    }()

    struct RemoteStatus: Sendable {
        let endpoint: String
        let reachable: Bool
    }

    func lookupDictionaryRemote(course: ExamCourse, query: String) async -> [DictionaryEntry] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        switch course {
        case .hsk:
            return await queryHanzii(word: trimmed)
        case .jlpt:
            return await queryMazii(word: trimmed)
        case .toeic:
            return await queryDunno(word: trimmed)
        case .topik:
            return await queryJaemy(word: trimmed)
        }
    }

    // Evidence: https://api.hanzii.net/api/search/
    private func queryHanzii(word: String) async -> [DictionaryEntry] {
        guard let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.hanzii.net/api/search/vi/\(encoded)?type=word&page=1&limit=10") else {
            return []
        }
        guard let json = await fetchJSONDict(url: url),
              let results = json["result"] as? [[String: Any]] else { return [] }
        return results.prefix(10).compactMap { item in
            let w = (item["word"] as? String) ?? word
            let py = (item["pinyin"] as? String) ?? ""
            var mean = ""
            if let contents = item["content"] as? [[String: Any]],
               let means = contents.first?["means"] as? [[String: Any]] {
                mean = (means.first?["mean"] as? String) ?? ""
            }
            guard !mean.isEmpty else { return nil }
            return DictionaryEntry(
                id: "hanzii-\(w)-\(py)",
                course: .hsk,
                headword: w,
                reading: py,
                partOfSpeech: "HSK",
                meaning: mean,
                example: nil,
                sourceLabel: "api.hanzii.net"
            )
        }
    }

    // Evidence: https://mazii.net/api/search/word/v3
    private func queryMazii(word: String) async -> [DictionaryEntry] {
        guard let url = URL(string: "https://mazii.net/api/search/word/v3") else { return [] }
        let payload: [String: Any] = ["dict": "javi", "type": "word", "query": word, "page": 1, "limit": 10]
        guard let json = await postJSONDict(url: url, body: payload),
              let data = json["data"] as? [[String: Any]] else { return [] }
        return data.prefix(10).compactMap { item in
            let w = (item["word"] as? String) ?? word
            let phonetic = (item["phonetic"] as? String) ?? ""
            var mean = ""
            if let means = item["means"] as? [[String: Any]] {
                mean = (means.first?["mean"] as? String) ?? ""
            }
            guard !mean.isEmpty else { return nil }
            return DictionaryEntry(
                id: "mazii-\(w)-\(phonetic)",
                course: .jlpt,
                headword: w,
                reading: phonetic,
                partOfSpeech: "JLPT",
                meaning: mean,
                example: nil,
                sourceLabel: "mazii.net"
            )
        }
    }

    // Evidence: https://api.dunno.ai/api/search/
    private func queryDunno(word: String) async -> [DictionaryEntry] {
        guard let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.dunno.ai/api/search/envi/\(encoded)?type=word&page=1&limit=10") else {
            return []
        }
        guard let json = await fetchJSONDict(url: url),
              let results = json["result"] as? [[String: Any]] else { return [] }
        return results.prefix(10).compactMap { item in
            let w = (item["word"] as? String) ?? word
            let pronounce = (item["pronounce"] as? String) ?? ""
            var mean = ""
            if let content = item["content"] as? [[String: Any]],
               let means = content.first?["means"] as? [[String: Any]] {
                mean = (means.first?["mean"] as? String) ?? ""
            }
            guard !mean.isEmpty else { return nil }
            return DictionaryEntry(
                id: "dunno-\(w)-\(pronounce)",
                course: .toeic,
                headword: w,
                reading: pronounce,
                partOfSpeech: "TOEIC",
                meaning: mean,
                example: nil,
                sourceLabel: "api.dunno.ai"
            )
        }
    }

    // Evidence: https://search.jaemy.net/search
    private func queryJaemy(word: String) async -> [DictionaryEntry] {
        guard let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://search.jaemy.net/search?query=\(encoded)&type=word&dict=kovi") else {
            return []
        }
        guard let json = await fetchJSONDict(url: url),
              let results = json["data"] as? [[String: Any]] else { return [] }
        return results.prefix(10).compactMap { item in
            let w = (item["word"] as? String) ?? word
            let pron = (item["pronounce"] as? String) ?? ""
            let mean = (item["mean"] as? String) ?? ""
            guard !mean.isEmpty else { return nil }
            return DictionaryEntry(
                id: "jaemy-\(w)-\(pron)",
                course: .topik,
                headword: w,
                reading: pron,
                partOfSpeech: "TOPIK",
                meaning: mean,
                example: nil,
                sourceLabel: "search.jaemy.net"
            )
        }
    }

    private func fetchJSONDict(url: URL) async -> [String: Any]? {
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return nil
            }
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch {
            return nil
        }
    }

    private func postJSONDict(url: URL, body: [String: Any]) async -> [String: Any]? {
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return nil
            }
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch {
            return nil
        }
    }
}
