//
//  FileDirectory.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/5.
//

import Foundation

/// 文件路径结构体
/// 表示一个目录的信息，包括路径、文件数量、大小和类型
struct FileDirectory {
    // MARK: - 静态属性
    
    /// 共享实例：Zima 备份文件夹
    /// 预定义的 Zima 备份文件夹实例
    static var zimaBackupFolder: FileDirectory {
        FileDirectory(
            fullDirectoryName: "media/Zima HD/Backup",
            fileNumbers: 0,
            sizeByMB: 0,
            category: .zima,
            availableSpaceByGB: 30
        )
    }
    
    // MARK: - Properties
    
    /// 完整的目录路径名
    let fullDirectoryName: String
    
    /// 目录中的文件数量
    let fileNumbers: Int
    
    /// 目录的大小，单位为兆字节（MB）
    let sizeByMB: Double
    
    /// 目录的类型（本地或 Zima）
    let category: Category
    
    /// 可用空间，单位为千兆字节（GB）（可选）
    let availableSpaceByGB: Double?
    
    // MARK: - 计算属性
    
    /// 路径标题
    /// 取 fullDirectoryName 路径尾部的名称
    /// 例如："Users/me/Desktop/Folder" 的 "Folder"
    var title: String {
        // 从完整路径中提取最后一个路径组件作为标题
        let pathComponents = fullDirectoryName.split(separator: "/")
        return String(pathComponents.last ?? "")
    }
    
    // MARK: - Enum
    
    /// 目录类型枚举
    enum Category {
        /// 本地类型
        case local
        
        /// Zima 类型
        case zima
        
        /// 根据类型返回对应的文本标签（计算属性）
        var labelText: String {
            switch self {
            case .local:
                return "Local"
            case .zima:
                return "Zima"
            }
        }
    }
}

