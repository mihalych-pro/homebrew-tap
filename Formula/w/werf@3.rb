class WerfAT3 < Formula
  # Held in a constant rather than inlined below: with no top-level `url`,
  # FormulaAudit/LivecheckUrlSymbol compares a literal livecheck URL against
  # itself and autocorrects it to `url :stable`, pointing livecheck at a binary.
  #
  # The channel only ever names a 3.x release, which is what pins this formula
  # to the series. Aliases/werf points here, which is why this one is linked
  # and werf@2 is keg-only.
  STABLE_CHANNEL = "https://tuf.werf.io/targets/channels/3/stable".freeze

  desc "Consistent delivery tool for Kubernetes"
  homepage "https://werf.io/"
  license "Apache-2.0"

  livecheck do
    url STABLE_CHANNEL
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :page_match
  end

  on_macos do
    on_intel do
      url "https://tuf.werf.io/targets/releases/3.15.0/darwin-amd64/bin/werf"
      sha256 "8665a8e637ed72a420fc9ec8edf04e9780ba2398b59e17ff04deb35b552efa68"
    end
    on_arm do
      url "https://tuf.werf.io/targets/releases/3.15.0/darwin-arm64/bin/werf"
      sha256 "1267f084dfc519efc92bc69133b81637e8a98ca6ed2a36a10fdbd048308b5917"
    end
  end

  on_linux do
    on_intel do
      url "https://tuf.werf.io/targets/releases/3.15.0/linux-amd64/bin/werf"
      sha256 "52c9cb4bc35905a4e09d5698b295be1c57b1af0f0723071baf21ec0f110abaa5"
    end
    on_arm do
      url "https://tuf.werf.io/targets/releases/3.15.0/linux-arm64/bin/werf"
      sha256 "c0d5d6e9564b04b9ad247468e142bedb7a2eadf718af3af29514ef0fbf9723d5"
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
