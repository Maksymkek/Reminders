//
//  SmartQueryPick.swift
//  Reminders
//
//  Created by Максим Грищенков on 03.10.2025.
//
internal import Combine
import SwiftUI

protocol OptionPickable : ObservableObject & SmartQueryBuilder{
    var selectedOptionIndex: Int { get set}
    var pickerOptions: [String] { get }
    var selectedOption: String { get set}
   // func updateSelectedBuilders(selectedBuilders: Binding<Array<any OptionPickable>>)
}

extension OptionPickable{
    var selectedOption: String {
        get{
            return pickerOptions[selectedOptionIndex]
        }
        
        set{
            if let index = pickerOptions.firstIndex(of: newValue){
                selectedOptionIndex = index
               
            }
        }
     }
    
}
