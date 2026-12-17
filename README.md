# LiquidCode

LiquidCode is a friendly AI coding and chat assistant for Windows and Android, built with Flutter and Dart.

## AI without an API key

LiquidCode uses [Ollama](https://ollama.com/) by default. Ollama runs an open model locally, so you do not need an API key, account, or paid API subscription.

1. Install Ollama.
2. Run `ollama run qwen2.5:3b` in a terminal and wait for the model download.
3. Keep Ollama running.
4. Open LiquidCode. The default endpoint is `http://localhost:11434/v1` and the model is `qwen2.5:3b`.

You can change the local endpoint and model in Settings. The assistant has a friendly, respectful Russian-first system instruction and can handle casual conversation as well as coding questions.

The model download is a one-time step. The first reply may take longer while the model loads.

## Android note

On Android, `localhost` means the phone itself. To use Ollama running on a separate computer, set the endpoint in LiquidCode to that computer's reachable local-network address and configure Ollama/network access accordingly. Do not expose the Ollama port to the public internet.

## Build

```bash
flutter pub get
flutter build apk --release
flutter build windows --release
```

GitHub Actions builds Android APK and Windows artifacts. The Windows installer script is in `installer/LiquidCode.iss`.

## Project status

The app currently provides the chat foundation and local-model connection. A full IDE with project explorer, editor tabs, preview, project generation, and safe code execution remains future work.
