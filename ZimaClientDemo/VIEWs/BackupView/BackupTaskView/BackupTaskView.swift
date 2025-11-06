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
    static let infoRefreshInterval: TimeInterval = 0.25
    
    /// 详情展开/收起的过渡动画
    /// 用于统一管理展开和收起时的动画效果
    static let detailsTransition: AnyTransition = .asymmetric(
        insertion: .push(from: .top)
            .combined(with: .opacity)
            .combined(with: .scale),
        removal: .move(edge: .top).animation(.easeOut)
            .combined(with: .opacity.animation(.easeOut(duration: 0.08)))
            .combined(with: .scale)
    )
    
    /// 是否显示详情（私有状态）
    /// 控制是否展开显示任务的详细信息
    @State private var showDetails: Bool = true
    
    /// 定时器发布者
    /// 创建一个 Timer 发布者，每 infoRefreshInterval 秒发布一次事件
    /// .autoconnect() 会在 View 出现时自动启动计时器，在 View 消失时自动取消连接
    @State private var timerPublisher = Timer.publish(every: Self.infoRefreshInterval, on: .main, in: .common).autoconnect()
    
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
                .transition(Self.detailsTransition)
                
                if task.status == .ongoing || task.status == .paused {
                    // 下部：底部操作栏视图
                    // 通过 Binding 直接操作任务状态
                    FooterBlockView(
                        doesRetainFileVersion: $task.doesRetainFileVersion,
                        taskStatus: $task.status
                    )
                    .transition(Self.detailsTransition)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showDetails)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .foregroundStyle(.background)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.separator, lineWidth: 0.5) // 0.5 细的边框
                }
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        
        .onReceive(timerPublisher) { inputTime in
            // 订阅定时器发布者，每次接收到 "tick" 时执行闭包
            // 只有当任务状态为 ongoing 时才更新任务信息
            if task.status == .ongoing {
                task.updateTaskInfo(refreshInterval: Self.infoRefreshInterval)
            }
        }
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
    
        BackupTaskView(task: $task)
            .padding()
            .frame(width: 800, height: 400, alignment: .top)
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
    
    BackupTaskView(task: $task)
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
    
    BackupTaskView(task: $task)
        .padding()
        .frame(width: 800)
}
