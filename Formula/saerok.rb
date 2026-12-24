class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.1.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.1.0/saerok_v0.1.0_darwin_arm64.tar.gz"
      sha256 "f31f9cc54e78ad5f4eaf05697ebdcc68d111334df59c2f5a8c745ca15f5c2565"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.1.0/saerok_v0.1.0_linux_arm64.tar.gz"
      sha256 "2ac4553816b430a64496f08e9702b9883e300394300455e418da4ac5cab72d9f"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.1.0/saerok_v0.1.0_linux_amd64.tar.gz"
      sha256 "cab9fc10a9e2709cc8d73e9d773f0635d1ad82b9c452cd0d88b8ba85d4d5f70e"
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
