//
//  ListScreen.swift
//  Reminders
//
//  Created by Максим Грищенков on 25.08.2025.
//

import SwiftUI
internal import EventKit

struct ListScreen <Content: View> : View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var syncService: EventKitSyncService
    @State private var isShowingReminderForm: Bool = false
    private var tintColor: Color
    var title: String
    var list: ReminderList?

    @ViewBuilder var content: () -> Content

    init(  title: String, tintColor: Color,
           list: ReminderList? = nil,
           @ViewBuilder content: @escaping () -> Content) {
        self.tintColor =  tintColor.ensuredReadable()
        self.content = content
        self.list = list
        self.title = title
    }
    
    var body: some View {
        
        ZStack {
            NavigationControllerAccessor(
                viewWillAppear: { nav in
                    nav.navigationBar.largeTitleTextAttributes = [
                        .foregroundColor: UIColor(tintColor)
                    ]
                    nav.navigationBar.titleTextAttributes = [.foregroundColor:UIColor(tintColor)]
                },
                viewWillDisappear: { nav in
                    nav.navigationBar.largeTitleTextAttributes = nil
                    nav.navigationBar.titleTextAttributes = nil
                }
            )
            AppColors.background
                .ignoresSafeArea()
            content()

        }
        
        .navigationTitle(title )
        .navigationBarTitleDisplayMode(.large)

        .toolbar {
            
            ToolbarSpacer(.flexible, placement: .bottomBar)
            if list != nil {
                
                ToolbarItem(placement: .bottomBar) {
                    Button("Add", systemImage: "plus") {
                        isShowingReminderForm = true
                        
                    }.buttonStyle(.borderedProminent).tint(tintColor)
                }
            }
            
        }
        .sheet(
            isPresented: $isShowingReminderForm,
        ) {
            FormReminderView(
                reminder: Reminder.getDefaultReminder(),
                ekreminder: EKReminder(
                    eventStore: syncService.eventStore
                ),
                list: list!)
        }

    }

}

#Preview {
    
    return NavigationStack {
        ListScreen(title: "My List", tintColor : AppColors.listBlue){
            Text("Test")
        }
    }
}
