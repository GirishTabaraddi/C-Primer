# C++ Primer

Exercises and solutions to *C++ Primer* (Fifth Edition) by Lippman, Lajoie and Moo, built with
CMake on **Linux** and **Windows**. The compilers and build tools come from the `build_tools`
git submodule where possible, so a fresh clone builds the same way on every machine.

---

## 1. Folder structure

```
CPP_Primer/
├── .gitattributes                  line-ending rules (LF for .sh, CRLF for .cmd)
├── .gitignore                      keeps build output out of git
├── .gitmodules                     declares the build_tools submodule
├── .vscode/                        VS Code settings shared by Linux and Windows
│   ├── extensions.json             recommended extensions (C/C++, CMake Tools)
│   ├── launch.json                 debug configuration (gdb), per-OS gdb path
│   ├── settings.json               CMake Tools settings common to both OSes
│   └── tasks.json                  "New exercise" and "Build exercise" tasks, per-OS commands
├── CPP_Primer_linux.code-workspace    open this on Linux
├── CPP_Primer_windows.code-workspace  open this on Windows
├── README.md
├── build_tools/                    git submodule (separate repo, large, uses git-lfs)
│   ├── CMake-linux/  ninja-linux/      used on Linux
│   ├── CMake/  MinGW/  ninja-win/      used on Windows
│   └── Python*, tricore-gcc11, zephyr  not used by this repository
├── scripts/
│   ├── linux/
│   │   ├── env.sh                  puts build_tools on PATH (source it)
│   │   ├── new_exercise.sh         creates source_code/Exercise_NN
│   │   └── build.sh                configure + build one exercise
│   ├── windows/
│   │   ├── env.cmd                 same as env.sh
│   │   ├── new_exercise.cmd        same as new_exercise.sh
│   │   └── build.cmd               same as build.sh
│   └── templates/
│       └── main.cpp                starter file copied by both new_exercise scripts
└── source_code/
    ├── CMakeLists.txt              defines how an Exercise_NN folder becomes an executable
    ├── CMakePresets.json           named build configurations (compiler, PATH, generator, build type)
    ├── Exercise_NN/                one folder per exercise (NN = two digits)
    │   ├── inc/                    headers (.h, .hpp)
    │   └── src/                    sources (.cpp, .cc, .cxx), exactly one main()
    └── build/                      GENERATED, ignored by git: build/<preset>/bin/<Exercise_NN>/
```

### Why each piece exists

| File / folder | Why it is needed |
|---|---|
| `build_tools/` (submodule) | Holds the tools (CMake, Ninja, MinGW) at fixed versions, so builds do not depend on what is installed on the machine. It is its own git repo, shared with other projects. |
| `.gitmodules` | Records where the submodule comes from (HTTPS URL, so no SSH key is needed to clone). The exact commit is stored in this repo's own history. |
| `source_code/CMakeLists.txt` | The build description. It scans for `Exercise_*` folders and creates one executable per folder, so adding an exercise never requires editing CMake files. It contains no paths or compilers, so it is the same on both OSes. |
| `source_code/CMakePresets.json` | The OS-specific part. A preset is a named, saved `cmake` command line: generator (Ninja), build type (Debug or Release), which compiler, and which `build_tools` folders go on `PATH`. The scripts and VS Code both call `cmake --preset <name>`, so there is one definition instead of three copies that can drift apart. It sits next to `CMakeLists.txt` because CMake looks for it there. |
| `scripts/linux`, `scripts/windows` | Same three steps on both systems: set up the environment, create an exercise, build an exercise. Scripts are separate because `bash` and `cmd.exe` are different languages, but they take the same arguments, validate the same way and produce the same results. |
| `scripts/templates/main.cpp` | One starter file used by both `new_exercise` scripts, so a new exercise looks identical on both systems. |
| `.vscode/settings.json` | Settings that are identical on both OSes (source directory, use presets). |
| `.vscode/tasks.json`, `launch.json` | VS Code natively supports per-OS blocks (`"windows": {...}`) in these two files, so one file serves both systems. |
| `CPP_Primer_linux.code-workspace` / `CPP_Primer_windows.code-workspace` | Settings that cannot be shared: which `cmake` binary to use (`CMake-linux/bin/cmake` vs `CMake/bin/cmake.exe`), the terminal `PATH` and the default terminal. VS Code has no per-OS blocks for these settings, hence two files. |
| `.gitattributes` | Shell scripts must keep LF line endings or bash fails with `$'\r': command not found`; `.cmd` files must keep CRLF. This is enforced regardless of the OS the file was committed on. |
| `.gitignore` | Excludes `source_code/build/` and tool caches. |
| `source_code/build/` | Created by CMake. Safe to delete at any time. Each preset has its own subfolder, so Debug and Release do not overwrite each other. |

