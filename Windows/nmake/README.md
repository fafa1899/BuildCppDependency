# FreeXL and RTTOPO native MSVC builds

Use Windows PowerShell 5.1 from the Windows directory:

```powershell
./BuildCppDependency.ps1 -Generator "Visual Studio 18 2026" -InstallDir "$env:eGova3rdParty/x64-v145" -SymbolDir "$env:eGova3rdParty/x64-v145/symbols" -Install freexl -Force 0 -Cleanup 1
./BuildCppDependency.ps1 -Generator "Visual Studio 18 2026" -InstallDir "$env:eGova3rdParty/x64-v145" -SymbolDir "$env:eGova3rdParty/x64-v145/symbols" -Install librttopo -Force 0 -Cleanup 1
```

These are nmake builds, not CMake-generated builds. Generator selects the VS
installation using FindVcVarsPath.ps1. The common nmake-build-ex.ps1/.bat pair
initializes an isolated x64 developer process and checks build/install exit codes.
No system environment or CMake PATH is changed. Templates under this directory
use ASCII (valid UTF-8 without BOM) because nmake misreads UTF-8 Chinese comments.
PowerShell scripts remain UTF-8 without BOM and CRLF with readable Chinese comments.

Component scripts prepare dependencies, copy extracted sources into an isolated
Windows/Name worktree, overwrite only that copy's makefile/option files, check
outputs, archive PDBs and write installed/Name.installed only after success.
The ZIPs and the old Source/*-config backups are never changed.

- Force=false skips marked installations; Force=true recreates only this component's
  build copy. Other toolchain/prefix settings in a retained copy require Force=true.
- Cleanup=false retains Source/Name and Windows/Name. The compiler records source
  paths under Windows/Name, so retain that directory for immediate PDB source lookup.
- Cleanup=true removes those two component directories after success, preserving
  ZIPs and Windows/nmake templates. Failures retain the worktree for diagnosis.
- SymbolDir copies both Name.pdb (link symbols) and Name-compile.pdb and verifies
  hashes before marking success. Empty SymbolDir disables copying.
- Shared dependencies are reused when the required headers/libraries exist.
  Missing dependencies invoke their existing component scripts in a child process
  to isolate legacy exit statements. Force is not forwarded to dependencies.

Build configuration is RelWithDebInfo-equivalent: /O2 /Zi /MD /DNDEBUG and
/DEBUG /INCREMENTAL:NO. Both original static archives and dynamic libraries are
installed. `freexl.lib` and `librttopo.lib` are static archives; `freexl_i.lib`
and `librttopo_i.lib` are DLL import libraries. Static archives use /MD and need
their transitive dependencies when linked; supplied CMake targets select the DLLs.

FreeXL depends on Iconv, Expat, traditional minizip and zlib. It enables XLS,
XLSX and ODS. RTTOPO depends on GEOS. Its Linux-generated rttopo_config.h is
replaced in the worktree by a Windows configuration, using the actual GEOS
major/minor concatenation used by upstream configure.ac. No algorithm C sources
are modified. DLL exports are generated from defined external functions in the
component object files, including internal functions, like an export-all policy.
The import library spelling is consistently librttopo_i.lib.

Installed packages:

- find_package(FreeXL CONFIG REQUIRED), target FreeXL::FreeXL
- find_package(RTTOPO CONFIG REQUIRED), target RTTOPO::RTTOPO (propagates GEOS)

Set CMAKE_PREFIX_PATH to the target prefix. No CUDA support is applicable here.
Iconv in the current prefix is a prebuilt package, not rebuilt with these scripts.
