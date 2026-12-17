<p align="center">
  <img src="assets/icon.png" alt="cue." width="96" height="96">
</p>

<h1 align="center">cue.</h1>

<p align="center">
  <strong>Stay one thought ahead.</strong><br>
  A local-first, real-time AI copilot for your meetings.
</p>

<p align="center">
  <a href="https://github.com/heysaad/meetring-cue-releases/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/heysaad/meetring-cue-releases?label=latest&color=black"></a>
  <img alt="Platform" src="https://img.shields.io/badge/macOS-Apple%20Silicon-black">
</p>

---

cue. listens to your meeting, transcribes it on your Mac, and runs several AI assistants side by side while the conversation is still happening. One might keep a running summary, another might flag risks, suggest questions or track action items. You write the instructions for each one.

## Download

Get the latest release from the **[Releases page](https://github.com/heysaad/meetring-cue-releases/releases/latest)**.

**Requirements:** a Mac with Apple Silicon (M1 or later).

## Install

### Quick install

```sh
curl -fsSL https://raw.githubusercontent.com/heysaad/meetring-cue-releases/main/install.sh | bash
```

### Manual install

1. Download the `.dmg` from the **[Releases page](https://github.com/heysaad/meetring-cue-releases/releases/latest)**.
2. Open the disk image and drag **cue.** to your **Applications** folder.
3. Launch cue. and allow microphone and system audio access when macOS asks.

### "cue. can't be opened" on first launch

Builds are not yet signed with an Apple Developer ID, so macOS may block the first launch. Either right-click the app, choose **Open**, then confirm, or run:

```sh
xattr -dr com.apple.quarantine /Applications/cue..app
```

### Verify your download

Each release includes a `.sha256` file next to the `.dmg`:

```sh
shasum -a 256 -c cue.<version>.arm64.dmg.sha256
```

If the check fails, download the file again.

## What it does

- **Live transcription.** Captures your microphone and system audio and transcribes locally with Whisper.
- **Configurable assistants.** Define what each assistant watches for, which model it uses and when it runs. No code changes needed.
- **Shared context.** Every assistant reads the same conversation, each with its own focus and output.
- **Local first.** Audio, transcripts and meeting history stay on your machine. You choose which AI providers see your conversation data.
- **Built-in updates.** cue. checks this repository for new releases.

## Privacy

Audio capture and transcription run on your device. Transcript text is sent only to the AI providers you configure, and only for the assistants you turn on.

## Feedback

Found a bug or have an idea? [Open an issue](https://github.com/heysaad/meetring-cue-releases/issues).

## Licenses

cue. includes third-party software, including WebRTC audio processing, whisper.cpp, abseil-cpp, pffft and rnnoise. License texts are bundled inside the app in `Resources/bin/licenses/`.
