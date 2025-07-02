//
//  SmartQuery.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.08.2025.
//

import Foundation
import SwiftData

enum FilterQuery: Codable {
    case tags(TagRule)
    case date(DateRule)
    case time(TimeRule)
  //  case location(LocationRule)
    case lists(ListRule)
    case special(SpecialRule)
}

enum TagRule: Codable {
    case off
    case anyTag
    case allSelectedTags([PersistentIdentifier])
    case anySelectedTags([PersistentIdentifier])
    case noTags
}

enum SpecialRule: String, Codable{
    case completed = "Completed"
}

enum DateRule: Codable {
    case off
    case any
    case today
    case onDate(Date)
    case beforeDate(Date)
    case afterDate(Date)
    case specifiedRange(Date, Date)
    case relativeRange(RelativeDirection,Int, TimeSpaceRange)
}

enum TimeRule: Codable {
    case off
    case any
    case morning
    case afternoon
    case evening
    case night
    case noTime
}
enum RelativeDirection : String, Codable, CaseIterable{
    case inTheNext = "In the Next"
    case inThePast = "In the Past"
}
enum TimeSpaceRange: String, Codable , CaseIterable{
    case hours
    case days
    case weeks
    case months
    case years
}

enum LocationRule: Codable {
    case off
    case noLocation
    case specific
}

enum ListRule: Codable {
    case off
    case include([String])
    case exclude([String])
}
