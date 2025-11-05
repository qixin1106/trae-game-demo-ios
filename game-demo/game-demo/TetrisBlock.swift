//
//  TetrisBlock.swift
//  game-demo
//
//  Created by XIN QI on 2025/11/5.
//

import Foundation
import UIKit

// 方块类型
enum TetrisBlockType: CaseIterable {
    case I, J, L, O, S, T, Z
}

// 方块方向
enum TetrisBlockDirection: Int, CaseIterable {
    case up = 0, right, down, left
}

class TetrisBlock {
    let type: TetrisBlockType
    var direction: TetrisBlockDirection
    var position: (x: Int, y: Int)
    let shape: [[Bool]]
    let color: UIColor
    
    // 初始化方块
    init(type: TetrisBlockType) {
        self.type = type
        self.direction = .up
        self.position = (x: 4, y: 0) // 默认从顶部中间开始
        
        // 定义7种方块的形状
        switch type {
        case .I:
            shape = [
                [false, false, false, false],
                [true, true, true, true],
                [false, false, false, false],
                [false, false, false, false]
            ]
            color = .cyan
        case .J:
            shape = [
                [true, false, false],
                [true, true, true],
                [false, false, false]
            ]
            color = .blue
        case .L:
            shape = [
                [false, false, true],
                [true, true, true],
                [false, false, false]
            ]
            color = .orange
        case .O:
            shape = [
                [true, true],
                [true, true]
            ]
            color = .yellow
        case .S:
            shape = [
                [false, true, true],
                [true, true, false],
                [false, false, false]
            ]
            color = .green
        case .T:
            shape = [
                [false, true, false],
                [true, true, true],
                [false, false, false]
            ]
            color = .purple
        case .Z:
            shape = [
                [true, true, false],
                [false, true, true],
                [false, false, false]
            ]
            color = .red
        }
    }
    
    // 旋转方块（顺时针）
    func rotate() {
        direction = TetrisBlockDirection(rawValue: (direction.rawValue + 1) % 4) ?? .up
    }
    
    // 获取当前方向的形状
    func currentShape() -> [[Bool]] {
        var rotatedShape = shape
        
        // 根据方向旋转形状
        for _ in 0..<direction.rawValue {
            rotatedShape = rotateShapeClockwise(rotatedShape)
        }
        
        return rotatedShape
    }
    
    // 顺时针旋转形状
    private func rotateShapeClockwise(_ shape: [[Bool]]) -> [[Bool]] {
        let rows = shape.count
        let cols = shape[0].count
        
        var rotated = Array(repeating: Array(repeating: false, count: rows), count: cols)
        
        for i in 0..<rows {
            for j in 0..<cols {
                rotated[j][rows - 1 - i] = shape[i][j]
            }
        }
        
        return rotated
    }
    
    // 获取方块的边界
    func getBounds() -> (minX: Int, maxX: Int, minY: Int, maxY: Int) {
        let currentShape = self.currentShape()
        var minX = Int.max
        var maxX = Int.min
        var minY = Int.max
        var maxY = Int.min
        
        for y in 0..<currentShape.count {
            for x in 0..<currentShape[y].count {
                if currentShape[y][x] {
                    let absoluteX = position.x + x
                    let absoluteY = position.y + y
                    
                    minX = min(minX, absoluteX)
                    maxX = max(maxX, absoluteX)
                    minY = min(minY, absoluteY)
                    maxY = max(maxY, absoluteY)
                }
            }
        }
        
        return (minX, maxX, minY, maxY)
    }
}