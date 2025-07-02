//
//  AnimatedCheckBoxView.swift
//  Reminders
//
//  Created by Максим Грищенков on 27.08.2025.
//

import SwiftUI

struct AnimatedCheckBoxView: View {

    @State private var isPressed: Bool = false
    @State private var isTicking: Bool = false
    @State private var tickTimer: Timer?
    @State private var countdown: Int = 3
    
    @State var isChecked: Bool
    var color: Color
    var size: CGFloat = 24
    var onCheckedChange: ((Bool) -> Void)

    var body: some View {
        Button(action: {
            handleTap()
        }) {
            ZStack {
                Circle()
                    .stroke(lineWidth: 2)
                    .foregroundColor(isPressed || isChecked ? color : .gray)
                    .frame(width: size, height: size)
                if isTicking {
                    Text("\(countdown)")
                        .font(.system(size: size - 5, weight: .semibold))
                        .foregroundColor(color)
                        .frame(width: size, height: size)
                }

                if  isChecked {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: size, weight: .medium))
                        .foregroundColor(color)
                        .frame(width: size, height: size)
                        .transition(.opacity.combined(with: .scale))
                }
            }.scaleEffect(isPressed ? 1.2 : 1.0)
        }
        .buttonStyle(.plain)
        .onDisappear {
            tickTimer?.invalidate()
        }
    }
    
    private func handleTap() {
            if isChecked {
                return
            }
            
            if isTicking {
                cancelTicking()
                return
            }
            
            startTicking()
        }
        
        private func startTicking() {
            withAnimation(.easeInOut(duration: 0.2)) {
                isPressed = true
            }
            
            isTicking = true
            countdown = 3
            
            tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                withAnimation(.easeOut(duration: 0.1)) {
                    DispatchQueue.main.async {
                        countdown -= 1
                        if countdown <= 0 {
                            completeTicking()
                        }
                    }
                }
            }
        }
        
        private func completeTicking() {
            tickTimer?.invalidate()
            tickTimer = nil
            
            withAnimation(.easeOut(duration: 0.3)) {
                isTicking = false
                isPressed = false
                isChecked = true
                onCheckedChange(isChecked)
            }
        }
        
        private func cancelTicking() {
            tickTimer?.invalidate()
            tickTimer = nil
            
            withAnimation(.easeOut(duration: 0.2)) {
                isTicking = false
                isPressed = false
            }
        }
        
        private func toggleChecked() {
            withAnimation(.easeInOut(duration: 0.2)) {
                isChecked.toggle()
                onCheckedChange(isChecked)
            }
        }

}

#Preview {
    AnimatedCheckBoxView(isChecked:false, color: .blue, size: 40, onCheckedChange: { check in})
}
