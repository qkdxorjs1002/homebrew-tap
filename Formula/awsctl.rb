class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.5/awsctl_darwin_arm64.tar.gz"
  version "0.1.5"
  sha256 "1f8f692e71494758db2dc4adfd8a8f298fd8bbaad15cb78832df27d178800d09"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.5", shell_output("#{bin}/awsctl --version").strip
  end
end
