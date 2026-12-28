class Saerok < Formula
  desc "Local knowledge base for coding agents"
  homepage "https://github.com/poorants/saerok"
  version "0.9.0"
  license "MIT"

  bottle do
    root_url "https://github.com/poorants/saerok/releases/download/v0.9.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "aa53a79585cc3fe7deb712224bca3e4180c6886589bdd4a525086d9325085c4c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1364664f949032ccc5bc35662e12a8bf61d14e9c941313872de1295c92d2ecb1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "bb9fcfa04fa03ddb33269d7125ee64527bfd471c2efde498b7c7b431dd7927b8"
  end

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.9.0/saerok_v0.9.0_darwin_arm64.tar.gz"
      sha256 "5d735262e706bb291f6e4c8947301101ef401f79c77b40da1668929ea1a93952"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/poorants/saerok/releases/download/v0.9.0/saerok_v0.9.0_linux_arm64.tar.gz"
      sha256 "2cc67b10e2d8bc8348a6c4e59dfe33455c6d7f4129c567a774e2f3d9a72dc6f2"
    end
    on_intel do
      url "https://github.com/poorants/saerok/releases/download/v0.9.0/saerok_v0.9.0_linux_amd64.tar.gz"
      sha256 "717e782f8afa81528846eec56a4ee36b081dd3730dc15b38369b6c741f5efb40"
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
