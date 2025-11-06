import SwiftUI


struct HeaderBlockView: View {

    let isCompleted: Bool  // 是否完成

    let title: String  // 标题
    let speedText: String  // 备份速度文本

    @Binding var showDetails: Bool  // 是否显示详情

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
    
            RoundedSquareWithSymbolView(
                symbolName: "checkmark.circle.fill",
                symbolColor: .green
            )

            VStack(alignment: .leading) {
                Text(title)
                    .font(.title)
                
                Spacer()
                
                HStack {
                    RoundedLabelView(
                        text: speedText,
                        textColor: .secondary
                    )
                    RoundedLabelView(
                        text: taskStatusText,
                        textColor: .secondary
                    )
                }
            }
            
            Spacer()

            Button(action: {
                showDetails.toggle() // 点击按钮时，显示详情状态取反
            }) {
                Image(systemName: showDetails ? "chevron.left" : "chevron.down")
                    .font(.headline)
            }
            .buttonStyle(.plain)
        }  // HStack
        .frame(height: 60)
        .padding()
        
        
    }  // body

    // 计算属性

    // 状态文字
    private var taskStatusText: String {
        isCompleted ? "Completed" : "Backing up ..."
    }
}

#Preview {
    HeaderBlockView(
        isCompleted: true,
        title: "Backup",
        speedText: "100 MB/s",
        showDetails: .constant(false)
    )
}
