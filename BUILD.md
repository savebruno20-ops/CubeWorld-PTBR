# Review of the Steam 1.1.2 package

## Identify the release

Run in PowerShell in the directory containing the original archive and the extracted installer.

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\CubeWorld-PTBR-1.1.2.zip
Get-FileHash -Algorithm SHA256 -LiteralPath .\CubeWorld-PTBR-1.1.2.exe
```

| File | SHA-256 |
| --- | --- |
| CubeWorld-PTBR-1.1.2.zip | c809b7ca6f18830360f5a29b3a5bdbf61ba20a44c947d3383448e69bc1a8e66e |
| CubeWorld-PTBR-1.1.2.exe | fe83bf87b3d1538a5e8ed74fcc89c013a26f2643352078af7b612fc94809434f |
| install.ps1 | 47b1da7fb6c30f4aa1a2daeb3caf813fd6478f4d7c8cb963c6d4ad7dc5ff2fb9 |

## Inspect without executing the installer

Use Python 3.10+ in a clean checkout. Preserve the original bytes of install.ps1 including BOM and CRLF. Place the original ZIP one directory above the checkout. Run from the checkout root.

```powershell
python prepare.py ../CubeWorld-PTBR-1.1.2.zip
```

The helper checks the installer digest, reads the NSIS LZMA stream at release-specific offsets, compares the embedded script with install.ps1, and checks each of the six files against the digests in that script. Compare the output with hashes.txt. The files are written to dist for local inspection. Do not commit dist or the original ZIP.

## Build the reconstructed wrapper

With NSIS 3.11 and its standard plugins available, run after the previous step.

```powershell
makensis -INPUTCHARSET UTF8 setup.nsi
```

The result in dist is a review build labeled 1.1.3-RC1. It embeds the original script and six files. The wrapper requests administrator rights, invokes PowerShell with RemoteSigned, creates an uninstaller and registers it under HKLM. The review build was compiled on Linux and its embedded file contents checked. Windows install, restore and reinstall have not been tested for this wrapper.

This is not a byte-for-byte build of the original NSIS executable. The original NSIS project and exact modified loader sources are unavailable. Binary dependencies are reused from the reviewed package. This procedure does not compile or establish the safety of those binaries.

## Third-party references

- [coremaze, Cube World Mod Launcher 7.1](https://github.com/coremaze/Cube-World-Mod-Launcher) — upstream reference for the modified loader.
- [ZaneYork, LocalizationMod 0.0.2](https://github.com/ZaneYork/CubeWorldMods) — upstream reference. See Creditos.txt for attribution.
