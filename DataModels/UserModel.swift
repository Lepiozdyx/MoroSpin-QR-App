import SwiftData
import Foundation

@Model
class UserModel {
    var id = UUID()
    
    var dateCreated = Date()
    var didActivateBonus: Bool
    
    var freeSpins: Int
    var activatedBonuses: Int
    var eventScannet: Int
    var points: Int
    
    var name: String
    var photoData: Data?
    
    init(id: UUID = UUID(), dateCreated: Date = Date(), didActivateBonus: Bool, freeSpins: Int, activatedBonuses: Int, eventScannet: Int, points: Int, name: String, photoData: Data? = nil) {
        self.id = id
        self.dateCreated = dateCreated
        self.didActivateBonus = didActivateBonus
        self.freeSpins = freeSpins
        self.activatedBonuses = activatedBonuses
        self.eventScannet = eventScannet
        self.points = points
        self.name = name
        self.photoData = photoData
    }
}