---

## 2. Naming and layout rules (identical on Linux and Windows)

- Each exercise lives in `source_code/Exercise_NN/` where `NN` is a **two-digit** number: `Exercise_01`, `Exercise_02`, ... `Exercise_99`.
- Sources go in `Exercise_NN/src/` and must end in `.cpp`, `.cc` or `.cxx`. Subfolders are allowed.
- Headers go in `Exercise_NN/inc/` (`.h` or `.hpp`). The `inc` folder is on the include path, so write `#include "my_header.h"`, not a relative path.
- Each exercise is one executable, so it must contain exactly one `main()`.
- The executable is named after the folder: `Exercise_02` (`Exercise_02.exe` on Windows).
- Output: `source_code/build/<preset>/bin/Exercise_NN/`, where `<preset>` is `linux-debug`, `linux-release`, `windows-debug` or `windows-release`.
- The language standard is C++11 (the standard the book targets), compiled with `-Wall -Wextra -Wpedantic`.

Creating an exercise is the same two steps on both systems:

1. **Create** it with `new_exercise` and a number. It makes the folders and a starter `src/main.cpp`.
2. **Build** it with `build` and the folder name.

A folder that has no sources in `src/` is skipped with a message during configuration. CMake re-scans folders on every build, so new files are picked up automatically.

---

## 3. Linux

### 3.1 One-time setup

```sh
sudo apt install git git-lfs build-essential    # g++ comes from build-essential
git lfs install

git clone --recurse-submodules https://github.com/GirishTabaraddi/CPP_Primer.git
cd CPP_Primer
```

Already cloned without `--recurse-submodules`:

```sh
git submodule update --init build_tools
```

`build_tools` is large (about 720 MB) because it also holds toolchains for other projects. Only `CMake-linux` and `ninja-linux` are used here. To reduce the download, use `--depth 1` with the command above.

Linux uses the **system** `g++`: `build_tools` only contains a Windows compiler (MinGW) and a TriCore cross-compiler, neither of which can build native Linux programs.

### 3.2 Everyday workflow (terminal)

```sh
source scripts/linux/env.sh                  # once per terminal; prints the tool versions
scripts/linux/new_exercise.sh 3              # creates source_code/Exercise_03
scripts/linux/build.sh Exercise_03 Debug     # configure + build
source_code/build/linux-debug/bin/Exercise_03/Exercise_03
```

- `build.sh` runs `env.sh` itself, so `source scripts/linux/env.sh` is only needed to use `cmake`/`ninja` by hand.
- Run `build.sh` with no arguments for menus listing the existing exercises and the build types.
- `new_exercise.sh` without an argument asks for the number.

### 3.3 VS Code on Linux

1. Install the recommended extensions (VS Code offers them when you open the workspace): **C/C++** and **CMake Tools**. For debugging also `sudo apt install gdb`.
2. Open `CPP_Primer_linux.code-workspace` (File > Open Workspace from File). This file points CMake Tools at `build_tools/CMake-linux/bin/cmake` and sets the terminal `PATH`.
3. Select the configure preset `linux-debug` or `linux-release` in the CMake Tools status bar. Configure and build from the status bar, or press `Ctrl+Shift+B` for the **Build exercise** task.
4. **Terminal > Run Task > New exercise** creates an exercise (same script as the terminal workflow).
5. To debug, select the exercise as launch target in the CMake Tools status bar, then run **Debug selected CMake target** (F5).

---

## 4. Windows

