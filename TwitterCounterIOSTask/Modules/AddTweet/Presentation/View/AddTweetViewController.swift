//
//  AddTweetViewController.swift
//  TwitterCounterIOSTask
//
//  Created by Mahmoud Ragab on 01/09/2025.
//

import UIKit
import Combine
import SharedUI

class AddTweetViewController: UIViewController {
    
    // MARK: - IBOutlet -
    @IBOutlet private weak var charactersTypedLabel: UILabel!
    @IBOutlet private weak var charactersTypedView: UIView!
    @IBOutlet private weak var charactersRemainingLabel: UILabel!
    @IBOutlet private weak var charactersRemainingView: UIView!
    @IBOutlet private weak var tweetTextView: TweetTextView!
    @IBOutlet private weak var copyTextButton: UIButton!
    @IBOutlet private weak var clearTextButton: UIButton!
    @IBOutlet private weak var postTweetButton: UIButton!
    
    // MARK: - Properties -
    private var cancellable: Set<AnyCancellable> = []
    private var viewModel: AddTweetViewModel
    
    init(viewModel: AddTweetViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    // MARK: - LifeCycle -
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        setupBinding()
    }
    
    // MARK: - IBAction -
    @IBAction func copyAction(_ sender: UIButton) {
        guard let text = tweetTextView.text else { return }
        UIPasteboard.general.string = text
    }
    
    @IBAction func clearAction(_ sender: UIButton) {
        tweetTextView.clearText()
    }
    
    @IBAction func postTweetAction(_ sender: UIButton) {
        guard let tweetText = tweetTextView.text, !tweetText.isEmpty else { return
            showAlert(title: "Validation Error", message: "Please enter tweet text")
        }
        viewModel.createTokenWithFireBaseAndPost(tweetText: tweetText)
    }
    
    
    // MARK: - Configurations -
    func configureUI() {
        title = "Twitter character count"
        tweetTextView.layer.cornerRadius = 12.0
        tweetTextView.layer.borderWidth = 1.0
        tweetTextView.layer.borderColor = UIColor(resource: .border).cgColor
        charactersRemainingView.layer.cornerRadius = 12.0
        charactersRemainingView.layer.maskedCorners = [ .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        charactersTypedView.layer.cornerRadius = 12.0
        charactersTypedView.layer.maskedCorners = [ .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
    }
    
    func setupBinding() {
        tweetTextView.$characterCount
            .map { "\($0)/280" }
            .sink { [weak self] text in
                self?.charactersTypedLabel?.text = text
            }
            .store(in: &cancellable)
        
        tweetTextView.$remainingCount
            .map { "\($0)" }
            .assign(to: \.text, on: charactersRemainingLabel)
            .store(in: &cancellable)
        
        viewModel.$isAuthSuccess
            .sink { isAuthSuccess in
                if isAuthSuccess {
                    self.showAlert(title: "Success", message: "✅ Firebase Auth success")
                }
            }
            .store(in: &cancellable)
        
        viewModel.$isPostSuccess
            .sink { isPostSuccess in
                if isPostSuccess {
                    self.showAlert(title: "Success", message: "✅ Tweet posted successfully")
                }
            }
            .store(in: &cancellable)
        
        NotificationCenter.default.publisher(for: UITextView.textDidChangeNotification, object: tweetTextView)
            .compactMap { ($0.object as? UITextView)?.text }
            .assign(to: \.tweetText, on: tweetTextView)
            .store(in: &cancellable)
    }
    
}

// MARK: - Helper -
extension AddTweetViewController {
    func showAlert(title: String = "Message", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "OK", style: .default) { _ in
            alert.dismiss(animated: true)
        }
        
        alert.addAction(okAction)
        self.present(alert, animated: true)
    }
}
