class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.6.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.6.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ec6360e3360660481d9facf773807a34cc22de7bfd922726ca9d606892505270"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c1a0e1dd840c96ad468a0fcc4c900453d869ef16ae567f41ab96fea02732529b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3ff3c174d5d7f6f83f4f3e25b6744d8594c60c3a08ec15eff26ba20dcc8e33e3"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.6.0/saerok_v0.6.0_darwin_arm64.tar.gz"
      sha256 "84c34af4fc02d708474eaacedcb52e5012f5f2c6a4c5a6709efedf3c852d2483"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.6.0/saerok_v0.6.0_linux_arm64.tar.gz"
      sha256 "cf90298b8899c5c9707d3720bbe489b90c8a0d473e850b45ccf68c610aa3c090"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.6.0/saerok_v0.6.0_linux_amd64.tar.gz"
      sha256 "811a6ffe4ddafbfc2551f316f9ed85288513e5217abf53b84dae852875f682a9"
    end
  end

  def install
    bin.install "saerok"
  end

  service do
    run [opt_bin/"saerok", "serve"]
    keep_alive true
    log_path var/"log/saerok.log"
    error_log_path var/"log/saerok.log"
  end

  def caveats
    <<~EOS
      To connect Claude Code:
        claude mcp add --scope user saerok -- "#{opt_bin}/saerok" mcp

      To share it with your other devices over Tailscale:
        brew services start saerok
    EOS
  end

  test do
    ENV["SAEROK_DB"] = testpath/"test.db"
    (testpath/"notes/acme/web/resources").mkpath
    (testpath/"notes/acme/web/resources/limits.md").write "# Limits\n\nThe payment API allows ten calls a second.\n"
    system bin/"saerok", "import", testpath/"notes"
    assert_match "ten calls", shell_output("#{bin}/saerok search payment API")
  end
end
