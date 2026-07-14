# 6502 CPU Emulator

C++20 starter project with one canonical `Makefile`. Visual Studio and VS Code both invoke that Makefile with the MSVC toolchain, producing compatible `.pdb` debugging symbols.

## Visual Studio (primary workflow)

1. Open `6502_cpu_emulator.sln` in Visual Studio 2022.
2. Select `Debug | x64` or `Release | x64`.
3. Build with **Ctrl+Shift+B**.
4. Set breakpoints and debug with **F5**.

The solution is a Makefile project; Visual Studio does not maintain a separate build definition.

## VS Code

Install Microsoft's **C/C++** extension (`ms-vscode.cpptools`), open this folder, then:

- Build: **Ctrl+Shift+B**
- Debug: **F5**, then select `Debug 6502 CPU Emulator (MSVC)` if prompted

## Command line

MSVC Debug build from an ordinary PowerShell terminal:

```powershell
./scripts/build.ps1 -Configuration Debug
```

Direct GNU Make build using MinGW:

```powershell
mingw32-make CONFIG=Debug TOOLCHAIN=mingw
```

Available make targets are `all`, `clean`, `rebuild`, and `run`. Build outputs stay separated under `build/<toolchain>/<configuration>/`.

Add implementation files under `src/` and public headers under `include/`. New top-level `.cpp` files are discovered automatically by the Makefile; add them to the Visual Studio project only when you want them listed in Solution Explorer.
