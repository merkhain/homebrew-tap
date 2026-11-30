# Homebrew formula template, rendered by packaging/release into dist/merkhain.rb
# from the GoReleaser archives and SHA256SUMS. Release finalization publishes
# the verified formula to merkhain/homebrew-tap (docs/development/distribution.md).
class Merkhain < Formula
  desc "Durable, private, collaborative memory for coding agents"
  homepage "https://merkhain.com"
  version "0.0.10"

  on_macos do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.10/merkhain_0.0.10_darwin_arm64.tar.gz"
      sha256 "f60ee6798b0a9202d91b6fcf1a4180e2a76bed6af783793a7fa98fe271b01380"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.10/merkhain_0.0.10_darwin_amd64.tar.gz"
      sha256 "f5f42c8bffe505f78a7bad31a6906c61fb78ca989dc1deebf92af46d20d4a0e3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.10/merkhain_0.0.10_linux_arm64.tar.gz"
      sha256 "5204c49677e4058456b3486563c57db61ab20f7a899cfcdfa6508b56bd3e6256"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.10/merkhain_0.0.10_linux_amd64.tar.gz"
      sha256 "9db2c7503262cf43a002f5102a6ac94557445b1460df79ae61342ab5de0bda33"
    end
  end

  def install
    bin.install "merkhain"
    if OS.mac?
      (share/"merkhain").install "share/launchd/ai.merkhain.local.plist"
    else
      (share/"merkhain").install Dir["share/systemd/*"]
    end
  end

  # The launcher runs serve local and activates the next `brew upgrade`
  # itself (merkhain supervise; docs/guide/upgrade.md).
  service do
    run [opt_bin/"merkhain", "supervise", "local", "--install-path", opt_bin/"merkhain"]
    keep_alive successful_exit: false
    environment_variables PATH: std_service_path_env
    log_path var/"log/merkhain-local.log"
    error_log_path var/"log/merkhain-local.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/merkhain version")
    ENV["MERKHAIN_HOME"] = testpath.to_s
    assert_match "merkhain.db", shell_output("#{bin}/merkhain config")
  end
end
