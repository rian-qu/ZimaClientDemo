import SwiftUI

/// BackupTaskView 的头部视图扩展
/// 将 HeaderBlockView 作为 BackupTaskView 的嵌套类型
extension BackupTaskView {
    /// 头部视图组件
    /// 显示任务标题、状态、速度和详情切换按钮
    struct HeaderBlockView: View {
        // MARK: - Properties
        
        /// 备份任务的状态
        let taskStatus: BackupTask.Status
        
        /// 标题
        let title: String
        
        /// 备份速度文本
        let speedText: String
        
        /// 是否显示详情（双向绑定）
        @Binding var showDetails: Bool
        
        var body: some View {
            HStack(alignment: .center, spacing: 16) {
                
                RoundedSquareWithSymbolView(
                    taskStatus: taskStatus
                )
                
                VStack(alignment: .leading) {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    HStack {
                        
                        RoundedLabelView(
                            text: taskStatusText,
                            textColor: taskStatus == .completed ? .green : (taskStatus == .canceled ? .red : .primary)
                        )
                        
                        // 速度
                        if taskStatus == .ongoing {
                            RoundedLabelView(
                                text: speedText,
                                textColor: .primary
                            )
                        }
                    }
                }
                
                Spacer()
                
                Button(action: {
                    // 点击按钮时，显示详情状态取反，并添加动画效果
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        showDetails.toggle()
                    }
                }) {
                    Image(systemName: showDetails ? "chevron.left" : "chevron.down")
                        .font(.body)
                        .fontWeight(.medium)
                        .frame(width: 28, height: 32)
                        .background {
                            Circle()
                                .foregroundStyle(.background)
                        }
                }
                .buttonStyle(.plain)
            }  // HStack
            .frame(height: 52)
            
        }  // body
        
        // 计算属性
        
        /// 根据状态返回对应的状态文本（计算属性）
        private var taskStatusText: String {
            switch taskStatus {
            case .completed:
                return "Completed"
            case .ongoing:
                return "Backing up..."
            case .paused:
                return "Paused"
            case .canceled:
                return "Canceled"
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 预览 1: 已完成状态
        BackupTaskView.HeaderBlockView(
            taskStatus: .completed,
            title: "Backup",
            speedText: "100.0 MB/s",
            showDetails: .constant(false)
        )
        
        // 预览 2: 进行中状态
        BackupTaskView.HeaderBlockView(
            taskStatus: .ongoing,
            title: "Documents",
            speedText: "32.5 MB/s",
            showDetails: .constant(false)
        )
        
        // 预览 3: 已暂停状态
        BackupTaskView.HeaderBlockView(
            taskStatus: .paused,
            title: "Photos",
            speedText: "0.0 MB/s",
            showDetails: .constant(true)
        )
    }
    .padding()
}
