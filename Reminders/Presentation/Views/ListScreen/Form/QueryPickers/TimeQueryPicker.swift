//
//  TimeQueryPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 02.10.2025.
//
import SwiftUI

struct TimeQueryPicker : FilterQueryPicker{
    @ObservedObject var state : TimeQueryState
    var body: some View{
        LabelPicker(labelOptionPickable: state)
    }
}

#Preview{
    TimeQueryPicker(state: TimeQueryState())
}
 
