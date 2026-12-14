{ lib, ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    ignores = lib.splitString "\n" (builtins.readFile ./files/git/ignore);

    # Commits are SSH-signed with ~/.ssh/id_ed25519 (via the ssh-agent)
    signing = {
      format = "ssh";
      key = "~/.ssh/id_ed25519.pub";
      signByDefault = true;
    };

    settings = {
      user = {
        name = "Octávio Richter";
        email = "4429577+OctavioBR@users.noreply.github.com";
      };
      core = {
        editor = "micro";
        ignorecase = false;
        autocrlf = "input";
      };
      alias = {
        co = "checkout";
        st = "status --short --branch";
        lg = "log --color --graph";
        wt = "worktree";
        wta = "!f(){ git worktree add .claude/worktrees/$1; }; f";
        amend = "commit --amend --no-edit";
        pushf = "push --force-with-lease";
        pushs = "push --push-option=ci.skip";
        fixup = "commit --fixup";
        branches = "branch --all";
        remotes = "remote --verbose";
        ver = "describe --tags --always";
        squash = ''!f(){ git reset --soft HEAD~''${1} && git commit --edit -m"$(git log --format=%B --reverse HEAD..HEAD@{1})"; };f'';
      };
      push.default = "current";
      pull.rebase = true;
      fetch.prune = true;
      status.showuntrackedfiles = "all";
      format.pretty = "%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset";
      color = {
        ui = 1;
        diff-highlight = {
          oldNormal = "red bold";
          oldHighlight = "red bold 52";
          newNormal = "green bold";
          newHighlight = "green bold 22";
        };
        diff = {
          meta = 227;
          frag = "magenta bold";
          commit = "227 bold";
          old = "red bold";
          new = "green bold";
          whitespace = "red reverse";
        };
      };
      init.defaultBranch = "main";
    };
  };

  # Was `npm install -g diff-so-fancy` + core.pager
  programs.diff-so-fancy = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.gh.enable = true;
}
