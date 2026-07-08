<div align="center">

# MeetMind 🎙️

### *Turn meeting chaos into clear action*

![Flutter](https://img.shields.io/badge/Flutter-3.41.9-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11.5-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Gemini AI](https://img.shields.io/badge/Gemini-1.5%20Flash-4285F4?style=for-the-badge&logo=google&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-FFD700?style=for-the-badge)

</div>

---

## ✨ About

**MeetMind** is an AI-powered meeting summarizer built with Flutter and Google Gemini 1.5 Flash. Paste any meeting transcript and get an instant structured summary — bullet-point highlights, action items with owners and deadlines, and key decisions — all saved locally so your team never loses track of what was agreed.

---

## 💡 Use Cases

- 👨‍🎓 **Students** — Summarize lecture recordings and study group sessions into clear notes
- 👥 **Teams** — Extract action items and decisions from long standup or sprint planning transcripts
- 🚀 **Founders** — Distill investor calls and client meetings into actionable next steps
- 🏢 **Agencies** — Keep client meeting records organized with auto-extracted deliverables and deadlines

---

## 📱 Screenshots

> Screenshots coming soon

---

## 🚀 Features

- 🎙️ **Transcript Input** — Paste any meeting transcript, interview notes, or call recording text
- 🤖 **AI Summarization** — Gemini 1.5 Flash extracts structured insights in seconds
- 📝 **3–5 Bullet Summary** — Concise meeting highlights, automatically generated
- ✅ **Action Items** — Each action item includes the task, owner, and deadline
- 🏛️ **Key Decisions** — Important decisions extracted and listed separately
- 📅 **Auto-Fill Title & Date** — Leave them blank and the AI fills them in from the transcript
- ✏️ **Edit Meetings** — Update any saved meeting via the edit icon on the card
- 🗑️ **Delete with Confirmation** — Confirmation dialog before permanently removing a meeting
- 💾 **Local History** — All meetings saved with Hive — works fully offline
- 📤 **Share Summary** — Export the full formatted summary via `share_plus`
- 🎬 **Smooth Animations** — Slide transitions and staggered card animations throughout
- 🎞️ **Onboarding Flow** — Guided intro slides on first launch
- ✨ **Splash Screen** — Navy & Gold branded launch experience
- ⚙️ **Settings Screen** — Clear all data option with confirmation

---

## 🤖 AI Output Format

MeetMind sends your transcript to Gemini and receives a structured JSON response:

```json
{
  "title": "Q3 Product Planning Meeting",
  "date": "Jun 16, 2026",
  "summary": [
    "Team aligned on launching the mobile app by end of Q3",
    "Budget approved for additional design resources",
    "Customer feedback from pilot users reviewed and prioritized"
  ],
  "action_items": [
    {
      "task": "Finalize onboarding flow wireframes",
      "owner": "Sarah",
      "deadline": "Jun 20"
    },
    {
      "task": "Set up beta testing group",
      "owner": "Ravi",
      "deadline": "Jun 25"
    }
  ],
  "key_decisions": [
    "Ship MVP without dark mode — add in v1.1",
    "Use Firebase for auth instead of custom backend"
  ]
}
```

---

## 🛠️ Tech Stack

| Technology | Version / Package |
|---|---|
| **Flutter** | 3.41.9 |
| **Dart** | 3.11.5 |
| **AI Model** | Google Gemini 1.5 Flash |
| **Local Storage** | `hive` + `hive_flutter` |
| **Share** | `share_plus` |
| **Fonts** | `google_fonts` — Poppins |
| **Networking** | `http` |
| **Date Formatting** | `intl` |

---

## ⚙️ Getting Started

### Prerequisites
- Flutter SDK 3.41+ installed
- A [Google AI Studio](https://aistudio.google.com) API key for Gemini

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-username/meeting_summarizer.git
cd meeting_summarizer

# 2. Install dependencies
flutter pub get

# 3. Add your Gemini API key
#    Open lib/services/gemini_service.dart and replace the key:
#    const _apiKey = 'YOUR_GEMINI_API_KEY';

# 4. Run the app
flutter run
```

> **Supported targets:** Android, iOS, Web, Windows, macOS, Linux

---

## 📖 How to Use

1. **Launch** the app and complete the one-time onboarding
2. **Tap +** on the Home screen to summarize a new meeting
3. **Paste your transcript** into the input area
4. **Add a title and date** — or leave them blank and let the AI fill them in automatically
5. **Tap "Summarize with AI"** — Gemini processes your transcript in seconds
6. **View your results:**
   - 3–5 bullet-point meeting summary
   - Action items with task, owner, and deadline
   - Key decisions made during the meeting
7. **Share the summary** via any app using the 📤 button
8. **Meeting saved automatically** — browse all meetings on the Home screen
9. **Edit** any meeting with ✏️ or **delete** with 🗑️ (confirmation required)

---

## 🤝 Contributing

Contributions are welcome! Feel free to open issues or submit pull requests.

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

Built with ❤️ using Flutter & Google Gemini AI

*MeetMind v1.0.0 — AI Meeting Summarizer*

</div>
