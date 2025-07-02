//
//  RecurrenceRuleBuilder.swift
//  Reminders
//
//  Created by Максим Грищенков on 15.09.2025.
//

import SwiftUI

protocol RecurrenceRuleBuilder {
    func buildRecurrenceRule(_ state : RecurrenceRuleState)
}
