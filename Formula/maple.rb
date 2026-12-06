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
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.4/maple-v0.6.4-aarch64-apple-darwin.tar.gz"
      sha256 "acfa292f4aa5b1c7b27a6c9514828061ad8040d0cd5befc1cdcc219dc27f10b2"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.4/maple-v0.6.4-x86_64-apple-darwin.tar.gz"
      sha256 "3a211a5c58f957adbb3907853ddae919099463241e508f22c240622aa35a3d4b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.4/maple-v0.6.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0ac4b66f9f2d30f9419e8f56ed2bd9b3315a6fceb1020ff0c7e3280e33c281de"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.4/maple-v0.6.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a5ca119aa956b57f5427706f82a6cb6f58214443265d4983ae87304c5fc93aaf"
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
