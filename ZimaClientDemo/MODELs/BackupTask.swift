//
//  BackupTask.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/5.
//

import Foundation

/// 备份任务结构体
/// 表示一个备份任务的信息，包括来源、目标、状态等
struct BackupTask: Identifiable {
    // MARK: - Properties
    
    /// 任务的唯一标识符
    let taskID: UUID
    
    /// Identifiable 协议要求：使用 taskID 作为 id
    var id: UUID { taskID }
    
    /// 备份的来源路径
    let source: FileDirectory
    
    /// 备份的目标路径
    var destination: FileDirectory
    
    /// 备份任务的状态
    var status: Status
    
    /// 是否保留文件版本（默认为 true）
    var doesRetainFileVersion: Bool = true
    
    /// 备份速度，单位为兆字节每秒（MB/s）
    var speedByMBperSec: Double
    
    // MARK: - Status Enum
    
    /// 备份任务状态枚举
    enum Status {
        /// 任务已完成
        case completed
        
        /// 任务正在进行中
        case ongoing
        
        /// 任务已暂停
        case paused
        
        /// 任务已取消
        case canceled
    }
    
    // MARK: - Computed Properties
    
    /// 任务的标题
    /// 通过 source.title 获取来源路径的标题
    /// 例如，如果 source.fullDirectoryName 是 "Users/me/Desktop/Folder"，则 title 为 "Folder"
    var title: String {
        // 直接使用 source 的 title 计算属性
        return source.title
    }
    
    /// 速度的文字描述
    /// 包含速度值和单位，并保留一位小数
    /// 例如："32.3 MB/s"
    var speedText: String {
        return String(format: "%.1f MB/s", speedByMBperSec)
    }
    
    // MARK: - Methods
    
    /// 更新任务信息
    /// 如果任务状态为 ongoing，则调用 BackupTaskService.getFakeBackupTaskDynamicInfo() 来更新任务的状态、备份速度、目标路径大小、目标路径文件数等属性
    /// - Parameter refreshInterval: 刷新间隔（秒）
    mutating func updateTaskInfo(refreshInterval: TimeInterval) {
        // 只有当任务状态为 ongoing 时，才更新任务信息
        guard status == .ongoing else {
            return
        }
        
        // 调用服务获取最新的动态信息并更新任务
        BackupTaskService.shared.getFakeBackupTaskDynamicInfo(task: &self, refreshInterval: refreshInterval)
    }
}

