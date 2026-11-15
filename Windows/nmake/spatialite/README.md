# SpatiaLite 5.1.0 / native MSVC nmake

From Windows PowerShell 5.1 in the Windows directory:

```powershell
./BuildCppDependency.ps1 -Generator "Visual Studio 18 2026" -InstallDir "$env:eGova3rdParty/x64-v145" -SymbolDir "$env:eGova3rdParty/x64-v145/symbols" -Install spatialite -Force 0 -Cleanup 1
```

The script uses nmake-build-ex.ps1 to select VS and initialize an isolated x64
developer process. It checks dependencies in the target prefix before building:
PROJ (including proj.db), GEOS, FreeXL, Iconv, SQLite, zlib, libxml2 and RTTOPO.
Missing dependencies invoke existing component scripts; present dependencies are
not rebuilt. The import libraries freexl_i.lib and librttopo_i.lib are required.

The main source ZIP is libspatialite-5.1.0.zip. A private source copy is built in
Windows/libspatialite-5.1.0. Templates here replace only that copy's makefile and
options; the original ZIP, Source/*-config backups and algorithm sources stay
unchanged. The object list follows the previously working makefile64.vc.

Build flags: /O2 /Zi /MD /DNDEBUG, /DEBUG /INCREMENTAL:NO. Input source charset
is Windows-1252 per the historical recipe; output strings use UTF-8 explicitly
to avoid current-code-page corruption in EPSG metadata.

libxml2 remains HTTP-disabled. The forced-include http-disabled.h makes only
xmlNanoHTTPCleanup() a no-op when LIBXML_HTTP_ENABLED is absent: there is no HTTP
state to release in that configuration. Local XML remains enabled. Network/WFS
HTTP functionality is unsupported and untested; no shared libxml2 changes are made.

Installed files: bin/spatialite.dll, lib/spatialite_i.lib (DLL import library),
lib/spatialite.lib (static archive with transitive dependencies required),
include/spatialite.h and include/spatialite/*.h. CMake consumers use
find_package(SpatiaLite CONFIG REQUIRED) and SpatiaLite::SpatiaLite, which selects
the DLL import library and propagates SQLite. This builds the linkable library,
not the separate SQLite-loadable mod_spatialite extension or CLI tools.

Force, Cleanup and symbols follow the FreeXL/RTTOPO component behavior. Successful
installation writes installed/libspatialite-5.1.0.installed after checking outputs
and copying/verifying spatialite.pdb and spatialite-compile.pdb to SymbolDir.
Cleanup=true removes only this component's extracted source and build copy; use
Cleanup=false to retain compiler source paths for debugging. Failures do not mark
success. No CUDA is involved.
