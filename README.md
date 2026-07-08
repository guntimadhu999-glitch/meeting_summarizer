# MeetMind - AI Meeting Summarizer

![Flutter](https://img.shields.io/badge/Flutter-3.41.9-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.11.5-blue?logo=dart)
![Gemini AI](https://img.shields.io/badge/Gemini-1.5%20Flash-orange?logo=google)
![License](https://img.shields.io/badge/License-MIT-green)

> Turn meeting chaos into clear action

## About
MeetMind is an AI-powered Flutter app that transforms messy meeting transcripts into clean summaries, action items with owners and deadlines, and key decisions in seconds.

## Screenshots
Screenshots coming soon

## Use Cases
- Team leads: share clean meeting summaries instantly
- Students: summarize group project discussions
- Founders: track client meeting action items
- Agencies: extract tasks from client calls

## Features
- Paste any meeting transcript
- Auto-fill meeting title and date if left empty
- AI extracts 3 to 5 bullet summary
- Action items with task, owner, and deadline
- Key decisions made in the meeting
- Save all meetings locally with Hive
- Edit and delete meetings with confirmation
- Share full summary as formatted text
- Navy and Gold premium UI with smooth animations
- Onboarding slides on first launch
- Undo delete with 7-second toast

## Tech Stack
| Technology | Purpose |
|---|---|
| Flutter 3.41.9 | UI framework |
| Gemini 1.5 Flash | AI analysis |
| Hive | Local storage |
| share_plus | Export and share |
| google_fonts Poppins | Typography |

## Getting Started
git clone https://github.com/guntimadhu999-glitch/meeting_summarizer.git
cd meeting_summarizer
flutter pub get

Add your Gemini API key in lib/services/gemini_service.dart

flutter run

## How to Use
1. Tap + to add a new meeting
2. Enter title and date, both are optional and auto-fill
3. Paste your meeting transcript
4. Tap Analyze with AI
5. View summary, action items, and key decisions
6. Share or save for later

## Contributing
Contributions are welcome!

## License
MIT License