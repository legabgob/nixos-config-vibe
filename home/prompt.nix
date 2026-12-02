# Shell prompt: starship, shared by fish and bash. Two lines: where you are
# and what is going on, then the input line. Colours are the terminal's ANSI
# names, so they follow the Noctalia palette kitty gets from its template.
# Icons need a Nerd Font (kitty uses JetBrainsMono Nerd Font).
{ lib, ... }:
{
  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      format = lib.concatStrings [
        "$os"
        "$username"
        "$hostname"
        "$directory"
        "$git_branch"
        "$git_state"
        "$git_status"
        "$nix_shell"
        "$python"
        "$rust"
        "$cmd_duration"
        "$line_break"
        "$shell"
        "$character"
      ];

      os = {
        disabled = false;
        style = "bold blue";
        format = "[$symbol]($style)";
        symbols.NixOS = " ";
      };

      # Only shown as root or over SSH.
      username.format = "[$user]($style) ";
      hostname = {
        ssh_only = true;
        format = "[@$hostname]($style) ";
      };

      directory = {
        style = "bold cyan";
        truncation_length = 3;
        truncation_symbol = "…/";
        read_only = " ";
        format = "[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        symbol = " ";
        style = "bold purple";
        format = "[$symbol$branch]($style) ";
      };
      git_status = {
        style = "yellow";
        format = "([$all_status$ahead_behind]($style) )";
      };

      # nix develop, nix-shell, and (with heuristic) nix shell.
      nix_shell = {
        heuristic = true;
        symbol = " ";
        style = "bold blue";
        format = "[$symbol($name )]($style)";
      };

      python = {
        symbol = " ";
        format = "[$symbol($version )(\\($virtualenv\\) )]($style)";
      };
      rust = {
        symbol = " ";
        format = "[$symbol($version )]($style)";
      };

      cmd_duration = {
        min_time = 2000; # ms
        style = "bright-black";
        format = "[took $duration]($style)";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold green)";
      };

      # Same prompt in bash and fish, so show which shell you are in, except
      # in fish (the normal case).
      shell = {
        disabled = false;
        fish_indicator = "";
        bash_indicator = "bash ";
        format = "[$indicator]($style)";
      };
    };
  };
}
