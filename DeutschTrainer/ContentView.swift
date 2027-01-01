import SwiftUI

struct Vocabulary: Identifiable, Codable {
    let id: UUID
    let german: String
    let chinese: String
    let article: String?

    init(german: String, chinese: String, article: String? = nil) {
        self.id = UUID()
        self.german = german
        self.chinese = chinese
        self.article = article
    }
}

struct QuizQuestion {
    let prompt: String
    let answer: String
    let choices: [String]
    let explanation: String
}

struct ContentView: View {
    @AppStorage("savedWords") private var savedWordsData = Data()
    @State private var selectedTab = 0
    @State private var questionIndex = 0
    @State private var selectedAnswer: String?
    @State private var score = 0

    private let questions = [
        QuizQuestion(prompt: "Was bedeutet „öffnen“?", answer: "打开", choices: ["关闭", "打开", "坐下", "来"], explanation: "öffnen = 打开；反义词：schließen"),
        QuizQuestion(prompt: "Was ist das Gegenteil von „kommen“?", answer: "gehen", choices: ["bleiben", "gehen", "sehen", "machen"], explanation: "kommen ↔ gehen"),
        QuizQuestion(prompt: "Was bedeutet „der Freund“?", answer: "朋友；男朋友", choices: ["朋友；男朋友", "家庭", "老师", "孩子"], explanation: "der Freund, die Freunde")
    ]

    private var savedWords: [Vocabulary] {
        (try? JSONDecoder().decode([Vocabulary].self, from: savedWordsData)) ?? []
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Deutsch Trainer")
                            .font(.largeTitle.bold())
                        Text("Deutsch Schritt für Schritt lernen")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                        GroupBox("学习内容") {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("A1–B2 德语练习", systemImage: "checkmark.circle")
                                Label("词汇与中文释义", systemImage: "character.book.closed")
                                Label("德语发音朗读", systemImage: "speaker.wave.2")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Button {
                            selectedTab = 1
                        } label: {
                            Label("开始练习", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
                .navigationTitle("首页")
            }
            .tabItem { Label("首页", systemImage: "house") }
            .tag(0)

            NavigationStack {
                VStack(spacing: 20) {
                    if questions.indices.contains(questionIndex) {
                        Text("第 \(questionIndex + 1) / \(questions.count) 题")
                            .foregroundStyle(.secondary)
                        Text(questions[questionIndex].prompt)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                        ForEach(questions[questionIndex].choices, id: \.self) { choice in
                            Button {
                                guard selectedAnswer == nil else { return }
                                selectedAnswer = choice
                                if choice == questions[questionIndex].answer { score += 1 }
                            } label: {
                                HStack {
                                    Text(choice)
                                    Spacer()
                                    if selectedAnswer == choice {
                                        Image(systemName: choice == questions[questionIndex].answer ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                        if let selectedAnswer {
                            Text(selectedAnswer == questions[questionIndex].answer ? "正确！" : "再记一下")
                                .font(.headline)
                            Text(questions[questionIndex].explanation)
                                .foregroundStyle(.secondary)
                            Button(questionIndex == questions.count - 1 ? "重新开始" : "下一题") {
                                if questionIndex == questions.count - 1 {
                                    questionIndex = 0
                                    score = 0
                                } else {
                                    questionIndex += 1
                                }
                                self.selectedAnswer = nil
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    Spacer()
                }
                .padding()
                .navigationTitle("练习")
            }
            .tabItem { Label("练习", systemImage: "pencil.and.list.clipboard") }
            .tag(1)

            NavigationStack {
                List(savedWords) { word in
                    VStack(alignment: .leading, spacing: 4) {
                        Text([word.article, word.german].compactMap { $0 }.joined(separator: " "))
                            .font(.headline)
                        Text(word.chinese)
                            .foregroundStyle(.secondary)
                    }
                }
                .overlay {
                    if savedWords.isEmpty {
                        ContentUnavailableView("词汇本为空", systemImage: "books.vertical", description: Text("后续版本可在练习中收藏单词。"))
                    }
                }
                .navigationTitle("词汇本")
            }
            .tabItem { Label("词汇本", systemImage: "book") }
            .tag(2)

            NavigationStack {
                List {
                    Section("常见反义词") {
                        LabeledContent("A1", value: "öffnen ↔ schließen")
                        LabeledContent("A2", value: "kommen ↔ gehen")
                        LabeledContent("A3", value: "sitzen ↔ stehen")
                    }
                    Section("学习工具") {
                        LabeledContent("发音", value: "使用 iPhone 德语语音")
                        LabeledContent("等级", value: "A1 · A2 · B1 · B2")
                    }
                }
                .navigationTitle("工具")
            }
            .tabItem { Label("工具", systemImage: "wrench.and.screwdriver") }
            .tag(3)
        }
    }
}
