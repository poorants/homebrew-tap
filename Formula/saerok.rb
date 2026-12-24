class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.5.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.5.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d248946c770a7079bec61fcbed36c22907655df30e10c4c5a435849a09974bc7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7d7d962b5c92ac83a8d74577c85246460994d43e40c6d9fc953307fcad1f187d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "f24ea4e59d852c31420a50050a39967c9f4ca2c05b1074e677c0214a30de80e0"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.5.0/saerok_v0.5.0_darwin_arm64.tar.gz"
      sha256 "0e4e74c457376971a5d59752621a94a2f92e9d5dad34c76ff59b3f8fa16c8b0e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.5.0/saerok_v0.5.0_linux_arm64.tar.gz"
      sha256 "15e50e688d05815b2fcd431922e176bb3916e5f5e53790845cdc1f16552eb333"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.5.0/saerok_v0.5.0_linux_amd64.tar.gz"
      sha256 "62f87fb0cbda55191b4e531557b12fef9563037f095850ee3ebdd8cec25c4815"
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
