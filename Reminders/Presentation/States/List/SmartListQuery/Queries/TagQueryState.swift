//
//  TagQueryState.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//
internal import Combine
import SwiftUI
import SwiftData

class TagQueryState : ObservableObject, SmartQueryLabel, OptionPickable{
    //    var selectedQueryBuilders: Binding<[any SmartQueryBuilder]>

    var title: String = "Tags"

    var imageName: String = "tag.fill"

    var color: Color = .gray

    @Published var selectedOptionIndex: Int = 0
    
    @Published var tagsIdentifiers: [PersistentIdentifier] = []

    var pickerOptions: [String] = ["off", "any tag", "all selected tags", "any selected tags", "no tags"]
    
    @Published var selectedTags: [Tag] = []

    init(_ tagRule: TagRule){
        switch tagRule {
        case .off:
            selectedOptionIndex = 0
        case .anyTag:
            selectedOptionIndex = 1
        case .allSelectedTags(let tags):
            selectedOptionIndex = 2
            tagsIdentifiers = tags
        case .anySelectedTags(let tags):
            selectedOptionIndex = 3
            tagsIdentifiers = tags
        case .noTags:
            selectedOptionIndex = 4
        }
    }
    
    init(){}
    
    func updateTagsIdentifiers(
    ){
        tagsIdentifiers = selectedTags.map { $0.id }
    }
    
    func buildQuery() -> FilterQuery {
        switch (selectedOption){
        case "off":
            return .tags(.off)
        case "any tag":
            return .tags(.anyTag)
        case "all selected tags":
            return .tags(
                .allSelectedTags(selectedTags.map { $0.id })
            )
        case "any selected tags":
            return .tags(
                .anySelectedTags(selectedTags.map { $0.id })
            )
        case "no tags":
            return .tags(.noTags)
        default:
            return .tags(.off)
       
        }
    }

}
