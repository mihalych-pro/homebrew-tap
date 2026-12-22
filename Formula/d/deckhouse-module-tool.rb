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
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.17/dmt-0.2.17-darwin-amd64.tar.gz"
      sha256 "b230a81b336a397a8b45f34f43e84cf01c709bee36211e9ffd9324e65589495b"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.17/dmt-0.2.17-darwin-arm64.tar.gz"
      sha256 "f80b05cc590ceebe05c947d719f01c7055e4c9ac24151497c4440054d05b5282"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.17/dmt-0.2.17-linux-amd64.tar.gz"
      sha256 "958bcacbf5b66ad6d06e60cbed0756358dbeab6b7626ce117fa5ff39af7bc651"
    end
    on_arm do
      url "https://github.com/deckhouse/dmt/releases/download/v0.2.17/dmt-0.2.17-linux-arm64.tar.gz"
      sha256 "2adcbfd8f06510e3483a500f8f00f0740dbc0d8a9ab25b121e7d6adcc82cd905"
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
