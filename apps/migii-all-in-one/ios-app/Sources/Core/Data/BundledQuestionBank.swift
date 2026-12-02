// Evidence: Offline practice & flashcard banks aligned with HSK 1-6, JLPT N5-N1, and TOPIK I/II curricula
// Port of Migii HSK / JLPT / TOPIK question generators & offline seed data

import Foundation

enum BundledQuestionBank {

    // MARK: - HSK & HSKK

    static func hskCoreFlashcards(language: AppLanguage) -> [NotebookItem] {
        let seeds: [(String, String, String, String, String)] = [
            ("学习", "xuéxí", "Học tập / Study", "我每天学习汉语。", "HSK 1"),
            ("准备", "zhǔnbèi", "Chuẩn bị / Prepare", "我已经准备好了。", "HSK 2"),
            ("环境", "huánjìng", "Môi trường / Environment", "保护环境非常重要。", "HSK 3"),
            ("经验", "jīngyàn", "Kinh nghiệm / Experience", "他有丰富的教学经验。", "HSK 4"),
            ("效率", "xiàolǜ", "Hiệu suất / Efficiency", "我们需要提高工作效率。", "HSK 5"),
            ("克服", "kèfú", "Khắc phục / Overcome", "大家一起克服困难。", "HSK 5"),
            ("趋势", "qūshì", "Xu hướng / Trend", "这是一个明显的发展趋势。", "HSK 6"),
            ("坚持", "jiānchí", "Kiên trì / Persist", "只要坚持就一定能成功。", "HSK 4"),
            ("鼓励", "gǔlì", "Khích lệ / Encourage", "老师经常鼓励我们多说中文。", "HSK 4"),
            ("习惯", "xíguàn", "Thói quen / Habit", "养成每天复习的好习惯。", "HSK 3"),
        ]
        return seeds.enumerated().map { idx, item in
            NotebookItem(
                id: "hsk-fc-\(idx)",
                course: .hsk,
                kind: .vocab,
                title: item.0,
                reading: "\(item.1) · \(item.4)",
                meaning: item.2,
                example: item.3,
                createdAt: Date()
            )
        }
    }

    static func hskQuestions(level: String, kind: PracticeKindItem, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        let bank = allHSKSeedQuestions(level: level, language: language)
        let filtered = bank.filter { $0.isListening == kind.isListening }
        let pool = filtered.isEmpty ? bank : filtered
        return repeatSlice(pool, count: count, prefix: kind.id)
    }

    static func hskExamQuestions(level: String, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        let pool = allHSKSeedQuestions(level: level, language: language)
        return repeatSlice(pool, count: count, prefix: "exam-\(level)")
    }

