//
//  TweetTextView.swift
//  TwitterCounterIOSTask
//
//  Created by Mahmoud Ragab on 01/09/2025.
//

import UIKit
import Combine

public class TweetTextView: UITextView , ObservableObject{
    
    // MARK: - Properties -
    @Published public var tweetText: String = ""
    @Published public var characterCount: Int = 0
    @Published public var remainingCount: Int = 280
    
    private var cancellable: Set<AnyCancellable> = []
    
    // Placeholder
    private let placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Start typing! You can enter up to 280 characters"
        label.textColor = UIColor(named: "placeholderTweet-color")
        label.font = .systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Init -
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        delegate = self
        setupPlaceholder()
        bindTweetText()
    }
    
    private func setupPlaceholder() {
        addSubview(placeholderLabel)
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 5)
        ])
        
        // Hide placeholder if there's text
        placeholderLabel.isHidden = !text.isEmpty
    }
    
    private func bindTweetText() {
        $tweetText
            .map { TwitterText.lengthOf(tweet: $0) }
            .sink { [weak self] count in
                self?.characterCount = count
                self?.remainingCount = 280 - count
                self?.placeholderLabel.isHidden = !(self?.tweetText.isEmpty ?? true)
            }
            .store(in: &cancellable)
    }
    
    public func clearText() {
        text = ""
        tweetText = text
        characterCount = 0
        remainingCount = 280
        placeholderLabel.isHidden = false
    }
}

// MARK: - UITextViewDelegate -
extension TweetTextView: UITextViewDelegate {
    
    public func textViewDidBeginEditing(_ textView: UITextView) {
        textView.text = nil
    }
    
    public func textViewDidChange(_ textView: UITextView) {
        tweetText = textView.text
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
    
    public func textView(_ textView: UITextView,
                         shouldChangeTextIn range: NSRange,
                         replacementText text: String) -> Bool {
        let currentText = textView.text as NSString
        let newText = currentText.replacingCharacters(in: range, with: text)
        return TwitterText.lengthOf(tweet: newText) <= 280
    }
}
