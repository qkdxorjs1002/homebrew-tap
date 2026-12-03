class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.0/awsctl_darwin_arm64.tar.gz"
  version "0.1.0"
  sha256 "ed0716e882d17eabe5f7cf8ceeabf550a556d6e40960d5e4b050c137c21cbe6c"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.0", shell_output("#{bin}/awsctl --version").strip
  end
end
