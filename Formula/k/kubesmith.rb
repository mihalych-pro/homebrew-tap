class Kubesmith < Formula
  desc "Terminal editor for Kubernetes kubeconfig files"
  homepage "https://github.com/mihalych-pro/kubesmith"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/mihalych-pro/kubesmith/releases/download/v1.1.0/kubesmith-tui-macos-amd64.tar.gz"
      sha256 "44a6793792329919c3574b09f6c178a50ac586a197ab2bec9ef7485a4324a3e3"
    end
    on_arm do
      url "https://github.com/mihalych-pro/kubesmith/releases/download/v1.1.0/kubesmith-tui-macos-arm64.tar.gz"
      sha256 "d3ed649ec66061fa1cbff98a60b3e42422647941518f7525d9cc3a4b447f6d2d"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mihalych-pro/kubesmith/releases/download/v1.1.0/kubesmith-tui-linux-amd64.tar.gz"
      sha256 "69dd9aac9a09f1fb785c788c22e865beee3bc20e7338cc6b0ca5e3bd4bd8f596"
    end
    on_arm do
      url "https://github.com/mihalych-pro/kubesmith/releases/download/v1.1.0/kubesmith-tui-linux-arm64.tar.gz"
      sha256 "2db02866792016e06cb22be9f998aec4627041bac8478f77a0d562911388049a"
    end
  end

  def install
    bin.install "kubesmith"
  end

  test do
    assert_match "kubesmith #{version}", shell_output("#{bin}/kubesmith --version")

    # Exercise the embedded MCP server over stdio without a terminal or cluster.
    request = {
      jsonrpc: "2.0",
      id:      1,
      method:  "initialize",
      params:  { protocolVersion: "2025-11-25", capabilities: {}, clientInfo: { name: "brew", version: "1" } },
    }
    initialized = { jsonrpc: "2.0", method: "notifications/initialized" }
    input = "#{request.to_json}\n#{initialized.to_json}\n"
    response = pipe_output("#{bin}/kubesmith --mcp --read-only", input, 0)
    assert_equal "kubesmith", JSON.parse(response).dig("result", "serverInfo", "name")
  end
end
