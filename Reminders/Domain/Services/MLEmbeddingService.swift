//  MLEmbeddingService.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.10.2025.
//

import Foundation
import NaturalLanguage
import CoreML
import SwiftData
internal import EventKit


actor ReminderListClassifier {
    private let context: ModelContext
    private let nlModel: NLModel

    init?(
        modelName: String = "PairwiseReminderCategoryModel",
        in bundle: Bundle = .main,
        container: ModelContainer
    ) {
        guard let url = bundle.url(forResource: modelName, withExtension: "mlmodelc") else {
            assertionFailure("Resource \(modelName).mlmodelc not found in bundle")
            return nil
        }
        do {
            let model = try NLModel(contentsOf: url)
            self.nlModel = model
            self.context = ModelContext(container)
        } catch {
            assertionFailure("Failed to load NLModel: \(error)")
            return nil
        }
    }

  
    func updateAILists(ekReminder: EKReminder) async throws {
        let aiLists = try context.fetch(FetchDescriptor<ReminderAIList>())
        let probsForCategories = nlModel.predictedLabelHypotheses(
            for: ekReminder.title ?? "",
            maximumCount: 3
        )
        for list in aiLists{
            let labelRawValue = list.label.rawValue
            if let probability =  probsForCategories[labelRawValue], probability >= 0.5{
                if !list.remindersId.contains(ekReminder.calendarItemIdentifier){
                    list.remindersId.append(ekReminder.calendarItemIdentifier)
                }
                break
            }
                let index = list.remindersId
                    .firstIndex(of: ekReminder.calendarItemIdentifier)
            if index != nil {
                list.remindersId.remove(at: index!)
            }
            
        }
        
    }

    func updateAIList(_ label: AIListLabel) async throws -> [String] {
        let reminders = try context.fetch(FetchDescriptor<Reminder>(
            predicate: #Predicate<Reminder> { $0.isCompleted == false }
        ))
        let remindersTitles: [String] = reminders.map { $0.title }
        var iterator : Int = 0
        let probs: [[String : Double]] = nlModel
            .predictedLabelHypotheses(
                forTokens: remindersTitles,
                maximumCount: 3
            )
        let res = probs.compactMap{
                dict in
                let probability: Double? = dict[label.rawValue]
                if probability != nil && probability! >= 0.5 {
                    iterator += 1
                    return reminders[iterator - 1].calendarItemIdentifier
                }
                iterator += 1
                return nil
            }
        return res
    }
}
