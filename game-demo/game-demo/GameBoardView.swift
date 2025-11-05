//
//  GameBoardView.swift
//  game-demo
//
//  Created by XIN QI on 2025/11/5.
//

import UIKit

class GameBoardView: UIView {
    // 游戏板尺寸
    static let columns = 10
    static let rows = 20
    
    // 方块大小
    let blockSize: CGFloat = 24.0
    
    // 游戏板数据
    var gameBoard: [[UIColor?]] = Array(repeating: Array(repeating: nil, count: GameBoardView.columns), count: GameBoardView.rows)
    
    // 当前方块
    var currentBlock: TetrisBlock?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .black
        layer.borderWidth = 2.0
        layer.borderColor = UIColor.gray.cgColor
    }
    
    // 更新游戏板
    func updateGameBoard(_ board: [[UIColor?]]) {
        gameBoard = board
        setNeedsDisplay()
    }
    
    // 更新当前方块
    func updateCurrentBlock(_ block: TetrisBlock?) {
        currentBlock = block
        setNeedsDisplay()
    }
    
    // 绘制游戏板
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // 绘制已落下的方块
        for y in 0..<GameBoardView.rows {
            for x in 0..<GameBoardView.columns {
                if let color = gameBoard[y][x] {
                    drawBlock(at: (x, y), color: color, context: context)
                }
            }
        }
        
        // 绘制当前移动的方块
        if let block = currentBlock {
            let shape = block.currentShape()
            
            for y in 0..<shape.count {
                for x in 0..<shape[y].count {
                    if shape[y][x] {
                        let absoluteX = block.position.x + x
                        let absoluteY = block.position.y + y
                        drawBlock(at: (absoluteX, absoluteY), color: block.color, context: context)
                    }
                }
            }
        }
    }
    
    // 绘制单个方块
    private func drawBlock(at position: (x: Int, y: Int), color: UIColor, context: CGContext) {
        let rect = CGRect(x: CGFloat(position.x) * blockSize + 1, y: CGFloat(position.y) * blockSize + 1, width: blockSize - 2, height: blockSize - 2)
        
        // 绘制方块
        context.setFillColor(color.cgColor)
        context.fill(rect)
        
        // 绘制高光
        context.setFillColor(color.withAlphaComponent(0.3).cgColor)
        context.fill(CGRect(x: rect.origin.x, y: rect.origin.y, width: rect.width, height: rect.height / 2))
        
        // 绘制边框
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(1.0)
        context.stroke(rect)
    }
}