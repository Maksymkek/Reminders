//
//  SmartListQueryState.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//
import Foundation
internal import Combine
import SwiftUI

class SmartListQueryState : ObservableObject{
    private var builders: [any OptionPickable] = []
    @Published var matchingRule : MatchingRule = .all
    @Republished var tagQueryState: TagQueryState = TagQueryState()
    @Republished var dateQueryState: DateQueryState = DateQueryState()
    @Republished var timeQueryState: TimeQueryState = TimeQueryState()
    @Republished var listQueryState: ListQueryState = ListQueryState()

    
    init(
        _ matchingRule: MatchingRule,
        _ selectedQueries: [FilterQuery],
    ) {
        self.matchingRule = matchingRule
        for query in selectedQueries{
            switch query {
            case .tags(let tagRule):
                let tagQueryState: TagQueryState = TagQueryState(tagRule)
                self.tagQueryState = tagQueryState
              //  selectedQueriesBuilder.append(tagQueryState)
            case .date(let dateRule):
                let dateQueryState: DateQueryState = DateQueryState(dateRule)
                self.dateQueryState = dateQueryState
               // selectedQueriesBuilder.append(dateQueryState)
            case .time(let timeRule):
                let timeQueryState: TimeQueryState = TimeQueryState(
                    timeRule,
                )
                self.timeQueryState = timeQueryState
               // selectedQueriesBuilder.append(timeQueryState)
            case .lists(let listRule):
                let listQueryState: ListQueryState = ListQueryState(listRule)
                self.listQueryState = listQueryState
               // selectedQueriesBuilder.append(listQueryState)
            case .special(_):
                continue
            }
        }
        self.builders = [tagQueryState, dateQueryState, timeQueryState, listQueryState]
       
    }
   
    func isSelectedFiltersEmpty() -> Bool {
        var isEmpty = true
        for builder in builders {
            isEmpty = builder.selectedOption == "off"
            if isEmpty == false {
                break
            }
        }
        return isEmpty
    }
    
    func buildQueries() -> [FilterQuery]
    {
        return builders.compactMap {
            if $0.selectedOption != "off" {
                return $0.buildQuery()
            }
            return nil
        }
    }
    
  
}
