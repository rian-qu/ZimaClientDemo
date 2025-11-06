//
//  DestinationBlockView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// 目的地块视图组件
/// 显示目标文件夹的路径和可用容量信息
struct DestinationBlockView: View {
    // MARK: - Properties
    
    /// 选中的目标文件夹
    let selectedDestination: FileDirectory
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading) {
            BackupTaskView.SelectionIndicatorAndLabelView(
                isSelected: true,
                prominentText: "To",
                subtleText: "Zima"
            )
            
            VStack(alignment: .leading, spacing: 12) {
                // 上半部分：带有极细边框的圆角矩形，显示完整路径
                RoundedRectangle(cornerRadius: 12)
                    .fill(.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.separator, lineWidth: 0.5) // 极细边框
                    )
                    .overlay(
                        // 路径文本
                        HStack {
                            Text(selectedDestination.fullDirectoryName)
                                .font(.body)
                                .foregroundColor(.primary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    )
                    .frame(height: 44)
                
                // 下半部分：剩余容量介绍
                if let availableSpace = selectedDestination.availableSpaceByGB {
                    Text("Available \(String(format: "%.0f", availableSpace)) GB")
                        .font(.body)
                        .foregroundStyle(.tertiary)
                        .fontWeight(.regular)
                        .padding(.leading, 4)
                }
            }  // VStack
            .padding(.leading, 32)
        }
        
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 预览 1: 使用默认的 Zima 备份文件夹
        DestinationBlockView(
            selectedDestination: .zimaBackupFolder
        )
        
        // 预览 2: 自定义目标文件夹
        DestinationBlockView(
            selectedDestination: FileDirectory(
                fullDirectoryName: "/media/ZimaOS-HD/Backup",
                fileNumbers: 0,
                sizeByMB: 0,
                category: .zima,
                availableSpaceByGB: 30
            )
        )
    }
    .padding()
    .frame(width: 600)
}
