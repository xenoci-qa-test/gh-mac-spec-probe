command -v cargo > /dev/null || { curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal > /dev/null 2>&1; . "$HOME/.cargo/env"; }
rustup toolchain install stable --profile minimal > /dev/null 2>&1 || true
export RUSTUP_TOOLCHAIN=stable
rustc --version
cd probe/rust
packages=(-p quiet)
[ "$1" = both ] && packages=(-p quiet -p broken)
for deny in "-D warnings" "-D warnings -D linker-messages"; do
  export RUSTFLAGS="$deny -C link-arg=-Wl,-L/opt/not-there/lib"
  rm -rf target
  if ! cargo build --keep-going "${packages[@]}" > ../cargo.log 2>&1 && grep -q linker.messages ../cargo.log; then break; fi
done
echo "RUSTFLAGS: $RUSTFLAGS"
cat ../cargo.log
grep -q '^error' ../cargo.log && exit 101
echo "no denied linker message"
