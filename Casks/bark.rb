cask "bark" do
  arch arm: "arm64", intel: "x64"
  os linux: "linux-"
  url_end = on_system_conditional macos: "dmg", linux: "AppImage"

  version "0.1.31"
  sha256 arm:          "9fa06dfe3c8839a7f94d08dfba3268999122122c4ae15916df1bcb4243f1ecb7",
         intel:        "45f10f8caf6c303fedc0b72cb18e845fdfc20895ea83128d033528d2257471c2",
         arm64_linux:  "09aa00dbf473913d71a9dbc4dc7a7de9b1dcd8023dec409038195f48191a3980",
         x86_64_linux: "cc49b4c90ad18b14bb89fa7e36d7a09643a0da2f9368747378d0fb267ef08cd5"

  on_macos do
    depends_on macos: :ventura

    app "Bark.app"
    binary "#{appdir}/Bark.app/Contents/Resources/bark"

    uninstall quit: "dev.bark.browser"

    zap trash: [
      "~/Library/Application Support/Bark",
      "~/Library/Caches/dev.bark.browser",
      "~/Library/Caches/dev.bark.browser.ShipIt",
      "~/Library/HTTPStorages/dev.bark.browser",
      "~/Library/HTTPStorages/dev.bark.browser.binarycookies",
      "~/Library/Logs/Bark",
      "~/Library/Preferences/dev.bark.browser.plist",
    ]
  end
  on_linux do
    app_image "Bark-#{version}-linux-#{arch}.AppImage", target: "Bark.AppImage"

    zap trash: "~/.config/Bark"
  end

  url "https://github.com/Makisuo/bark-releases/releases/download/v#{version}/Bark-#{version}-#{os}#{arch}.#{url_end}"
  name "Bark"
  desc "Arc-style Chromium browser with built-in AI agent control"
  homepage "https://barkbrowser.com/"

  auto_updates true
end
