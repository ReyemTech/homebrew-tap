class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.4.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.0/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "f7c5e94cadcd3a35db5a13344fa4ffd5ee08601e31bab21936b0ab911d2c3476"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.0/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "5515d4f746e5fa56f55bc6372e06ab02cd8fc5af8f62abbc07031e2d606c7032"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.0/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "92de60a5bb3effe897dc78fed36e99e9174918eb65eea92f43563296fe25ba80"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.0/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "fb0a9d766fb4152fcec3efa10aa2b50cf055447643d90010f19025398eb74d0e"
    end
  end
  license "Elastic-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {
      axl: [
        "axl-server",
      ],
    },
    "aarch64-unknown-linux-gnu": {
      axl: [
        "axl-server",
      ],
    },
    "x86_64-apple-darwin":       {
      axl: [
        "axl-server",
      ],
    },
    "x86_64-unknown-linux-gnu":  {
      axl: [
        "axl-server",
      ],
    },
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
