defmodule Commands.TmuxInstallerCmd do
  @moduledoc """
  Build Homebrew invocations for managing `tmux`.

  Each helper returns the command as `[exe | args]`.
  """

  @doc "Build `brew install tmux`."
  @spec install_tmux_command() :: [String.t()]
  def install_tmux_command, do: ["brew", "install", "tmux"]

  @doc "Build `brew uninstall tmux`."
  @spec uninstall_tmux_command() :: [String.t()]
  def uninstall_tmux_command, do: ["brew", "uninstall", "tmux"]

  @doc "Build `brew list --formula --versions tmux`. Exits 0 when installed, non-zero when not."
  @spec tmux_installed_command() :: [String.t()]
  def tmux_installed_command, do: ["brew", "list", "--formula", "--versions", "tmux"]
end
