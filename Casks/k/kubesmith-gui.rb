cask "kubesmith-gui" do
  arch arm: "arm64", intel: "amd64"

  version "1.1.0"
  sha256 arm:          "65ecc0894b49c1866d0bf195de41855d8727149aa6e0d4efedff15ffbd5e1e71",
         intel:        "fe968e9f39dae403f89962e06839e3579dcb97cebf589520479bdb83dbe4d8a2",
         arm64_linux:  "4f4b987d09fe74b9f149846062747257a0c0811cbc1c26869d031a844dd529d0",
         x86_64_linux: "b93883874aa217665ae39d178e4965267b602ccc06aa6e879d6f9e43459d85ac"

  on_macos do
    url "https://github.com/mihalych-pro/kubesmith/releases/download/v#{version}/kubesmith-gui-macos-#{arch}.dmg"

    app "Kubesmith.app"
    binary "#{appdir}/Kubesmith.app/Contents/MacOS/kubesmith-gui"

    zap trash: [
      "~/Library/Caches/pro.mihalych.kubesmith",
      "~/Library/Preferences/pro.mihalych.kubesmith.plist",
      "~/Library/Saved Application State/pro.mihalych.kubesmith.savedState",
      "~/Library/WebKit/pro.mihalych.kubesmith",
    ]

    caveats <<~EOS
      Kubesmith is not notarised. If Gatekeeper blocks the first launch,
      allow it in System Settings > Privacy & Security > Open Anyway.
    EOS
  end
  on_linux do
    url "https://github.com/mihalych-pro/kubesmith/releases/download/v#{version}/kubesmith-gui-linux-#{arch}.tar.gz"

    binary "kubesmith-gui"

    zap trash: [
      "~/.cache/pro.mihalych.kubesmith",
      "~/.local/share/pro.mihalych.kubesmith",
    ]

    caveats <<~EOS
      Kubesmith supports Linux with glibc 2.43 or later and needs GTK 3 and WebKitGTK 4.1.
      On Ubuntu 26.04, install the runtime with:
        sudo apt install libwebkit2gtk-4.1-0
    EOS
  end

  name "Kubesmith"
  desc "Desktop editor for Kubernetes kubeconfig files"
  homepage "https://github.com/mihalych-pro/kubesmith"

  livecheck do
    url :url
    strategy :github_latest
  end
end
