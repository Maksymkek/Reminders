//
//  CompactReminderView.swift
//  Reminders
//
//  Created by Максим Грищенков on 26.08.2025.
//

import SwiftUI
internal import EventKit
import SwiftData


struct CompactReminderView: View {
    @EnvironmentObject private var syncService: EventKitSyncService
     private var reminder: Reminder
    @Environment(\.modelContext) private var context
    @State private var showDetails: Bool = false
    @State private var tint: Color
    @State private var dateColor: Color
    
    init(reminder: Reminder, tint: Color = .blue) {
        self.reminder = reminder
        self.tint = tint
        if let dueDate = reminder.dueDate{
            self.dateColor = dueDate < Date.now ? .red : .secondary
        }
        else{
            self.dateColor = .secondary
        }
       
    }
    
    var body: some View {
        
        HStack(spacing: 16) {
            AnimatedCheckBoxView(
                isChecked: reminder.isCompleted,
                color: tint,
                size: 20,
                onCheckedChange: {
                    check in
                    Task{
                        try await syncService.completeReminder(reminder)
                    }
                }
            )
            VStack(alignment: .leading){
                Text(reminder.ekReminder?.title ?? "Debug Title")
                    .font(.system(size: 20,weight: .medium))
                    .foregroundStyle(reminder.isCompleted ? .secondary : .primary)
                HStack {
                    Text(
                        reminder.ekReminder?.dueDateComponents?.date?.formatted(date: .abbreviated, time: .shortened) ?? ""
                    )
                    if !reminder.isCompleted &&
                        !(reminder.ekReminder?.recurrenceRules?.isEmpty ?? false)
                     {
                        HStack (spacing: 4){
                            Image(systemName: "repeat").font(.system(size: 12))
                            Text(
                                reminder.ekReminder?.recurrenceRules?.last?.stringValue ?? "No repeat"
                            )
                        }}
                }
                .lineLimit(1)
                .font(.system(size: 14))
                .foregroundStyle(
                    dateColor
                )
            }
            Spacer()
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true ){
            Button(role: .destructive)
            {
                do{
                   // try .deleteReminder(context: context)
                }
                catch{
                    print("Failed to delete reminder: \(error)")
                }
            }
            label:{
                Label("Delete", systemImage: "trash")}
            
            Button
            {
                showDetails.toggle()
            }
            label:{
                Label("Info", systemImage: "info")}
        }
        .sheet(isPresented: $showDetails){
            
            if let ekreminder = reminder.ekReminder{
                
                if let list = syncService.getListByIdentifier(
                    reminder.calendarIdentifier
                ){
                    
                       
                    
                    FormReminderView(
                        reminder: getReminder(
                            ekIdentifier: ekreminder
                                .calendarItemIdentifier) ?? reminder,
                        ekreminder: ekreminder,
                        list: list
                    )
                }
            }
            EmptyView()
        }
        
        
       
    }
    
    func getReminder(ekIdentifier : String) -> Reminder?{
        
        let reminder = try? context.fetch(FetchDescriptor<Reminder>(
            predicate: #Predicate{
                $0.calendarItemIdentifier == ekIdentifier
            }
        )).first
        return reminder
    }
}

#Preview {
    var reminder = Reminder.getDefaultReminder()
    //reminder.dueDate = Date.now.addingTimeInterval(-3600)
    reminder.isCompleted = true
    return List{
        CompactReminderView(
            reminder:
                reminder
            
        )
    }
}
