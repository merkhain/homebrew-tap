# Homebrew formula template, rendered by packaging/release into dist/merkhain.rb
# from the GoReleaser archives and SHA256SUMS. Release finalization publishes
# the verified formula to merkhain/homebrew-tap (docs/development/distribution.md).
class Merkhain < Formula
  desc "Durable, private, collaborative memory for coding agents"
  homepage "https://merkhain.com"
  version "0.0.14"

  on_macos do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.14/merkhain_0.0.14_darwin_arm64.tar.gz"
      sha256 "c1b0fef03311e057461e5be7dd7f6a380832d20ceecba55a10efc2631ab23145"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.14/merkhain_0.0.14_darwin_amd64.tar.gz"
      sha256 "7e1cab302687868a5b28de82becfe8a7ee122789f00907ffd73bd52bfa9bab28"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.14/merkhain_0.0.14_linux_arm64.tar.gz"
      sha256 "0e90b2d93411d956563f3a58d7d3e30f9e2e8e100b871d321e4696e5bc41a26b"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.14/merkhain_0.0.14_linux_amd64.tar.gz"
      sha256 "f96767fd597cc83dba59689602e743ca593a5959fdc12a439b203e6d6541605d"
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
    # Without it launchd throttles the service's CPU and disk I/O, and the
    # agents' hooks then wait for its database writes.
    process_type :interactive
    environment_variables PATH: std_service_path_env
    log_path var/"log/merkhain-local.log"
    error_log_path var/"log/merkhain-local.log"
  end

  def caveats
    <<~EOS
      `merkhain setup` registers its own background service (`ai.merkhain.local` on macOS,
      `merkhain-local.service` on Linux) and applies `brew upgrade` updates automatically.
      If you set up merkhain with `merkhain setup`, do not also run `brew services start`
      or `brew services restart` (which starts a second supervisor); use `brew services`
      only if you chose it instead of `merkhain setup` (or after `merkhain setup uninstall`).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/merkhain version")
    ENV["MERKHAIN_HOME"] = testpath.to_s
    assert_match "merkhain.db", shell_output("#{bin}/merkhain config")
  end
end
