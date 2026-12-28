class Missionbase < Formula
  desc "Missionbase CLI (missionbase-agent) and cross-platform agent runner (missionbase-runner)"
  homepage "https://dash.missionbase.app"
  version "0.45.0"
  license "MIT"

  depends_on "python@3.12"

  on_macos do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-arm64"
      sha256 "2c323814cc5f323b75c6e8df8b2dc1debb4f37e11cf4ccab8a36f705ad1fe101"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-amd64"
      sha256 "b9c2f9163c0930045d59bf92b47e5a9150cc16a25e2fae6e39ab9afe1ab1da6f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-arm64"
      sha256 "c958fb07bdf07b3f43ddcf453b7afaf45a660624f39b47c4083b1294894abc41"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-amd64"
      sha256 "3029b23b79521613fc367aad9ca5fc4a121fd0891b1c97480c3901b2b85080bf"
    end
  end

  resource "missionbase-runner" do
    url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v0.45.0/missionbase-runner"
    sha256 "058f3b483427beb2cb2b501557f70c90713098ce3f7031e8a4d7277160e77ff8"
  end

  def install
    agent_binary = Dir["missionbase-agent-*"].first
    bin.install agent_binary => "missionbase-agent"

    resource("missionbase-runner").stage do
      libexec.install "missionbase-runner"
      chmod 0755, libexec/"missionbase-runner"
    end

    python = Formula["python@3.12"].opt_bin/"python3.12"
    (bin/"missionbase-runner").write <<~SH
      #!/bin/sh
      exec "#{python}" "#{libexec}/missionbase-runner" "$@"
    SH
  end

  def caveats
    <<~EOS
      To configure Missionbase and install the background service:
        missionbase-runner init
        missionbase-runner doctor

      For CLI-only setup without the background runner:
        missionbase-agent auth set-token --token <YOUR_API_KEY>
    EOS
  end

  test do
    assert_match "Missionbase", shell_output("#{bin}/missionbase-agent version")
    assert_match version.to_s, shell_output("#{bin}/missionbase-runner --version")
  end
end
