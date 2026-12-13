
import SwiftUI

private enum Palette {
    static let bg = Color(red: 0.035, green: 0.025, blue: 0.03)
    static let panel = Color(red: 0.105, green: 0.045, blue: 0.06)
    static let wine = Color(red: 0.30, green: 0.035, blue: 0.085)
    static let gold = Color(red: 0.82, green: 0.64, blue: 0.38)
    static let cream = Color(red: 0.96, green: 0.90, blue: 0.80)
    static let muted = Color(red: 0.68, green: 0.59, blue: 0.53)
}
enum AppTab: String, CaseIterable {
    case home = "Главная", study = "Изучение", practice = "Проверка", progress = "Прогресс"
    var symbol: String {
        switch self { case .home: "house.fill"; case .study: "books.vertical"; case .practice: "pencil.and.list.clipboard"; case .progress: "chart.bar.xaxis" }
    }
}
struct ContentView: View {
    @State private var tab: AppTab = .home
    @State private var data = StudyDataStore.load()
    @State private var known = Set<String>()
    @State private var completedTests = 0
    @State private var correctTotal = 0
    @State private var reaction: Reaction?
    var body: some View {
        TabView(selection: $tab) {
            HomeView(data: data, knownCount: known.count, onSelect: { tab = $0 }).tag(AppTab.home)
                .tabItem { Label(AppTab.home.rawValue, systemImage: AppTab.home.symbol) }
            StudyHubView(data: data, onReaction: { reaction = $0 }).tag(AppTab.study)
                .tabItem { Label(AppTab.study.rawValue, systemImage: AppTab.study.symbol) }
            PracticeHubView(data: data, onReaction: { reaction = $0 }, onComplete: { completedTests += 1; correctTotal += $0 }).tag(AppTab.practice)
                .tabItem { Label(AppTab.practice.rawValue, systemImage: AppTab.practice.symbol) }
            ProgressViewScreen(known: known.count, tests: completedTests, correct: correctTotal).tag(AppTab.progress)
                .tabItem { Label(AppTab.progress.rawValue, systemImage: AppTab.progress.symbol) }
        }
        .tint(Palette.gold)
        .background(Palette.bg)
        .overlay {
            if let reaction {
                ReactionOverlay(reaction: reaction) { self.reaction = nil }
                    .transition(.opacity.combined(with: .scale))
                    .zIndex(5)
            }
        }
        .preferredColorScheme(.dark)
    }
}
struct LuxuryBackground: View {
    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            RadialGradient(colors: [Palette.wine.opacity(0.55), .clear], center: .topTrailing, startRadius: 8, endRadius: 420).ignoresSafeArea()
        }
    }
}
struct GoldTitle: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 28, weight: .regular, design: .serif)).foregroundStyle(Palette.cream)
            if let subtitle { Text(subtitle.uppercased()).font(.system(size: 9, weight: .semibold, design: .rounded)).tracking(2.2).foregroundStyle(Palette.gold) }
        }
    }
}
struct LuxuryCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16).background(LinearGradient(colors: [Palette.panel, Palette.panel.opacity(0.78)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.gold.opacity(0.32), lineWidth: 0.8))
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
struct HomeView: View {
    let data: StudyData; let knownCount: Int; let onSelect: (AppTab)->Void
    private let modules: [(String,String,String,AppTab)] = [
        ("Просто изучение","Читай Устав по разделам","book.closed",.study),
        ("Заучивание консультации","Карточки и воспроизведение","rectangle.stack",.study),
        ("Тесты по консультации 1","Отдельная проверка знаний","checkmark.seal",.practice),
        ("Практические задачи","Случайные условия и решения","function",.practice),
        ("Лица","ФИО по фотографиям","person.crop.rectangle",.study),
        ("Кроссворды","Термины в игровой форме","square.grid.3x3",.practice)
    ]
    var body: some View {
        NavigationStack {
            ZStack { LuxuryBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack { VStack(alignment:.leading,spacing:4) {
                            Text("УСТАВ | ВМС").font(.system(size: 13,weight:.bold,design:.rounded)).tracking(2.8).foregroundStyle(Palette.gold)
                            Text("Твоя личная академия").font(.system(size: 30,weight:.regular,design:.serif)).foregroundStyle(Palette.cream)
                        }; Spacer(); Image(systemName:"laurel.leading").font(.system(size:30)).foregroundStyle(Palette.gold) }
                        LuxuryCard {
                            HStack(alignment:.center) {
                                VStack(alignment:.leading,spacing:6) {
                                    Text("ТВОЙ ПРОГРЕСС").font(.caption2.weight(.bold)).tracking(1.5).foregroundStyle(Palette.gold)
                                    Text("\(knownCount)").font(.system(size:36,design:.serif)).foregroundStyle(Palette.cream)
                                    Text("отмечено для повторения").font(.caption).foregroundStyle(Palette.muted)
                                }
                                Spacer()
                                ZStack { Circle().stroke(Palette.gold.opacity(0.2),lineWidth:7); Circle().trim(from:0,to:min(1,Double(knownCount)/Double(max(1,data.quotes.count)))).stroke(Palette.gold,style:StrokeStyle(lineWidth:7,lineCap:.round)).rotationEffect(.degrees(-90)); Text("\(Int(Double(knownCount)/Double(max(1,data.quotes.count))*100))%").font(.system(.headline,design:.serif)).foregroundStyle(Palette.cream) }.frame(width:76,height:76)
                            }
                        }
                        GoldTitle(title:"Учебная библиотека",subtitle:"выбери направление")
                        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:12) {
                            ForEach(modules,id:\.0) { item in
                                Button { onSelect(item.3) } label: {
                                    VStack(alignment:.leading,spacing:11) {
                                        Image(systemName:item.2).font(.system(size:23)).foregroundStyle(Palette.gold)
                                        Text(item.0).font(.system(size:16,weight:.medium,design:.serif)).foregroundStyle(Palette.cream).multilineTextAlignment(.leading)
                                        Text(item.1).font(.system(size:11)).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                                    }.frame(maxWidth:.infinity,minHeight:116,alignment:.leading).padding(14).background(Palette.panel).clipShape(RoundedRectangle(cornerRadius:17)).overlay(RoundedRectangle(cornerRadius:17).stroke(Palette.gold.opacity(0.25)))
                                }.buttonStyle(.plain)
                            }
                        }
                        HStack(spacing:10) { Text("🐈").font(.system(size:27)); VStack(alignment:.leading,spacing:3) { Text("Академический настрой").font(.system(.headline,design:.serif)).foregroundStyle(Palette.cream); Text("Даже пять минут сегодня — уже победа.").font(.caption).foregroundStyle(Palette.muted) } }
                            .padding(14).frame(maxWidth:.infinity,alignment:.leading).background(Palette.wine.opacity(0.55)).clipShape(RoundedRectangle(cornerRadius:16))
                    }.padding(18)
                }
            }.toolbar(.hidden,for:.navigationBar)
        }
    }
}
struct StudyHubView: View {
    let data: StudyData; let onReaction:(Reaction)->Void
    var body: some View {
        NavigationStack {
            ZStack { LuxuryBackground(); List {
                Section { NavigationLink("Полный Устав · 14 разделов",destination:SectionListView(data:data)); NavigationLink("Заучивание консультации 1",destination:ConsultationFlashView(cards:data.consultation1,onReaction:onReaction)); NavigationLink("Формулировки Устава · 217",destination:QuoteListView(quotes:data.quotes)) }
                Section("Отдельные блоки") { NavigationLink("Лица · письменная проверка",destination:FacesView(cards:data.consultation1.filter{($0.imgFile ?? "").isEmpty == false},onReaction:onReaction)) }
            }.scrollContentBackground(.hidden).background(Palette.bg).navigationTitle("Изучение").foregroundStyle(Palette.cream) }
        }
    }
}
struct SectionListView: View {
    let data: StudyData
    var body: some View { List { ForEach(Array(data.sections.enumerated()),id:\.offset) { i,s in NavigationLink { QuoteListView(quotes:data.quotes.filter{$0.sec==i+1},title:"Раздел \(i+1)") } label: { Text("\(i+1). \(s)").foregroundStyle(Palette.cream) } } }.scrollContentBackground(.hidden).background(Palette.bg).navigationTitle("Полный Устав") }
}
struct QuoteListView: View {
    let quotes:[Quote]; var title="Формулировки"
    var body: some View { List(quotes) { q in VStack(alignment:.leading,spacing:7) { Text(q.ref).font(.caption.bold()).foregroundStyle(Palette.gold); Text(q.t).foregroundStyle(Palette.cream).font(.system(.body,design:.serif)) } .padding(.vertical,6) }.scrollContentBackground(.hidden).background(Palette.bg).navigationTitle(title) }
}
struct ConsultationFlashView: View {
    let cards:[ConsultationCard]; let onReaction:(Reaction)->Void
    @State private var index=0; @State private var reveal=false; @State private var answer=""
    var body: some View {
        ZStack { LuxuryBackground(); VStack(spacing:18) {
            if cards.indices.contains(index) {
                HStack { Text("КАРТОЧКА \(index+1) / \(cards.count)").font(.caption.bold()).tracking(1.3).foregroundStyle(Palette.gold); Spacer(); Text(cards[index].c).font(.caption).foregroundStyle(Palette.muted) }
                ProgressView(value:Double(index+1),total:Double(max(1,cards.count))).tint(Palette.gold)
                VStack(spacing:20) {
                    Text(cards[index].q).font(.system(size:25,design:.serif)).foregroundStyle(Color(red:0.19,green:0.12,blue:0.09)).multilineTextAlignment(.center)
                    if reveal { Text(cards[index].a).font(.system(size:17,design:.serif)).foregroundStyle(Color(red:0.19,green:0.12,blue:0.09)).multilineTextAlignment(.leading) }
                    Button(reveal ? "Скрыть ответ":"Показать ответ") { withAnimation(.spring){reveal.toggle()} }.buttonStyle(.borderedProminent).tint(Palette.wine)
                }.frame(maxWidth:.infinity,minHeight:300).padding(22).background(Color(red:0.91,green:0.82,blue:0.69)).clipShape(RoundedRectangle(cornerRadius:24)).overlay(RoundedRectangle(cornerRadius:24).stroke(Palette.gold,lineWidth:2))
                HStack { Button("Повторить") { onReaction(.wrong); next() }.buttonStyle(.bordered).tint(Palette.gold); Spacer(); Button("Знаю ✓") { onReaction(.correct); next() }.buttonStyle(.borderedProminent).tint(Palette.wine) }
            }
            Spacer()
        }.padding(18) }
        .navigationTitle("Заучивание консультации").navigationBarTitleDisplayMode(.inline)
    }
    func next(){ index=(index+1)%max(1,cards.count); reveal=false }
}
struct FacesView: View {
    let cards:[ConsultationCard]; let onReaction:(Reaction)->Void
    @State private var index=0; @State private var typed=""
    var body: some View {
        VStack(spacing:14) {
            if cards.indices.contains(index) {
                Text(cards[index].q).font(.title2).foregroundStyle(Palette.cream)
                TextField("Введи ФИО и должность",text:$typed).textFieldStyle(.roundedBorder)
                Button("Проверить") { let ok=normalize(typed)==normalize(cards[index].a); onReaction(ok ? .correct:.wrong) }.buttonStyle(.borderedProminent).tint(Palette.wine)
                Button("Следующее лицо") { index=(index+1)%max(1,cards.count); typed="" }.tint(Palette.gold)
            } else { Text("Фотографии лиц пока не добавлены в этот раздел базы.") }
        }.padding().background(Palette.bg).navigationTitle("Лица")
    }
}
func normalize(_ s:String)->String { s.lowercased().replacingOccurrences(of:"ё",with:"е").components(separatedBy:CharacterSet.alphanumerics.inverted).filter{!$0.isEmpty}.joined(separator:" ") }
struct PracticeHubView: View {
    let data:StudyData; let onReaction:(Reaction)->Void; let onComplete:(Int)->Void
    var body: some View {
        NavigationStack {
            ZStack { LuxuryBackground(); List {
                Section("Отдельные проверки") {
                    NavigationLink("Тесты по Консультации 1",destination:QuizSetupView(cards:data.consultation1,onReaction:onReaction,onComplete:onComplete))
                    NavigationLink("Практические задачи",destination:TaskQuizView(tasks:data.bank,onReaction:onReaction,onComplete:onComplete))
                    NavigationLink("Кроссворд",destination:CrosswordView(cards:data.consultation1))
                }
            }.scrollContentBackground(.hidden).background(Palette.bg).navigationTitle("Проверка") }
        }
    }
}
struct QuizSetupView: View {
    let cards:[ConsultationCard]; let onReaction:(Reaction)->Void; let onComplete:(Int)->Void
    @State private var count=10
    var body: some View { Form { Picker("Количество",selection:$count){ForEach([5,10,15,20,30],id:\.self){Text("\($0)").tag($0)}}; NavigationLink("Сформировать тест") { QuizView(items:Array(cards.shuffled().prefix(count)),onReaction:onReaction,onComplete:onComplete) } }.scrollContentBackground(.hidden).background(Palette.bg).navigationTitle("Тест · Консультация 1") }
}
struct QuizView: View {
    let items:[ConsultationCard]; let onReaction:(Reaction)->Void; let onComplete:(Int)->Void
    @State private var i=0; @State private var typed=""; @State private var feedback:String?
    var body: some View { VStack(alignment:.leading,spacing:15) {
        if items.indices.contains(i) {
            Text("ВОПРОС \(i+1) ИЗ \(items.count)").font(.caption.bold()).foregroundStyle(Palette.gold)
            Text(items[i].q).font(.system(size:24,design:.serif)).foregroundStyle(Palette.cream)
            TextEditor(text:$typed).frame(minHeight:120).scrollContentBackground(.hidden).padding(8).background(.white.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius:14))
            if let feedback { Text(feedback).foregroundStyle(Palette.gold) }
            Button("Проверить ответ") { let ok=normalize(typed)==normalize(items[i].a); onReaction(ok ? .correct:.wrong); feedback=ok ? "Верно! 🐈":"Почти! Правильный ответ: \(items[i].a)" }.buttonStyle(.borderedProminent).tint(Palette.wine)
            Button("Дальше") { if i+1<items.count { i+=1;typed="";feedback=nil } else { onComplete(i+1) } }.tint(Palette.gold)
        }
        Spacer()
    }.padding().background(Palette.bg).navigationTitle("Тест") }
}
struct TaskQuizView: View {
    let tasks:[StudyTask]; let onReaction:(Reaction)->Void; let onComplete:(Int)->Void
    @State private var list:[StudyTask]=[]; @State private var i=0; @State private var typed=""; @State private var result:String?
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            if list.isEmpty { Button("Сформировать тест из 10 задач") { list=Array(tasks.shuffled().prefix(10)) }.buttonStyle(.borderedProminent).tint(Palette.wine) }
            else if list.indices.contains(i) {
                Text("ЗАДАЧА \(i+1) / \(list.count)").foregroundStyle(Palette.gold)
                Text(list[i].q).font(.system(size:21,design:.serif)).foregroundStyle(Palette.cream)
                TextField("Ответ",text:$typed).textFieldStyle(.roundedBorder).keyboardType(.numbersAndPunctuation)
                if let result { Text(result).foregroundStyle(Palette.gold) }
                Button("Проверить") { let ok=normalize(typed)==normalize(list[i].a); onReaction(ok ? .correct:.wrong); result=ok ? "Правильно!":"Ответ: \(list[i].a)" }.buttonStyle(.borderedProminent).tint(Palette.wine)
                Button("Следующая") { i+=1;typed="";result=nil;if i>=list.count { onComplete(i) } }.tint(Palette.gold)
            }
            Spacer()
        }.padding().background(Palette.bg).navigationTitle("Практические задачи")
    }
}
struct CrosswordView: View {
    let cards:[ConsultationCard]
    @State private var answer=""
    var body: some View { VStack(alignment:.leading,spacing:15) { Text("МИНИ-КРОССВОРД").font(.caption.bold()).tracking(2).foregroundStyle(Palette.gold); Text("Восстанови термин по определению").font(.title2).foregroundStyle(Palette.cream); Text(cards.first?.a ?? "Материал консультации").font(.body).foregroundStyle(Palette.cream); TextField("Термин",text:$answer).textFieldStyle(.roundedBorder); Text("Здесь будет интерактивная сетка кроссворда в следующем проходе.").font(.caption).foregroundStyle(Palette.muted); Spacer() }.padding().background(Palette.bg).navigationTitle("Кроссворд") }
}
struct ProgressViewScreen: View {
    let known:Int; let tests:Int; let correct:Int
    var body: some View { ZStack { LuxuryBackground(); VStack(alignment:.leading,spacing:18) { GoldTitle(title:"Твои достижения",subtitle:"личная статистика"); LuxuryCard { Text("Выучено формулировок: \(known)").foregroundStyle(Palette.cream); Text("Пройдено тестов: \(tests)").foregroundStyle(Palette.cream); Text("Верных ответов: \(correct)").foregroundStyle(Palette.cream) }; Spacer() }.padding(18) } }
}
enum Reaction { case correct, wrong }
struct ReactionOverlay: View {
    let reaction:Reaction; let dismiss:()->Void
    var body: some View { ZStack { Color.black.opacity(0.78).ignoresSafeArea(); VStack(spacing:12) {
        Text(reaction == .correct ? "😻":"😾").font(.system(size:82))
        Text(reaction == .correct ? "ВОТ ЭТО УРОВЕНЬ!" : "НУ КАААК ТАК?!").font(.system(size:21,weight:.bold,design:.serif)).foregroundStyle(Palette.gold)
        Text(reaction == .correct ? "Котик гордится тобой" : "Котик требует повторить материал").font(.callout).foregroundStyle(Palette.cream)
        Button("Продолжить",action:dismiss).buttonStyle(.borderedProminent).tint(Palette.wine)
    }.padding(28).background(Palette.panel).clipShape(RoundedRectangle(cornerRadius:24)).overlay(RoundedRectangle(cornerRadius:24).stroke(Palette.gold,lineWidth:1)) } }
}
