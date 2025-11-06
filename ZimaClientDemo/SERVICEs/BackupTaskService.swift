//
//  BackupTaskService.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import Foundation

/// 备份任务服务类
/// 负责管理备份任务的数据和提供模拟的后端接口
class BackupTaskService {
    // MARK: - Singleton
    
    /// 全局共享 Singleton 实例
    static let shared = BackupTaskService()
    
    // MARK: - Static Properties
    
    /// 备份速度区间（MB/s）
    static let backupSpeedRange: ClosedRange<Double> = 20...100
    
    /// 后端的备份任务信息（模拟）
    /// 包含所有备份任务的初始数据
    static let fakeBackupTasks: [BackupTask] = [
        // 示例任务 1
        BackupTask(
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
                fileNumbers: 0,
                sizeByMB: 0,
                category: .zima,
                availableSpaceByGB: 30
            ),
            status: .ongoing,
            doesRetainFileVersion: false,
            speedByMBperSec: 50.0
        ),
        // 可以根据需要添加更多示例任务
    ]
    
    // MARK: - Private Properties
    
    /// 跟踪每个任务的状态信息
    /// Key: taskID (UUID), Value: (currentSpeed: Double, destinationSize: Double, destinationFiles: Int, lastUpdateTime: Date)
    private var taskStateStore: [UUID: (currentSpeed: Double, destinationSize: Double, destinationFiles: Int, lastUpdateTime: Date)] = [:]
    
    // MARK: - Initialization
    
    /// 私有初始化方法，确保只能通过 shared 实例访问
    private init() {
        // 初始化任务状态存储
        initializeTaskStates()
    }
    
    // MARK: - Private Methods
    
    /// 初始化任务状态存储
    private func initializeTaskStates() {
        for task in Self.fakeBackupTasks {
            let taskID = task.taskID
            // 存储初始状态
            taskStateStore[taskID] = (
                currentSpeed: task.speedByMBperSec,
                destinationSize: task.destination.sizeByMB,
                destinationFiles: task.destination.fileNumbers,
                lastUpdateTime: Date()
            )
        }
    }
    
    // MARK: - Public Methods
    
    /// 从后端获取备份任务信息（模拟）
    /// 处理传入的任务，计算、更改其状态、备份速度、目标路径大小、目标路径文件数等属性
    /// 每次获取信息时，都在合理范围内随机调整 fakeBackupTasks 中的元素的 speedByMBperSec 值，
    /// 且根据刷新间隔，计算出新的任务的备份进度。从而模拟出一个备份速度（在合理区间内）不断变化、
    /// 目标路径的大小和文件数量也随着备份而增加，并最终变为 completed 状态的过程。
    /// - Parameters:
    ///   - task: 备份任务（引用，会被修改）
    ///   - refreshInterval: 刷新间隔（秒）
    func getFakeBackupTaskDynamicInfo(task: inout BackupTask, refreshInterval: TimeInterval) {
        let taskID = task.taskID
        
        // 查找对应的初始任务（用于获取初始大小和文件数）
        // 如果找不到初始任务（比如新创建的任务），则使用传入的任务本身作为初始任务
        let initialTask = Self.fakeBackupTasks.first(where: { $0.taskID == taskID }) ?? task
        
        // 获取当前状态
        // 如果状态存储中没有该任务，则初始化状态（使用任务的当前值）
        var currentState = taskStateStore[taskID] ?? (
            currentSpeed: task.speedByMBperSec,
            destinationSize: task.destination.sizeByMB,
            destinationFiles: task.destination.fileNumbers,
            lastUpdateTime: Date()
        )
        
        // 如果这是新任务，保存初始状态到存储中
        if taskStateStore[taskID] == nil {
            taskStateStore[taskID] = currentState
        }
        
        let now = Date()
        let timeElapsed = now.timeIntervalSince(currentState.lastUpdateTime)
        
        // 如果时间间隔足够，更新状态
        if timeElapsed >= refreshInterval {
            // 随机调整速度（在合理范围内）
            let speedVariation = Double.random(in: -10...10) // 速度变化范围
            let newSpeed = max(Self.backupSpeedRange.lowerBound,
                              min(Self.backupSpeedRange.upperBound,
                                  currentState.currentSpeed + speedVariation))
            
            // 计算本次备份的数据量（MB）
            let dataBackedUp = newSpeed * refreshInterval
            
            // 从初始任务获取初始大小和文件数
            let initialSize = initialTask.source.sizeByMB
            let initialFiles = initialTask.source.fileNumbers
            
            // 更新目标路径的大小和文件数
            let currentDestinationSize = currentState.destinationSize
            let currentDestinationFiles = currentState.destinationFiles
            
            // 计算备份进度（0.0 到 1.0）
            let progress = initialSize > 0 ? currentDestinationSize / initialSize : 0.0
            
            // 如果进度还未完成，继续增加
            if progress < 1.0 {
                // 计算本次应该增加的大小和文件数
                let remainingSize = initialSize - currentDestinationSize
                let sizeToAdd = min(dataBackedUp, remainingSize)
                
                // 计算文件数增量（按比例增加）
                let remainingFiles = initialFiles - currentDestinationFiles
                let filesToAdd: Int
                if remainingSize > 0 {
                    // 按数据量比例计算文件数增量
                    filesToAdd = max(1, Int(Double(remainingFiles) * (sizeToAdd / remainingSize)))
                } else {
                    // 如果剩余大小为 0，不再增加文件数
                    filesToAdd = 0
                }
                
                // 更新状态
                let newDestinationSize = min(currentDestinationSize + sizeToAdd, initialSize)
                let newDestinationFiles = min(currentDestinationFiles + filesToAdd, initialFiles)
                
                currentState = (
                    currentSpeed: newSpeed,
                    destinationSize: newDestinationSize,
                    destinationFiles: newDestinationFiles,
                    lastUpdateTime: now
                )
                
                // 保存更新后的状态
                taskStateStore[taskID] = currentState
            }
        }
        
        // 判断是否完成
        let initialSize = initialTask.source.sizeByMB
        let isCompleted = currentState.destinationSize >= initialSize * 0.99 // 99% 即视为完成
        
        // 更新传入的任务对象
        // 更新速度
        task.speedByMBperSec = currentState.currentSpeed
        
        // 更新目标路径
        task.destination = FileDirectory(
            fullDirectoryName: task.destination.fullDirectoryName,
            fileNumbers: currentState.destinationFiles,
            sizeByMB: currentState.destinationSize,
            category: task.destination.category,
            availableSpaceByGB: task.destination.availableSpaceByGB // 保持原有的可用空间信息
        )
        
        // 如果任务已完成，更新状态为 completed
        if isCompleted {
            task.status = .completed
        }
    }
}

