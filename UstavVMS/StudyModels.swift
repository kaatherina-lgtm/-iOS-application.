
import Foundation

struct StudyData: Decodable {
    let sections: [String]
    let quotes: [Quote]
    let bank: [StudyTask]
    let consultation1: [ConsultationCard]
    let photos: [PhotoRecord]?
}
struct Quote: Decodable, Identifiable {
    var id: String { "\(ref)-\(sec)" }
    let ref: String
    let src: String?
    let t: String
    let sec: Int
}
struct StudyTask: Decodable, Identifiable {
    let id: String
    let sec: Int
    let kind: String?
    let q: String
    let a: String
    let ref: String?
    let src: String?
    let explain: String?
}
struct ConsultationCard: Decodable, Identifiable {
    var id: String { "\(c)|\(q)" }
    let c: String
    let q: String
    let a: String
    let imgFile: String?
}
struct PhotoRecord: Decodable, Identifiable {
    var id: String { imgFile ?? title ?? UUID().uuidString }
    let imgFile: String?
    let title: String?
}
enum StudyDataStore {
    static func load() -> StudyData {
        guard let url = Bundle.main.url(forResource: "content", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(StudyData.self, from: data) else {
            return StudyData(sections: [], quotes: [], bank: [], consultation1: [], photos: [])
        }
        return decoded
    }
}