### 4.1 One-time setup

Install:

- **Git for Windows** and **Git LFS** (recent Git for Windows installers include it; check with `git lfs version`).
- **Visual Studio Code**.

No compiler or CMake installation is needed: `build_tools` provides MinGW, CMake and Ninja.

```bat
git lfs install
git clone --recurse-submodules https://github.com/GirishTabaraddi/CPP_Primer.git
cd CPP_Primer
```

Already cloned without `--recurse-submodules`:

```bat
git submodule update --init build_tools
```

Check that LFS files arrived: `build_tools\CMake\bin\cmake.exe` must be several MB. If it is a tiny text file, run `git lfs pull` inside `build_tools`.

### 4.2 Everyday workflow (Command Prompt)

```bat
scripts\windows\env.cmd                      REM once per window; prints the tool versions
scripts\windows\new_exercise.cmd 3           REM creates source_code\Exercise_03
scripts\windows\build.cmd Exercise_03 Debug  REM configure + build
source_code\build\windows-debug\bin\Exercise_03\Exercise_03.exe
```

- `build.cmd` calls `env.cmd` itself, so running `env.cmd` first is only needed to use `cmake`/`ninja` by hand.
- Run `build.cmd` with no arguments to be prompted (the existing exercises are listed first).
- `new_exercise.cmd` without an argument asks for the number.
- Use **Command Prompt**, not PowerShell, for the `.cmd` scripts (the Windows workspace sets this as the default terminal in VS Code).

### 4.3 VS Code on Windows

1. Install the recommended extensions: **C/C++** and **CMake Tools**.
2. Open `CPP_Primer_windows.code-workspace`. It points CMake Tools at `build_tools\CMake\bin\cmake.exe` and sets the terminal `PATH` and default terminal.
3. Select the configure preset `windows-debug` or `windows-release` in the CMake Tools status bar, then configure and build from the status bar, or press `Ctrl+Shift+B` for the **Build exercise** task.
4. **Terminal > Run Task > New exercise** creates an exercise.
5. **Debugging is not ready on Windows yet:** `launch.json` expects `build_tools\MinGW\bin\gdb.exe`, and the MinGW in `build_tools` does not contain a `gdb`. Add one to the submodule (or change `miDebuggerPath` in the `windows` block of `launch.json` to another gdb) before pressing F5.

---

## 5. How a build works

1. `build.sh` / `build.cmd` sets up the environment, then runs `cmake --preset <os>-<type>` from `source_code/`.
2. CMake reads `CMakePresets.json` (compiler, `PATH`, Ninja, build type, output folder `build/<preset>`) and then `CMakeLists.txt`, which registers every `Exercise_NN` folder as a target.
3. `cmake --build --preset <os>-<type> --target Exercise_NN` compiles only the selected exercise. A half-finished exercise therefore never breaks the build of another one.

---

## 6. Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `build_tools/.../cmake not found` | The submodule is empty. Run `git submodule update --init build_tools`. |
| `cmake.exe` or other tool is a tiny text file | LFS files not downloaded. Install git-lfs, run `git lfs install`, then `git lfs pull` inside `build_tools`. |
| Linux: `g++ not found` | `sudo apt install build-essential`. |
| Linux: `$'\r': command not found` | A script has CRLF endings. Run `git add --renormalize .` and re-checkout, or `sed -i 's/\r$//' scripts/linux/*.sh`. |
| `... does not exist` from `build` | The exercise folder name must match exactly (`Exercise_03`, not `Exercise_3`). Create it with `new_exercise`. |
| VS Code: CMake Tools finds no presets | Open the `.code-workspace` file, not just the folder, and check that `cmake.sourceDirectory` is `${workspaceFolder}/source_code`. |
| VS Code: wrong or missing `cmake` | You opened the other OS's workspace file. |
| Build seems stale or broken after changing tools | Delete `source_code/build/` and build again. |

## 7. Updating the tools

`build_tools` is a separate repository. To move to newer tools, update it in its own repo (add the new files, commit, merge to its `master`), then record the new version here:

```sh
git submodule update --remote build_tools
git add build_tools
git commit -m "Update build_tools"
```
