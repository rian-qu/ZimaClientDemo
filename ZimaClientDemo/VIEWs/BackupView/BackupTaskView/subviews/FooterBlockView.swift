//
//  FooterBlockView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// BackupTaskView 的底部操作栏视图扩展
/// 将 FooterBlockView 作为 BackupTaskView 的嵌套类型
extension BackupTaskView {
    /// 底部操作栏视图
    /// 包含左侧的复选框选项和右侧的操作按钮（Stop 和 Pause）
    struct FooterBlockView: View {
        // MARK: - Properties
        
        /// 是否维持文件版本（双向绑定）
        @Binding var doesRetainFileVersion: Bool
        
        /// 备份任务状态（双向绑定）
        /// 用于直接操作任务的状态
        @Binding var taskStatus: BackupTask.Status
        
        /// 显示问题的 popover（本地状态）
        @State private var showQuestionPopover: Bool = false
        
        // MARK: - Body
        
        var body: some View {
            HStack {
                // 左侧：复选框和问号图标
                leftSection
                
                Spacer()
                
                // 右侧：操作按钮
                rightSection
            }
        }
        
        // MARK: - Subviews
        
        /// 左侧部分：复选框选项和问号帮助按钮
        private var leftSection: some View {
            HStack(spacing: 8) {
                // 复选框
                Toggle("", isOn: $doesRetainFileVersion)
                    .labelsHidden()
                    .toggleStyle(.checkbox)
                
                // 标签文字
                Text("Retain file version")
                    .font(.body)
                    .foregroundColor(.primary)
                
                // 问号帮助按钮
                Button(action: {
                    showQuestionPopover.toggle()
                }) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .fontWeight(.medium)
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showQuestionPopover, arrowEdge: .bottom) {
                    // Popover 内容（可以根据实际需求自定义）
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Retain file version")
                            .font(.headline)
                        Text("When enabled, the backup will preserve the original file versions.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(width: 250)
                }
            }
        }
        
        /// 右侧部分：Stop 和 Pause/Continue 按钮
        private var rightSection: some View {
            HStack(spacing: 8) {
                // Stop 按钮 - 使用 dangerous 样式（红色文字）
                // 点击后将任务状态改为 canceled
                LabelButton(
                    labelText: "Stop",
                    style: .dangerous
                ) {
                    taskStatus = .canceled
                }
                
                // Pause/Continue 按钮 - 使用 subtle 样式（浅灰背景）
                // 根据当前状态动态显示文本和操作
                LabelButton(
                    labelText: pauseButtonText,
                    style: .subtle
                ) {
                    // 如果当前是暂停状态，点击后继续（改为 ongoing）
                    // 如果当前是进行状态，点击后暂停（改为 paused）
                    if taskStatus == .paused {
                        taskStatus = .ongoing
                    } else if taskStatus == .ongoing {
                        taskStatus = .paused
                    }
                }
            }
        }
        
        // MARK: - Computed Properties
        
        /// 暂停按钮的文本（计算属性）
        /// 根据任务状态返回对应的文本
        private var pauseButtonText: String {
            switch taskStatus {
            case .paused:
                // 暂停状态下显示 "Continue"
                return "Continue"
            case .ongoing:
                // 进行状态下显示 "Pause"
                return "Pause"
            default:
                // 其他状态显示 "Pause"
                return "Pause"
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 预览 1: 进行中状态
        BackupTaskView.FooterBlockView(
            doesRetainFileVersion: .constant(true),
            taskStatus: .constant(.ongoing)
        )
        
        // 预览 2: 暂停状态
        BackupTaskView.FooterBlockView(
            doesRetainFileVersion: .constant(false),
            taskStatus: .constant(.paused)
        )
    }
    .frame(width: 800)
    .padding()
}
