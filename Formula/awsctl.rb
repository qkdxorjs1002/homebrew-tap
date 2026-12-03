class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.1/awsctl_darwin_arm64.tar.gz"
  version "0.1.1"
  sha256 "7c3b359ac260a9daf06199fff01a75e2b6a334b86d7c1bc2382150de9a320369"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.1", shell_output("#{bin}/awsctl --version").strip
  end
end
