import Foundation

struct Place: Decodable, Identifiable {
    let id: String
    let name: String
    let address: String
    let coordinates: Coordinates
    var phone: String?
    var openingHours: [String]?
    var categories: [String]?
    
    struct Coordinates: Decodable {
        let lon: Double
        let lat: Double
    }
}

struct ApiResponse: Decodable {
    let features: [Feature]
    
    struct Feature: Decodable {
        let properties: Properties
        
        struct Properties: Decodable {
            let place_id: String
            let name: String
            let formatted: String
            let lon: Double
            let lat: Double
        }
    }
}

struct PlaceDetailsResponse: Decodable {
    let features: [DetailFeature]

    struct DetailFeature: Decodable {
        let properties: DetailProperties
    }

    struct DetailProperties: Decodable {
        let place_id: String
        let categories: [String]?
        let contact: Contact?
        let opening_hours: OpeningHours?
    }

    struct Contact: Decodable {
        let phone: String?
    }

    struct OpeningHours: Decodable {
        let weekday_text: [String]?
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let _ = try? container.decode(String.self) {
                self.weekday_text = nil
                return
            }
            if let dict = try? container.decode([String: [String]].self) {
                self.weekday_text = dict["weekday_text"]
                return
            }
            self.weekday_text = nil
        }
    }
}
