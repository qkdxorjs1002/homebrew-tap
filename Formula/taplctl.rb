class Taplctl < Formula
  include Language::Python::Virtualenv

  desc "Codex workflow harness backed by repo-local SQLite state"
  homepage "https://github.com/qkdxorjs1002/tapl"
  url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-10.0.0-py3-none-any.whl"
  version "10.0.0"
  sha256 "e5239b9daf497053d2830de86d26fb1db7a1160563b0675c53e0c137d147d02c"
  license "MIT"
  head "https://github.com/qkdxorjs1002/tapl.git", branch: "main"

  depends_on "python@3.12"

  conflicts_with "taplctl-pre", because: "both install the taplctl executable"

  # taplctl-mcp-runtime-begin
  on_macos do
    on_arm do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-mcp-runtime-10.0.0-macos-arm64.tar.gz"
        sha256 "9aa5d858fdc47ac06c93d98c0477b8ab2bb0dd8183569809c218109de378ac2c"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-semantic-runtime-10.0.0-macos-arm64.tar.gz"
        sha256 "8797824b0189b5815f66a9e3b05dbd954a1f9ad2969e4c261ba685ea22ad80cf"
      end
    end
    on_intel do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-mcp-runtime-10.0.0-macos-x86_64.tar.gz"
        sha256 "c14c78f37864cfff7a2866e0b409dd21b60f19c521a381ff9244482323547162"
      end
    end
  end
  on_linux do
    on_arm do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-mcp-runtime-10.0.0-linux-arm64.tar.gz"
        sha256 "3f7c67aeef942b613237018847d1f37906ea80850560e87f2e9583a0238da297"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-semantic-runtime-10.0.0-linux-arm64.tar.gz"
        sha256 "b257fe7ccdeeb415447419b41e2bbb6c659eaacaa019608b903ae7acb05269e9"
      end
    end
    on_intel do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-mcp-runtime-10.0.0-linux-x86_64.tar.gz"
        sha256 "27be1904393a3f70f41a504213717fae763d7d342f6fdff7527fda3d0d0aaf7c"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/10.0.0/taplctl-semantic-runtime-10.0.0-linux-x86_64.tar.gz"
        sha256 "4eed7c0a6597eebe8dafe4ee24c77a69524bdc75a72b7cf9c5c02ae9c493ca86"
      end
    end
  end

  def semantic_supported?
    return Hardware::CPU.arm? && MacOS.version >= :sonoma if OS.mac?

    quiet_system Formula["python@3.12"].opt_bin/"python3.12", "-c",
                 "import os, sys; v = os.confstr('CS_GNU_LIBC_VERSION').split()[1]; sys.exit(tuple(map(int, v.split('.'))) < (2, 28))"
  end

  def install_semantic_runtime(pip_install)
    unless semantic_supported?
      opoo "Semantic search is unsupported on this platform. Text search remains available."
      return
    end

    resource("semantic-runtime").stage do
      wheels = Pathname.glob("*.whl")
      raise "Could not find semantic wheels" if wheels.empty?

      system *pip_install, *wheels
    end

    # Homebrew runs post_install with a temporary HOME. Keep models across upgrades.
    models = var/"tapl/models"
    models.mkpath
    libexec.install_symlink models => "tapl-models"
  rescue StandardError => e
    opoo "Could not install semantic search dependencies (#{e.message}). Text search remains available."
  end
  # taplctl-mcp-runtime-end

  # Preserve the Developer ID signatures on runtime wheel dylibs.
  preserve_rpath

  def install
    wheel = Pathname.glob("*.whl").first
    raise "Could not find taplctl wheel" unless wheel

    wheelhouse = buildpath/"wheelhouse"
    wheelhouse.mkpath
    resource("mcp-runtime").stage { wheelhouse.install Dir["*.whl"] }

    dependency_wheels = wheelhouse.glob("*.whl")
    raise "Could not find dependency wheels" if dependency_wheels.empty?
    virtualenv_create(libexec, "python3.12", system_site_packages: false)
    pip_install = ["python3.12", "-m", "pip", "--python=#{libexec}/bin/python", "install",
                   "--no-index", "--no-deps", "--no-compile"]
    system *pip_install, *dependency_wheels
    system *pip_install, wheel
    bin.install_symlink libexec/"bin/taplctl"
    bin.install_symlink libexec/"bin/tapl-mcp"
    bin.install_symlink libexec/"bin/tapl-hook"
    install_semantic_runtime(pip_install)
  end

  # taplctl-service-restart-begin
  def prepare_semantic_model
    return unless (libexec/"tapl-models").symlink?

    system libexec/"bin/python", "-I", "-B", "-m", "taplctl.semantic_setup"
  rescue StandardError
    opoo "Semantic search setup failed. Text search remains available."
  end

  def post_install
    prepare_semantic_model

    if OS.mac?
      quiet_system "/bin/launchctl", "kill", "SIGTERM", "gui/#{Process.uid}/#{plist_name}"
    elsif OS.linux?
      systemctl = which("systemctl")
      if systemctl
        quiet_system systemctl, "--user", "daemon-reload"
        quiet_system systemctl, "--user", "try-restart", service_name
      end
    end
  end
  # taplctl-service-restart-end

  service do
    run [opt_bin/"taplctl", "viewer", "--service"]
    run_at_load true
    keep_alive successful_exit: false
    restart_delay 5
    log_path var/"log/taplctl-viewer.log"
    error_log_path var/"log/taplctl-viewer.log"
  end

  test do
    # taplctl-mcp-smoke-begin
    assert_path_exists bin/"tapl-mcp"
    assert_path_exists bin/"tapl-hook"
    system libexec/"bin/python", "-c",
           "from mcp.server import MCPServer; from taplctl.mcp_server import create_server; assert create_server()"
    if semantic_supported?
      system libexec/"bin/python", "-c", "import numpy, onnxruntime, sqlite_vec, tokenizers"
    end
    # taplctl-mcp-smoke-end

    assert_match(/\Ataplctl \d+\.\d+\.\d+(?:(?:a|b|rc)\d+)?\z/, shell_output("#{bin}/taplctl --version").strip)
    system bin/"taplctl", "install", "repo", "--repo", testpath, "--taplctl-command", bin/"taplctl", "--json"
    assert_path_exists testpath/".codex/hooks.json"
    assert_path_exists testpath/".tapl/config.toml"
    assert_path_exists testpath/".tapl/tapl.db"
  end
end
