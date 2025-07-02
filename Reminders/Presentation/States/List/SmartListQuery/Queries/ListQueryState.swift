//
//  ListQueryState.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//

internal import Combine
import SwiftUI
import SwiftData

class ListQueryState:  SmartQueryLabel,  OptionPickable{
    var title: String = "Lists"

    var imageName: String = "list.bullet"

    var color: Color = .teal

    @Published var selectedOptionIndex: Int = 0
    
    @Published var listsIdentifiers: [String] = []

    var pickerOptions: [String] = ["off","include", "exclude"]
        
    init(_ list: ListRule) {
        switch list {
        case .off:
            selectedOptionIndex = 0
        case .include(let lists):
            selectedOptionIndex = 1
            listsIdentifiers = lists
        case .exclude(let lists):
            selectedOptionIndex = 2
            listsIdentifiers = lists
        }
    }
    
    init(){}
    
    
    func buildQuery() -> FilterQuery {
        switch (selectedOption){
        case "off":
            return .lists(.off)
        case "include":
            return .lists(.include(listsIdentifiers))
        case "exclude":
            return .lists(.exclude(listsIdentifiers))
        default:
            return .lists(.off)
        }
    }
    
}
