# TwitterCounterIOSTask with MVVM

A Swift iOS application that Twitter Counter and real tweet in twitter

## Features
- UIKit
- MVVM 
- Reactive programming with Combine framework
- Reusable components split into a Swift Package (e.g. TweetTextView)
- Twitter authentication via Firebase (3‑legged OAuth through twitter.com provider)
- Post real tweets using Twitter API with User Context

## Architecture

The project follows the MVVM (Model-View-ViewModel) architectural pattern :

```
├── Modules
│ ├── AddTweet
│ │ ├── Presentation
│ │ │ ├── Views
│ │ │ │ ├── AddTweetViewController.swift
│ │ │ │ ├── AddTweetViewController.xib
│ │ │ ├── ViewModel
│ │ │ └── AddTweetViewModel.swift
├── Packages
│ └── TwitterCounterUIComponents (Swift Package)
│ └── Sources
│ └── TweetTextView
│ └── TweetTextView.swift```

### Key Components

- **Views**: AddTweetViewController
- **ViewModels**: Business logic and state management using @ObservableObject
- **Package Components**: TweetTextView (character counting, remaining characters, published text)

## Requirements

- iOS 15.0+
- Xcode 16.0+
- Swift 5.7+
- A Firebase project with Twitter Sign‑In enabled
- A Twitter/X developer app with Read and Write permissions and 3‑legged OAuth enabled

## Dependencies

- **UIKit**: Modern declarative UI framework
- **Combine**: Apple's framework for handling asynchronous events and reactive programming
- **FirebaseAuth / FirebaseCore**: for Twitter Sign‑In

## Installation

1. Clone the repository:
```bash
git clone https://github.com/mahmoud4dev/TwitterCounterIOSTask.git
```

2. Open `TwitterCounterIOSTask.xcodeproj` in Xcode 16.0 or later

3. Install dependencies using Swift Package Manager:
   - The project uses Swift Package Manager for dependency management
   - Dependencies will be resolved automatically when opening the project

4. Build and run the project

## Swift Package: UI Components

This project splits reusable UI into a separate Swift Package to encourage composition and reuse.

Package name: TwitterCounterUIComponents

Included component: TweetTextView

public class TweetTextView: UITextView

Published properties (Combine):

@Published public var tweetText: String

@Published public var characterCount: Int

@Published public var remainingCount: Int (defaults to 280)

Designed to be exposed as an IBOutlet in the main app.

## Authentication with Twitter using Firebase

This app authenticates users with Firebase Authentication using the Twitter provider.

1) Configure Firebase

- Add iOS app to your Firebase project.
- Add GoogleService-Info.plist to the iOS target.
- Enable Twitter in Firebase Console → Authentication → Sign-in method.
- Enter your Twitter API Key and API Key Secret from your Twitter developer app.

2) Configure Twitter Developer App
- In your Twitter/X developer portal, enable 3‑legged OAuth and set permissions to Read and Write.
- Add the callback URL provided by Firebase:
- https://<your-project-id>.firebaseapp.com/__/auth/handler

3) iOS URL Schemes

- In Xcode target Info → URL Types, add your reversed client ID and any needed custom schemes.
- Ensure your app can open the Firebase redirect and return to your app after auth.
4) Sign‑In Flow (Code)

## Option A — OAuth 2.0 User Context (recommended if your Twitter app supports it)

- During Firebase Twitter sign‑in, request scopes that include posting (e.g., tweet.write).
- Retrieve the OAuth access token (and refresh token if available) from the credential result.
- Call Twitter API v2 POST /2/tweets with the user access token.

## Option B — OAuth 1.0a User Context (classic 3‑legged OAuth)

- Exchange tokens after sign‑in and sign requests with consumer key/secret + oauth token/secret.
- Use a small signer utility or a library capable of OAuth 1.0a signing.
