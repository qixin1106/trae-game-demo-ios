//
//  GameViewController.swift
//  game-demo
//
//  Created by XIN QI on 2025/11/5.
//

import UIKit

class GameViewController: UIViewController, TetrisGameManagerDelegate {
    
    // 游戏管理器
    private var gameManager: TetrisGameManager!
    
    // UI组件
    private let gameBoardView = GameBoardView()
    private let scoreLabel = UILabel()
    private let highScoreLabel = UILabel()
    private let restartButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGame()
        setupUI()
        setupGestures()
    }
    
    // 设置游戏
    private func setupGame() {
        gameManager = TetrisGameManager()
        gameManager.delegate = self
        gameManager.startGame()
    }
    
    // 设置UI
    private func setupUI() {
        view.backgroundColor = .darkGray
        
        // 游戏板视图
        gameBoardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gameBoardView)
        
        // 分数标签
        scoreLabel.text = "得分: 0"
        scoreLabel.textColor = .white
        scoreLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scoreLabel)
        
        // 最高分标签
        highScoreLabel.text = "最高分: \(gameManager.highScore)"
        highScoreLabel.textColor = .yellow
        highScoreLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        highScoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(highScoreLabel)
        
        // 重新开始按钮
        restartButton.setTitle("重新开始", for: .normal)
        restartButton.setTitleColor(.white, for: .normal)
        restartButton.backgroundColor = .blue
        restartButton.layer.cornerRadius = 8.0
        restartButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        restartButton.addTarget(self, action: #selector(restartGame), for: .touchUpInside)
        restartButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(restartButton)
        
        // 布局约束
        NSLayoutConstraint.activate([
            // 分数标签
            scoreLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scoreLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            // 最高分标签
            highScoreLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 10),
            highScoreLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            // 重新开始按钮
            restartButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            restartButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            restartButton.widthAnchor.constraint(equalToConstant: 120),
            restartButton.heightAnchor.constraint(equalToConstant: 44),
            
            // 游戏板视图
            gameBoardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameBoardView.topAnchor.constraint(equalTo: highScoreLabel.bottomAnchor, constant: 30),
            gameBoardView.widthAnchor.constraint(equalToConstant: CGFloat(GameBoardView.columns) * gameBoardView.blockSize),
            gameBoardView.heightAnchor.constraint(equalToConstant: CGFloat(GameBoardView.rows) * gameBoardView.blockSize)
        ])
    }
    
    // 设置手势
    private func setupGestures() {
        // 左滑
        let leftSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        leftSwipe.direction = .left
        view.addGestureRecognizer(leftSwipe)
        
        // 右滑
        let rightSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        rightSwipe.direction = .right
        view.addGestureRecognizer(rightSwipe)
        
        // 下滑
        let downSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        downSwipe.direction = .down
        view.addGestureRecognizer(downSwipe)
        
        // 点击旋转
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        view.addGestureRecognizer(tapGesture)
    }
    
    // 处理滑动手势
    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        switch gesture.direction {
        case .left:
            gameManager.moveLeft()
        case .right:
            gameManager.moveRight()
        case .down:
            gameManager.moveDown()
        default:
            break
        }
    }
    
    // 处理点击手势
    @objc private func handleTap() {
        gameManager.rotate()
    }
    
    // 重新开始游戏
    @objc private func restartGame() {
        gameManager.startGame()
    }
    
    // MARK: - TetrisGameManagerDelegate
    
    func gameDidUpdate(gameBoard: [[UIColor?]], currentBlock: TetrisBlock?) {
        gameBoardView.updateGameBoard(gameBoard)
        gameBoardView.updateCurrentBlock(currentBlock)
    }
    
    func gameDidScore(points: Int, totalScore: Int) {
        scoreLabel.text = "得分: \(totalScore)"
    }
    
    func gameDidEnd(score: Int, isNewHighScore: Bool) {
        // 显示游戏结束提示
        var message = "游戏结束，得分：\(score)"
        if isNewHighScore {
            message += "\n恭喜！新纪录！"
        }
        
        let alert = UIAlertController(title: "游戏结束", message: message, preferredStyle: .alert)
        let restartAction = UIAlertAction(title: "重新开始", style: .default) { [weak self] _ in
            self?.gameManager.startGame()
        }
        alert.addAction(restartAction)
        
        present(alert, animated: true, completion: nil)
        
        // 更新最高分显示
        highScoreLabel.text = "最高分: \(gameManager.highScore)"
    }
}