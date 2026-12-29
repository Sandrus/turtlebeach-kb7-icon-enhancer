# Turtle Beach Command KB7 Icon Enhancer

**Sharper, larger, label-free application shortcuts for the Command KB7 touchscreen.**

An unofficial Windows-side community patch for Turtle Beach Swarm II. The V5
patch improves how custom application icons are extracted and composed, and
removes their automatically generated labels. No keyboard firmware is modified.

<p align="center">
  <img src="examples/swarm-ii.webp" alt="Swarm II preview showing six enhanced shortcut icons" width="270">
</p>

*Actual Swarm II application preview captured with V4 and the example icon pack. V5 retains the same visual design.*

## What V5 changes

| Feature | Original behavior | V5 |
|---|---|---|
| Shortcut icon extraction | Can use a low-resolution icon | Prefers the existing high-resolution shell image path (up to 256 px) |
| Icon scale | 55% of the image canvas | 100% |
| Composition | Shifted up by 10 px | Centered |
| Application shortcut labels | Visible | Hidden (scoped to application shortcuts) |

The custom icon canvas observed on the tested KB7 is 142 × 148 pixels.
The patch does not change the screen resolution or widget grid. A source
image with transparent padding may still appear smaller than the canvas.

## Compatibility and important limitations

- Tested on a physical **Command KB7** using Windows 11, with KB7 firmware
  V1.41 present in the Swarm II installation. Other firmware versions are untested.
- This is a build-specific binary patch, **not** a universal Swarm II mod.
  Only the exact original x64 `COMMAND_KB7.dll` with the SHA-256 below is
  supported. The script refuses other binaries. The Swarm II software version
  itself was not recorded.
- Command KP7 support is not included.
- The modified DLL no longer has a valid original Authenticode signature.
  Do not disable Windows security controls to install it. If your system
  rejects the modified DLL, restore the original.
- Swarm II updates or repairs may restore the DLL. Do not reuse the patch on
  a newly updated DLL unless the original hash still matches.
- V5 narrows label removal to the application-shortcut naming branch, leaving
  the shared widget text routine intact. Other shortcut types may still show
  their labels. This patch is unsupported by Turtle Beach. Keep a backup.

## V5 update: CPU temperature fix

V4 could cause the CPU temperature widget to report 0 °C. Restoring the
shared label-copying routine restored temperature readings during testing.
V5 instead leaves the application-specific name empty and keeps the original
shared routine. The maintainer verified normal CPU temperature reporting and
icon behavior on their KB7 with V5; other systems are untested.

**Upgrading from V4:** Close Swarm II, restore your verified original DLL
using the rollback instructions below, then build and install V5. Do not patch
a previously modified DLL. V4 is superseded and should not be used.

## 1. Download and build V5

