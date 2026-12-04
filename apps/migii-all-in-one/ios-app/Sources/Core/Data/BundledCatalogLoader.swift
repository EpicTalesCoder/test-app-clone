// Evidence: Decodes all 29 bundled original datasets from Migii HSK, JLPT, TOEIC, and TOPIK
// Port of dataJsonHSK, dataMyTestVN/EN, dataMigiiVN/EN, cau-hoi, loi-giai, the, bank, practice_sections

import Foundation

// MARK: - Raw JSON Decodable Schemas

struct RawHSKLevelNode: Codable {
    let nameHSK: Int
    let types: [RawHSKSkillType]
}

struct RawHSKSkillType: Codable {
    let type: String
    let practiceObject: [RawHSKPracticeObject]
}

struct RawHSKKLevelNode: Codable {
    let nameHSK: Int
    let practiceObject: [RawHSKPracticeObject]
}

struct RawHSKPracticeObject: Codable {
    let idKind: String
    let nameShowVN: String
    let nameDesVN: String
    let titleVN: String
    let titleEN: String
    let isLock: Bool?
    let idType: Int?
}

struct RawJLPTPrivateTip: Codable {
    let kind: String
    let tips: [String]
}

struct RawJLPTTipGroup: Codable {
    let type: String
    let generalTips: [String]
    let privateTips: [RawJLPTPrivateTip]

    enum CodingKeys: String, CodingKey {
        case type
        case generalTips = "general_tips"
        case privateTips = "private_tips"
    }
}

struct RawJLPTTitleTip: Codable {
    let title: String
    let tip: String
}

struct RawJLPTKnowledgeGroup: Codable {
    let type: String
    let tips: [RawJLPTTitleTip]
}

struct RawTOEICPartItem: Codable {
    let part: Int
    let partIndex: Int
    let kind: String
    let numberQues: Int
    let name: String
    let description: String
    let descriptionEn: String?
    let icon: String?
    let isLock: Bool?

    enum CodingKeys: String, CodingKey {
        case part
        case partIndex = "part_index"
        case kind
        case numberQues = "number_ques"
        case name, description
        case descriptionEn = "description_en"
        case icon, isLock
    }
}

struct RawTOEICQuestion: Codable {
    let s: String
    let o: [String]
    let a: String
    let p: String
    let t: String
}

struct RawTOEICExplanationWrapper: Codable {
    let g: RawTOEICExplanation
}

struct RawTOEICOptionReason: Codable {
    let nhan: String?
    let lyDo: String?

    enum CodingKeys: String, CodingKey {
        case nhan
        case lyDo = "ly_do"
    }
}

struct RawTOEICExplanation: Codable {
    let chot: String
    let canCu: [RawTOEICCitation]?
    let the: String?
    let tuVung: [RawTOEICVocab]?
    let dich: String?
    let phuongAn: [String: RawTOEICOptionReason]?

    enum CodingKeys: String, CodingKey {
        case chot
        case canCu = "can_cu"
        case the
        case tuVung = "tu_vung"
        case dich
        case phuongAn = "phuong_an"
    }
}

struct RawTOEICCitation: Codable {
    let nguon: String
    let trich: String
}

struct RawTOEICVocab: Codable {
    let tu: String
    let loai: String
    let nghia: String
}

struct RawTOEICPassageItem: Codable {
    let itemId: String
    let part: String
    let moc: String
    let doanId: String
    let thuTu: String

    enum CodingKeys: String, CodingKey {
        case itemId = "item_id"
        case part, moc
        case doanId = "doan_id"
        case thuTu = "thu_tu"
    }
}

struct RawTOEICDiagnosticBank: Codable {
    let version: String
    let ghiChu: String
    let cau: [String: RawTOEICDiagnosticItem]

    enum CodingKeys: String, CodingKey {
        case version
        case ghiChu = "ghi_chu"
        case cau
    }
}

struct RawTOEICDiagnosticItem: Codable {
    let part: String
    let typeId: String
    let nhom: String
    let doKho: Int
    let moc: Int
    let deBai: String?
    let phuongAn: [String]
    let dapAn: Int
    let giaiThichVi: String?
    let transcript: String?
    let tts: String?

    enum CodingKeys: String, CodingKey {
        case part
        case typeId = "type_id"
        case nhom
        case doKho = "do_kho"
        case moc
        case deBai = "de_bai"
        case phuongAn = "phuong_an"
        case dapAn = "dap_an"
        case giaiThichVi = "giai_thich_vi"
        case transcript, tts
    }
}

struct RawTOPIKLevelSection: Codable {
    let levelTopik: Int
    let skills: [RawTOPIKSkill]
}

