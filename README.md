# ezc

Compile whatever is in the current folder into a double-clickable macOS `.app`.

```
curl -fsSL https://tommfr38.com/ezcompiler/install.sh | bash
```

Then `cd` into any source folder and run `ezc`. Pick a language, name the app, say whether it's a GUI app, optionally add an icon, and it builds `<name>.app` in that folder.

Supported: Python (PyInstaller), C, C++, Objective-C, Swift, Rust, C#, Go, Java, JavaScript. Missing toolchains are flagged with the install command. Apps are ad-hoc signed, not notarized. macOS only.

`testcalc/` is a small Swift calculator to try it on. `dev-install.sh` symlinks a local checkout of `ezc` onto your PATH.
