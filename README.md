# Sakura GT

**I wanted to make a car interface that felt like somewhere, not like software from an office.**

Why does a cockpit have to look corporate to be taken seriously? I wanted to see if I could make one that felt playful without making it harder to use. So I gave it a voxel city to drive through and a cherry-blossom grove to come home to.

In Drive, I keep the speed and the next turn easy to find. In Park, I let the camera slow down. The headlights catch the wet stones. The blossoms show up in the glass. When I move a vent, I can see the air change direction. Those are the moments I wanted to build: when motion tells me what changed, and the cockpit feels like it belongs to this car.


An independent automotive HMI prototype by **Sandeep Pariyar**.

![Sakura Sanctuary in the original Qt build](docs/Sakura%20GT%20-%20Reflection%20Angle.png)

## Two places, one cockpit

| Neon City | Cabin airflow |
| :--- | :--- |
| ![Neon City and the blended route map](docs/Sakura%20GT%20-%20Blended%20Street%20Map.png) | ![Air flowing from the dashboard vents](docs/Sakura%20GT%20-%20Clean%20Airflow.png) |
| The map fades into the live street, while the driver readout stays put. | Aim the air and watch it spread through the cabin. |


| Music | Momo |
| :--- | :--- |
| ![Music cover rail and player](website/captures/music.png) | ![Momo voxel voice companion](website/captures/momo.png) |
| A sideways cover rail and Now Playing on the dock. | A voice companion that leaves the driver readout clear. |

## Under the surface

| Part | How it works |
| --- | --- |
| Cockpit UI | Qt Quick and QML handle Home, Drive, media, map, camera states, and controls. |
| Park and Drive | Qt Quick 3D renders instanced voxel scenery. A scripted road model drives wheel motion, junction turns, traffic, and the navigation cue. Street Demo uses simulated signals and closing distance, not vehicle sensors or live GPS. |
| Cabin Airflow | Four vents feed one 64 x 48 C++ velocity grid. Tracers and density move with the field; a feathered plume widens downstream. QML supplies fan level, aim, and temperature. Qt's scene graph draws the animated geometry. This is a visualization, not validated CFD. |
| Sakura reflections | The original vehicle's GLSL materials sample procedural blossom clusters and branch gaps using the reflected viewing direction. Glass keeps the shapes clearer; paint softens them. No secondary reflection render. Material studies are included separately. |
| Lighting | Qt Quick 3D lights shape the car. Emissive lamps, camera-facing halos, and shader-driven ground pools make headlights and lanterns read without a full-screen bloom pass. |
| Shadows | The under-car shadow is a soft, precomputed alpha mask on a ground quad. It travels with the car, with no live shadow map for that contact effect. |
| Rain | Instanced streaks end at fixed paver points and trigger splash rings at those same locations. A wet surface shader makes nearby pools of light more visible. |
| Music | The QML cover rail and mini-player share one Qt Multimedia playback state. Original audio and artwork are not bundled. |
| Momo companion | An optional Windows speech helper recognizes a small command grammar and speaks a response. It is not a cloud assistant. |

## Code map

- **app/**: QML cockpit, driving state, camera paths, navigation, and instantiated voxel scene data.
- **runtime/**: desktop launcher, four-vent C++ solver and renderer, and the optional local speech helper.
- **materials/**: GLSL studies for pearl paint, optical glass, and the roof canopy.
- **docs/**: captures of the original vehicle build.

## Run the Windows source build

Use Qt 6.11 Desktop (MinGW), Qt Quick 3D, Qt Multimedia, CMake, and Ninja. From a terminal where the matching Qt and MinGW bins are on PATH:

    cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH="C:/Qt/6.11.2/mingw_64"
    cmake --build build
    .\build\SakuraGT.exe .\app .\runtime

Open **Airflow** from Home or **Street demo** for a simulated intersection. Pass **--badge-arrival** to try the optional front-camera transition on the stand-in. For optional audio, supply **app/assets/demo.wav**. Momo speech requires compiling **runtime/MomoSpeech.cs** against the Windows .NET Framework System.Speech assembly as **runtime/MomoSpeech.exe**.

## Assets and scope

The screenshots are from the original Windows build. The public source build uses a procedural sedan built from Qt primitives, and does not distribute the licensed Lucid mesh or its textures, the original playlist or cover art, or the custom speed font.

- Original vehicle shown in captures: [Lucid Air Sapphire 2024 by geyges](https://sketchfab.com/3d-models/lucid-air-sapphire-2024-06159f1e901840e4ac938536fcd742e0), under the [Sketchfab Standard license](https://sketchfab.com/licenses). No affiliation with Lucid Motors is implied.
- Music and release covers shown in the desktop capture: [Nihilore](https://www.nihilore.com/). No audio files or standalone cover images are included in this repository.
- [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) are credited for the offline Barcelona atlas. See [atlas attribution](app/assets/Barcelona_OSM_Attribution.md).
- This is a prototype, not a production or automotive safety implementation.