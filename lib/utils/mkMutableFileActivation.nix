{ lib }:
{ source, target }:
''
  run mkdir -p ${lib.escapeShellArg (dirOf target)}
  run rm -f ${lib.escapeShellArg target}
  run install -m 0644 ${lib.escapeShellArg source} ${lib.escapeShellArg target}
''
