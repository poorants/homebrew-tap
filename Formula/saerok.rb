class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.3.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.3.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b3490d307dcbd85edd36e3696b12db28cac5efd12bf018f638dfd10248282902"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d2941ed0e0d32a51c31f94c86ebf5ad0a44833665e427ffbacbadfa7ca35ed1c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2d7562a45394c267db8162ee7e0f6a1cf1fc1c9389a4fd5b2c9dc04802bb75ec"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.3.0/saerok_v0.3.0_darwin_arm64.tar.gz"
      sha256 "e4fc0d5fd5aa521d7143b69df2bf0b5a85aec8f3e0b14d0dc1da084e26a67c01"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.3.0/saerok_v0.3.0_linux_arm64.tar.gz"
      sha256 "e67268a1895ce50ffafc6ffc86c4272647137a117bbb94033c9fc767015b75a9"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.3.0/saerok_v0.3.0_linux_amd64.tar.gz"
      sha256 "31f71986a4c0fdd3236d9d74d29d754c503249baf2ce3255a5b32a155c8e0e2a"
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
