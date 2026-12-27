class Pds < Formula
  desc "Search Markdown notes by keyword and meaning, fully local"
  homepage "https://github.com/shaunmalti/pds"
  version "0.1.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.1.0/pds-v0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "849039422fd00b81601e002d5b418dc6918e242f27309e8728b2019c522c0da2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.1.0/pds-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "346758bbfb6a05bf227651e957c225234c6571af3a22dfe301b2ebd9cb7357a6"
    end
    on_intel do
      url "https://github.com/shaunmalti/pds/releases/download/v0.1.0/pds-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "df1033707b86cf2fa383687e8c84af367da5eea0f71db10805e2315ce08339b8"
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
