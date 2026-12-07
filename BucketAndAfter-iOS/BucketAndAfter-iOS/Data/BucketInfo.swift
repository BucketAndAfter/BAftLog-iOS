//
//  GetAllList.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 11/2/26.
//

import Foundation
import SwiftData

@Model
class BucketInfo {
    /// Stable tie breaker for records created before `orderIndex` was added.
    var stableID: UUID = UUID()
    var orderIndex: Int = 0
    var isDone : Bool
    var name : String
    var moreInfo : String
    var thoughts : String
    var date : String
    var photos : [Data] = []
    
    init(isDone : Bool, name : String, moreInfo : String, thoughts : String, date : String?) {
        self.isDone = isDone
        self.name = name
        self.moreInfo = moreInfo
        self.thoughts = thoughts
        self.date = date ?? "달성일 미기록"
    }

    /// SwiftData does not guarantee fetch order unless it is explicitly sorted.
    /// Normalize legacy duplicate indices once, then return a stable list order.
    static func fetchInOrder(from context: ModelContext) throws -> [BucketInfo] {
        let items = try context.fetch(FetchDescriptor<BucketInfo>())
        let ordered = items.sorted {
            if $0.orderIndex != $1.orderIndex { return $0.orderIndex < $1.orderIndex }
            return $0.stableID.uuidString < $1.stableID.uuidString
        }

        if ordered.enumerated().contains(where: { $0.element.orderIndex != $0.offset }) {
            for (index, item) in ordered.enumerated() {
                item.orderIndex = index
            }
            try context.save()
        }
        return ordered
    }
}
