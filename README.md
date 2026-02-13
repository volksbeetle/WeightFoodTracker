# WeightFoodTracker

An iOS app for tracking daily weight and food intake with AI-powered calorie estimation from food photos.

## Features

- **Dashboard** - Daily summary with weight, calorie progress, quick actions, and weekly stats
- **Weight Tracking** - Log weight entries with notes, view history, set a goal weight, and visualize trends with charts
- **Food Logging** - Record meals by type (breakfast, lunch, dinner, snack), track daily calories against a configurable goal
- **AI Food Scanner** - Take a photo of your food and get automatic identification and calorie estimation powered by GPT-5
- **Charts** - Weight trend line charts and daily calorie bar charts using Apple Charts
- **On-Device Fallback** - Falls back to Vision/CoreML (MobileNetV2) when no API key is configured

## Tech Stack

| | |
|---|---|
| **UI** | SwiftUI |
| **Architecture** | MVVM |
| **Persistence** | CoreData |
| **Local ML** | Vision + CoreML |
| **Cloud AI** | OpenAI GPT-5 |
| **Charts** | Apple Charts |
| **Security** | Keychain (API key storage) |

## Requirements

- iOS 16.0+
- Xcode 15.0+

## Setup

1. Clone the repo
   ```
   git clone https://github.com/volksbeetle/WeightFoodTracker.git
   ```
2. Open `WeightFoodTracker.xcodeproj` in Xcode
3. Build and run on a simulator or device

### AI Food Recognition (Optional)

To enable AI-powered calorie estimation:

1. Get an API key from [OpenAI](https://platform.openai.com/api-keys)
2. In the app, go to **Scan** tab → tap the **gear icon** → enter your API key → **Save**

Without an API key, the app uses on-device ML for food identification with manual calorie entry.

## Project Structure

```
WeightFoodTracker/
├── Models/            # CoreData entities (Weight, FoodEntry)
├── ViewModels/        # WeightViewModel, FoodViewModel, CameraViewModel
├── Views/
│   ├── Dashboard/     # Main overview screen
│   ├── Weight/        # Weight list, add, chart
│   ├── Food/          # Food log, add, detail
│   ├── Camera/        # Photo capture & AI recognition
│   └── Settings/      # API key management
├── Services/          # OpenAIService, FoodRecognitionService, PersistenceController
└── Utilities/         # KeychainHelper, CalorieDatabase, Extensions
```
