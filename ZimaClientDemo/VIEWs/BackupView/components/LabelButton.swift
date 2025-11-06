//
//  LabelButton.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI

/// 标签按钮组件
/// 支持三种不同的样式：subtle（微妙）、dangerous（危险）、prominent（突出）
struct LabelButton: View {
    // MARK: - Properties
    
    /// 按钮文字
    let labelText: String
    
    /// 按钮样式
    let style: Style
    
    /// 按钮执行的动作（闭包）
    let perform: () -> Void
    
    // MARK: - Style Enum
    
    /// 按钮样式枚举
    enum Style {
        /// 微妙样式：透明/浅色背景 + 实线边框 + 深色文字
        case subtle
        
        /// 危险样式：浅色背景 + 深色边框 + 深红色文字
        case dangerous
        
        /// 突出样式：深色/蓝色背景 + 白色文字，无边框
        case prominent
    }
    
    // MARK: - Body
    
    var body: some View {
        Button(action: perform) {
            Text(labelText)
                .font(.body)
                .foregroundColor(textColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minWidth: 76)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .foregroundStyle(backgroundColor)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Computed Properties
    
    /// 根据样式返回文字颜色
    private var textColor: Color {
        switch style {
        case .subtle:
            return .primary // 深色文字
        case .dangerous:
            return .red // 深红色文字
        case .prominent:
            return .white // 白色文字
        }
    }
    
    /// 根据样式返回背景颜色
    private var backgroundColor: Color {
        switch style {
        case .subtle:
            return .tertiarySystemFill
        case .dangerous:
            return .gray.opacity(0.001)  // 假透明（可以点击）
        case .prominent:
            return .blue // 蓝色背景（或深色背景）
        }
    }
}

// MARK: - Preview

#Preview {
    // 预览 "Stop" 按钮的三种样式
    VStack(spacing: 20) {

        LabelButton(
            labelText: "Button",
            style: .subtle
        ) {
            print("Stop button tapped")
        }
        
        LabelButton(
            labelText: "Button",
            style: .dangerous
        ) {
            print("Stop button tapped")
        }
        
        LabelButton(
            labelText: "Button",
            style: .prominent
        ) {
            print("Stop button tapped")
        }
    }
    .padding()
}
