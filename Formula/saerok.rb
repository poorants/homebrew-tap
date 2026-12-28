class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.10.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.10.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cbcc31cefd991b45675b7a6b546d7e0b592d149670fa11f21ccac0a6b189265e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c8532de2643ac3616564d9bd5387e7a0da265d50a77bac1905e50fbce676f8f1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "768abd756fc948c85428b3449c5a4cc2e8b9434bdcd29f670732f2efb3fde1b6"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.10.0/saerok_v0.10.0_darwin_arm64.tar.gz"
      sha256 "0f202ca6fd645c3fec5dba71f1b0bb447765af7be889169e492dd628484375d4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.10.0/saerok_v0.10.0_linux_arm64.tar.gz"
      sha256 "af97e916441915abc239ee634b7116da9648763b579ddc84df938ce3192f5640"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.10.0/saerok_v0.10.0_linux_amd64.tar.gz"
      sha256 "1311b6d2ce813268a76eec1edee85a088b0b7394d03fa1318eeaec115aef0d7a"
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
