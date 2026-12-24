class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.2.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9724cd6ad746cac903633180acfe0cda8aca82632ce20807a657830d399ebc47"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d42ed1c43467b7e1d840b2cf9b0ff5b4a6b6c9ae602355c66d699fd804ce07c0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "cf6f4e31eb9c651e4aea1e51c6a1ef2a24f2b7c24265824cd6277fec08bbb49d"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.2.0/saerok_v0.2.0_darwin_arm64.tar.gz"
      sha256 "f04f62d18c38b2f81927942d8a871552cb08f22c44620b016b6950828f72d8ce"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.2.0/saerok_v0.2.0_linux_arm64.tar.gz"
      sha256 "b8ab795149061c464259fd91c4f3b93bab2ddcb6590e8af71a9ecb4d43a58ede"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.2.0/saerok_v0.2.0_linux_amd64.tar.gz"
      sha256 "1d59be5f78d77d5dda9094ffd1bf4c57d0e8593e2a18cdfcea8bfe35490a820a"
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
