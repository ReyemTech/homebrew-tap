class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.2.16"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.16/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "1e24968c736ae4d73b09c1c938b0c6be88388b720fd959ded3385d5d79d78106"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.16/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "2ee1d8d56610048cf2bafc587c9aa9e0c2c4e6e443a8204a2d33b4a7ba79daa7"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.16/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "9561eda8b1c971edfe09eb38459bc961e56fbbee36e5b1b43b375d845e637d29"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.16/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "edd91c6a5e12b4a8b2589d6458d42672d0a1cd093c5ddb3ba4020a2558e63e9b"
    end
  end
  license "Elastic-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {},
    "aarch64-unknown-linux-gnu": {},
    "x86_64-apple-darwin":       {},
    "x86_64-unknown-linux-gnu":  {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    man1.install Dir["man/*.1"]
    if OS.mac? && Hardware::CPU.arm?
      bin.install "axl"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "axl"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "axl"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "axl"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  # axle-post-install (scripts/release/brew-post-install.sh)
  def post_install
    system bin/"axl", "install", "--refresh"
  rescue => e
    opoo "axl install --refresh did not finish (#{e.message}); run it yourself, then restart harness sessions"
  end

  def caveats
    <<~EOS
      Axle refreshes its harness hooks on first run; run `axl install` to set up a new
      machine, then restart harness sessions.
    EOS
  end
end
