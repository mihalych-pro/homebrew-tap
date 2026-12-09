# The binary is `dmt`; the formula is named after the upstream project so that
# `brew search deckhouse` finds it and it does not squat the short name.
class DeckhouseModuleTool < Formula
  desc "Linter, renderer and test runner for Deckhouse modules"
  homepage "https://github.com/deckhouse/dmt"
  license "Apache-2.0"

  livecheck do
    url :stable
    # The latest GitHub release rather than tags, which livecheck would read by
    # default: the binaries are release assets, and a tag has preceded its
    # release by up to a day (v0.2.8).
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.13/dmt-0.2.13-darwin-amd64.tar.gz"
      sha256 "55cdde3637a2d6e3062730715da8bf6e73e2000ffd54ae8d1f1bf1a2f43e1c0b"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.13/dmt-0.2.13-darwin-arm64.tar.gz"
      sha256 "5bbe5702bc72e1e96405d3c98b2e01204cc50356e0d9e58415c49bd725c4941c"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.13/dmt-0.2.13-linux-amd64.tar.gz"
      sha256 "227a45368a995a5e37b5d21a16bc1c14970082f2b5d2da607f4094d514b3bb71"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.13/dmt-0.2.13-linux-arm64.tar.gz"
      sha256 "e221188c6dc6564dc4768e8ce0f6e859a47685accaaf2ae84be5f8cf380c84d7"
    end
  end

  def install
    bin.install "dmt"
    generate_completions_from_executable(bin/"dmt", shell_parameter_format: :cobra)
  end

  test do
    assert_match "dmt version: v#{version}", shell_output("#{bin}/dmt --version")

    (testpath/"testmod/module.yaml").write <<~YAML
      name: testmod
      weight: 900
      namespace: d8-testmod
    YAML
    (testpath/"testmod/Chart.yaml").write <<~YAML
      name: testmod
      version: 0.0.1
    YAML

    # The module is deliberately incomplete: dmt must load it, run the linters
    # and exit non-zero with the findings it reported.
    output = shell_output("#{bin}/dmt lint #{testpath}/testmod 2>&1", 1)
    assert_match "definition-file", output
    assert_match "Lint failed", output

    assert_match "#compdef dmt", (zsh_completion/"_dmt").read
  end
end
