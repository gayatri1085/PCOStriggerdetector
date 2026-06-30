# 🌸 PCOS Insight AI - Flutter App

**Discover what actually triggers YOUR PCOS—not the average person's.**

## Overview

PCOS Insight AI is a comprehensive Flutter application designed to help women with PCOS (Polycystic Ovary Syndrome) understand their personal health patterns through AI-powered trigger detection, cycle tracking, and hydration monitoring.

### Key Features ✨

- **🎤 Voice Logging** - Speak to log symptoms, food, and lifestyle in natural language
- **🕵️ AI Trigger Detection** - Discover personalized patterns between food, lifestyle, and symptoms
- **📊 Trigger Network Graph** - Visualize relationships between triggers and symptoms with confidence scores
- **🩸 Cycle Tracking** - Monitor your menstrual cycle and predict irregularities
- **💧 Hydration Tracker** - Track water intake and receive personalized hydration recommendations
- **🧪 Delayed Effect Analysis** - The app detects triggers that appear 24-48 hours later (not just immediately)
- **🎯 Personalized Insights** - Get recommendations based on YOUR data, not generic advice
- **📈 Progress Dashboard** - Beautiful visualizations of your health metrics and goals

## Installation & Setup

### Prerequisites

- Flutter SDK 3.0+ ([Download](https://flutter.dev/docs/get-started/install))
- Dart SDK (comes with Flutter)
- Android Studio or Xcode for emulator/device testing
- A device or emulator running Android 5.0+ or iOS 12+

### Step 1: Clone the Repository

```bash
git clone https://github.com/yourusername/pcos-insight-ai.git
cd pcos-insight-ai
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

### Step 3: Generate Hive Adapters

```bash
flutter pub run build_runner build
```

### Step 4: Run the App

**On Android:**
```bash
flutter run
```

**On iOS:**
```bash
flutter run -d iphone
```

**On Specific Device:**
```bash
flutter devices  # List available devices
flutter run -d <device_id>
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── user_profile.dart     # User data model
│   ├── daily_log.dart        # Symptoms, food, lifestyle
│   ├── cycle_event.dart      # Cycle tracking
│   └── trigger_analysis.dart # AI analysis models
├── providers/
│   └── health_provider.dart  # State management & AI logic
├── screens/
│   ├── onboarding/           # Initial setup
│   ├── dashboard/            # Home screen
│   ├── voice_logging/        # Voice input screen
│   ├── triggers/             # Trigger visualization
│   ├── cycle/                # Cycle tracking
│   ├── hydration/            # Water intake
│   └── profile/              # User profile & settings
├── utils/
│   └── theme.dart            # Colors, typography, spacing
└── assets/
    ├── images/
    ├── lottie/
    └── icons/
```

## How to Use

### First Launch - Onboarding
1. Enter your name, height, weight
2. Set your menstrual cycle info (last period date, average cycle length)
3. Set health goals (goal weight, daily water intake)
4. Start tracking!

### Daily Logging
Choose between two methods:

**Voice Logging** 🎤
- Tap the mic button
- Say things like: "I woke up with a pimple", "I had coffee", "I did 30 mins yoga"
- The AI automatically processes and logs your input

**Manual Entry** ✍️
- Manually select symptoms, foods, and lifestyle data
- Use sliders to set sleep, stress, exercise duration, water intake

### Analyzing Triggers
Navigate to the "Triggers" tab to see:
- Top triggers affecting your symptoms (ranked by confidence)
- Timing information (same day, 24h later, 48h later, 1 week later)
- Evidence supporting each trigger connection
- Recommendations for managing triggers

### Tracking Your Cycle
- View current cycle phase with personalized tips
- Log your period with flow intensity
- Get predictions for your next period
- Identify cycle irregularity patterns

### Hydration Monitoring
- Track daily water intake
- Visual progress indicator
- Personalized hydration goals based on PCOS
- Dehydration symptom tracking

## AI Trigger Detection Algorithm

The app uses temporal pattern analysis to detect triggers:

```
1. Data Collection: Logs food, symptoms, lifestyle daily
2. Pattern Matching: Compares all logs against each other
3. Delay Analysis: Checks 0h, 24h, 48h, 72h, 1-week delays
4. Confidence Scoring: (occurrences / total) × weighting factors
5. Cycle Phase Correlation: Checks if patterns vary by cycle phase
6. Output: Ranked list with confidence scores and evidence
```

### Example Detection

**User Input:**
- Day 1: Ate milk + dairy, slept 8h → Clear skin
- Day 2: Ate milk + dairy, slept 6h → Clear skin
- Day 3: Ate milk + dairy, slept 4h → Acne flare

**App Analysis:**
- Milk appears in all 3 days, not the trigger
- Sleep < 6h appears once, acne appears once
- **Result:** Sleep deprivation + dairy interaction might be the trigger
- **Confidence:** 60% (needs more data)

## Color Scheme & Design

### Brand Colors
- **Purple** `#9B59B6` - Primary
- **Pink** `#E83E8C` - Secondary
- **Orange** `#FF8C42` - Accent

### Typography
- **Headers:** Poppins Bold/SemiBold
- **Body:** Poppins Regular
- **Captions:** DM Sans Regular

## Building for Release

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/apk/release/app-release.apk
```

### Android App Bundle (for Google Play)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
flutter build ipa --release
# Output: build/ios/ipa/
```

## Publishing to Google Play Store

1. **Create a Google Play Developer Account** ($25 one-time fee)
2. **Create a signing key:**
```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

3. **Configure signing in** `android/app/build.gradle`
4. **Build the bundle:**
```bash
flutter build appbundle --release
```

5. **Upload to Google Play Console:**
   - Create new app
   - Upload AAB file
   - Add screenshots, description, privacy policy
   - Submit for review

## Publishing to Apple App Store

1. **Create Apple Developer Account** ($99/year)
2. **Create App ID** in Apple Developer Portal
3. **Create certificates and provisioning profiles**
4. **Build for iOS:**
```bash
flutter build ipa --release
```

5. **Upload using Transporter app or Xcode**

## Privacy & Data Security

✅ **Local-First Architecture**
- All health data stored locally on device using Hive
- No cloud sync by default (privacy-focused)
- No personal data leaves device unless user explicitly enables it

✅ **Encryption-Ready**
- Can add device encryption without code changes
- Supports encrypted Hive boxes for sensitive data

✅ **HIPAA Considerations**
- Not a medical device replacement
- Educational tool for personal health tracking
- Always consult healthcare providers for medical advice

## Troubleshooting

### "flutter: command not found"
```bash
export PATH="$PATH:$HOME/flutter/bin"
```

### Hive boxes not opening
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Voice recognition not working
- Android: Ensure microphone permission is granted
- iOS: Add microphone permission to `ios/Runner/Info.plist`

### App crashes on startup
```bash
flutter clean
flutter pub get
flutter run
```

## Contributing

We welcome contributions! To contribute:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## Future Enhancements 🚀

- [ ] Cloud sync with end-to-end encryption
- [ ] Apple HealthKit & Google Fit integration
- [ ] Wearable data integration (Fitbit, Apple Watch)
- [ ] AI chatbot for health questions
- [ ] Community insights (anonymized patterns)
- [ ] Export data to PDF reports
- [ ] Dark mode
- [ ] Multilingual support
- [ ] Desktop version (Web, macOS, Windows)

## License

MIT License - See LICENSE file for details

## Support & Feedback

- **Issues:** Report bugs on GitHub Issues
- **Feature Requests:** Discussions tab
- **Email:** support@pcosinsightai.com

## Disclaimer

⚠️ **Not a Medical Device**

PCOS Insight AI is an educational tracking and analytics tool. It does not:
- Diagnose or treat PCOS
- Replace medical advice from healthcare providers
- Guarantee health outcomes

Always consult with your doctor before making health decisions based on app insights.

---

**Made with ❤️ for women managing PCOS**

🌸 **Download Now** | ⭐ **Star on GitHub** | 💬 **Share Feedback**
