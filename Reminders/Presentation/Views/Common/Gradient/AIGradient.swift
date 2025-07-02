//
//  AIGradient.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.11.2025.
//

import SwiftUI

func getAIGradient() -> AngularGradient{
   return  AngularGradient(
        gradient: Gradient(colors: [
            .red, .pink, .purple, .blue, .green, .yellow, .orange, .red,
        ]),
        center: .center
    )
}
