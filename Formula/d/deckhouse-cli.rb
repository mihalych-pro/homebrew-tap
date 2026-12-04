# The binary is `d8`; the formula is named after the upstream project so that
# `brew search deckhouse` finds it and it does not squat the short name.
class DeckhouseCli < Formula
  desc "Command-line client for the Deckhouse Kubernetes Platform"
  homepage "https://deckhouse.io/"
  # Fallback spec, reached on linux-arm64 and nowhere else: every other platform
  # is overridden by an `on_macos`/`on_linux` block below. Upstream publishes no
  # linux-arm64 binary, and the `depends_on arch: :x86_64` below is what refuses
  # to install there -- but a spec still has to resolve, because `brew tap` loads
  # every formula under every OS/arch pair (`Readall.valid_tap?`) and one that
  # resolves to no url raises "formula requires at least a URL", failing the
  # whole tap. Neither `depends_on arch:` nor `disable!` excuses a missing url.
  # Pointing it at the source of the same tag is core's own shape (see
  # `graalvm`) and keeps the formula from claiming an arm64 binary that does not
  # exist. Nothing is ever fetched from it: the requirement fails first.
  url "https://github.com/deckhouse/deckhouse-cli/archive/refs/tags/v0.34.11.tar.gz"
  sha256 "0ee3ccf8faa894caab5f8cf6165086e0e31e3e27702e145ae11e3488942aa9f3"
  license "Apache-2.0"

  livecheck do
    url :stable
    # The latest GitHub release rather than tags, which livecheck would read by
    # default: the binaries are release assets, and a tag has preceded its
    # release by up to three days (v0.33.29).
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/deckhouse/deckhouse-cli/releases/download/v0.34.11/d8-v0.34.11-darwin-amd64.tar.gz"
      sha256 "0a35852b3d29d0085a8060f1b2d38b63026e0e3875ffce45c7288353527020e5"
    end
    on_arm do
      url "https://github.com/deckhouse/deckhouse-cli/releases/download/v0.34.11/d8-v0.34.11-darwin-arm64.tar.gz"
      sha256 "7d734144c524078e40c8a06248f80c47d8ac352b8c7ffdbb72c9f479e0487f49"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/deckhouse/deckhouse-cli/releases/download/v0.34.11/d8-v0.34.11-linux-amd64.tar.gz"
      sha256 "6ab06a5c625288a15ce11983326f8ad328b6bd713dce29207f2bf5e92c834c9b"
    end
  end

  def install
    bin.install "bin/d8"
    generate_completions_from_executable(bin/"d8", shell_parameter_format: :cobra)
  end

  test do
    assert_match "d8 version v#{version}", shell_output("#{bin}/d8 --version")

    # `d8 k` is an embedded kubectl; the client-side version works without a cluster.
    assert_match "Client Version:", shell_output("#{bin}/d8 k version --client")

    assert_match "#compdef d8", (zsh_completion/"_d8").read
  end
end
