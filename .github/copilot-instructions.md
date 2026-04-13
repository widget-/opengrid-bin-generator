# Copilot Instructions (Workspace)

This project generates OpenSCAD geometry for modular grid bins. The Copilot assistant should follow these conventions when working in this workspace.

## Goals

- Keep OpenSCAD renders deterministic and repeatable.
- Avoid creating extraneous files.
- Respect existing workspace tooling and auto-approval rules.

## Key files

- `opengrid-bin.scad` — primary OpenSCAD entrypoint.
- `lib/shapes.scad` — core geometry generators (prism stacks, chamfers, sweep polyhedra).
- `test.scad` — render/test harness used for validation.

## Terminal usage

Only certain commands are allowed. The render workflow section below lists them out.

Many commands you would normally use will not work. Permission will always be declined. There is no way to override this behavior, so please refer to the approved commands below.

If you are running into trouble running OpenSCAD commands, please double-check that you are using the exact approved syntax.
The user will not run OpenSCAD for you or check the output manually, so it's critical that you follow the approved command patterns to ensure renders work correctly.

For example, these commands will **not** work:

```cmd
cmd /c "echo ok"
cmd /c 'Find . -name "test.png"'
powershell -Command "Get-ChildItem test.png"
python script.py
```

## OpenSCAD render workflow (approved)

1. **Run OpenSCAD** using the approved command pattern (exact binary + correct quoting):

```cmd
cmd /c "C:\PROGRA~1\OpenSCAD\openscad.exe --hardwarnings -o test.png test.scad"
```

- The full path form also works if properly quoted:
  ```cmd
  cmd /c "\"C:\Program Files\OpenSCAD\openscad.exe\" --hardwarnings -o test.png test.scad"
  ```
- You may include `-D` flags to override variables (e.g., `-D "$overlap=0.01"`).
- You may include view/camera flags for consistent snapshots.
- Do **not** run other tools (Python, PowerShell scripts, etc.). Only OpenSCAD CLI invocations are permitted.

2. **Allow OpenSCAD time to finish** (at least 10 seconds). Do not abort early.

3. **Verify output exists**:

```cmd
cmd /c "dir test.png"
```

(This command is whitelisted but must match **exactly**.)

4. **Delete the output** to avoid clutter/pollution:

```cmd
cmd /c "del test.png"
```

(This command is whitelisted but must match **exactly**.)

### Notes

- Only `test.png` is permitted as an output file. Do not create or remove other files.
- When adjusting rendering parameters, prefer changing `test.scad` or using `-D` flags.
- If OpenSCAD does not produce `test.png`, double-check that the command you ran matches the approved syntax **exactly** (quotes, binary path, flags, and file names).

## Troubleshooting (for the assistant)

If a render does not produce `test.png` or fails silently:

- Confirm the command exactly matches the approved pattern (including correct quoting around the OpenSCAD path). Copy/paste if needed.
- Ensure that you are using proper quoting (double quotes) around the OpenSCAD path; missing or mismatched quotes will cause the command to fail.
- Check for extraneous trailing quotes.
- Verify that a sufficient timeout was given for OpenSCAD to complete (usually 10 seconds).
- Check the terminal output for OpenSCAD errors or warnings; if found, address the underlying OpenSCAD syntax/geometry issue.
- Verify OpenSCAD is actually running by ensuring the command returns an exit code (use the tool output). If it returns immediately with no output, the command may be malformed or the call to the tool may have been killed immediately.
- If the issue persists, check the current working directory and ensure you are in the repo root where `test.scad` lives.

## When to modify code vs config

- If a render fails due to OpenSCAD syntax/geometry, fix the relevant `.scad` file.
- If a render fails due to the command line, ensure it matches the approved patterns in this file.

---

> This file serves as the workspace bootstrap for copilot-based assistance. Use it as the single source of truth for terminal execution & rendering conventions.
