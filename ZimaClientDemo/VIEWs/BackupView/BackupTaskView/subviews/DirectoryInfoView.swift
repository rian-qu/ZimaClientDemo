//
//  DirectoryInfoView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/5.
//

import SwiftUI

/// BackupTaskView 的路径信息视图扩展
/// 将 DirectoryInfoView 作为 BackupTaskView 的嵌套类型
extension BackupTaskView {
    /// 路径信息视图组件
    /// 显示文件目录的详细信息，包括路径、大小和文件数量
    struct DirectoryInfoView: View {
        // MARK: - Properties
        
        /// 文件目录
        let fileDirectory: FileDirectory
        
        /// 是否是起点（来源路径）
        let isSource: Bool
        
        // MARK: - Computed Properties
        
        /// 根据 isSource 返回对应的标签文本（计算属性）
        /// - true: "From"
        /// - false: "To"
        var labelText: String {
            isSource ? "From" : "To"
        }
        
        /// 格式化文件大小文本（MB）
        private var sizeText: String {
            String(format: "%.0f MB", fileDirectory.sizeByMB)
        }
        
        /// 格式化文件数量文本
        private var fileCountText: String {
            let count = fileDirectory.fileNumbers
            return count == 1 ? "1 file" : "\(count) files"
        }
        
        // MARK: - Body
        
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                // 第一行：左侧 "From/To + 类型"，右侧 大小和文件数量标签
                HStack(alignment: .center) {
                    // 左侧：From/To + 类型
                    HStack(spacing: 4) {
                        // "From" 或 "To" 文字（粗体）
                        Text(labelText)
                            .foregroundColor(.primary)
                            .fontWeight(.semibold)
                        
                        // 类型文字（浅灰色）
                        Text(fileDirectory.category.labelText)
                            .foregroundStyle(.tertiary)
                            .fontWeight(.medium)
                    }
                    .font(.title2)
                    
                    
                    Spacer()
                    
                    // 右侧：文件大小和文件数量标签
                    HStack(spacing: 8) {
                        RoundedLabelView(
                            text: sizeText,
                            textColor: .primary
                        )
                        
                        RoundedLabelView(
                            text: fileCountText,
                            textColor: .primary
                        )
                    }
                }  // HStack
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.separator)
                
                // 第二行：目录路径
                Text(fileDirectory.fullDirectoryName)
                    .font(.body)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.quaternarySystemFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.separator, lineWidth: 0.5) // 0.5 细的边框
                    }
            )
        }
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 20) {
        // 预览 1: 起点（From）
        BackupTaskView.DirectoryInfoView(
            fileDirectory: FileDirectory(
                fullDirectoryName: "/Users/vicky/Desktop/Holiday",
                fileNumbers: 1,
                sizeByMB: 988,
                category: .local,
                availableSpaceByGB: nil
            ),
            isSource: true
        )
        
        // 预览 2: 终点（To）
        BackupTaskView.DirectoryInfoView(
            fileDirectory: FileDirectory(
                fullDirectoryName: "/Users/vicky/Documents/Backup",
                fileNumbers: 5,
                sizeByMB: 245.5,
                category: .zima,
                availableSpaceByGB: 30
            ),
            isSource: false
        )
    }
    .padding()
}

