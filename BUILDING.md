# Build a Linux x86_64 executable

Version 0.0.38. Run these commands from the project root on Linux x86_64.
Use Python 3.10 or newer with its `venv` support, pip, and the system `binutils`
tools available. The published executable was built with Python 3.14.4 and
PyInstaller 6.22.3. On Debian/Ubuntu, the system packages are typically
`python3`, `python3-venv`, and `binutils`; install them through your OS package
manager if missing.

## Create the environment and build

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r dependencies.txt
python -m pip check
./build-linux.sh
deactivate
```

`dependencies.txt` pins PyInstaller, its Linux dependencies, Paho MQTT for both
reporting channels, and the optional offline test libraries. The build script
always uses `.venv/bin/python`; activating the venv is only needed for the
installation commands above. It includes all `paho.mqtt` submodules so frozen
completion and live-preview workers can re-execute the executable.

The result is `dist/linux-x86_64/rclone-multithreaded-upload`. The script checks
its version, help and both example configs without starting a job. Config files
remain external: the executable does not embed your config, credentials, tests,
venv or build directory. Python and the MQTT library are bundled. **Install and
configure rclone separately** for real transfers.

PyInstaller uses `build/` for its generated spec, analysis and cache; `dist/`
holds the build result. `.gitignore` excludes both directories, `.venv/`,
`venv/`, `env/`, Python bytecode and generated `.spec` files. The reviewed
executable is deliberately committed separately under `bin/linux-x86_64/`.

## Use the published executable

```bash
sha256sum --check SHA256SUMS
chmod +x bin/linux-x86_64/rclone-multithreaded-upload
bin/linux-x86_64/rclone-multithreaded-upload --version
bin/linux-x86_64/rclone-multithreaded-upload --help
cp configs/config.example.json config.json
# Edit config.json for your environment before validating it.
bin/linux-x86_64/rclone-multithreaded-upload --config config.json --validate-config
```

Validation checks syntax and values; it does not check remote credentials or
connectivity. A normal invocation without `--validate-config` performs the
configured upload and cleanup operations. Read [README.md](README.md), including
the owner's disclaimer, before running a job. The CCTV config is under
`configs/rclone-cctv-config.example.json`.

The supplied binary is Linux x86_64 and requires glibc 2.38 or newer; it was
tested on glibc 2.43. It is not a Windows, macOS, ARM or Alpine/musl build.
Rebuild on your target Linux baseline when you need older glibc compatibility.
PyInstaller bundles are specific to their build platform; pinned Python packages
alone do not guarantee identical bytes across machines or compatible system
libraries. See [PyInstaller usage](https://pyinstaller.org/en/stable/usage.html)
and [platform compatibility](https://pyinstaller.org/en/stable/operating-mode.html).
Bundled third-party licenses are in `bin/linux-x86_64/THIRD-PARTY-NOTICES/`.

## Publish a rebuilt executable to next

Only after the build and validation succeed, copy the result into the tracked
binary directory:

```bash
install -Dm755 dist/linux-x86_64/rclone-multithreaded-upload \
    bin/linux-x86_64/rclone-multithreaded-upload
```

Review the changed source, dependencies, licenses and verification results;
refresh `RELEASE_MANIFEST.json`, `verification_report.txt` and `SHA256SUMS` for
the new version before committing. `build/`, `dist/` and `.venv/` must stay
untracked. The published binary is a convenience download on `next`; a new
GitHub release is not required for this workflow.
