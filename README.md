# Verilog/SystemVerilog ctags Script

This repository provides a Bash script to generate `ctags` for Verilog/SystemVerilog files.

## Files
- `generate_tags.sh`: generate tags from `.v`, `.vh`, `.sv`, `.svh`

## Usage
```bash
chmod +x generate_tags.sh
./generate_tags.sh
./generate_tags.sh -r ./rtl -e build -e out -o tags.verilog
```

## Default Excluded Directories
- `sim`
- `cov`
- `svn`
- `.svn`
- `.git`
- `.hg`
- `.idea`
- `.vscode`

## Notes
- Requires `ctags` in `PATH`.
- You can append excludes with repeated `-e` options.
