# DelphiGoogleMap packages

One folder per Delphi version. The full guide is the
[Installation](https://ethea.it/docs/delphigooglemap/Installation) page of the documentation:
there are three ways to install the component.

1. **Setup**: run [DelphiGoogleMaps_Setup.exe](https://github.com/EtheaDev/DelphiGoogleMap/releases/latest/download/DelphiGoogleMaps_Setup.exe),
   which builds and installs these packages for the Delphi versions it finds.
2. **DPM**: `dpm install EtheaDev.DelphiGoogleMap <path of your project>.dproj`
   ([delphi.dev](https://delphi.dev/packages/etheadev.delphigooglemap)).
3. **By hand**, with the packages of this folder: see below.

## What each folder contains

| Folder | Delphi | IDE |
|---|---|---|
| `D13` | 13 Florence | 32 and 64 bit |
| `D12` | 12 Athens | 32 and 64 bit |
| `D11` | 11 Alexandria | 32 bit |
| `D10_4` | 10.4.2 Sydney | 32 bit |

| Package | Kind | Contents |
|---|---|---|
| `DelphiGoogleMap` | run-time | `TEdgeGoogleMapViewer` (`Source\Vcl.GoogleMap.pas`), Win32 and Win64 |
| `dclDelphiGoogleMap` | design | palette (page **Ethea**), component editor with *Test Google Map...* (Win32, and Win64 for the 64-bit IDE of Delphi 12 and 13) |

## Installing by hand

1. Get the sources (clone or download the repository).
2. Open `DelphiGoogleMapsPackages.groupproj` in the folder of your Delphi version.
3. **Build** the run-time package `DelphiGoogleMap` (Win32, and Win64 if you build 64-bit
   applications), then **build and install** the design-time package `dclDelphiGoogleMap`.
   In the 64-bit IDE of Delphi 12 and 13, build and install `dclDelphiGoogleMap` for Win64.
4. Add the `Source` folder to the library path of every platform you target.

Your application ships `WebView2Loader.dll` of its platform next to its executable: the copies
are in `Demo\GoogleMaps\Bin\Win32` and `Win64`.

## From a command line

The scripts build the packages with MSBuild, for the Delphi versions installed under
`C:\BDS\Studio` (`-BDSRoot` to change it). Close the IDE that has the packages loaded first,
otherwise the BPL cannot be written (error F2039). They do not install the design-time package
in the IDE: do that once from *Component > Install Packages*.

- `BuildAllPackages.ps1` builds every installed version - the run-time package, then the
  design-time one, Win32 and Win64 - and ends with a table of the results;
  `-DelphiVersion D13,D12` limits it to those versions, `-Platform Win32` to one platform.
- `BuildAllPackagesD13.ps1` (and `D12`, `D11`, `D10.4`) builds one version.
- `BuildPackages.ps1` builds one package of one version, for example
  `.\BuildPackages.ps1 -DelphiVersion D12 -Platform Win64 -Project dclDelphiGoogleMap.dproj`.

Started from Explorer, the window stays open at the end, so the errors can be read.
