![LumiLaser](./doc/screenshots/home.png)
# Lumi Laser - Medical device software built with Qt

Lumi Laser is a touch-screen UI demo for a fictional laser therapy device, built with Qt 6.8 (Qt Quick,
Qt Quick 3D). The user picks a procedure, selects a body part and muscle on a 3D anatomical model, adjusts
the parameters and runs a timed procedure. Finished and stopped procedures are kept in a history list.
On a Raspberry Pi the laser is simulated with two LEDs driven through GPIO (header pins 11 and 12).

"Laser Medical" is the internal code name. It is still used for the repository, the CMake project and
the `LM_` prefix.

You can try the [Lumi Laser medical laser device demo](https://somcosoftware.com/en/projects/embedded-application-for-medical-laser-device#:~:text=Explore%20LumiLaser%20yourself%20%2D%20Navigate%20and%20interact%20with%20the%20interface) directly in your browser thanks to a WebAssembly build hosted by Somco Software.

![Lumi Laser running on the demo device](./doc/pictures/laser-device.jpg)

---

[![Somco Software](./doc/pictures/somco-software.png)](https://somcosoftware.com)

[![Built with Qt](./doc/pictures/built-with-qt.png)](https://qt.io)

---

| Body-part selection | Procedure running |
| --- | --- |
| ![Body-part selection](./doc/screenshots/body-part-selection.png) | ![Procedure running](./doc/screenshots/procedure.png) |

## Medical disclaimer

**This is a UI demo only. It is not a medical device, it has not been clinically validated, and it must
not be used for diagnosis, treatment or any other clinical purpose.** Procedure names, parameters and
muscle data are illustrative. Off the Raspberry Pi the default procedure time is random.

## 3D model not included

This repository does not include the 3D human model shown in the screenshots.

## Requirements

- **Qt 6.8** (tested with 6.8.3) with these modules:
  - Qt Quick, Qt Quick Controls 2 and Qt Quick Shapes (part of Qt Quick / qtdeclarative)
  - Qt Quick 3D, including Quick 3D Asset Import (its assimp plugin loads the `.glb` model); Qt Quick 3D
    needs Qt Shader Tools and Qt Quick Timeline

  In the Qt Online Installer, select the kit for your compiler plus *Qt Quick 3D*, *Qt Quick Timeline*
  and *Qt Shader Tools*.
- **CMake 3.21 or newer** (the CMake shipped with the Qt installer works) and Ninja (optional on Windows).
- **A C++17 compiler**:
  - Windows: MSVC 2022 (Visual Studio 2022 or Build Tools), 64-bit, with the matching Qt kit
    (`msvc2022_64`).
  - Linux: GCC with the matching Qt kit (`gcc_64` or `gcc_arm64`), plus the system packages Qt needs
    (OpenGL and xcb/Wayland libraries, see [Qt for Linux requirements](https://doc.qt.io/qt-6/linux-requirements.html)).
- **Raspberry Pi build only**: libgpiod **2.x** with its C++ bindings.

## Building

The examples use Qt in `C:\Qt\6.8.3\msvc2022_64` (Windows) and `~/Qt/6.8.3/gcc_64` (Linux). Change the
paths to match your installation.

### Windows (MSVC)

Open the *x64 Native Tools Command Prompt for VS 2022* (so that `cl.exe` is on the `PATH`), then:

```bat
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=C:\Qt\6.8.3\msvc2022_64
cmake --build build
```

With the Visual Studio generator instead of Ninja:

```bat
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH=C:\Qt\6.8.3\msvc2022_64
cmake --build build --config Release
```

The executable is `build\MasterModule\MasterModule.exe` (Visual Studio generator:
`build\MasterModule\Release\MasterModule.exe`). To start it from the build folder, put
`C:\Qt\6.8.3\msvc2022_64\bin` on the `PATH`, or deploy it first (see [Deploying](#deploying)).
You can also open the folder in Qt Creator or Visual Studio as a CMake project.

### Linux

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=$HOME/Qt/6.8.3/gcc_64
cmake --build build
./build/MasterModule/MasterModule -w
```

## Deploying

`cmake --install` installs the executable together with the Qt libraries, plugins and QML modules it
needs (Qt's `qt_generate_deploy_qml_app_script`). Deploy a **Release** build.

### Windows

From the same *x64 Native Tools Command Prompt*:

```bat
cmake --install build --prefix C:\LumiLaser
C:\LumiLaser\bin\MasterModule.exe
```

(Visual Studio generator: `cmake --install build --config Release --prefix C:\LumiLaser`.)

The install step runs `windeployqt` for the Qt files and also copies the Visual C++ runtime DLLs
(`msvcp140.dll`, `vcruntime140.dll`, ...) into `bin`, so the folder runs on a PC without Qt or
Visual Studio. `windeployqt` on its own only bundles the Visual C++ runtime when it is run from a Visual
Studio developer prompt (and then as the `vc_redist.x64.exe` installer, not as DLLs). If you deploy
by hand with `windeployqt --qmldir MasterModule\qml build\MasterModule\MasterModule.exe`, install the
[Visual C++ Redistributable (x64)](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist)
on the target PC.

### Linux

```sh
cmake --install build --prefix $HOME/lumilaser
$HOME/lumilaser/bin/MasterModule
```

The installed executable finds the deployed Qt libraries in `<prefix>/lib`. System libraries (glibc,
OpenGL, X11/Wayland and, on the Raspberry Pi, libgpiod from the package manager) are not copied and must
be installed on the target.

## Running

| Option | Meaning |
| --- | --- |
| (none) | Fullscreen (default) |
| `-w`, `--window` | Windowed, 1280×720 |
| `-f`, `--full-screen` | Fullscreen (same as the default) |
| `-h`, `--help` | Show the options |

To quit from fullscreen:

- tap the 3D icon (top right of the start screen) 6 times, or
- press Alt+F4, where there is a keyboard and a window manager.

Or run with `-w` for a normal window.

LED/laser state changes are logged in the `lasermedical.emission` logging category, with or without
GPIO hardware.

### Display

The UI has a fixed size of **1280×720** and is not scaled. In fullscreen it is centred on the screen,
with the background colour around it, so the screen must be at least 1280×720. In windowed mode the
window is fixed at 1280×720.

With Windows display scaling, the screen must be at least 1280×720 **after** scaling: 1920×1080 at
150% works (1280×720), but a 1366×768 laptop at 125% (1093×614) does not fit.

## UI tests (Testudos)

The [testudos/](testudos/) folder holds automated UI tests written for [Testudos](https://testudos.io),
a Qt/QML test tool. Testudos starts the installed app (windowed, `-w`) for each test and drives it
through object names, so the tests work in any window position and size. The tests cover
the requirements in [testudos/REQUIREMENTS.md](testudos/REQUIREMENTS.md): start-up, navigation,
body-part selection on the 3D model, Completed and Stopped treatments in the history, and the
parameter sliders. They are written for Linux.

You need Testudos for your Qt version and a Testudos licence. See [testudos.io](https://testudos.io).

1. Build the app and install it into `install/` in the repository, the path the Testudos project
   file (`testudos/testudos-project.json`) expects:

   ```sh
   cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH=$HOME/Qt/6.8.3/gcc_64
   cmake --build build
   cmake --install build --prefix install
   ```

2. Run the tests:

   ```sh
   cd testudos
   export TESTUDOS_PROJECT_DIR=$PWD
   testudos tests -v
   ```

   `testudos` is the launcher of your Testudos installation (`bin/testudos` in a Testudos
   package). It starts a Testudos engine if none is running.

3. Optional: add `--generate-report` for a JSON and PDF report in a new folder under
   `testudos/testudos-reports/` (add `--session-name <name>` to name the folder). For every test
   the report shows the result, its description and requirement IDs (the Testudos markers
   `tc_desc` and `tc_req_id` on each test) and a screenshot of the app at the end of the test.

   [testudos/testudos-reports/2026-12-07/report.pdf](testudos/testudos-reports/2026-12-07/report.pdf)
   is only an example of such a report, from one run on Linux. It is not kept up
   to date with the code: generate your own to check the current state.

## Project layout

The folder and target names are historical and kept as they are:

```
CMakeLists.txt                top-level project (LaserMedical), Qt packages, shared build settings
SubModules/                   static library "SubModules" + QML module "AppControllers"
  SubModules/                 C++ managers (state, parameters + GPIO, history, protocols, window, theme)
MasterModule/                 executable "MasterModule" + app QML module "LaserMedical"
  main.cpp
  assets/                     fonts, icons, background (assets.qrc); model/ for the 3D model (not included)
  qml/                        main.qml, TimerPage.qml
    arranging/                QML module "arranging": page frame, side menu
    interactive/              QML module "interactive": buttons, dial, slider, body-part hit areas
      d3/                     QML module "interactive.d3": 3D model
    views/                    QML module "views": one view per screen
    visual/                   QML module "visual": text, icons, tiles, performance overlay
doc/                          wiring diagram, screenshots, README pictures
testudos/                     Testudos UI tests: project file, REQUIREMENTS.md
  tests/                      the tests (pytest)
  testudos-reports/           an example test report (JSON, PDF, screenshots)
```

Each `qml/` subfolder is a static QML module (`qt_add_qml_module`) linked into the executable.

## Licences

- **Source code**: MIT, see [LICENSE](LICENSE).
- **Poppins font** (`MasterModule/assets/fonts/`): SIL Open Font License 1.1, see
  [OFL.txt](MasterModule/assets/fonts/OFL.txt).
- **Qt**: the project is built with Qt 6.8, used under the
  [GNU General Public License v3](https://www.gnu.org/licenses/gpl-3.0.html).

## About Somco Software
[Somco Software](https://somcosoftware.com/en/) is an embedded and cross-platform software development company with a strong focus on Qt and C++, delivering reliable, high-quality solutions for regulated industries, with particular expertise in medical devices. We are an ISO 9001 and ISO 13485 certified software house, specializing in GUI development, Linux-based systems, and advanced connectivity solutions. Somco Software is an official Qt Service Partner and a trusted partner of leading hardware manufacturers.

Lumi Laser shows the kind of UI that could be developed into a fully functional application for a real
laser device. To see how we approach embedded software for medical lasers, read our case study
[Embedded application for a medical laser device](https://somcosoftware.com/en/portfolio/embedded-application-for-medical-laser-device).

<table style="margin: 0 auto; border:0;">
    <tr style="border:0">
        <td style="border:0">
            <a href="https://somcosoftware.com/">
                <img src="./doc/pictures/Qt-service-partner-badge.png">
            </a>
        </td>
        <td style="border:0">
            <a href="https://clutch.co/profile/somco-software">
                <img height="150" width="150"
                    src="https://github.com/user-attachments/assets/023e102e-84c1-4e7e-b9de-cae476e681e7">
            </a>
        </td>
        <td style="border:0">
            <a href="https://somcosoftware.com/en/iso">
                <img src="./doc/pictures/iso-13485.png" style="background: #031813;">
            </a>
        </td>
        <td style="border:0">
            <a href="https://somcosoftware.com/en/iso">
                <img src="./doc/pictures/iso-9001.png" style="background: #031813;">
            </a>
        </td>
    </tr>
</table>

We support projects from design to delivery, offering UX/UI design, custom Yocto Linux images, and development in Qt as well as LVGL and TouchGFX. We also help with software modernization, training, and technical consulting. With a practical, developer-focused approach, we build efficient, reliable solutions that fit real project needs.

## Professional Support
Need help with anything? We’ve got you covered. Our professional support services are here to assist you with Qt, QML and C++ development. For more details about support options and pricing, just drop us a line at https://somcosoftware.com/en/contact.

## Follow us
Check out those links if you want to see Somco Software in action and follow the newest trends saying about Qt Qml development.

* 🌐 [Somco Software Website](https://somcosoftware.com/en/)
* ✍️ [Somco Software Blog Website](https://somcosoftware.com/en/blog)
* 👔 [Somco Software LinkedIn Profile](https://www.linkedin.com/company/somcosoftware)
* 🎥 [Somco Software Youtube Channel](https://www.youtube.com/channel/UCf4OHosddUYcfmLuGU9e-SQ/featured)
