//
//  DateQueryPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 04.10.2025.
//
import SwiftUI

struct DateQueryPicker : FilterQueryPicker {
    @ObservedObject var state : DateQueryState
    private var dateFormatter : DateFormatter {
        get {
            let f = DateFormatter()
            f.dateStyle = .short
            return f
        }
    }
    
    @State private var isFromDateShown : Bool = false
    @State private var isToDateShown : Bool = false
    @State private var isRelativeRangeShown : Bool = false

    
    var body : some View {
        
            LabelPicker(labelOptionPickable: state)
        
        
        if ["on date", "before date", "after date"].contains(
            state.selectedOption
        )
         {
            DatePicker(
                "",
                selection: $state.selectedDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical).listRowInsets(.vertical,0)
        }
        if state.selectedOption == "specified range" {
            Button(action: {
                withAnimation{
                    isFromDateShown.toggle()
                    isToDateShown = false
                }
            }){
                
                HStack{
                    Text("From")
                    Spacer()
                    Text(dateFormatter.string(from: state.selectedRange.start))
                        .foregroundStyle(.secondary)
                }
            }.tint(.primary)
            if(isFromDateShown){
                DatePicker(
                    "",
                    selection: $state.selectedRange.start,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical).listRowInsets(.vertical,0)
            }
            Button(action: {
                withAnimation{
                    isToDateShown.toggle()
                    isFromDateShown = false
                }
            }){
                
                HStack{
                    Text("To")
                    Spacer()
                    Text(dateFormatter.string(from: state.selectedRange.end))
                        .foregroundStyle(.secondary)
                }
            }.tint(.primary)
            if(isToDateShown){
                DatePicker(
                    "",
                    selection: $state.selectedRange.end,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical).listRowInsets(.vertical,0)
            }
        }
        if state.selectedOption == "relative range"{
            Button(action: {
                withAnimation{
                    isToDateShown.toggle()
                    isFromDateShown = false
                }
            }){
                
                HStack{
                    Text("From")
                    Spacer()
                    Text(
                        state.relativeRangeDescription
                    )
                        .foregroundStyle(.secondary)
                }
            }.tint(.primary)
            HStack{
                Picker("",selection: $state.relativeRange.direction){
                    ForEach(RelativeDirection.allCases, id: \.self ){ direction in
                        Text(direction.rawValue).tag(direction)
                    }
                }.pickerStyle(.wheel)
                    .clipShape(.rect.offset(x: -22))
                    .padding(.trailing, -50)
                Picker("",selection: $state.relativeRange.amount){
                    ForEach(1..<1000, id: \.self ){ number in
                        Text(number.description)
                            .tag(number)
                            
                    }
                }.pickerStyle(.wheel).padding(.horizontal, -30).clipShape(.rect.offset(x: -20)).clipShape(.rect.offset(x: 20))
                    
                Picker("",selection: $state.relativeRange.timeSpaceRange){
                    ForEach(TimeSpaceRange.allCases, id: \.self ){ timeSpaceRange in
                        Text(timeSpaceRange.rawValue).tag(timeSpaceRange)
                    }
                }.pickerStyle(.wheel).clipShape(.rect.offset(x: 22))
                    .padding(.leading, -50)
                    
            }.listRowInsets(.vertical,0)
        }
       
    }
}

#Preview {
    var state = DateQueryState()
    NavigationStack {
        ZStack{
            Form{
                DateQueryPicker(state: state)
            }.animation(.linear, value: state.selectedOptionIndex)
        }
    }
}
