class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.6/awsctl_darwin_arm64.tar.gz"
  version "0.1.6"
  sha256 "baf0b9b35b1b90ce3aa46bb8ce8b7bda431ef4449c0d2bdca03d76dc2ad94f70"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.6", shell_output("#{bin}/awsctl --version").strip
  end
end
