cask "nimbus" do
  version "0.1.49"

  on_macos do
    on_arm do
      sha256 "2ffbe29e45dee5b23876eda5c9311a43adc728a4b11a32ee6973572c0e3db447"
      url "https://github.com/nimbus/nimbus/releases/download/v#{version}/nimbus_darwin_arm64.tar.gz"
    end
    # Intel Macs are not a release target: there is no nimbus_darwin_x86_64
    # asset, so the requirement is declared rather than left to a 404.
    depends_on arch: :arm64
    depends_on macos: :sonoma
  end
  on_linux do
    on_arm do
      sha256 "c203c792537155ab4b75374d4d83632691fbf6bbeb4a9ba9d058dfd96f3b90b5"
      url "https://github.com/nimbus/nimbus/releases/download/v#{version}/nimbus_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "d0fbcfcd9fa48d1633bce6058dc022a588cfdf2ecab80c91b5e740e142a050f8"
      url "https://github.com/nimbus/nimbus/releases/download/v#{version}/nimbus_linux_x86_64.tar.gz"
    end
  end

  name "nimbus"
  desc "Self-hosted JavaScript backend runtime powered by V8"
  homepage "https://github.com/nimbus/nimbus"

  livecheck do
    skip "Auto-generated on release."
  end

  # No depends_on formula for the krunkit chain: krunkit lives in the
  # third-party libkrun/krun tap, and tap trust is non-transitive, so a
  # nimbus/tap cask can never pre-trust another tap on the user's behalf. The
  # chain is optional and the caveats below explain it.
  binary "nimbus"

  # Homebrew quarantines the downloaded archive and extraction propagates the
  # attribute onto the unsigned binary, so Gatekeeper would kill it on first
  # run. There is no cask-side opt-out; `--no-quarantine` is the user's flag,
  # not the cask's. `xattr -dr` exits 0 whether or not the attribute is
  # present, so this is also correct under `--no-quarantine`.
  #
  # `postflight_steps` is the structured replacement for the legacy Ruby
  # flight blocks and needs Homebrew 5.1.14 or newer. An older Homebrew reports
  # "Unexpected method 'postflight_steps'" and installs without running it;
  # Homebrew self-updates, and tap trust already requires 6.0, so that window
  # is narrow.
  postflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"], sudo: false, must_succeed: true
    end
  end

  caveats <<~EOS
    Nimbus is installed. Quick start:
      nimbus --help              # Show all commands
      nimbus start               # Start the server

    Optional macOS microVM dev flow ('nimbus machine'):
    it needs krunkit from the third-party libkrun/krun tap. Installing krunkit
    by its full name trusts krunkit alone, and the install then stops at the
    gvproxy dependency in that same tap, so trust the whole tap first:

      brew trust libkrun/krun
      brew install libkrun/krun/krunkit

    The 'nimbus' server itself runs fine without this chain.

    A pinned vfkit (Apple Virtualization.framework) ships bundled in
    this cask as an opt-in machine backend; enable it with
    NIMBUS_MACHINE_PROVIDER=vfkit. The default backend stays krunkit.

    Documentation: https://github.com/nimbus/nimbus
  EOS
end
