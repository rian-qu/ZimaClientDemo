//
//  SelectionIndicatorAndLabelView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// BackupTaskView 的选择指示器和标签视图扩展
/// 将 SelectionIndicatorAndLabelView 作为 BackupTaskView 的嵌套类型
extension BackupTaskView {
    /// 选择指示器和标签视图组件
    /// 显示一个选择指示器（圆形图标）和文字标签（深色文字和可选的浅色文字）
    struct SelectionIndicatorAndLabelView: View {
        // MARK: - Properties
        
        /// 是否选中
        let isSelected: Bool
        
        /// 深色文字（主要文字）
        let prominentText: String
        
        /// 浅色文字（可选，次要文字）
        let subtleText: String?
        
        // MARK: - Computed
        
        /// 根据选中状态返回对应的 SF Symbol 名称
        private var symbolName: String {
            isSelected ? "checkmark.circle.fill" : "circle"
        }
        
        
        // MARK: - Body
        
        var body: some View {
            HStack(spacing: 12) {
                // 左侧：选择指示器（SF Symbol）
                Image(systemName: symbolName)
                    .font(.system(size: 18))
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                
                // 右侧：文字标签
                HStack(spacing: 4) {
                    // 深色文字（主要文字）
                    Text(prominentText)
                        .foregroundColor(.primary)
                        .fontWeight(.medium)
                    
                    // 浅色文字（可选，次要文字）
                    if let subtleText = subtleText {
                        Text(subtleText)
                            .foregroundStyle(.tertiary)
                            .fontWeight(.medium)
                    }
                }  // HStack
                .font(.title)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 预览 1: 选中状态，有浅色文字
        BackupTaskView.SelectionIndicatorAndLabelView(
            isSelected: true,
            prominentText: "From",
            subtleText: "Local"
        )
        
        // 预览 2: 未选中状态，有浅色文字
        BackupTaskView.SelectionIndicatorAndLabelView(
            isSelected: false,
            prominentText: "To",
            subtleText: "Zima"
        )
        
        // 预览 3: 选中状态，无浅色文字
        BackupTaskView.SelectionIndicatorAndLabelView(
            isSelected: true,
            prominentText: "Select a folder",
            subtleText: nil
        )
        
        // 预览 4: 未选中状态，无浅色文字
        BackupTaskView.SelectionIndicatorAndLabelView(
            isSelected: false,
            prominentText: "Select a folder",
            subtleText: nil
        )
    }
    .padding()
}

