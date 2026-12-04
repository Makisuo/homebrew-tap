class Maple < Formula
  desc "OpenTelemetry observability platform"
  homepage "https://maple.dev"
  license "FSL-1.1-ALv2"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.3/maple-v0.6.3-aarch64-apple-darwin.tar.gz"
      sha256 "243f03b81c01e2ae10b3a048e052bc7580b5adf912d58ba8baeea3d7c165c3ec"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.3/maple-v0.6.3-x86_64-apple-darwin.tar.gz"
      sha256 "1da3047b841f658090f0d71b4566fbd31a008fa82471a94a1e225eb2c0e8a5ab"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.3/maple-v0.6.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "367e899bee41870a19ffc1205850b482172626a3656d0befa935b78324a52d8c"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.3/maple-v0.6.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5b2a3b265bc0c49a2f101dc182cc69331a11946519fbecb20f75036bad5d90d6"
    end
  end

  def install
    libexec.install "maple", "libchdb.so"

    (bin/"maple").write <<~SH
      #!/bin/sh
      if [ "${1:-}" = "update" ]; then
        echo "maple was installed by Homebrew; use 'brew upgrade maple' to upgrade." >&2
        exit 1
      fi

      export MAPLE_NO_UPDATE_CHECK=1
      exec "#{libexec}/maple" "$@"
    SH
    chmod 0755, bin/"maple"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/maple --version")
    assert_match "USAGE", shell_output("#{bin}/maple --help")
    assert_match "installed by Homebrew", shell_output("#{bin}/maple update 2>&1", 1)
  end
end
