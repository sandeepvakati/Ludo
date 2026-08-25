# 🎲 Ludo Star Pro - Flutter Ludo Game

A complete, production-ready Ludo board game built with Flutter, ready for Google Play Store publication.

## 📱 Features

### Game Modes
- **Local Multiplayer** - 2 to 4 players on the same device (pass-and-play)
- **vs Computer (AI)** - 1 to 3 human players vs AI bots with 3 difficulty levels
- **Online Multiplayer** - Framework ready for future implementation

### Core Game Logic
✅ Full standard Ludo rules implemented:
- 4 colored players: Red, Blue, Green, Yellow
- Each player has 4 tokens (pieces)
- Tokens start in HOME BASE and must reach HOME COLUMN
- Roll a 6 to move a token out of base
- Safe squares (star squares) - tokens cannot be captured here
- Capturing opponent tokens sends them back to home base
- Rolling a 6 gives an extra turn
- Triple-6 skip rule (toggleable in settings)
- Win condition: all 4 tokens reach the center HOME

### AI Features
- **Easy** - Random moves
- **Medium** - Prioritizes captures and moving tokens out of base
- **Hard** - Advanced scoring system considering:
  - Capturing opponents
  - Moving to safe squares
  - Progress towards home
  - Defensive positioning
  - Forming blocks with own tokens

### UI/UX
- Beautiful gradient home screen
- Animated dice roll
- Responsive board rendering using CustomPainter
- Player progress panels
- Turn indicators
- Pause menu
- How to Play guide
- Results screen with rankings

### Monetization (AdMob Ready)
- Banner ads on home screen
- Interstitial ads after games
- Rewarded ads (for extra dice rolls)
- Test ad unit IDs included (replace with production IDs)

### Data Persistence
- Settings saved locally
- Win/loss statistics tracking
- Game state save/load framework

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── app/                         # App configuration
├── screens/
│   ├── home_screen.dart         # Home screen with mode selection
│   ├── setup_screen.dart        # Player setup (included in home_screen.dart)
│   ├── game_screen.dart         # Main game screen
│   ├── win_screen.dart          # Victory/results screen
│   ├── settings_screen.dart     # Game settings
│   └── how_to_play_screen.dart  # Rules explanation
├── game/
│   ├── ludo_controller.dart     # Main game logic & state management
│   ├── token.dart               # Token model & movement
│   ├── dice.dart                # Dice logic & animation
│   └── ai_player.dart           # Computer AI logic
├── widgets/
│   ├── board_widget.dart        # Board rendering (CustomPainter)
│   ├── dice_widget.dart         # Animated dice widget
│   └── player_panel.dart        # Player info display
├── providers/
│   └── game_provider.dart       # State management (Provider)
├── services/
│   ├── audio_service.dart       # Sound effects
│   ├── ad_service.dart          # AdMob integration
│   └── storage_service.dart     # Local data persistence
├── models/
│   ├── player.dart              # Player model (in ludo_controller.dart)
│   └── game_state.dart          # Game state enum (in ludo_controller.dart)
└── utils/
    ├── constants.dart           # Board paths, colors, sizes
    └── helpers.dart             # Utility functions
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.0.0
- Android Studio / VS Code
- Android minSdkVersion 21, targetSdkVersion 34

### Installation

1. Clone the repository
```bash
cd /workspace
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

### Build for Release

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

## ⚙️ Configuration

### AdMob Setup

Before publishing, replace test ad unit IDs in `lib/services/ad_service.dart`:

```dart
static const String _bannerAdUnitId = 'YOUR_BANNER_AD_UNIT_ID';
static const String _interstitialAdUnitId = 'YOUR_INTERSTITIAL_AD_UNIT_ID';
static const String _rewardedAdUnitId = 'YOUR_REWARDED_AD_UNIT_ID';
```

### App Icon & Graphics

Replace placeholder assets in `assets/images/`:
- `app_icon.png` (512x512) - App icon
- Create feature graphic (1024x500) for Play Store

### Sound Effects

Add sound files to `assets/sounds/`:
- `dice_roll.mp3`
- `token_move.mp3`
- `token_capture.mp3`
- `win.mp3`
- `background_music.mp3`

Update `lib/services/audio_service.dart` to use `audioplayers` package.

## 🎮 How to Play

1. **Goal**: Be the first to move all 4 tokens from home base to center
2. **Start**: Roll a 6 to move a token out of base
3. **Move**: Tap dice to roll, then tap a token to move
4. **Capture**: Land on opponent's token to send it home
5. **Safe Squares**: Star squares protect tokens from capture
6. **Extra Turns**: Rolling 6 or finishing a token gives extra turn
7. **Triple Six**: Three consecutive 6s = lost turn (optional rule)

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2           # State management
  audioplayers: ^6.0.0       # Sound effects
  confetti: ^0.7.0           # Win celebration
  shared_preferences: ^2.3.2 # Local storage
  hive_flutter: ^1.1.0       # Local database
  google_mobile_ads: ^5.1.0  # AdMob
  flutter_launcher_icons: ^0.13.1
```

## 🔧 Customization

### Themes

Edit `lib/main.dart` to customize app theme:

```dart
theme: ThemeData(
  primarySwatch: Colors.purple, // Change brand color
  // ...
),
```

### Game Rules

Modify `lib/utils/constants.dart`:

```dart
class GameConfig {
  static bool tripleSixSkip = true; // Enable/disable triple-6 rule
  static bool strictMode = false;   // Require exact roll to finish
}
```

### AI Difficulty

Adjust AI behavior in `lib/game/ai_player.dart` by modifying the scoring weights in `_calculateMoveScore()`.

## 📱 Play Store Submission Checklist

- [ ] Replace AdMob test IDs with production IDs
- [ ] Add app icon (512x512 PNG)
- [ ] Create feature graphic (1024x500 PNG)
- [ ] Generate screenshots (at least 2 phone screenshots)
- [ ] Write privacy policy (required for apps with ads)
- [ ] Update package name in `android/app/build.gradle`
- [ ] Set version code and name
- [ ] Enable 64-bit support
- [ ] Configure Play App Signing
- [ ] Build release AAB: `flutter build appbundle --release`

## 📄 License

This project is provided as-is for educational and commercial use.

## 🤝 Contributing

Feel free to enhance this project with:
- Online multiplayer using Firebase/WebSockets
- More themes and customization options
- Additional game modes
- Improved AI algorithms
- Sound effects and music

## 📞 Support

For issues or questions, please create an issue in the repository.

---

**Built with ❤️ using Flutter**

Good luck with your Play Store submission! 🚀
