class OnionGen < Formula
  desc "Vanity address generator for Tor Onion Service v3"
  homepage "https://github.com/mihalych-pro/onion-gen"
  license "Apache-2.0"

  livecheck do
    url :stable
    # The latest GitHub release rather than tags, which livecheck would read by
    # default: the binaries are release assets, attached only once the release
    # workflow finishes after the tag.
    strategy :github_latest
  end

  # Upstream publishes a `<asset>.sha256` beside every binary; the bump script
  # checks each download against it before writing the checksum here.
  on_macos do
    on_intel do
      url "https://github.com/mihalych-pro/onion-gen/releases/download/v1.0.3/onion-gen-darwin-amd64"
      sha256 "88a2c8d7e1b276d10c1c9a575d33bb0d4fca1cdf186bb895c74c8a05284a89bb"
    end
    on_arm do
      url "https://github.com/mihalych-pro/onion-gen/releases/download/v1.0.3/onion-gen-darwin-arm64"
      sha256 "524190c2746660b2f739a0353c5091b9387443243b506c73165f854b6ab368fc"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mihalych-pro/onion-gen/releases/download/v1.0.3/onion-gen-linux-amd64"
      sha256 "387e140b5210399f69fde5889bb6b4f757940a70a06814bbbb39cf772da8a876"
    end
    on_arm do
      url "https://github.com/mihalych-pro/onion-gen/releases/download/v1.0.3/onion-gen-linux-arm64"
      sha256 "40ed6377033094f468532cd707463a7fb6c151ca17b937f33c951d9529153c65"
    end
  end

  def install
    # The release asset is a bare binary named after its platform.
    bin.install Dir["onion-gen-*"].first => "onion-gen"
    # A downloaded file has no executable bit, and Cleaner only keeps a bit
    # that is already set.
    chmod 0555, bin/"onion-gen"
  end

  test do
    assert_match "onion-gen #{version}", shell_output("#{bin}/onion-gen --version")

    # A two-symbol prefix is found within a second on one thread. The card is
    # left alone so the test does not depend on a GPU driver.
    address = shell_output("#{bin}/onion-gen --compute cpu --threads 1 --limit 1 " \
                           "--quiet-diagnostics --filter ab --out-dir #{testpath}/keys").strip
    assert_match(/\Aab[a-z2-7]{54}\.onion\z/, address)
    assert_equal "#{address}\n", (testpath/"keys/#{address}/hostname").read

    assert_match "1 key(s) checked, 0 failed", shell_output("#{bin}/onion-gen verify #{testpath}/keys")
  end
end
