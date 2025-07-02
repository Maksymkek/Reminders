//
//  CustomList.swift
//  Reminders
//
//  Created by Максим Грищенков on 19.07.2025.
//

import SwiftUI

struct CustomList<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        LazyVStack (spacing: 0){
            content()
        }.padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background { Rectangle().fill(AppColors.listBackground) }.cornerRadius(24)
    }
}
#Preview {
    ZStack {
        Color.blue.ignoresSafeArea()
        CustomList {
           
            Text("Hello World!")
            Image(systemName: "star.fill")
        }.padding(.horizontal, 16)
    }
}
