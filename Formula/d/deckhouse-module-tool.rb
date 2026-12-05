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
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.12/dmt-0.2.12-darwin-amd64.tar.gz"
      sha256 "9dbd1748a4e93bfb4aab8fb24a0453bf21c4e0ef0a498b186d51c2037df6de06"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.12/dmt-0.2.12-darwin-arm64.tar.gz"
      sha256 "4c12049336b58a2a94eff12536db68acd76a2d1602ef7c7b504bac2d07658d2f"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.12/dmt-0.2.12-linux-amd64.tar.gz"
      sha256 "5b4f5e8d8eb8d42b9352454b97c10b6d2f4dc3c2fa80035d4e2db79bbc62b33f"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.12/dmt-0.2.12-linux-arm64.tar.gz"
      sha256 "f1e877c4fbacc5eeed99e071312065fa8a2f9b098de4cfa9cad425b8c91d0562"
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
