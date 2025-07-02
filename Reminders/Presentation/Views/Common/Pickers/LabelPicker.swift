import SwiftUI
internal import Combine

struct LabelPicker<Content: SmartQueryLabel & OptionPickable >: View {
    @ObservedObject var labelOptionPickable: Content
    
    var body: some View {
        HStack {
            ReminderListLabel(
                title: labelOptionPickable.title,
                imageName: labelOptionPickable.imageName,
                color: labelOptionPickable.color
            )
            Spacer()
            Picker("", selection: $labelOptionPickable.selectedOption) {
                ForEach(labelOptionPickable.pickerOptions, id: \.self) { option in
                    Text(String(describing: option)).tag(option)
                }
            }
            .tint(.secondary)
        }
    }
}
