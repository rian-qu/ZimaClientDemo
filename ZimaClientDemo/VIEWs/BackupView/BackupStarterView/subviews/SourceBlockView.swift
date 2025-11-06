//
//  SourceBlockView.swift
//  ZimaClientDemo
//
//  Created by Rui on 2025/11/6.
//

import SwiftUI
import AppKit

/// 来源块视图组件
/// 显示文件夹选择界面，包括文件夹图标、标题、路径和选择按钮
struct SourceBlockView: View {
    // MARK: - Properties
    
    /// 选中的来源文件夹（双向绑定）
    @Binding var selectedSource: FileDirectory?
    
    
    // MARK: - 计算属性
    
    // 已选择
    private var hasSelected: Bool { selectedSource != nil }
    
    /// 竖线颜色（计算属性）
    /// 如果 selectedSource 不为空，返回绿色；否则返回灰色
    private var verticalLineColor: Color {
        hasSelected ? .green : .systemFill
    }
    
    // 竖线高度
    private var verticalLineHeight: CGFloat {
        hasSelected ? 100 : 80
    }
    
    // MARK: - Body
    
    var body: some View {
        
        VStack(alignment: .leading) {
            BackupTaskView.SelectionIndicatorAndLabelView(
                isSelected: hasSelected,
                prominentText: hasSelected ? "From" : "Select a folder",
                subtleText: hasSelected ? "Local" : nil
            )
            
            HStack(spacing: 24) {
                // 最左边：竖线
                // 如果 selectedSource 不为空，显示绿色；否则显示灰色
                RoundedRectangle(cornerRadius: 100)
                    .fill(verticalLineColor)
                    .frame(width: 2, height: verticalLineHeight)
                
                // 竖线右边：圆角矩形块
                HStack(spacing: 16) {
                    // 左边：文件夹信息
                    folderInfoSection
                    
                    Spacer()
                    
                    // 右边：选择按钮
                    selectButton
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(.separator, lineWidth: 0.5) // 细边框
                        )
                )
            }  // HStack
            .padding(.leading, 10)
        }  // VStack
    }
    
    // MARK: - Subviews
    
    /// 文件夹信息部分
    /// 包含文件夹图标、标题和完整路径
    private var folderInfoSection: some View {
        HStack(spacing: 16) {
            // 文件夹图标
            if let _ = selectedSource {
                Image("folder")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 48)
            }
            
            // 文件夹标题和路径
            VStack(alignment: .leading, spacing: 8) {
                // 文件夹标题
                if let selectedSource = selectedSource {
                    // 直接使用 FileDirectory 的 title 计算属性
                    Text(selectedSource.title)
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                
                // 完整路径（使用 RoundedLabelView 显示）
                if let selectedSource = selectedSource {
                    RoundedLabelView(
                        text: selectedSource.fullDirectoryName,
                        textColor: .secondary
                    )
                }
            }
        }
    }
    
    /// 选择按钮
    /// 根据 selectedSource 是否为空，使用不同的样式
    private var selectButton: some View {
        LabelButton(
            labelText: "Select",
            style: selectedSource == nil ? .prominent : .subtle
        ) {
            selectFolder()
        }
    }
    
    // MARK: - Methods
    
    /// 选择文件夹
    /// 通过 NSOpenPanel 选择一个文件夹，并基于用户选中的文件夹的信息创建 FileDirectory 并将其赋值给 selectedSource
    @MainActor
    private func selectFolder() {
        // 创建文件选择面板
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.title = "Select a folder"
        
        // 显示面板并处理结果
        if panel.runModal() == .OK {
            guard let url = panel.url else { return }
            
            // 获取文件夹路径
            let path = url.path
            
            // 获取文件夹信息
            let fileManager = FileManager.default
            var fileCount = 0
            var totalSize: Int64 = 0
            
            // 计算文件夹中的文件数量和总大小
            if let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) {
                for case let fileURL as URL in enumerator {
                    if let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey]),
                       let isDirectory = resourceValues.isDirectory,
                       !isDirectory {
                        fileCount += 1
                        if let fileSize = resourceValues.fileSize {
                            totalSize += Int64(fileSize)
                        }
                    }
                }
            }
            
            // 将字节转换为 MB
            let sizeInMB = Double(totalSize) / (1024 * 1024)
            
            // 创建 FileDirectory 对象
            let fileDirectory = FileDirectory(
                fullDirectoryName: path,
                fileNumbers: fileCount,
                sizeByMB: sizeInMB,
                category: .local,
                availableSpaceByGB: nil // 本地文件夹不需要可用空间信息
            )
            
            // 赋值给 selectedSource
            selectedSource = fileDirectory
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // 预览 1: 已选择文件夹
        SourceBlockView(
            selectedSource: .constant(
                FileDirectory(
                    fullDirectoryName: "/Users/vicky/Desktop/Holiday",
                    fileNumbers: 150,
                    sizeByMB: 988,
                    category: .local,
                    availableSpaceByGB: nil
                )
            )
        )
        
        // 预览 2: 未选择文件夹
        SourceBlockView(
            selectedSource: .constant(nil)
        )
    }
    .padding()
    .frame(width: 800)
}

