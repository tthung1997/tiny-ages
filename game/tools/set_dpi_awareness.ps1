## Declares an exported exe per-monitor DPI aware.
##   pwsh -File game/tools/set_dpi_awareness.ps1 -Exe game/build/TinyAges.exe
## Godot only declares "system" awareness, so on a monitor scaled differently from the primary one
## Windows stretches the whole window: soft pixels, and lines along the click region (issue #92).
## The manifest is overwritten in place, at its old size, because the game data is appended to the
## exe and rebuilding the resources would lose it.
param([Parameter(Mandatory)][string]$Exe)

$ErrorActionPreference = "Stop"
$Exe = (Resolve-Path -LiteralPath $Exe).Path

Add-Type -Namespace TinyAges -Name Resources -MemberDefinition @'
[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
public static extern IntPtr LoadLibraryEx(string name, IntPtr file, uint flags);
[DllImport("kernel32.dll")] public static extern bool FreeLibrary(IntPtr module);
[DllImport("kernel32.dll")]
public static extern IntPtr FindResource(IntPtr module, IntPtr name, IntPtr type);
[DllImport("kernel32.dll")] public static extern uint SizeofResource(IntPtr module, IntPtr res);
[DllImport("kernel32.dll")] public static extern IntPtr LoadResource(IntPtr module, IntPtr res);
[DllImport("kernel32.dll")] public static extern IntPtr LockResource(IntPtr data);
'@

# The application manifest (resource 1 of type RT_MANIFEST) as Windows itself reads it.
function Read-Manifest {
	$module = [TinyAges.Resources]::LoadLibraryEx($Exe, [IntPtr]::Zero, 0x2)  # As a data file.
	if ($module -eq [IntPtr]::Zero) {
		throw "Cannot read the resources of $Exe"
	}
	try {
		$found = [TinyAges.Resources]::FindResource($module, [IntPtr]1, [IntPtr]24)
		if ($found -eq [IntPtr]::Zero) {
			throw "$Exe has no application manifest."
		}
		$bytes = [byte[]]::new([TinyAges.Resources]::SizeofResource($module, $found))
		$data = [TinyAges.Resources]::LoadResource($module, $found)
		$pointer = [TinyAges.Resources]::LockResource($data)
		[System.Runtime.InteropServices.Marshal]::Copy($pointer, $bytes, 0, $bytes.Length)
		return , $bytes
	}
	finally {
		[TinyAges.Resources]::FreeLibrary($module) | Out-Null
	}
}

# One character per byte, so string offsets are file offsets.
$latin = [System.Text.Encoding]::GetEncoding(28591)
$old = $latin.GetString((Read-Manifest))
if ($old -match "PerMonitorV2") {
	return
}

# Everything Godot's own manifest declares, plus dpiAwareness, written compactly to fit.
foreach ($needed in "longPathAware", "Microsoft.Windows.Common-Controls") {
	if (-not $old.Contains($needed)) {
		throw "The manifest of $Exe has changed: it no longer mentions $needed."
	}
}
$manifest = -join @(
	'<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">'
	'<application xmlns="urn:schemas-microsoft-com:asm.v3">'
	'<windowsSettings xmlns:w="http://schemas.microsoft.com/SMI/2016/WindowsSettings">'
	'<w:longPathAware>true</w:longPathAware><w:dpiAwareness>PerMonitorV2</w:dpiAwareness>'
	'</windowsSettings></application><dependency><dependentAssembly>'
	'<assemblyIdentity type="win32" name="Microsoft.Windows.Common-Controls" version="6.0.0.0" '
	'processorArchitecture="*" publicKeyToken="6595b64144ccf1df" language="*"/>'
	'</dependentAssembly></dependency></assembly>'
)
if ($manifest.Length -gt $old.Length) {
	throw "The new manifest ($($manifest.Length) bytes) does not fit in $($old.Length)."
}

$file = [System.IO.File]::ReadAllBytes($Exe)
$at = $latin.GetString($file).IndexOf($old, [System.StringComparison]::Ordinal)
if ($at -lt 0) {
	throw "Cannot find the manifest inside $Exe."
}
$new = $latin.GetBytes($manifest.PadRight($old.Length))
[Array]::Copy($new, 0, $file, $at, $new.Length)
[System.IO.File]::WriteAllBytes($Exe, $file)

if ($latin.GetString((Read-Manifest)) -notmatch "PerMonitorV2") {
	throw "$Exe is still not per-monitor DPI aware."
}
