//
//  RoundedSquareWithSymbolView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/5.
//

import SwiftUI

/// 圆角方形内含 Symbol 的视图组件
/// - 方形视图，高度填满环境
/// - 根据 taskStatus 计算对应的 Symbol 名称和颜色
struct RoundedSquareWithSymbolView: View {
    // MARK: - Properties
    
    /// 备份任务的状态
    let taskStatus: BackupTask.Status
    
    // MARK: - Computed Properties
    
    /// 根据 taskStatus 返回对应的 Symbol 名称（计算属性）
    var symbolName: String {
        switch taskStatus {
        case .completed:
            return "checkmark.circle"
        case .ongoing:
            return "arrow.trianglehead.2.clockwise"
        case .paused:
            return "pause"
        case .canceled:
            return "xmark.circle"
        }
    }
    
    /// 根据 taskStatus 返回对应的颜色（计算属性）
    var symbolColor: Color {
        switch taskStatus {
        case .completed:
            return .green
        case .ongoing:
            return .blue
        case .paused:
            return .yellow
        case .canceled:
            return .red
        }
    }
    
    var symbolSizeFactor: CGFloat {
        switch taskStatus {
        case .completed:
            return 0.45
        case .ongoing:
            return 0.45
        case .paused:
            return 0.5
        case .canceled:
            return 0.45
        }
    }
    
    // MARK: - Body
    
    var body: some View {

        GeometryReader { geo in
            let size = geo.size.height
            
            ZStack {
                // 圆角方形背景
                RoundedRectangle(cornerRadius: 12) // 圆角半径设为边长的 15%
                    .fill(.subtleFill) // 浅灰色背景
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.foreground.tertiary, lineWidth: 0.3)
                    )
                    .frame(maxWidth: size, maxHeight: size)
                
                // SF Symbol
                Image(systemName: symbolName)
                    .font(.system(size: size * symbolSizeFactor))
                    .fontWeight(.medium)
                    .foregroundColor(symbolColor)
            }
            
        }
        .aspectRatio(1, contentMode: .fit) // 保持方形比例
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 30) {
        // 示例 1: 已完成状态（绿色 checkmark.circle）
        RoundedSquareWithSymbolView(
            taskStatus: .completed
        )
        .frame(height: 100)
        
        // 示例 2: 进行中状态（黄色 arrow.trianglehead.2.clockwise）
        RoundedSquareWithSymbolView(
            taskStatus: .ongoing
        )
        .frame(height: 150)
        
        // 示例 3: 已暂停状态（蓝色 pause）
        RoundedSquareWithSymbolView(
            taskStatus: .paused
        )
        .frame(height: 80)
    }
    .padding()
}

