class WerfAT2 < Formula
  # Held in a constant rather than inlined below: with no top-level `url`,
  # FormulaAudit/LivecheckUrlSymbol compares a literal livecheck URL against
  # itself and autocorrects it to `url :stable`, pointing livecheck at a binary.
  #
  # The channel only ever names a 2.x release, which is what pins this formula
  # to the series.
  STABLE_CHANNEL = "https://tuf.werf.io/targets/channels/2/stable".freeze

  desc "Consistent delivery tool for Kubernetes"
  homepage "https://werf.io/"
  license "Apache-2.0"

  livecheck do
    url STABLE_CHANNEL
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :page_match
  end

  # Aliases/werf points at werf@3, the default since 3.x reached a stable
  # channel, so this one is not linked: both install `bin/werf`.
  keg_only :versioned_formula

  on_macos do
    on_intel do
      url "https://tuf.werf.io/targets/releases/2.85.1/darwin-amd64/bin/werf"
      sha256 "095df0da82a68bd0f3f5dfb74c57f28e6224f5c2753644a58d1b131d7ab109a7"
    end
    on_arm do
      url "https://tuf.werf.io/targets/releases/2.85.1/darwin-arm64/bin/werf"
      sha256 "ed635a7e75f04f0ed47abd81f734331b5dbd918b0d8492f056e22849ad6924e0"
    end
  end

  on_linux do
    on_intel do
      url "https://tuf.werf.io/targets/releases/2.85.1/linux-amd64/bin/werf"
      sha256 "629d436aa29eb1f262659c57d5e09087476e4122f8b8910ca41fd6bb6104e1c6"
    end
    on_arm do
      url "https://tuf.werf.io/targets/releases/2.85.1/linux-arm64/bin/werf"
      sha256 "0f0e24d3410d094fe868c13469c63b5d11957f1c4b5a4c14e09ba28f08bb36f7"
    end
  end

  # `werf config graph` in the test reports telemetry to telemetry.werf.io;
  # the test must not phone home. Install only runs `werf completion`, offline.
  deny_network_access! :test

  def install
    bin.install "werf"
    # The TUF repository serves a bare binary, so the executable bit is not
    # preserved by the download; Cleaner only keeps a bit that is already set.
    chmod 0555, bin/"werf"

    # werf takes the shell as `--shell=zsh`; with the cobra format it silently
    # returns the bash script for every shell.
    generate_completions_from_executable(bin/"werf", "completion", shell_parameter_format: :arg)
  end

  test do
    werf_config = testpath/"werf.yaml"
    werf_config.write <<~YAML
      configVersion: 1
      project: quickstart-application
      ---
      image: vote
      dockerfile: Dockerfile
      context: vote
      ---
      image: result
      dockerfile: Dockerfile
      context: result
      ---
      image: worker
      dockerfile: Dockerfile
      context: worker
    YAML

    output = <<~YAML
      - image: result
      - image: vote
      - image: worker
    YAML

    system "git", "init"
    system "git", "add", werf_config
    system "git", "commit", "-m", "Initial commit"

    assert_equal output,
      shell_output("#{bin}/werf config graph").lines.sort.join

    assert_match version.to_s, shell_output("#{bin}/werf version")

    assert_match "#compdef werf", (zsh_completion/"_werf").read
  end
end
