class Live2text < Formula
  desc "🎤 Speak → 💬 Live text on your Touch Bar!"
  homepage "https://github.com/roboloop/live2text"
  url "https://github.com/roboloop/live2text/archive/refs/tags/0.7.0.tar.gz"
  sha256 "e341d44e17d4f9d93551395c0250f691e6933436c17d6365e5a1cde9d88313f6"
  license "MIT"
  head "https://github.com/roboloop/live2text.git", branch: "main"

  depends_on "go" => :build
  depends_on "portaudio"

  def install
    ENV["CGO_ENABLED"] = "1"

    version = "0.7.0"
    build_time = Time.now.utc.iso8601
    go_version = Utils.safe_popen_read("go", "version").strip.sub(/^go version /, "")
    ldflags = %W[
      -s -w
      -X 'live2text/internal/env.Version=#{version}'
      -X 'live2text/internal/env.BuildTime=#{build_time}'
      -X 'live2text/internal/env.GoVersion=#{go_version}'
    ]

    system "go", "build", "-trimpath", *std_go_args(ldflags: ldflags.join(" ")), "-o", bin/"live2text", "cmd/live2text/main.go"
  end

  def caveats
    <<~EOS
    ⚠️ Customizing live2text before the first run:

    1. Create a config file at: ~/.live2textrc
    Example:
      -btt-port: 12345
      -btt-host: 127.0.0.1

    2. Run installation in Better Touch Tool:
live2text install

    3. Run the app:
brew services restart live2text

    You can view logs with:
      #{var}/"log/live2text.log"
      #{var}/"log/live2text.err.log"

    📖 See: https://github.com/roboloop/live2text for full documentation.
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
    assert_match "0.7.0", output.lines.first
  end
end