Open the [latest release](https://github.com/Sandrus/turtlebeach-kb7-icon-enhancer/releases/latest) and download **Source code (zip)**. Extract the archive to a permanent
folder, then open PowerShell in that folder. Review the script before running it.

```powershell
.\scripts\Build-KB7Patch.ps1
```

By default, the script reads:

```text
C:\Program Files\Turtle Beach Swarm II\Data\Devices\COMMAND_KB7\COMMAND_KB7.dll
```

It creates `COMMAND_KB7-v5-Scoped-NoLabel.dll` in the current directory and
does not overwrite or install anything. If Swarm II is installed elsewhere,
provide `-Source 'C:\path\to\COMMAND_KB7.dll'`.

**Expected SHA-256 digests:**

| File | SHA-256 |
|---|---|
| Original DLL | `298492026B7B6E8FCAD4EE2551CD5E7AEDEAB1B6AC8C6ABDDCB0EB94C25C7055` |
| V5 generated DLL | `A271AAC544510E45AD23C7C11FF514A2B880E74471D8599D0DBB4A8D82289DC1` |

No vendor binary is downloaded or distributed. Only the four small
byte-level changes are implemented in the script.

## 2. Install the patch

1. Close Swarm II completely, including its notification-area icon.
2. Open an administrator PowerShell window in the extracted repository
   folder. Back up the original DLL before replacing it:

```powershell
$dll = Join-Path $env:ProgramFiles 'Turtle Beach Swarm II\Data\Devices\COMMAND_KB7\COMMAND_KB7.dll'
$backup = Join-Path (Get-Location) 'COMMAND_KB7-original.dll'
if ((Get-FileHash -LiteralPath $dll -Algorithm SHA256).Hash -ne '298492026B7B6E8FCAD4EE2551CD5E7AEDEAB1B6AC8C6ABDDCB0EB94C25C7055') {
    throw 'Installed DLL does not match the supported original.'
}
$patch = Join-Path (Get-Location) 'COMMAND_KB7-v5-Scoped-NoLabel.dll'
if ((Get-FileHash -LiteralPath $patch -Algorithm SHA256).Hash -ne 'A271AAC544510E45AD23C7C11FF514A2B880E74471D8599D0DBB4A8D82289DC1') {
    throw 'V5 patch hash does not match.'
}
if (Test-Path -LiteralPath $backup) {
    if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne '298492026B7B6E8FCAD4EE2551CD5E7AEDEAB1B6AC8C6ABDDCB0EB94C25C7055') {
        throw 'Existing backup does not match the supported original; do not overwrite it.'
    }
} else {
    Copy-Item -LiteralPath $dll -Destination $backup -ErrorAction Stop
}
Copy-Item -LiteralPath $patch -Destination $dll -Force -ErrorAction Stop
```

3. Relaunch Swarm II. Remove and re-add the application shortcuts you want to
   refresh; existing icon images can remain cached.
4. Verify the shortcut appears correctly on the KB7, launches its application,
   and the CPU temperature widget continues to report correctly.

## 3. Optional: matching dark icons

![Six matching dark icons](examples/icon-pack.png)

The included example Windows ICO files contain eight sizes (16, 24, 32, 48, 64,
96, 128 and 256 px): Battle.net, Discord, Roblox, Minecraft, Chrome and Steam.

To keep your usual Windows shortcuts unchanged, create separate copies for
the KB7:

```powershell
.\scripts\New-KB7Shortcuts.ps1
```

This searches the desktop and Start menu for existing `.lnk` files, copies
matching links to `Documents\TurtleBeach\Shortcuts` and sets their custom icons.
It does not overwrite existing output links unless you pass `-Overwrite`.
Import those links into Swarm II instead of the original shortcuts. Keep the
repository's `icons` folder in place so Windows can resolve the icon paths.

If an app is missing or installed through the Microsoft Store, create or
duplicate its shortcut manually, open Properties → Change Icon, select the
corresponding ICO and test the link before importing. If several matching
links exist, the script uses the first match; check the source printed by the
script.

## Troubleshooting

- **Unsupported DLL:** Report the SHA-256, Swarm II version and KB7 firmware
  version in an issue. Do not force a patch onto an unknown version.
- **Old icon remains:** Remove and re-add the shortcut. A duplicated shortcut
  may still reuse a cached image.
- **Icon still blurred:** Prefer a custom ICO containing a genuine 256 px
  frame. Increasing only the image dimensions cannot restore lost detail.
- **CPU temperature stays at 0 °C:** Ensure you are using V5, not V4. If the
  issue persists, restore the original DLL and report both test results.
- **Swarm II fails to start:** Close it and restore the original DLL. Do not
  disable signature enforcement or other security features.

## Rollback

Close Swarm II completely, then in administrator PowerShell from the folder
containing your backup:

```powershell
$dll = Join-Path $env:ProgramFiles 'Turtle Beach Swarm II\Data\Devices\COMMAND_KB7\COMMAND_KB7.dll'
$backup = Join-Path (Get-Location) 'COMMAND_KB7-original.dll'
if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne '298492026B7B6E8FCAD4EE2551CD5E7AEDEAB1B6AC8C6ABDDCB0EB94C25C7055') {
    throw 'Backup hash does not match the supported original.'
}
Copy-Item -LiteralPath $backup -Destination $dll -Force -ErrorAction Stop
```

If Swarm II has been updated since the backup was made, do not overwrite the
updated DLL with an older one. Use the vendor's repair/reinstallation option
instead.

## AI assistance

This project was developed with AI assistance (ChatGPT): binary analysis,
patch design, PowerShell scripting, icon artwork and documentation. The
maintainer tested V4 and V5 on their own physical Command KB7
and supplied the screenshot above. AI assistance is disclosed for transparency;
independent review and bug reports are welcome.

## License

The project's scripts and original documentation are released under the
[MIT License](LICENSE). See [third-party notices](NOTICE.md) for the example
icons and vendor trademarks. This is not an official Turtle Beach project.
