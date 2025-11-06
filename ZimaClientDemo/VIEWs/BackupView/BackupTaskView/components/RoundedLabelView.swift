//
//  RoundedLabelView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/5.
//

import SwiftUI


/// 圆角文字标签视图组件
/// - 圆角矩形的尺寸包裹住内部文字
/// - 文字上下左右的 padding 为 4
/// - 带有 0.5 细的边框
struct RoundedLabelView: View {
    // MARK: - PRPOS
    
    /// 文字内容
    let text: String
    
    /// 文字颜色
    let textColor: Color
    
    // MARK: - BODY
    
    var body: some View {
        Text(text)
            .foregroundStyle(textColor)
            .font(Font.callout)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 8) // 圆角矩形
                    .foregroundStyle(.background) // 背景色
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.foreground.tertiary, lineWidth: 0.5) // 0.5 细的边框
                    )
            )
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 示例 1: 红色文字
        RoundedLabelView(
            text: "Hello",
            textColor: .red
        )
        
        // 示例 2: 蓝色文字
        RoundedLabelView(
            text: "SwiftUI",
            textColor: .blue
        )
        
        // 示例 3: 绿色文字，较长文本
        RoundedLabelView(
            text: "圆角文字标签",
            textColor: .green
        )
        
        // 示例 4: 自定义颜色
        RoundedLabelView(
            text: "Custom Color",
            textColor: .purple
        )
    }
    .padding()
}

