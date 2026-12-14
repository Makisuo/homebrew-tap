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
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.0/maple-v0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "d1c5893f55ef80bfc6b329d061f6f806309f84224de7877fbe1431bc737301c8"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.0/maple-v0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "a0eb8e998c258e1eb933e0882d747be708bb21f5ec6308240f2d1c7091fd172f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.0/maple-v0.7.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7bb87544f3a2434cbd32253b5a3f5eca2e2586ff5f787c82e1679daac2e8f753"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.0/maple-v0.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3583da69ca22b1b8730c5114ab2bc3191017f2660d84f6a9b43052d42753f4de"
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
