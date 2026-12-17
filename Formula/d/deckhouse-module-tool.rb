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
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.15/dmt-0.2.15-darwin-amd64.tar.gz"
      sha256 "d0d4aed1b858edae2ffd706d06ac478742914a8286b0162ec9f3161528e41340"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.15/dmt-0.2.15-darwin-arm64.tar.gz"
      sha256 "642eee790f99f87a71c7ed3cab4cf00bdc84d9aa2651408412294f554880919e"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.15/dmt-0.2.15-linux-amd64.tar.gz"
      sha256 "4406f9290eeaec5f18498c6a21c8f3ca3b0dd8dc1a9e913dcf72c4668df48668"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.15/dmt-0.2.15-linux-arm64.tar.gz"
      sha256 "625ca5039c9a0c83fb72769dccf3ae69a53683a01410afc4f2345cf6415cf468"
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
