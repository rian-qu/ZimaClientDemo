//
//  BackupStarterView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// 备份发起视图
/// 用于创建新的备份任务，包括选择来源文件夹和目标文件夹
struct BackupStarterView: View {
    // MARK: - Properties
    
    /// 任务列表（双向绑定）
    @Binding var backupTasks: [BackupTask]
    
    /// 所选来源路径（可选，本地状态）
    @State private var selectedSource: FileDirectory?
    
    /// 环境变量：用于 dismiss 界面
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            // 顶部：引导文字 + 退出按钮
            headerSection
            
            // SourceBlockView：来源文件夹选择
            SourceBlockView(selectedSource: $selectedSource)
            
            // DestinationBlockView：目标文件夹显示
            DestinationBlockView(selectedDestination: .zimaBackupFolder)
            
            Spacer()
            
            // 底部：开始按钮
            startButtonSection
        }
        .padding(32)
        .frame(width: 600, height: 600)
    }
    
    // MARK: - Subviews
    
    /// 顶部区域：引导文字 + 退出按钮
    private var headerSection: some View {
        HStack {
            // 引导文字
            Text("Add backup folder")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Spacer()
            
            // 退出按钮
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "xmark")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .frame(width: 28, height: 28)
                    .background(
                        Circle()
                            .fill(.quaternary)
                    )
            }
            .buttonStyle(.plain)
        }
    }
    
    /// 底部区域：开始按钮
    private var startButtonSection: some View {
        HStack {
            Spacer()
            
            // 开始按钮
            // 只有当 selectedSource 不为空时才启用
            LabelButton(
                labelText: "Start",
                style: .prominent
            ) {
                createBackupTask()
                dismiss()
            }
            .disabled(selectedSource == nil)
            .opacity(selectedSource == nil ? 0.5 : 1.0)
        }
    }
    
    // MARK: - Methods
    
    /// 创建备份任务
    /// 基于 selectedSource 和 FileDirectory.zimaBackupFolder，创建一个新的 BackupTask 并添加入 backupTasks 中
    private func createBackupTask() {
        // 确保 selectedSource 不为空
        guard let source = selectedSource else {
            return
        }
        
        // 构建目标路径：zimaBackupFolder 的路径 + "/" + source 的 title
        // 例如："media/Zima HD/Backup" + "/" + "Holidays" = "media/Zima HD/Backup/Holidays"
        let zimaBackupPath = FileDirectory.zimaBackupFolder.fullDirectoryName
        let destinationPath = "\(zimaBackupPath)/\(source.title)"
        
        // 创建目标 FileDirectory
        let destination = FileDirectory(
            fullDirectoryName: destinationPath,
            fileNumbers: 0,
            sizeByMB: 0,
            category: .zima,
            availableSpaceByGB: FileDirectory.zimaBackupFolder.availableSpaceByGB
        )
        
        // 创建新的备份任务
        let newTask = BackupTask(
            taskID: UUID(),
            source: source,
            destination: destination,
            status: .ongoing,
            speedByMBperSec: Double.random(in: 20...100) // 随机初始速度
        )
        
        // 将新任务添加到任务列表中
        backupTasks.append(newTask)
    }
}

// MARK: - Preview

#Preview {
    BackupStarterView(backupTasks: .constant([]))
}