struct RawTOPIKSkill: Codable {
    let type: Int
    let name: [String: String]
    let kinds: [RawTOPIKKind]
}

struct RawTOPIKKind: Codable {
    let kindId: String
    let isLock: Bool
    let icon: String
    let type: Int
    let name: [String: String]
    let description: [String: String]
}

struct RawTOPIKInfoSection: Codable {
    let heading: String
    let content: [RawTOPIKInfoRow]
}

struct RawTOPIKInfoRow: Codable {
    let h: String
    let c: String
}

struct RawTOPIKExpLanguageGroup: Codable {
    let language: String
    let data: [ExamReviewItem]
}

// MARK: - Catalog Loader

final class BundledCatalogLoader {
    static let shared = BundledCatalogLoader()

    // HSK
    let hskLevels: [RawHSKLevelNode]
    let hskkLevels: [RawHSKKLevelNode]
    let hskTipsVi: [String: [String: [String: [String]]]]
    let hskTipsEn: [String: [String: [String: [String]]]]
    let hskkTipsVi: [String: [String: [String]]]
    let hskkTipsEn: [String: [String: [String]]]

    // JLPT
    let jlptTreeVi: [String: [String: [String]]]
    let jlptTreeEn: [String: [String: [String]]]
    let jlptTipsVi: [RawJLPTTipGroup]
    let jlptTipsEn: [RawJLPTTipGroup]
    let jlptKnowledgeVi: [RawJLPTKnowledgeGroup]
    let jlptKnowledgeEn: [RawJLPTKnowledgeGroup]
    let jlptStrategyVi: [RawJLPTKnowledgeGroup]
    let jlptStrategyEn: [RawJLPTKnowledgeGroup]
    let jlptKana: [KanaEntry]
    let jlptStrokeSVGs: [KanaStrokeSVG]
    let jlptKanjiList: [KanjiEntry]

    // TOEIC
    let toeicTreeVi: [String: [RawTOEICPartItem]]
    let toeicTreeEn: [String: [RawTOEICPartItem]]
    let toeicQuestions: [String: RawTOEICQuestion]
    let toeicExplanations: [String: RawTOEICExplanationWrapper]
    let toeicPassageItems: [RawTOEICPassageItem]
    let toeicRuleCards: [String: RuleCard]
    let toeicDiagnosticBank: RawTOEICDiagnosticBank?

    // TOPIK
    let topikSections: [RawTOPIKLevelSection]
    let topikInfoVi: [RawTOPIKInfoSection]
    let topikInfoEn: [RawTOPIKInfoSection]
    let topikReviews: [RawTOPIKExpLanguageGroup]
    let topikSchedule: [TopikScheduleItem]

