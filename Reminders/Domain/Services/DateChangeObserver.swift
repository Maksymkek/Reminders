//
//  DateListenter.swift
//  Reminders
//
//  Created by Максим Грищенков on 28.07.2025.
//

import Foundation
/// A class that observes changes in the date and notifies when the date changes.
class DateChangeObserver {
    private var timer: Timer?
    private var lastDate: Date = Date()

    var onDateChanged: ((Date) -> Void)?

    init() {
        startMonitoring()
    }

    private func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] timer in
            guard let self = self else { return }

            let now = Date()
             Task { @MainActor in
                if !Calendar.current.isDate(now, inSameDayAs:  self.lastDate) {
                    self.lastDate = now
                    self.onDateChanged?(now)
                    
                }
            }
        }
    }

    deinit {
        DispatchQueue.main.sync {
            timer?.invalidate()
        }
    }
}
