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
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.1/maple-v0.7.1-aarch64-apple-darwin.tar.gz"
      sha256 "409a97b5ff7c63ac471d8b4a46f33e563e4deb6a52b8a80d35164ac0cbed9ad2"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.1/maple-v0.7.1-x86_64-apple-darwin.tar.gz"
      sha256 "e3227aed5373ef2907313192465dd4cf28b9e13917f553fe2676ac936d801466"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.1/maple-v0.7.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "814df6501aeb01a937e57667df0f14da49a4be2bc51b515baaf72cf62eeff3f5"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.7.1/maple-v0.7.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "cb896f3bf18633dfb760a4e1aa869e1b861229df9ce84fb6985a678f8fccb870"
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
