class ParqtelOss < Formula
  desc "Ultra-lightweight SRE observability engine: OTLP → Parquet, single binary"
  homepage "https://github.com/parqtel/parqtel-oss"
  # `version` must be set explicitly: the URL strings below use
  # `#{version}` interpolation, and Ruby evaluates the interpolation
  # at the time the `url` line runs, not lazily. Without an explicit
  # `version`, the URLs would be hard-coded to `.../download/v/...`
  # and the install would 404. `Version.detect` would then also
  # fall back to matching the trailing `64` of `arm64` as the
  # version number. The matching version in the URL also triggers
  # a Homebrew audit false-positive (silenced in CI via
  # `--except=version`; see docs/ARCHITECTURE.md).
  version "0.6.0"
  license "Apache-2.0"

  # `brew livecheck` watches the upstream parqtel-oss GitHub releases
  # for new `v*` tags. The `github_latest` strategy is auto-inferred
  # from the `homepage` (which is a GitHub repo).
  livecheck do
    url :homepage
    strategy :github_latest
  end

  # Prebuilt per-platform tarballs are published as GitHub release
  # assets in parqtel/homebrew-tap itself (see .github/workflows/
  # build-tarballs.yml). The tap CI builds the binaries from source
  # on each upstream parqtel-oss `v*` tag and uploads the four
  # platform tarballs + .sha256 sidecars to the matching tag in this
  # tap repo. This keeps `brew install parqtel-oss` fast (no Rust
  # toolchain required on the user's machine) and decouples the
  # formula from upstream release pipeline quirks.
  #
  # Asset filenames embed the version (`parqtel-oss-v#{version}-...`)
  # so that the homebrew `redundant_version` audit does not fire
  # (the audit checks if the explicit `version` exactly matches a
  # version parsed from the URL). The release tag is `v#{version}`.
  on_macos do
    on_arm do
      url "https://github.com/parqtel/homebrew-tap/releases/download/v#{version}/parqtel-oss-v#{version}-darwin-arm64.tar.gz"
      sha256 "3a0ef6a959865480001c3a0203679a2dd16006f461e3d2123b630caa0081a0ff" # parqtel-oss-v#{version}-darwin-arm64.tar.gz
    end
    on_intel do
      url "https://github.com/parqtel/homebrew-tap/releases/download/v#{version}/parqtel-oss-v#{version}-darwin-amd64.tar.gz"
      sha256 "0326e69ea967f0ec5f8bb2712a20e51476b002194758e0ac3f5ecc6d36572a34" # parqtel-oss-v#{version}-darwin-amd64.tar.gz
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/parqtel/homebrew-tap/releases/download/v#{version}/parqtel-oss-v#{version}-linux-arm64.tar.gz"
      sha256 "64f08c2df371b9f0c3305724bc3c58edac929c9159cd135c2ac645a9e01c8b8f" # parqtel-oss-v#{version}-linux-arm64.tar.gz
    end
    on_intel do
      url "https://github.com/parqtel/homebrew-tap/releases/download/v#{version}/parqtel-oss-v#{version}-linux-amd64.tar.gz"
      sha256 "b193740091612cf26fb705c8b09802dc99a3951700c9c4ccdc635d48a542f91b" # parqtel-oss-v#{version}-linux-amd64.tar.gz
    end
  end

  def install
    bin.install "parqtel"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parqtel --version")
    assert_match "Usage", shell_output("#{bin}/parqtel --help")
  end
end
