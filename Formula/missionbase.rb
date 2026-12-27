class Missionbase < Formula
  desc "Missionbase CLI (missionbase-agent) and cross-platform agent runner (missionbase-runner)"
  homepage "https://dash.missionbase.app"
  version "0.43.0"
  license "MIT"

  depends_on "python@3.12"

  on_macos do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-arm64"
      sha256 "REPLACE_WITH_DARWIN_ARM64_SHA256"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-amd64"
      sha256 "REPLACE_WITH_DARWIN_AMD64_SHA256"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-arm64"
      sha256 "REPLACE_WITH_LINUX_ARM64_SHA256"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-amd64"
      sha256 "REPLACE_WITH_LINUX_AMD64_SHA256"
    end
  end

  resource "missionbase-runner" do
    url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v0.43.0/missionbase-runner"
    sha256 "REPLACE_WITH_RUNNER_SHA256"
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
