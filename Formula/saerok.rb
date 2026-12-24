class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.4.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.4.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b6d40721cdb5d05b00c33fbb090678d00144013f8068bff5ccf379cbd9022efa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e4a81eaa9541e2e8db4c4046480447bd2ed8036b353e4d702f2d4e8126de5f3e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "e55ea14462e7463751193ca61f6d1ac1a12563795825a329f58fb5965872bb7b"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.4.0/saerok_v0.4.0_darwin_arm64.tar.gz"
      sha256 "139e223725a0c2d747efde57468b9c4e71dc5272542b13eb65e685ae26b38e96"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.4.0/saerok_v0.4.0_linux_arm64.tar.gz"
      sha256 "8839cd1546d906a730c97f0073c775ba4d2b421674ac743ae1d95e17d814d037"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.4.0/saerok_v0.4.0_linux_amd64.tar.gz"
      sha256 "1c6e3dce0341502186950a5f3618d046a1bd6630ad8b87e177a73f15cb4f7b79"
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
