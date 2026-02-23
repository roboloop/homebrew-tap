class Live2text < Formula
  desc "🎤 Speak → 💬 Live text on your Touch Bar!"
  homepage "https://github.com/roboloop/live2text"
  url "https://github.com/roboloop/live2text/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "8bc493b393ccf6dbd8d771d7264a79dc286521dc72c2e8967654df460d2b2d93"
  license "MIT"
  head "https://github.com/roboloop/live2text.git", branch: "main"

  depends_on "go" => :build
  depends_on "portaudio"

  def install
    ENV["CGO_ENABLED"] = "1"

    version = "v0.8.3"
    build_time = Time.now.utc.iso8601
    go_version = Utils.safe_popen_read("go", "version").strip.sub(/^go version /, "")
    ldflags = %W[
      -s -w
      -X 'github.com/roboloop/live2text/internal/env.Version=#{version}'
      -X 'github.com/roboloop/live2text/internal/env.BuildTime=#{build_time}'
      -X 'github.com/roboloop/live2text/internal/env.GoVersion=#{go_version}'
    ]

    system "go", "build", "-trimpath", *std_go_args(ldflags: ldflags.join(" ")), "-o", bin/"live2text", "cmd/live2text/main.go"
  end

  def caveats
    <<~EOS
      ⚙️  First-time setup for live2text:

      1. Enable the Web Server in BetterTouchTool and note the listening port

      2. Install the BetterTouchTool integration:
         live2text install [--args]

      3. Start the live2text service:
         brew services restart live2text

      📄 Logs are available at:
         #{var}/log/live2text.log
         #{var}/log/live2text.err.log

      📘 Full documentation:
         https://github.com/roboloop/live2text
EOS
  end

  service do
    run [opt_bin/"live2text", "serve"]
    keep_alive successful_exit: true
    log_path var/"log/live2text.log"
    error_log_path var/"log/live2text.err.log"
  end

  test do
    output = shell_output("#{bin}/live2text version")
    assert_match "v0.8.1", output.lines.first
  end
end
