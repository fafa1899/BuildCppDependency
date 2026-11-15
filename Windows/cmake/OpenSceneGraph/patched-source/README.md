# Patched source snapshot

`src/osgPlugins/osga/OSGA_Archive.cpp` is an exact copy of the patched source used
to build the VS2026/v145 osga plugin. Keep this snapshot when removing the
extracted `Source/OpenSceneGraph-3.6.5` directory. The original ZIP is unchanged.

The PDB records the original compilation path:

`D:/Github/BuildCppDependency/Source/OpenSceneGraph-3.6.5/src/osgPlugins/osga/OSGA_Archive.cpp`

If that directory has been deleted, select this snapshot when the debugger asks
for the source file, configure a source-path mapping, or restore this file at
the original path. Other OSG source files must be restored from the original ZIP
as needed. The component build script can reapply the patch after extraction.
