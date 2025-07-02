//
//  ReccurenceRuleMapper.swift
//  Reminders
//
//  Created by Максим Грищенков on 10.08.2025.
//

import Foundation

actor DataMapper{
    static func mapObjectToData<T : Encodable>(_ object: T) -> Data? {
        try? JSONEncoder().encode(object)
    }
    
    static func mapObjectFromData<T : Decodable>(_ data: Data, as type: T.Type) -> T? {
        try? JSONDecoder().decode(T.self, from: data)
    }
}

