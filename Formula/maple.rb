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
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.1/maple-v0.6.1-aarch64-apple-darwin.tar.gz"
      sha256 "22142759203adebff8f5f0b91a5eff2c01e6efaf996b849ec8dd698bcbc0ed2f"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.1/maple-v0.6.1-x86_64-apple-darwin.tar.gz"
      sha256 "007324ddb67e368215cc9131542112a2f66c0993296fe52c63000c0f5c078716"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.1/maple-v0.6.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d28b5d4880a8f8d03d5994de1a388b21d844425c6cfdbcfd70195ef234a0be91"
    end

    on_intel do
      url "https://github.com/MapleTechLabs/maple/releases/download/v0.6.1/maple-v0.6.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "47283e281baef59191286bac6c512d78213c87788d2c7f6612523586d6600983"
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
