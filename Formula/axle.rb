class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.3.5"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.5/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "f85afa90e1b64773fbbca88f7c01aa8d39d51b78147e1bf8a3edc1f25952231d"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.5/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "96bf8684b504dcf6d24eb02e3d7e9174bfb225557da246ac485118442b3ceaa2"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.5/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "3e8a1368353edeef63af08f1780bbe0fc10825df30159719058d32550c3f281a"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.5/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "75e3045cf31659d13fb230d006a80f951cf5286ba38cfb4c9bb8a78dfaa4dfa3"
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
