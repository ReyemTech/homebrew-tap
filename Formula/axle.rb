class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.1.6"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.6/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "e56ca59ea86716af3cfc53d498525702f8aa58c3073a0894fbc808f9fa69f87e"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.6/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "3b802c67b136da8f4535f26332bbce892df2c7c216177c2459b6c3a5fe68f731"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.6/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "9a137683dc162fad86e27c68aa02cded5095de62d030627b7cc40aef5155cc62"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.6/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "ba7792b462c875386bd0dfdb5e285fec259d90aaf7ff110c56f783ed6f005a94"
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
end
