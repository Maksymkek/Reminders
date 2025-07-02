//
//  FiltersView.swift
//  Reminders
//
//  Created by Максим Грищенков on 28.09.2025.
//

import SwiftUI

struct SmartQueryPickerView: View {
    @ObservedObject var state: SmartListQueryState
    var dateQueryPicker: DateQueryPicker
    var timeQueryPicker: TimeQueryPicker
    var tagQueryPicker: TagQueryPicker
    var listQueryPicker: ListQueryPicker

    @State private var filters: [AnyView] = []

    init(state: SmartListQueryState) {
        self.state = state
        self.dateQueryPicker = DateQueryPicker(state: state.dateQueryState)
        self.timeQueryPicker = TimeQueryPicker(state: state.timeQueryState)
        self.tagQueryPicker = TagQueryPicker(state: state.tagQueryState)
        self.listQueryPicker = ListQueryPicker(state: state.listQueryState)

    }

    var body: some View {
        Form {
            FlowLayout(alignment: .leading, spacing: 5) {
                Text("Include reminders matching")
                Picker("", selection: $state.matchingRule) {
                    Text("all").tag(MatchingRule.all)
                    Text("any").tag(MatchingRule.any)
                }
                .labelsHidden().buttonStyle(
                    .bordered
                )
                Text("filters")
            }.font(.body)
                .lineLimit(1)
                .listRowInsets(.vertical,10)
            if !state.isSelectedFiltersEmpty(){
                Section("Selected Filters") {
                    if isFilterEnabled(dateQueryPicker) { dateQueryPicker }
                    if isFilterEnabled(timeQueryPicker) { timeQueryPicker }
                    if isFilterEnabled(tagQueryPicker) { tagQueryPicker }
                    if isFilterEnabled(listQueryPicker) { listQueryPicker }
                    
                }.headerProminence(.increased)
            }
            Section("Select Filters") {
                if !isFilterEnabled(dateQueryPicker) { dateQueryPicker }
                if !isFilterEnabled(timeQueryPicker) { timeQueryPicker }
                if !isFilterEnabled(tagQueryPicker) { tagQueryPicker }
                if !isFilterEnabled(listQueryPicker) { listQueryPicker }
            }.headerProminence(.increased)
        }.animation(.default, value: state.tagQueryState.selectedOptionIndex)
            .animation(
                .default,
                value: state.listQueryState.selectedOptionIndex
            )
            .animation(
                .default,
                value: state.dateQueryState.selectedOptionIndex
            )
            .animation(
                .default,
                value: state.timeQueryState.selectedOptionIndex
            ).contentMargins(.top, 0)

    }

    private func isFilterEnabled(_ filter: any FilterQueryPicker) -> Bool {
        filter.state.selectedOption != "off"
    }

}


#Preview {
    NavigationStack {
        SmartQueryPickerView(state: SmartListQueryState(.all ,[]))
    }
}
