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
    
    /// 旋转角度（用于 ongoing 状态的旋转动画）
    @State private var rotationAngle: Double = 0
    
    // MARK: - Computed Properties
    
    /// 根据 taskStatus 返回对应的 Symbol 名称（计算属性）
    var symbolName: String {
        switch taskStatus {
        case .completed:
            return "checkmark.circle"
        case .ongoing:
            return "arrow.clockwise"
        case .paused:
            return "pause"
        case .canceled:
            return "xmark"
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
            return 0.42
        }
    }
    
    // MARK: - Body
    
    var body: some View {

        GeometryReader { geo in
            let size = geo.size.height
            
            ZStack {
                // 圆角方形背景
                RoundedRectangle(cornerRadius: 12) // 圆角半径设为边长的 15%
                    .fill(.quaternarySystemFill) // 浅灰色背景
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.foreground.tertiary, lineWidth: 0.3)
                    )
                    .frame(maxWidth: size, maxHeight: size)
                
                // SF Symbol
                // 使用 id 修饰符，当 taskStatus 改变时强制重新创建视图，确保动画完全停止
                Image(systemName: symbolName)
                    .id("symbol-\(taskStatus)")
                    .font(.system(size: size * symbolSizeFactor))
                    .fontWeight(.medium)
                    .foregroundColor(symbolColor)
                    // 只在 ongoing 状态时应用旋转
                    .rotationEffect(.degrees(taskStatus == .ongoing ? rotationAngle : 0))
                    // 只在 ongoing 状态时应用旋转动画
                    .animation(
                        taskStatus == .ongoing 
                            ? .linear(duration: 2.0).repeatForever(autoreverses: false)
                            : nil,
                        value: taskStatus == .ongoing ? rotationAngle : 0
                    )
            }
            
        }
        .aspectRatio(1, contentMode: .fit) // 保持方形比例
        .onAppear {
            // 当视图出现时，如果状态是 ongoing，启动旋转动画
            if taskStatus == .ongoing {
                startRotation()
            }
        }
        .onChange(of: taskStatus) { oldStatus, newStatus in
            // 当状态改变时，重新管理旋转动画
            if newStatus == .ongoing {
                // 如果状态变为 ongoing，启动旋转
                startRotation()
            } else {
                // 如果状态不是 ongoing，停止旋转
                // 使用无动画的方式立即重置角度
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    rotationAngle = 0
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// 启动旋转动画
    /// 让 Symbol 持续顺时针旋转（仅在 ongoing 状态时）
    private func startRotation() {
        // 只有在 ongoing 状态时才启动旋转
        guard taskStatus == .ongoing else {
            return
        }
        
        // 重置旋转角度
        rotationAngle = 0
        
        // 延迟一小段时间后开始旋转，确保动画能够正确触发
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            // 再次检查状态，确保仍然是 ongoing
            guard taskStatus == .ongoing else {
                return
            }
            
            // 更新旋转角度，触发动画
            rotationAngle = 360
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 30) {
        // 示例 1: 已完成状态（绿色 checkmark.circle）
        RoundedSquareWithSymbolView(
            taskStatus: .completed
        )
        .frame(height: 80)
        
        // 示例 2: 进行中状态（黄色 arrow.trianglehead.2.clockwise）
        RoundedSquareWithSymbolView(
            taskStatus: .ongoing
        )
        .frame(height: 80)
        
        // 示例 3: 已暂停状态（蓝色 pause）
        RoundedSquareWithSymbolView(
            taskStatus: .paused
        )
        .frame(height: 80)
    }
    .padding()
}

