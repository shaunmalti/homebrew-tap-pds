class Pds < Formula
  desc "Search Markdown notes by keyword and meaning, fully local"
  homepage "https://github.com/shaunmalti/pds"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.2.0/pds-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "64be1ca5c0357944d541cadf69ef7ca19d5c65b575fbd7ce79d27cec6094b04d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.2.0/pds-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3c7ac7753500a1341481e96963eb3064009c62a80c0196cf390200c75a6fdbfe"
    end
    on_intel do
      url "https://github.com/shaunmalti/pds/releases/download/v0.2.0/pds-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "efa8a7f38b56ee3b98efaf9922e952858da020c2ad6a0b39e5cbf221c4dfa2f7"
    end
  end

  def install
    bin.install "pds"
    pkgshare.install "pds.sh"
    doc.install "THIRD-PARTY-LICENSES.txt"
  end

  def caveats
    <<~EOS
      Add a folder of Markdown notes to get started:
        pds --add ~/notes

      For the pdo and pdi commands, add this to ~/.zshrc or ~/.bashrc:
        source #{opt_pkgshare}/pds.sh
    EOS
  end

  test do
    (testpath/"notes/a.md").write "# Bread\n\nLet the dough rise overnight.\n"
    # Keyword search only, so the test does not download the model.
    args = ["--root", testpath/"notes", "--db", testpath/"index.db", "-q", "-l", "-p"]
    assert_match "a.md:", shell_output("#{bin}/pds #{args.join(" ")} dough")
  end
end
