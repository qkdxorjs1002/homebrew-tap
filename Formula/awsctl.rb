class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.4/awsctl_darwin_arm64.tar.gz"
  version "0.1.4"
  sha256 "56b5e3d2dddce0dac67b9c24cdb023e3f0535752a36ef21649e9a9381e3121c4"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.4", shell_output("#{bin}/awsctl --version").strip
  end
end
