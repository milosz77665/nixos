{
  vars,
  lib,
  config,
  localLib,
  hostName,
  ...
}:
let
  cfg = config.programs.dev.git;

  problems = localLib.utils.checkVarsSchema {
    inherit vars;
    requiredPaths = localLib.utils.varsSchemaPaths.gitRequiredPaths;
  };

  formatProblems = lib.concatMapStringsSep "\n" (problem: "  - ${problem}");
in
{
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = problems == [ ];
        message = ''
          The Git module is enabled for host "${hostName}", but its vars are missing or invalid:

          ${formatProblems problems}
        '';
      }
    ];

    programs.git = {
      enable = true;
      settings.user = lib.mkIf (problems == [ ]) {
        name = vars.git.username;
        email = vars.git.email;
      };
    };
  };
}
