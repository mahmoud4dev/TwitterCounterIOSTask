//
//  AddTweetViewModel.swift
//  TwitterCounterIOSTask
//
//  Created by Mahmoud Ragab on 01/09/2025.
//

import Foundation
import TwitterAPIKit
import SafariServices
import FirebaseAuth


class AddTweetViewModel: ObservableObject {
    
    // MARK: - Properties-
    var client: TwitterAPIClient? = .init(nilLiteral: ())
    var provider = OAuthProvider(providerID: "twitter.com")
    @Published var isAuthSuccess: Bool = false
    @Published var isPostSuccess: Bool = false

    // MARK: - Logic -
    func postTweetWithTokens(tweetText: String, accessToken: String, secret: String) {
        let client = TwitterAPIClient(
            .oauth10a(
                .init(
                    consumerKey: "BRJZvOCzqQEDgsbwkA6TSeLQA",
                    consumerSecret: "kg6RD6DJ3PoG6Wg407nX9AkU5s8GVwmmqipO5uybI8jVCZxUsD",
                    oauthToken: accessToken,
                    oauthTokenSecret: secret
                )
            )
        )
        let request = PostTweetsRequestV2(
            text: tweetText
        )
        self.isPostSuccess = true
        let task = client.v2.postTweet(request)
        task.responseObject { response in
            switch response.result {
            case .success(let json):
                self.isPostSuccess = true
                print("✅ Tweet posted successfully: \(json)")
            case .failure(let error):
                print("❌ Error posting tweet: \(error)")
            }
        }
    }
    
    func createTokenWithFireBaseAndPost(tweetText: String) {
        provider.getCredentialWith(nil) { credential, error in
            if let error = error {
                print("Error getting Twitter credential: \(error.localizedDescription)")
                return
            }
            if let credential = credential {
                // Sign in with Firebase
                Auth.auth().signIn(with: credential) { authResult, error in
                    if let error = error {
                        print("Firebase sign in failed: \(error.localizedDescription)")
                        return
                    }
                    
                    print("✅ Firebase Auth success!")
                    self.isAuthSuccess = true
                    
                    if let oauthCredential = authResult?.credential as? OAuthCredential {
                        let accessToken = oauthCredential.accessToken
                        let secret = oauthCredential.secret
                        print("Twitter access token: \(accessToken ?? "")")
                        print("Twitter secret: \(secret ?? "")")
                        self.postTweetWithTokens(tweetText: tweetText, accessToken: accessToken ?? "", secret: secret ?? "")
                    }
                }
            }
        }

    }
}


