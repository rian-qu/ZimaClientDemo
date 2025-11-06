//
//  BackupTaskView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI
import Combine

/// 备份任务视图
/// 显示备份任务的完整信息，包括头部、路径信息和底部操作栏
struct BackupTaskView: View {
    // MARK: - Properties
    
    /// 备份任务（双向绑定）
    @Binding var task: BackupTask
    
    /// 信息刷新间隔（秒）
    /// 每隔这个时间间隔，会从后端获取最新的任务信息并更新视图
    static let infoRefreshInterval: TimeInterval = 0.5
    
    /// 是否显示详情（私有状态）
    /// 控制是否展开显示任务的详细信息
    @State private var showDetails: Bool = true
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 16) {
            // 上部：头部视图
            HeaderBlockView(
                taskStatus: task.status,
                title: task.title,
                speedText: task.speedText,
                showDetails: $showDetails
            )
            
            // 中部：路径信息视图（横向并排）
            if showDetails {
                HStack(spacing: 16) {
                    // 左侧：来源路径信息
                    DirectoryInfoView(
                        fileDirectory: task.source,
                        isSource: true
                    )
                    
                    // 右侧：目标路径信息
                    DirectoryInfoView(
                        fileDirectory: task.destination,
                        isSource: false
                    )
                }
                
                if task.status == .ongoing || task.status == .paused {
                    // 下部：底部操作栏视图
                    // 通过 Binding 直接操作任务状态
                    FooterBlockView(
                        doesRetainFileVersion: $task.doesRetainFileVersion,
                        taskStatus: $task.status
                    )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.background)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.separator, lineWidth: 0.5) // 0.5 细的边框
                }
//                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
        .onReceive(timerPublisher) { _ in
            // 定时器触发时，调用 task.updateTaskInfo 方法更新任务信息
            // 只有当任务状态为 ongoing 时才更新
            if task.status == .ongoing {
                task.updateTaskInfo(refreshInterval: Self.infoRefreshInterval)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    /// 定时器发布者（计算属性，事件源）
    /// 每 infoRefreshInterval 发布事件，用于定期更新任务信息
    /// 使用 autoconnect() 自动连接，当有订阅者时会自动开始发布
    private var timerPublisher: Publishers.Autoconnect<Timer.TimerPublisher> {
        Timer.publish(every: Self.infoRefreshInterval, on: .main, in: .common)
            .autoconnect()
    }
}

// MARK: - Preview

#Preview("进行中的备份任务") {
    // 创建一个进行中的备份任务用于预览
    @Previewable @State var task = BackupTask(
        taskID: UUID(),
        source: FileDirectory(
            fullDirectoryName: "/Users/vicky/Desktop/Holiday",
            fileNumbers: 150,
            sizeByMB: 988,
            category: .local,
            availableSpaceByGB: nil
        ),
        destination: FileDirectory(
            fullDirectoryName: "/Users/vicky/Documents/Backup",
            fileNumbers: 45,
            sizeByMB: 320,
            category: .zima,
            availableSpaceByGB: 30
        ),
        status: .ongoing,
        doesRetainFileVersion: true,
        speedByMBperSec: 38.4
    )
    
    return BackupTaskView(task: $task)
        .padding()
        .frame(width: 800)
}

#Preview("已完成的备份任务") {
    // 创建一个已完成的备份任务用于预览
    @Previewable @State var task = BackupTask(
        taskID: UUID(),
        source: FileDirectory(
            fullDirectoryName: "/Users/vicky/Desktop/Documents",
            fileNumbers: 200,
            sizeByMB: 1200,
            category: .local,
            availableSpaceByGB: nil
        ),
        destination: FileDirectory(
            fullDirectoryName: "/Users/vicky/Documents/Backup/Documents",
            fileNumbers: 200,
            sizeByMB: 1200,
            category: .zima,
            availableSpaceByGB: 30
        ),
        status: .completed,
        doesRetainFileVersion: false,
        speedByMBperSec: 0
    )
    
    return BackupTaskView(task: $task)
        .padding()
        .frame(width: 800)
}

#Preview("已暂停的备份任务") {
    // 创建一个已暂停的备份任务用于预览
    @Previewable @State var task = BackupTask(
        taskID: UUID(),
        source: FileDirectory(
            fullDirectoryName: "/Users/vicky/Desktop/Photos",
            fileNumbers: 500,
            sizeByMB: 2500,
            category: .local,
            availableSpaceByGB: nil
        ),
        destination: FileDirectory(
            fullDirectoryName: "/Users/vicky/Documents/Backup/Photos",
            fileNumbers: 150,
            sizeByMB: 800,
            category: .zima,
            availableSpaceByGB: 30
        ),
        status: .paused,
        doesRetainFileVersion: true,
        speedByMBperSec: 0
    )
    
    return BackupTaskView(task: $task)
        .padding()
        .frame(width: 800)
}
