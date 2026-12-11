import Foundation

struct APIEnvelope<Value: Decodable>: Decodable {
    let response: Value
}
