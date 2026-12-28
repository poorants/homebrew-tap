class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.8.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.8.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d410b1b9e3535c7c7e1b5e63fa0827b1646f4128f181199c4a607edb47a2e64a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c0b5300c479bd1d7f893449b77cdd985081f58cdccea6436444626d199f08661"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "769e4e74ea7989c38fdcbf595ec106f1bc1f73eb3c25a4c88408806c9025134f"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.8.0/saerok_v0.8.0_darwin_arm64.tar.gz"
      sha256 "812caadff4a4c8a8743d3a953c616c5aefc7eb02552422354a3c2091c57d0a52"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.8.0/saerok_v0.8.0_linux_arm64.tar.gz"
      sha256 "9ce426583d7a65478fa849157e69b6b2dc05de2d3f4b3b89c6d26e0f091e4bc5"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.8.0/saerok_v0.8.0_linux_amd64.tar.gz"
      sha256 "c8d30b4b1fc0b4dead97272e280c9d4892597d725c0bfbed30360085b59b11fe"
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
