class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.7.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.7.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5933b58f25f3aa91035adde765e694e2218032a5d2a67af67bd7d92d0cfdae94"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2a6988fbb22ce5445f970d72ee307e472ea3f42a5f8722f94d986b6640e11692"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "84e5e3cd44073258e51937bf162165976f302ed0880bf1e1b195d6fba8373726"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.7.0/saerok_v0.7.0_darwin_arm64.tar.gz"
      sha256 "f34aa193835f1f2a10de64ca7a2695440527b775a3ad4ab15184730667c71e2f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.7.0/saerok_v0.7.0_linux_arm64.tar.gz"
      sha256 "0f86c90e5debae6af135292e9adc543ebe7a9450be92afadcc03e3cd5af659fd"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.7.0/saerok_v0.7.0_linux_amd64.tar.gz"
      sha256 "ff1ccb3bd6e08fcab8b8ec96c521ab1ec4087cac30876a49b94ab19be2944519"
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
