//
//  FilterQueryPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 06.10.2025.
//

import SwiftUI

protocol FilterQueryPicker: View {
    associatedtype FilterQueryType: OptionPickable
    var state: FilterQueryType { get set }
}