    private static func allHSKSeedQuestions(level: String, language: AppLanguage) -> [UnifiedQuestion] {
        let isVi = language == .vi
        return [
            UnifiedQuestion(
                id: "hsk-q1", course: .hsk, level: level, sectionName: "Listening", kindId: "listen",
                stem: isVi ? "Nghe câu sau và chọn đáp án đúng:" : "Listen and choose the matching response:",
                passage: nil,
                listeningScript: "明天上午九点我们在图书馆门口见面吧。",
                audioURL: nil,
                options: ["Ở cổng thư viện lúc 9h sáng mai", "Ở nhà ăn lúc 7h tối nay", "Ở sân bay lúc 9h sáng mai", "Ở công ty chiều nay"],
                correctIndex: 0,
                explanation: isVi ? "图书馆门口 = cổng thư viện; 明天上午九点 = 9 giờ sáng mai." : "图书馆门口 means library entrance at 9 AM tomorrow.",
                evidenceExcerpt: "明天上午九点 · 图书馆门口", ruleCardId: nil,
                translation: "Ngày mai 9 giờ sáng chúng ta gặp nhau ở cổng thư viện nhé.",
                vocabItems: [QuestionVocabNote(word: "图书馆", partOfSpeech: "n", meaning: "Thư viện")],
                isListening: true
            ),
            UnifiedQuestion(
                id: "hsk-q2", course: .hsk, level: level, sectionName: "Listening", kindId: "listen",
                stem: isVi ? "Người nói muốn làm gì cuối tuần?" : "What does the speaker want to do this weekend?",
                passage: nil,
                listeningScript: "这个周末天气不错，我想去爬山锻炼身体。",
                audioURL: nil,
                options: ["Đi leo núi rèn luyện sức khỏe", "Ở nhà ngủ cả ngày", "Đi xem phim với bạn", "Đi công tác Thượng Hải"],
                correctIndex: 0,
                explanation: isVi ? "爬山 = leo núi; 锻炼身体 = rèn luyện sức khỏe." : "爬山 (climb mountains) + 锻炼身体 (exercise).",
                evidenceExcerpt: "去爬山锻炼身体", ruleCardId: nil,
                translation: "Cuối tuần này thời tiết khá đẹp, tôi muốn đi leo núi rèn luyện sức khỏe.",
                vocabItems: [QuestionVocabNote(word: "爬山", partOfSpeech: "v", meaning: "Leo núi")],
                isListening: true
            ),
            UnifiedQuestion(
                id: "hsk-q3", course: .hsk, level: level, sectionName: "Reading", kindId: "read",
                stem: "虽然这次考试很难，______他还是取得了很好的成绩。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["但是", "因为", "所以", "而且"],
                correctIndex: 0,
                explanation: isVi ? "Cấu trúc cố định: 虽然……但是…… (Tuy... nhưng...)." : "Fixed pair: 虽然...但是... (Although... yet...).",
                evidenceExcerpt: "虽然...但是...", ruleCardId: nil,
                translation: "Tuy kỳ thi lần này rất khó, nhưng anh ấy vẫn đạt được thành tích rất tốt.",
                vocabItems: [QuestionVocabNote(word: "成绩", partOfSpeech: "n", meaning: "Thành tích")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "hsk-q4", course: .hsk, level: level, sectionName: "Reading", kindId: "read",
                stem: "为了提高汉语水平，她每天坚持______半个小时。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["阅读", "经过", "决定", "刚才"],
                correctIndex: 0,
                explanation: isVi ? "阅读 (đọc sách/bài đọc) phù hợp với ngữ cảnh nâng cao trình độ tiếng Hán." : "阅读 (reading) fits improving Chinese proficiency.",
                evidenceExcerpt: "每天坚持阅读半个小时", ruleCardId: nil,
                translation: "Để nâng cao trình độ tiếng Hán, cô ấy mỗi ngày kiên trì đọc nửa tiếng.",
                vocabItems: [QuestionVocabNote(word: "坚持", partOfSpeech: "v", meaning: "Kiên trì")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "hsk-q5", course: .hsk, level: level, sectionName: "Writing", kindId: "write",
                stem: isVi ? "Sắp xếp thành câu đúng: ① 老师 ② 耐心 ③ 非常 ④ 对学生" : "Order into a valid sentence: ① 老师 ② 耐心 ③ 非常 ④ 对学生",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["①④③②", "④①②③", "③②①④", "①③④②"],
                correctIndex: 0,
                explanation: isVi ? "Trật tự chuẩn: Chủ ngữ (老师) + 对 + Tân ngữ (学生) + Phó từ (非常) + Tính từ (耐心)." : "Subject + 对 + Object + Adverb + Adjective.",
                evidenceExcerpt: "老师对学生非常耐心。", ruleCardId: nil,
                translation: "Thầy cô đối với học sinh vô cùng kiên nhẫn.",
                vocabItems: [QuestionVocabNote(word: "耐心", partOfSpeech: "adj", meaning: "Kiên nhẫn")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "hsk-q6", course: .hsk, level: level, sectionName: "Reading", kindId: "read",
                stem: "这本书的内容很______，我一晚上就看完了。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["吸引人", "认真", "着急", "清楚"],
                correctIndex: 0,
                explanation: isVi ? "吸引人 = thu hút người đọc, giải thích lý do đọc xong trong một đêm." : "吸引人 (engaging/attractive) explains finishing in one night.",
                evidenceExcerpt: "内容很吸引人", ruleCardId: nil,
                translation: "Nội dung cuốn sách này rất lôi cuốn, tôi đọc một tối là xong.",
                vocabItems: [QuestionVocabNote(word: "吸引", partOfSpeech: "v", meaning: "Thu hút")],
                isListening: false
            ),
        ]
    }

    // MARK: - JLPT

    static func jlptQuestions(level: String, kind: PracticeKindItem, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        let pool = allJLPTSeedQuestions(level: level, language: language)
        let filtered = pool.filter { $0.isListening == kind.isListening }
        return repeatSlice(filtered.isEmpty ? pool : filtered, count: count, prefix: kind.id)
    }

    static func jlptExamQuestions(level: String, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        return repeatSlice(allJLPTSeedQuestions(level: level, language: language), count: count, prefix: "exam-\(level)")
    }

    private static func allJLPTSeedQuestions(level: String, language: AppLanguage) -> [UnifiedQuestion] {
        let isVi = language == .vi
        return [
            UnifiedQuestion(
                id: "jlpt-q1", course: .jlpt, level: level, sectionName: "Vocab & Grammar", kindId: "Vocabulary",
                stem: "来週の会議の【予定】を確認してください。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["よてい", "よそう", "じゅんび", "けいかく"],
                correctIndex: 0,
                explanation: isVi ? "予定 đọc là よてい (dự định, lịch trình)." : "予定 is read よてい (schedule / plan).",
                evidenceExcerpt: "予定 = よてい", ruleCardId: nil,
                translation: "Hãy xác nhận lịch trình cuộc họp tuần tới.",
                vocabItems: [QuestionVocabNote(word: "予定", partOfSpeech: "n", meaning: "Dự định / Lịch trình")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "jlpt-q2", course: .jlpt, level: level, sectionName: "Vocab & Grammar", kindId: "Grammar",
                stem: "雨が降っている______、彼は傘を持たずに出かけた。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["のに", "ので", "から", "ため"],
                correctIndex: 0,
                explanation: isVi ? "〜のに diễn tả sự tương phản: 'Mặc dù trời đang mưa nhưng...'." : "〜のに expresses contrast: 'Even though it is raining...'.",
                evidenceExcerpt: "降っているのに", ruleCardId: nil,
                translation: "Mặc dù trời đang mưa nhưng anh ấy vẫn ra ngoài mà không mang ô.",
                vocabItems: [QuestionVocabNote(word: "傘", partOfSpeech: "n", meaning: "Cái ô")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "jlpt-q3", course: .jlpt, level: level, sectionName: "Reading", kindId: "Read",
                stem: isVi ? "Theo đoạn văn, tại sao tác giả đi làm sớm hơn 30 phút?" : "According to the passage, why does the author go to work 30 minutes early?",
                passage: "毎朝、電車が混む時間を避けるために、会社へ30分早く行くことにしている。そのおかげで、静かなオフィスでゆっくりコーヒーを飲みながら一日の予定を整理できる。",
                listeningScript: nil, audioURL: nil,
                options: ["Để tránh giờ tàu đông và sắp xếp công việc", "Vì công ty bắt buộc họp sớm", "Để về nhà sớm hơn vào buổi tối", "Vì tàu buổi sáng chạy chậm hơn"],
                correctIndex: 0,
                explanation: isVi ? "Câu đầu: 電車が混む時間を避けるために (để tránh giờ tàu đông đúc)." : "電車が混む時間を避けるために (to avoid crowded trains).",
                evidenceExcerpt: "電車が混む時間を避けるために", ruleCardId: nil,
                translation: "Mỗi sáng để tránh giờ tàu đông, tôi quyết định đến công ty sớm 30 phút.",
                vocabItems: [QuestionVocabNote(word: "避ける", partOfSpeech: "v", meaning: "Tránh")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "jlpt-q4", course: .jlpt, level: level, sectionName: "Listening", kindId: "Listen",
                stem: isVi ? "Nghe đoạn hội thoại và chọn hành động tiếp theo:" : "Listen and choose what the woman will do next:",
                passage: nil,
                listeningScript: "すみません、この資料を十部コピーしておいてくれませんか。はい、すぐやります。",
                audioURL: nil,
                options: ["Photo tài liệu thành 10 bản", "Gửi email cho giám đốc", "Đặt phòng họp tầng 3", "Mang tài liệu ra bưu điện"],
                correctIndex: 0,
                explanation: isVi ? "この資料を十部コピー = photo tài liệu này 10 bản." : "十部コピー = make 10 copies of this document.",
                evidenceExcerpt: "十部コピー", ruleCardId: nil,
                translation: "Xin lỗi, bạn photo giúp tôi tài liệu này thành 10 bản nhé. Vâng, tôi làm ngay.",
                vocabItems: [QuestionVocabNote(word: "資料", partOfSpeech: "n", meaning: "Tài liệu")],
                isListening: true
            ),
            UnifiedQuestion(
                id: "jlpt-q5", course: .jlpt, level: level, sectionName: "Vocab & Grammar", kindId: "Grammar",
                stem: "日本語が上手になる______、毎日ニュースを聞いています。",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["ように", "ために", "ことに", "そうに"],
                correctIndex: 0,
                explanation: isVi ? "Động từ khả năng/trạng thái (上手になる) dùng với 〜ように (để đạt trạng thái...)." : "Potential/state changes pair with 〜ように (so that).",
                evidenceExcerpt: "上手になるように", ruleCardId: nil,
                translation: "Để giỏi tiếng Nhật hơn, tôi nghe tin tức mỗi ngày.",
                vocabItems: [QuestionVocabNote(word: "ニュース", partOfSpeech: "n", meaning: "Tin tức")],
                isListening: false
            ),
        ]
    }

    // MARK: - TOPIK

    static func topikCoreFlashcards(language: AppLanguage) -> [NotebookItem] {
        let seeds: [(String, String, String, String)] = [
            ("경험", "gyeongheom", "Kinh nghiệm / Experience", "한국에서 공부한 경험이 있습니다."),
            ("노력하다", "noryeokhada", "Nỗ lực / Make an effort", "목표를 이루기 위해 매일 노력해요."),
            ("중요하다", "jungyohada", "Quan trọng / Important", "건강 관리가 가장 중요합니다."),
            ("해결하다", "haegyeolhada", "Giải quyết / Solve", "문제를 빠르게 해결했습니다."),
            ("환경 보호", "hwangyeong boho", "Bảo vệ môi trường / Environment protection", "환경 보호 캠페인에 참여했어요."),
            ("발표하다", "balpyohada", "Phát biểu, trình bày / Present", "내일 회의에서 결과를 발표합니다."),
            ("늘어나다", "neureonada", "Tăng lên / Increase", "외국인 관광객이 크게 늘어났다."),
            ("유지하다", "yujihada", "Duy trì / Maintain", "집중력을 유지하는 것이 필요해요."),
        ]
        return seeds.enumerated().map { idx, item in
            NotebookItem(
                id: "topik-fc-\(idx)",
                course: .topik,
                kind: .vocab,
                title: item.0,
                reading: item.1,
                meaning: item.2,
                example: item.3,
                createdAt: Date()
            )
        }
    }

    static func topikQuestions(level: String, kind: PracticeKindItem, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        let pool = allTOPIKSeedQuestions(level: level, language: language)
        let filtered = pool.filter { $0.isListening == kind.isListening }
        return repeatSlice(filtered.isEmpty ? pool : filtered, count: count, prefix: kind.id)
    }

    static func topikExamQuestions(level: String, count: Int, language: AppLanguage) -> [UnifiedQuestion] {
        return repeatSlice(allTOPIKSeedQuestions(level: level, language: language), count: count, prefix: "exam-\(level)")
    }

    private static func allTOPIKSeedQuestions(level: String, language: AppLanguage) -> [UnifiedQuestion] {
        let isVi = language == .vi
        return [
            UnifiedQuestion(
                id: "topik-q1", course: .topik, level: level, sectionName: "Listening", kindId: "110001",
                stem: isVi ? "Nghe hội thoại và chọn câu trả lời phù hợp:" : "Listen and select the natural response:",
                passage: nil,
                listeningScript: "지민 씨, 오늘 오후에 시간이 있어요? 같이 도서관에 갈까요?",
                audioURL: nil,
                options: ["네, 좋아요. 2시에 도서관 앞에서 만나요.", "아니요, 어제 이미 갔다 왔어요.", "도서관은 집에서 아주 가까워요.", "오늘 날씨가 정말 따뜻하네요."],
                correctIndex: 0,
                explanation: isVi ? "Câu hỏi rủ đi thư viện chiều nay → đáp lại đồng ý và hẹn giờ gặp." : "Accepting an invitation to go to the library this afternoon.",
                evidenceExcerpt: "같이 도서관에 갈까요?", ruleCardId: nil,
                translation: "Jimin à, chiều nay có rảnh không? Cùng đi thư viện nhé?",
                vocabItems: [QuestionVocabNote(word: "도서관", partOfSpeech: "n", meaning: "Thư viện")],
                isListening: true
            ),
            UnifiedQuestion(
                id: "topik-q2", course: .topik, level: level, sectionName: "Reading", kindId: "210001",
                stem: "날씨가 추워져서 따뜻한 차를 (        ) 싶습니다.",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["마시고", "읽고", "입고", "신고"],
                correctIndex: 0,
                explanation: isVi ? "차 (trà) đi với động từ 마시다 (uống) → 마시고 싶습니다." : "차 (tea) collocates with 마시다 (to drink).",
                evidenceExcerpt: "따뜻한 차를 마시고 싶습니다", ruleCardId: nil,
                translation: "Vì trời trở lạnh nên tôi muốn uống một tách trà ấm.",
                vocabItems: [QuestionVocabNote(word: "따뜻하다", partOfSpeech: "adj", meaning: "Ấm áp")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "topik-q3", course: .topik, level: level, sectionName: "Reading", kindId: "210002",
                stem: isVi ? "Chọn ý chính đúng với nội dung thông báo:" : "Choose the statement matching the notice:",
                passage: "한국어 말하기 대회 안내: 일시 11월 20일 오후 2시 / 장소: 서울 문화센터 대강당 / 신청 마감: 11월 10일까지 이메일 접수.",
                listeningScript: nil, audioURL: nil,
                options: ["Hạn chót đăng ký qua email là 10/11", "Cuộc thi diễn ra vào buổi sáng", "Đăng ký trực tiếp tại hội trường", "Thí sinh thi viết luận vào 20/11"],
                correctIndex: 0,
                explanation: isVi ? "신청 마감: 11월 10일까지 이메일 접수 = hạn nộp đơn qua email đến 10/11." : "Email registration deadline is November 10.",
                evidenceExcerpt: "11월 10일까지 이메일 접수", ruleCardId: nil,
                translation: "Thông báo cuộc thi nói tiếng Hàn: 14h ngày 20/11, hạn đăng ký email 10/11.",
                vocabItems: [QuestionVocabNote(word: "신청 마감", partOfSpeech: "n", meaning: "Hạn chót đăng ký")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "topik-q4", course: .topik, level: level, sectionName: "Writing", kindId: "310001",
                stem: "요즘 전자책을 이용하는 사람들이 점점 (        ).",
                passage: nil, listeningScript: nil, audioURL: nil,
                options: ["늘어나고 있다", "줄어들고 싶었다", "만들기로 했다", "도착할 것이다"],
                correctIndex: 0,
                explanation: isVi ? "점점 (dần dần) + 늘어나고 있다 (đang tăng lên) chuẩn văn viết TOPIK II." : "점점 늘어나고 있다 (gradually increasing) is natural TOPIK writing style.",
                evidenceExcerpt: "점점 늘어나고 있다", ruleCardId: nil,
                translation: "Gần đây số người sử dụng sách điện tử đang ngày càng tăng lên.",
                vocabItems: [QuestionVocabNote(word: "전자책", partOfSpeech: "n", meaning: "Sách điện tử")],
                isListening: false
            ),
            UnifiedQuestion(
                id: "topik-q5", course: .topik, level: level, sectionName: "Listening", kindId: "110002",
                stem: isVi ? "Hai người đang nói chuyện ở đâu?" : "Where are the two speakers talking?",
                passage: nil,
                listeningScript: "이 셔츠 다른 색깔도 있나요? 네, 손님. 흰색하고 파란색이 있습니다. 한번 입어 보시겠어요?",
                audioURL: nil,
                options: ["Cửa hàng quần áo", "Hiệu thuốc", "Bưu điện", "Nhà hàng"],
                correctIndex: 0,
                explanation: isVi ? "셔츠 (áo sơ mi), 다른 색깔 (màu khác), 입어 보다 (mặc thử) → cửa hàng quần áo." : "Shirt colors + try on = clothing store.",
                evidenceExcerpt: "셔츠 · 입어 보시겠어요?", ruleCardId: nil,
                translation: "Chiếc áo sơ mi này có màu khác không? Dạ có màu trắng và xanh dương, quý khách thử mặc xem ạ.",
                vocabItems: [QuestionVocabNote(word: "색깔", partOfSpeech: "n", meaning: "Màu sắc")],
                isListening: true
            ),
        ]
    }

    private static func repeatSlice(_ pool: [UnifiedQuestion], count: Int, prefix: String) -> [UnifiedQuestion] {
        guard !pool.isEmpty, count > 0 else { return [] }
        var result: [UnifiedQuestion] = []
        for i in 0..<count {
            let base = pool[i % pool.count]
            result.append(
                UnifiedQuestion(
                    id: "\(prefix)-\(i)-\(base.id)",
                    course: base.course,
                    level: base.level,
                    sectionName: base.sectionName,
                    kindId: base.kindId,
                    stem: base.stem,
                    passage: base.passage,
                    listeningScript: base.listeningScript,
                    audioURL: base.audioURL,
                    options: base.options,
                    correctIndex: base.correctIndex,
                    explanation: base.explanation,
                    evidenceExcerpt: base.evidenceExcerpt,
                    ruleCardId: base.ruleCardId,
                    translation: base.translation,
                    vocabItems: base.vocabItems,
                    isListening: base.isListening
                )
            )
        }
        return result
    }
}
