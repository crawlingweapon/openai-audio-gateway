# Repository Guidelines

## Project Structure

- `main.go` provides the CLI and starts the OpenAI-compatible audio gateway.
- `server/` contains HTTP handlers for speech-to-text and text-to-speech, upstream failover, and API middleware.
- `transcode/` wraps ffmpeg and handles audio formats and WAV headers. `config/` loads, validates, and reloads YAML configuration.
- `logging/` and `metrics/` provide structured logging and Prometheus metrics. The sample configuration is `config.example.yaml`, and the systemd unit is `deploy/audio-gateway.service`.

## Build and Run Locally

Use the Go version declared in `go.mod`. Install `ffmpeg` on PATH to exercise audio conversion.

- `go build -o audio-gateway .` builds the gateway binary. On Windows, use `audio-gateway.exe` as the output name.
- Copy `config.example.yaml` to `config.yaml` and set the upstream URLs for your speech backends.
- `go run . configtest -config config.yaml` validates local configuration.
- `go run . serve -config config.yaml` starts the gateway. The sample listens on port 8086.

## Coding Style and Configuration

Format changed Go files with `gofmt -w <file.go>`. Use tabs for Go indentation, mixed caps for Go identifiers, and snake_case for YAML keys, such as `max_upload_bytes`. When changing configuration fields or defaults, update the sample YAML and relevant README examples. Keep local credentials and `generated_keys.yaml` out of commits.

## Testing

Keep tests alongside their packages in `*_test.go` and use descriptive `Test...` names. Handler integration tests in `server/` use `net/http/httptest` to stand in for live backends. `TestToWAVRealFFmpeg` skips when ffmpeg is unavailable.

Run `go test -timeout 120s ./...` for the full suite or `go test ./server -run '^TestE2E'` for handler integration tests. CI also checks `gofmt -l .`, `go vet ./...`, and `go build ./...`.

## Commits and Pull Requests

Follow the recent `fix:` pattern for bug fixes and name the behavior that changed, as in `fix: patch RIFF/data sizes after ffmpeg pipe transcode`. In the PR description, explain the user-visible behavior, note API or configuration changes, list the checks you ran, and link the related issue when one exists.
