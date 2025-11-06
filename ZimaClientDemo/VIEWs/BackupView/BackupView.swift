//
//  BackupView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// 备份视图
/// 显示备份任务列表，包括添加按钮和任务列表
struct BackupView: View {
    // MARK: - Properties
    
    /// 是否显示备份发起视图（Sheet）
    @State private var showBackupStaterSheet: Bool = false
    
    /// 备份任务列表
    @State private var backupTasks: [BackupTask] = []
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 上方：界面标题 + 添加按钮
            headerSection
            
            // 下方：BackupTaskView 列表
            taskListSection
        }
        .backgroundStyle(.background.secondary)
        // 隐藏窗口和工具栏之间的分隔线
        .toolbarBackground(.hidden, for: .windowToolbar)
        
        .sheet(isPresented: $showBackupStaterSheet) {
            // 备份发起视图（Sheet）
            BackupStarterView(backupTasks: $backupTasks)
        }
    }
    
    // MARK: - Subviews
    
    /// 顶部区域：界面标题 + 添加按钮
    private var headerSection: some View {
        HStack {
            // 界面标题
            Text("Backup")
                .font(.largeTitle)
                .foregroundColor(.primary)
            
            Spacer()
            
            // 添加按钮
            // 点击则 showBackupStaterSheet = true
            Button(action: {
                showBackupStaterSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.blue)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 20)
    }
    
    /// 任务列表区域
    private var taskListSection: some View {
        Group {
            if backupTasks.isEmpty {
                // 如果任务列表为空，显示提示文字
                VStack {
                    Spacer()
                    Text("Click + to add a backup task.")
                        .font(.callout)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 24)
            } else {
                // 如果任务列表不为空，显示任务列表
                ScrollView {
                    VStack(spacing: 16) {
                        // 遍历备份任务列表，每个任务使用 BackupTaskView 显示
                        // 使用反转的索引，使后添加的任务显示在上面
                        ForEach(backupTasks.indices.reversed(), id: \.self) { index in
                            BackupTaskView(task: $backupTasks[index])
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .padding(.top, 8)
                }  // ScrollView
            }
        }
    }
}

// MARK: - Preview

#Preview {
    BackupView()
        .frame(width: 800, height: 600)
}

