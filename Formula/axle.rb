class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.4.3"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.3/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "aca8131bb82b2760e01760aa539c008fdf801b4f33ff8443781a6f10332abb91"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.3/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "24bd7eb88f8909fe1799955e2115f8e666609a015f27e5f34eb28a72fd8cc172"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.3/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "1b9be4637be9975519dfe8bf995bf8c681a76c9019a667e1d16729de76e84eb3"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.3/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "6628933b800e0c82dc7b6f4caf6ef802160b1de8e96c76a62fd8e93cbdbb5d61"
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