    init(bundle: Bundle = .main) {
        self.hskLevels = Self.decodeJSON("dataJsonHSK", subdirectory: "BundledData/hsk", bundle: bundle) ?? []
        self.hskkLevels = Self.decodeJSON("dataJsonHSKK", subdirectory: "BundledData/hsk", bundle: bundle) ?? []
        self.hskTipsVi = Self.decodeJSON("data_tips_vi", subdirectory: "BundledData/hsk", bundle: bundle) ?? [:]
        self.hskTipsEn = Self.decodeJSON("data_tips_en", subdirectory: "BundledData/hsk", bundle: bundle) ?? [:]
        self.hskkTipsVi = Self.decodeJSON("data_tips_hskk_vi", subdirectory: "BundledData/hsk", bundle: bundle) ?? [:]
        self.hskkTipsEn = Self.decodeJSON("data_tips_hskk_en", subdirectory: "BundledData/hsk", bundle: bundle) ?? [:]

        self.jlptTreeVi = Self.decodeJSON("dataMyTestVN", subdirectory: "BundledData/jlpt", bundle: bundle) ?? [:]
        self.jlptTreeEn = Self.decodeJSON("dataMyTestEN", subdirectory: "BundledData/jlpt", bundle: bundle) ?? [:]
        self.jlptTipsVi = Self.decodeJSON("tips_vn", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptTipsEn = Self.decodeJSON("tips_en", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptKnowledgeVi = Self.decodeJSON("knowledge_vn", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptKnowledgeEn = Self.decodeJSON("knowledge_en", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptStrategyVi = Self.decodeJSON("strategy_vn", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptStrategyEn = Self.decodeJSON("strategy_en", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptKana = Self.decodeJSON("json_summary_alphabet", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptStrokeSVGs = Self.decodeJSON("json_test", subdirectory: "BundledData/jlpt", bundle: bundle) ?? []
        self.jlptKanjiList = Self.loadIKanji(subdirectory: "BundledData/jlpt", bundle: bundle)

        self.toeicTreeVi = Self.decodeJSON("dataMigiiVN", subdirectory: "BundledData/toeic", bundle: bundle) ?? [:]
        self.toeicTreeEn = Self.decodeJSON("dataMigiiEN", subdirectory: "BundledData/toeic", bundle: bundle) ?? [:]
        self.toeicQuestions = Self.decodeJSON("cau-hoi", subdirectory: "BundledData/toeic", bundle: bundle) ?? [:]
        self.toeicExplanations = Self.decodeJSON("loi-giai", subdirectory: "BundledData/toeic", bundle: bundle) ?? [:]
        self.toeicPassageItems = Self.decodeJSON("item-doan", subdirectory: "BundledData/toeic", bundle: bundle) ?? []
        self.toeicRuleCards = Self.decodeJSON("the", subdirectory: "BundledData/toeic", bundle: bundle) ?? [:]
        self.toeicDiagnosticBank = Self.decodeJSON("bank", subdirectory: "BundledData/toeic", bundle: bundle)

        self.topikSections = Self.decodeJSON("practice_sections", subdirectory: "BundledData/topik", bundle: bundle) ?? []
        self.topikInfoVi = Self.decodeJSON("topik_info_vi", subdirectory: "BundledData/topik", bundle: bundle) ?? []
        self.topikInfoEn = Self.decodeJSON("topik_info_en", subdirectory: "BundledData/topik", bundle: bundle) ?? []
        self.topikReviews = Self.decodeJSON("dataExpExam", subdirectory: "BundledData/topik", bundle: bundle) ?? []
        self.topikSchedule = Self.decodeJSON("schedule_test_en", subdirectory: "BundledData/topik", bundle: bundle) ?? []
    }

    private static func decodeJSON<T: Decodable>(_ name: String, subdirectory: String, bundle: Bundle) -> T? {
        guard let url = bundle.url(forResource: name, withExtension: "json", subdirectory: subdirectory),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private static func loadIKanji(subdirectory: String, bundle: Bundle) -> [KanjiEntry] {
        guard let url = bundle.url(forResource: "ikanji", withExtension: "txt", subdirectory: subdirectory),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return []
        }
        return text.components(separatedBy: .newlines).compactMap { line in
            let parts = line.split(separator: ";", maxSplits: 2).map(String.init)
            guard parts.count >= 2 else { return nil }
            let ch = parts[0].trimmingCharacters(in: .whitespaces)
            guard !ch.isEmpty else { return nil }
            let en = parts[1].trimmingCharacters(in: .whitespaces)
            let vi = parts.count >= 3 ? HTMLTextCleaner.plainText(from: parts[2]) : en
            return KanjiEntry(character: ch, english: en, vietnameseMnemonic: vi)
        }
    }

    // MARK: - Skill Tree Projections (1:1 per Course & Level)

    func skillGroups(for course: ExamCourse, level: String, language: AppLanguage) -> [PracticeSkillGroup] {
        switch course {
        case .hsk:
            return hskSkillGroups(level: level, language: language)
        case .jlpt:
            return jlptSkillGroups(level: level, language: language)
        case .toeic:
            return toeicSkillGroups(level: level, language: language)
        case .topik:
            return topikSkillGroups(level: level, language: language)
        }
    }

    private func hskSkillGroups(level: String, language: AppLanguage) -> [PracticeSkillGroup] {
        if level.uppercased().contains("HSKK") {
            let kinds = hskkLevels.flatMap { node in
                node.practiceObject.map { item in
                    PracticeKindItem(
                        id: item.idKind,
                        course: .hsk,
                        level: level,
                        skillName: "HSKK \(node.nameHSK)",
                        skillKey: "hskk-\(node.nameHSK)",
                        title: item.nameShowVN,
                        subtitle: item.nameDesVN,
                        instructions: language == .vi ? item.titleVN : item.titleEN,
                        questionCountHint: 5,
                        isListening: true
                    )
                }
            }
            return [
                PracticeSkillGroup(
                    skillKey: "hskk",
                    title: language == .vi ? "Nói HSKK (Sơ / Trung / Cao cấp)" : "HSKK Speaking",
                    iconName: "mic.fill",
                    kinds: kinds
                )
            ]
        }

        let levelNum = Int(level.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) ?? 4
        guard let node = hskLevels.first(where: { $0.nameHSK == levelNum }) ?? hskLevels.first else {
            return []
        }
        return node.types.map { typeNode in
            let title: String
            let icon: String
            let isListen = typeNode.type == "listen"
            switch typeNode.type {
            case "listen":
                title = language == .vi ? "Nghe hiểu (听力)" : "Listening (听力)"
                icon = "headphones"
            case "read":
                title = language == .vi ? "Đọc hiểu (阅读)" : "Reading (阅读)"
                icon = "book.fill"
            default:
                title = language == .vi ? "Viết (书写)" : "Writing (书写)"
                icon = "pencil.line"
            }
            let kinds = typeNode.practiceObject.map { item in
                PracticeKindItem(
                    id: item.idKind,
                    course: .hsk,
                    level: level,
                    skillName: title,
                    skillKey: typeNode.type,
                    title: item.nameShowVN,
                    subtitle: item.nameDesVN,
                    instructions: language == .vi ? item.titleVN : item.titleEN,
                    questionCountHint: 10,
                    isListening: isListen
                )
            }
            return PracticeSkillGroup(skillKey: typeNode.type, title: title, iconName: icon, kinds: kinds)
        }
    }

    private func jlptSkillGroups(level: String, language: AppLanguage) -> [PracticeSkillGroup] {
        let tree = language == .vi ? jlptTreeVi : jlptTreeEn
        guard let levelMap = tree[level] ?? tree["N3"] else { return [] }
        let orderedKeys: [(String, String, String, Bool)] = [
            ("Vocabulary", language == .vi ? "Từ vựng (文字・語彙)" : "Vocabulary", "character.ja", false),
            ("Grammar", language == .vi ? "Ngữ pháp (文法)" : "Grammar", "text.alignleft", false),
            ("Read", language == .vi ? "Đọc hiểu (読解)" : "Reading", "doc.text.fill", false),
            ("Listen", language == .vi ? "Nghe hiểu (聴解)" : "Listening", "headphones", true),
        ]
        return orderedKeys.compactMap { key, display, icon, isListen in
            guard let items = levelMap[key], !items.isEmpty else { return nil }
            let kinds = items.enumerated().map { idx, name in
                PracticeKindItem(
                    id: "\(level)-\(key)-\(idx + 1)",
                    course: .jlpt,
                    level: level,
                    skillName: display,
                    skillKey: key,
                    title: name,
                    subtitle: "\(level) · \(display)",
                    instructions: language == .vi
                        ? "Luyện tập dạng bài \(name) theo cấu trúc đề thi JLPT \(level) chuẩn."
                        : "Practice \(name) following official JLPT \(level) exam format.",
                    questionCountHint: 10,
                    isListening: isListen
                )
            }
            return PracticeSkillGroup(skillKey: key, title: display, iconName: icon, kinds: kinds)
        }
    }

    private func toeicSkillGroups(level: String, language: AppLanguage) -> [PracticeSkillGroup] {
        let tree = language == .vi ? toeicTreeVi : toeicTreeEn
        let isSW = level.uppercased().contains("S&W")
        let orderedKeys: [(String, String, String, Bool)] = isSW
            ? [
                ("Speaking", language == .vi ? "Nói (Speaking)" : "Speaking", "mic.fill", true),
                ("Writing", language == .vi ? "Viết (Writing)" : "Writing", "pencil.and.outline", false),
            ]
            : [
                ("Listening", language == .vi ? "Nghe hiểu (Part 1–4)" : "Listening (Part 1–4)", "headphones", true),
                ("Reading", language == .vi ? "Đọc hiểu (Part 5–7)" : "Reading (Part 5–7)", "book.fill", false),
            ]

        return orderedKeys.compactMap { key, display, icon, isListen in
            guard let items = tree[key], !items.isEmpty else { return nil }
            let kinds = items.map { item in
                let partCode = "P\(item.part)"
                let bundledCount = toeicQuestions.values.filter { $0.p == partCode }.count
                return PracticeKindItem(
                    id: "TOEIC-P\(item.part)-\(item.partIndex)",
                    course: .toeic,
                    level: level,
                    skillName: display,
                    skillKey: partCode,
                    title: "Part \(item.part): \(item.name)",
                    subtitle: bundledCount > 0 ? "\(bundledCount) bundled items · \(item.kind)" : item.kind,
                    instructions: item.description,
                    questionCountHint: max(5, item.numberQues),
                    isListening: isListen
                )
            }
            return PracticeSkillGroup(skillKey: key, title: display, iconName: icon, kinds: kinds)
        }
    }

    private func topikSkillGroups(level: String, language: AppLanguage) -> [PracticeSkillGroup] {
        let targetLevelInt: Int = {
            if level.uppercased().contains("EPS") { return 3 }
            if level.uppercased().contains("TOPIK II") { return 2 }
            return 1
        }()
        guard let node = topikSections.first(where: { $0.levelTopik == targetLevelInt }) ?? topikSections.first else {
            return []
        }
        let langKey = language == .vi ? "vi" : "en"
        return node.skills.map { skill in
            let title = skill.name[langKey] ?? skill.name["en"] ?? "Skill \(skill.type)"
            let icon: String
            switch skill.type {
            case 1: icon = "headphones"
            case 2: icon = "book.fill"
            case 3: icon = "pencil.line"
            default: icon = "mic.fill"
            }
            let kinds = skill.kinds.map { k in
                PracticeKindItem(
                    id: k.kindId,
                    course: .topik,
                    level: level,
                    skillName: title,
                    skillKey: "skill-\(skill.type)",
                    title: k.name[langKey] ?? k.name["en"] ?? k.kindId,
                    subtitle: k.description[langKey] ?? k.description["en"] ?? "",
                    instructions: k.description[langKey] ?? k.description["en"] ?? "",
                    questionCountHint: 10,
                    isListening: skill.type == 1 || skill.type == 4
                )
            }
            return PracticeSkillGroup(skillKey: "topik-\(skill.type)", title: title, iconName: icon, kinds: kinds)
        }
    }

    // MARK: - Exam Templates & Tips Projections

    func examTemplates(for course: ExamCourse, level: String, language: AppLanguage) -> [ExamTemplate] {
        switch course {
        case .hsk:
            let isHSKK = level.uppercased().contains("HSKK")
            let isBasic = level.contains("1") || level.contains("2")
            let secs = isHSKK ? ["Repeat", "Describe", "Q&A"] : (isBasic ? ["Listening", "Reading"] : ["Listening", "Reading", "Writing"])
            return [
                ExamTemplate(
                    id: "hsk-\(level)-full-1",
                    course: .hsk,
                    level: level,
                    title: "\(level) Full Mock Test #1",
                    subtitle: language == .vi ? "Đề thi chuẩn cấu trúc Hanban" : "Official Hanban structure",
                    durationMinutes: isHSKK ? 20 : (isBasic ? 40 : 90),
                    questionCount: 15,
                    isMiniTest: false,
                    sections: secs
                ),
                ExamTemplate(
                    id: "hsk-\(level)-mini-1",
                    course: .hsk,
                    level: level,
                    title: "\(level) Mini Assessment",
                    subtitle: language == .vi ? "Kiểm tra nhanh 10 câu trọng tâm" : "Quick 10-question checkpoint",
                    durationMinutes: 15,
                    questionCount: 10,
                    isMiniTest: true,
                    sections: secs
                ),
            ]
        case .jlpt:
            let isN45 = level.contains("N5") || level.contains("N4")
            let secs = isN45 ? ["Language + Reading", "Listening"] : ["Vocab & Grammar", "Reading", "Listening"]
            return [
                ExamTemplate(
                    id: "jlpt-\(level)-full-1",
                    course: .jlpt,
                    level: level,
                    title: "JLPT \(level) Official Simulation #1",
                    subtitle: language == .vi ? "Chấm điểm thang 180 + điểm liệt 19" : "180-pt scale + 19-pt cutoff",
                    durationMinutes: level == "N1" ? 170 : 110,
                    questionCount: 15,
                    isMiniTest: false,
                    sections: secs
                ),
                ExamTemplate(
                    id: "jlpt-\(level)-mini-1",
                    course: .jlpt,
                    level: level,
                    title: "JLPT \(level) Mini Mock",
                    subtitle: language == .vi ? "Thi thử rút gọn đánh giá năng lực" : "Condensed proficiency test",
                    durationMinutes: 20,
                    questionCount: 10,
                    isMiniTest: true,
                    sections: secs
                ),
            ]
        case .toeic:
            return [
                ExamTemplate(
                    id: "toeic-full-1",
                    course: .toeic,
                    level: level,
                    title: "TOEIC L&R Full Simulation #1",
                    subtitle: language == .vi ? "Ngân hàng câu hỏi thực tế P1–P7 (thang 990)" : "Real P1–P7 bank (10–990 scale)",
                    durationMinutes: 45,
                    questionCount: 25,
                    isMiniTest: false,
                    sections: ["Listening", "Reading"]
                ),
                ExamTemplate(
                    id: "toeic-mini-1",
                    course: .toeic,
                    level: level,
                    title: "TOEIC Mini Test (Part 1, 2, 5, 6)",
                    subtitle: language == .vi ? "Đánh giá nhanh Listening & Reading" : "Fast Listening & Reading check",
                    durationMinutes: 15,
                    questionCount: 12,
                    isMiniTest: true,
                    sections: ["Listening", "Reading"]
                ),
            ]
        case .topik:
            let isI = level.uppercased().contains("TOPIK I") && !level.uppercased().contains("TOPIK II")
            let secs = isI ? ["Listening", "Reading"] : ["Listening", "Writing", "Reading"]
            return [
                ExamTemplate(
                    id: "topik-\(level)-full-1",
                    course: .topik,
                    level: level,
                    title: "\(level) Official Mock Test #1",
                    subtitle: language == .vi ? (isI ? "Thang 200 điểm (Cấp 1–2)" : "Thang 300 điểm (Cấp 3–6)") : (isI ? "200-pt scale (Grade 1–2)" : "300-pt scale (Grade 3–6)"),
                    durationMinutes: isI ? 100 : 180,
                    questionCount: 15,
                    isMiniTest: false,
                    sections: secs
                ),
                ExamTemplate(
                    id: "topik-\(level)-mini-1",
                    course: .topik,
                    level: level,
                    title: "\(level) Sprint Test",
                    subtitle: language == .vi ? "Đề rút gọn 10 câu sát đề thật" : "10-question exam sprint",
                    durationMinutes: 15,
                    questionCount: 10,
                    isMiniTest: true,
                    sections: secs
                ),
            ]
        }
    }

    func tipSections(for course: ExamCourse, language: AppLanguage) -> [TipSection] {
        switch course {
        case .hsk:
            let dict = language == .vi ? hskTipsVi : hskTipsEn
            var result: [TipSection] = []
            for lvl in dict.keys.sorted(by: >) {
                guard let kinds = dict[lvl] else { continue }
                for kindKey in kinds.keys.sorted() {
                    guard let inner = kinds[kindKey] else { continue }
                    for secTitle in inner.keys.sorted() {
                        if let lines = inner[secTitle], !lines.isEmpty {
                            result.append(TipSection(
                                id: "hsk-\(lvl)-\(kindKey)-\(secTitle)",
                                category: "HSK \(lvl)",
                                title: kindKey == "review" ? "\(secTitle.capitalized) (HSK \(lvl))" : "Kind \(kindKey) · \(secTitle)",
                                items: lines
                            ))
                        }
                    }
                }
            }
            let hskkDict = language == .vi ? hskkTipsVi : hskkTipsEn
            for lvl in hskkDict.keys.sorted() {
                guard let parts = hskkDict[lvl] else { continue }
                for p in parts.keys.sorted() {
                    if let lines = parts[p], !lines.isEmpty {
                        result.append(TipSection(
                            id: "hskk-\(lvl)-\(p)",
                            category: "HSKK \(lvl.capitalized)",
                            title: "Part \(p)",
                            items: lines
                        ))
                    }
                }
            }
            return result

        case .jlpt:
            let tips = language == .vi ? jlptTipsVi : jlptTipsEn
            let know = language == .vi ? jlptKnowledgeVi : jlptKnowledgeEn
            let strat = language == .vi ? jlptStrategyVi : jlptStrategyEn
            var out: [TipSection] = []
            for group in tips {
                for priv in group.privateTips {
                    out.append(TipSection(
                        id: "jlpt-tip-\(group.type)-\(priv.kind)",
                        category: group.type,
                        title: priv.kind,
                        items: priv.tips
                    ))
                }
            }
            for k in know {
                out.append(TipSection(
                    id: "jlpt-know-\(k.type)",
                    category: "Knowledge",
                    title: k.type.capitalized,
                    items: k.tips.map { "\($0.title): \($0.tip)" }
                ))
            }
            for s in strat {
                out.append(TipSection(
                    id: "jlpt-strat-\(s.type)",
                    category: "Strategy",
                    title: s.type.capitalized,
                    items: s.tips.map { "\($0.title): \($0.tip)" }
                ))
            }
            return out

        case .toeic:
            return toeicRuleCards.values.sorted { $0.ma < $1.ma }.map { card in
                TipSection(
                    id: card.ma,
                    category: card.nhom,
                    title: "\(card.ma) · \(card.ten)",
                    items: [
                        HTMLTextCleaner.plainText(from: card.noiDung),
                        "✓ \(card.vdDung)",
                        "✗ \(card.vdSai)"
                    ].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                )
            }

        case .topik:
            let info = language == .vi ? topikInfoVi : topikInfoEn
            return info.map { sec in
                TipSection(
                    id: "topik-info-\(sec.heading)",
                    category: "TOPIK Guide",
                    title: HTMLTextCleaner.plainText(from: sec.heading),
                    items: sec.content.map { row in
                        "\(HTMLTextCleaner.plainText(from: row.h))\n\(HTMLTextCleaner.plainText(from: row.c))"
                    }
                )
            }
        }
    }

    func topikExperienceReviews(language: AppLanguage) -> [ExamReviewItem] {
        let code = language == .vi ? "vi" : "en"
        return topikReviews.first(where: { $0.language == code })?.data
            ?? topikReviews.first?.data
            ?? []
    }

    // MARK: - Flashcards & Local Dictionary Extraction

    func flashcards(for course: ExamCourse, language: AppLanguage) -> [NotebookItem] {
        switch course {
        case .toeic:
            var seen = Set<String>()
            var items: [NotebookItem] = []
            for (_, wrap) in toeicExplanations {
                for v in wrap.g.tuVung ?? [] {
                    let key = v.tu.lowercased()
                    guard !seen.contains(key) else { continue }
                    seen.insert(key)
                    items.append(NotebookItem(
                        id: "toeic-voc-\(key)",
                        course: .toeic,
                        kind: .vocab,
                        title: v.tu,
                        reading: v.loai,
                        meaning: v.nghia,
                        example: wrap.g.dich,
                        createdAt: Date()
                    ))
                    if items.count >= 60 { return items }
                }
            }
            return items

        case .jlpt:
            return jlptKanjiList.prefix(60).map { k in
                NotebookItem(
                    id: "jlpt-kanji-\(k.character)",
                    course: .jlpt,
                    kind: .vocab,
                    title: k.character,
                    reading: k.english,
                    meaning: language == .vi ? k.vietnameseMnemonic : k.english,
                    example: nil,
                    createdAt: Date()
                )
            }

        case .hsk:
            return BundledQuestionBank.hskCoreFlashcards(language: language)

        case .topik:
            return BundledQuestionBank.topikCoreFlashcards(language: language)
        }
    }

    func localDictionarySearch(course: ExamCourse, query: String, language: AppLanguage) -> [DictionaryEntry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        switch course {
        case .jlpt:
            let kanjiHits = jlptKanjiList.filter {
                $0.character.lowercased().contains(q)
                || $0.english.lowercased().contains(q)
                || $0.vietnameseMnemonic.lowercased().contains(q)
            }.prefix(12).map { k in
                DictionaryEntry(
                    id: "local-kanji-\(k.character)",
                    course: .jlpt,
                    headword: k.character,
                    reading: k.english,
                    partOfSpeech: "Kanji",
                    meaning: language == .vi ? k.vietnameseMnemonic : k.english,
                    example: nil,
                    sourceLabel: "ikanji.txt (Offline)"
                )
            }
            let kanaHits = jlptKana.filter {
                $0.hiragana.contains(q) || $0.katakana.contains(q) || $0.romaji.lowercased().contains(q)
            }.prefix(6).map { ka in
                DictionaryEntry(
                    id: "local-kana-\(ka.stt)",
                    course: .jlpt,
                    headword: "\(ka.hiragana) / \(ka.katakana)",
                    reading: ka.romaji,
                    partOfSpeech: "Kana",
                    meaning: "Romaji: \(ka.romaji) (Row \(ka.row))",
                    example: nil,
                    sourceLabel: "json_summary_alphabet.json"
                )
            }
            return Array(kanaHits) + Array(kanjiHits)

        case .toeic:
            var results: [DictionaryEntry] = []
            var seen = Set<String>()
            for (_, wrap) in toeicExplanations {
                for v in wrap.g.tuVung ?? [] {
                    let hay = "\(v.tu) \(v.nghia)".lowercased()
                    if hay.contains(q) && !seen.contains(v.tu.lowercased()) {
                        seen.insert(v.tu.lowercased())
                        results.append(DictionaryEntry(
                            id: "local-toeic-\(v.tu)",
                            course: .toeic,
                            headword: v.tu,
                            reading: v.loai,
                            partOfSpeech: v.loai,
                            meaning: v.nghia,
                            example: wrap.g.dich,
                            sourceLabel: "loi-giai.json (Offline)"
                        ))
                        if results.count >= 15 { return results }
                    }
                }
            }
            return results

        case .hsk, .topik:
            return flashcards(for: course, language: language).filter {
                $0.title.lowercased().contains(q)
                || $0.reading.lowercased().contains(q)
                || $0.meaning.lowercased().contains(q)
            }.map { item in
                DictionaryEntry(
                    id: "local-\(item.id)",
                    course: course,
                    headword: item.title,
                    reading: item.reading,
                    partOfSpeech: course.shortName,
                    meaning: item.meaning,
                    example: item.example,
                    sourceLabel: "Bundled Offline Bank"
                )
            }
        }
    }

    // MARK: - Question Retrieval (Real Bundled TOEIC + Curated Level Banks)

    func practiceQuestions(
        course: ExamCourse,
        level: String,
        kind: PracticeKindItem,
        count: Int,
        language: AppLanguage
    ) -> [UnifiedQuestion] {
        switch course {
        case .toeic:
            return toeicQuestionsFor(partKey: kind.skillKey, level: level, count: count)
        case .hsk:
            return BundledQuestionBank.hskQuestions(level: level, kind: kind, count: count, language: language)
        case .jlpt:
            return BundledQuestionBank.jlptQuestions(level: level, kind: kind, count: count, language: language)
        case .topik:
            return BundledQuestionBank.topikQuestions(level: level, kind: kind, count: count, language: language)
        }
    }

    func examQuestions(for template: ExamTemplate, language: AppLanguage) -> [UnifiedQuestion] {
        switch template.course {
        case .toeic:
            let p12 = toeicQuestionsFor(partKey: "P1", level: template.level, count: 2)
                + toeicQuestionsFor(partKey: "P2", level: template.level, count: max(4, template.questionCount / 3))
            let p56 = toeicQuestionsFor(partKey: "P5", level: template.level, count: max(6, template.questionCount - p12.count))
            return Array((p12 + p56).prefix(template.questionCount))
        case .hsk:
            return BundledQuestionBank.hskExamQuestions(level: template.level, count: template.questionCount, language: language)
        case .jlpt:
            return BundledQuestionBank.jlptExamQuestions(level: template.level, count: template.questionCount, language: language)
        case .topik:
            return BundledQuestionBank.topikExamQuestions(level: template.level, count: template.questionCount, language: language)
        }
    }

    func diagnosticQuestions(for course: ExamCourse, language: AppLanguage) -> [UnifiedQuestion] {
        if course == .toeic, let bank = toeicDiagnosticBank {
            let sorted = bank.cau.sorted { $0.key < $1.key }.prefix(10)
            return sorted.map { qId, item in
                let isListen = ["P1", "P2", "P3", "P4"].contains(item.part)
                let stem = item.deBai ?? (isListen ? "[Listening \(item.part)] Listen carefully and choose the best response." : "Diagnostic question \(qId)")
                let script = item.transcript ?? item.tts
                return UnifiedQuestion(
                    id: "diag-\(qId)",
                    course: .toeic,
                    level: "Diagnostic",
                    sectionName: item.part,
                    kindId: item.typeId,
                    stem: stem,
                    passage: nil,
                    listeningScript: script,
                    audioURL: nil,
                    options: item.phuongAn,
                    correctIndex: min(max(0, item.dapAn), max(0, item.phuongAn.count - 1)),
                    explanation: item.giaiThichVi ?? "Target band: \(item.moc) · \(item.nhom)",
                    evidenceExcerpt: script,
                    ruleCardId: nil,
                    translation: nil,
                    vocabItems: [],
                    isListening: isListen
                )
            }
        }
        let template = examTemplates(for: course, level: course.defaultLevel, language: language).last
            ?? ExamTemplate(id: "diag", course: course, level: course.defaultLevel, title: "Diagnostic", subtitle: "", durationMinutes: 10, questionCount: 8, isMiniTest: true, sections: ["Core"])
        return Array(examQuestions(for: template, language: language).prefix(8))
    }

    private func toeicQuestionsFor(partKey: String, level: String, count: Int) -> [UnifiedQuestion] {
        let normalizedPart = partKey.hasPrefix("P") ? partKey : "P5"
        var matching = toeicQuestions.filter { $0.value.p == normalizedPart }.sorted { $0.key < $1.key }
        if matching.isEmpty {
            matching = toeicQuestions.sorted { $0.key < $1.key }
        }
        let isListen = ["P1", "P2", "P3", "P4"].contains(normalizedPart)
        let letterIndex: [String: Int] = ["A": 0, "B": 1, "C": 2, "D": 3]

        return matching.prefix(count).map { key, q in
            let correctIdx: Int
            if let exact = q.o.firstIndex(of: q.a) {
                correctIdx = exact
            } else if let mapped = letterIndex[q.a.uppercased()] {
                correctIdx = mapped
            } else {
                correctIdx = 0
            }

            let expWrap = toeicExplanations[key]
            let g = expWrap?.g
            let explanation = g.map { HTMLTextCleaner.plainText(from: $0.chot) } ?? "Correct answer: \(q.a)"
            let evidence = g?.canCu?.first?.trich
            let vocab = (g?.tuVung ?? []).map { QuestionVocabNote(word: $0.tu, partOfSpeech: $0.loai, meaning: $0.nghia) }

            return UnifiedQuestion(
                id: key,
                course: .toeic,
                level: level,
                sectionName: q.p == "P1" || q.p == "P2" || q.p == "P3" || q.p == "P4" ? "Listening" : "Reading",
                kindId: q.p,
                stem: q.s,
                passage: nil,
                listeningScript: isListen ? q.s : nil,
                audioURL: nil,
                options: q.o,
                correctIndex: min(max(0, correctIdx), max(0, q.o.count - 1)),
                explanation: explanation,
                evidenceExcerpt: evidence,
                ruleCardId: g?.the,
                translation: g?.dich,
                vocabItems: vocab,
                isListening: isListen
            )
        }
    }
}
