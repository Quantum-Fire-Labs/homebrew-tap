class Missionbase < Formula
  desc "Missionbase CLI (missionbase-agent) and cross-platform agent runner (missionbase-runner)"
  homepage "https://dash.missionbase.app"
  version "0.44.0"
  license "MIT"

  depends_on "python@3.12"

  on_macos do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-arm64"
      sha256 "6a1a5a516e488363f709c68789a0c883d85a2d45208c4ff6008ed1d98a7409c1"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-darwin-amd64"
      sha256 "c455105ef23305091e803b79cab3ecca7a25008ff1cee461eb023738b710bcc1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-arm64"
      sha256 "cb831c93f3aabab4822433326ab5c00cf6a6782682eb9ff783183434b5bf4960"
    end
    on_intel do
      url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v#{version}/missionbase-agent-linux-amd64"
      sha256 "48594bd312a322cbcf2545178f6516a6ff2f003085188962effdbb1e7386bdd0"
    end
  end

  resource "missionbase-runner" do
    url "https://github.com/Quantum-Fire-Labs/missionbase-releases/releases/download/v0.44.0/missionbase-runner"
    sha256 "d1677b44995b86bf110b7eb2a20d3157ad05b46ea9300b8aad2121a8fb7610b3"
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
