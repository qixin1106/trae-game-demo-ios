//
//  TetrisGameManager.swift
//  game-demo
//
//  Created by XIN QI on 2025/11/5.
//

import Foundation
import UIKit

protocol TetrisGameManagerDelegate: AnyObject {
    func gameDidUpdate(gameBoard: [[UIColor?]], currentBlock: TetrisBlock?)
    func gameDidScore(points: Int, totalScore: Int)
    func gameDidEnd(score: Int, isNewHighScore: Bool)
}

class TetrisGameManager {
    weak var delegate: TetrisGameManagerDelegate?
    
    // 游戏板尺寸
    static let columns = 10
    static let rows = 20
    
    // 游戏状态
    private var gameBoard: [[UIColor?]] = Array(repeating: Array(repeating: nil, count: columns), count: rows)
    private var currentBlock: TetrisBlock?
    private var nextBlock: TetrisBlock?
    
    // 游戏数据
    var score: Int = 0
    var highScore: Int = 0
    
    // 下落计时器
    private var dropTimer: Timer?
    private var dropInterval: TimeInterval = 0.5 // 下落速度
    
    // 初始化
    init() {
        loadHighScore()
        resetGame()
    }
    
    // 加载最高分
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "TetrisHighScore")
    }
    
    // 保存最高分
    private func saveHighScore() {
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "TetrisHighScore")
        }
    }
    
    // 开始游戏
    func startGame() {
        resetGame()
        spawnNextBlock()
        startDropTimer()
    }
    
    // 重置游戏
    func resetGame() {
        gameBoard = Array(repeating: Array(repeating: nil, count: TetrisGameManager.columns), count: TetrisGameManager.rows)
        score = 0
        currentBlock = nil
        nextBlock = nil
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: currentBlock)
    }
    
    // 生成新方块
    private func spawnNextBlock() {
        // 如果没有下一个方块，随机生成一个
        if nextBlock == nil {
            nextBlock = TetrisBlock(type: TetrisBlockType.allCases.randomElement() ?? .I)
        }
        
        currentBlock = nextBlock
        nextBlock = TetrisBlock(type: TetrisBlockType.allCases.randomElement() ?? .I)
        
        // 检查游戏是否结束
        if !isValidPosition(for: currentBlock!) {
            gameOver()
            return
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: currentBlock)
    }
    
    // 开始下落计时器
    private func startDropTimer() {
        dropTimer?.invalidate()
        dropTimer = Timer.scheduledTimer(timeInterval: dropInterval, target: self, selector: #selector(dropBlock), userInfo: nil, repeats: true)
    }
    
    // 下落方块
    @objc private func dropBlock() {
        guard let block = currentBlock else { return }
        
        block.position.y += 1
        
        if !isValidPosition(for: block) {
            block.position.y -= 1
            placeBlock()
            return
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: block)
    }
    
    // 放置方块到游戏板
    private func placeBlock() {
        guard let block = currentBlock else { return }
        
        let shape = block.currentShape()
        
        // 将方块放置到游戏板
        for y in 0..<shape.count {
            for x in 0..<shape[y].count {
                if shape[y][x] {
                    let absoluteX = block.position.x + x
                    let absoluteY = block.position.y + y
                    
                    if absoluteY < TetrisGameManager.rows && absoluteX < TetrisGameManager.columns {
                        gameBoard[absoluteY][absoluteX] = block.color
                    }
                }
            }
        }
        
        // 检查消行
        checkLines()
        
        // 生成下一个方块
        spawnNextBlock()
    }
    
    // 检查消行
    private func checkLines() {
        var linesCleared = 0
        
        for y in (0..<TetrisGameManager.rows).reversed() {
            // 检查行是否填满
            if gameBoard[y].allSatisfy({ $0 != nil }) {
                // 移除该行
                gameBoard.remove(at: y)
                // 在顶部添加新行
                gameBoard.insert(Array(repeating: nil, count: TetrisGameManager.columns), at: 0)
                linesCleared += 1
            }
        }
        
        // 计算得分
        if linesCleared > 0 {
            let points = calculatePoints(for: linesCleared)
            score += points
            delegate?.gameDidScore(points: points, totalScore: score)
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: currentBlock)
    }
    
    // 计算得分
    private func calculatePoints(for lines: Int) -> Int {
        switch lines {
        case 1: return 100
        case 2: return 300
        case 3: return 600
        case 4: return 1000
        default: return 0
        }
    }
    
    // 检查位置是否有效
    private func isValidPosition(for block: TetrisBlock) -> Bool {
        let shape = block.currentShape()
        
        for y in 0..<shape.count {
            for x in 0..<shape[y].count {
                if shape[y][x] {
                    let absoluteX = block.position.x + x
                    let absoluteY = block.position.y + y
                    
                    // 检查边界
                    if absoluteX < 0 || absoluteX >= TetrisGameManager.columns || absoluteY >= TetrisGameManager.rows {
                        return false
                    }
                    
                    // 检查是否与已有方块重叠
                    if absoluteY >= 0 && gameBoard[absoluteY][absoluteX] != nil {
                        return false
                    }
                }
            }
        }
        
        return true
    }
    
    // 控制方法
    func moveLeft() {
        guard let block = currentBlock else { return }
        
        block.position.x -= 1
        
        if !isValidPosition(for: block) {
            block.position.x += 1
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: block)
    }
    
    func moveRight() {
        guard let block = currentBlock else { return }
        
        block.position.x += 1
        
        if !isValidPosition(for: block) {
            block.position.x -= 1
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: block)
    }
    
    func moveDown() {
        guard let block = currentBlock else { return }
        
        block.position.y += 1
        
        if !isValidPosition(for: block) {
            block.position.y -= 1
            placeBlock()
            return
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: block)
    }
    
    func rotate() {
        guard let block = currentBlock else { return }
        
        let originalDirection = block.direction
        block.rotate()
        
        if !isValidPosition(for: block) {
            block.direction = originalDirection
        }
        
        delegate?.gameDidUpdate(gameBoard: gameBoard, currentBlock: block)
    }
    
    // 游戏结束
    private func gameOver() {
        dropTimer?.invalidate()
        saveHighScore()
        delegate?.gameDidEnd(score: score, isNewHighScore: score == highScore)
    }
}