defmodule Commands.TmuxCmd do
  @moduledoc """
  Build `tmux` invocations.

  Each public function returns the command as `[exe | args]`.

  Each builder accepts a uniform option shape so any tmux flag can be
  emitted without a per-command schema:

    * `:flags` - list of single-letter flags. Atoms or strings are
      both accepted; each item becomes its own `-x` argument.
    * `:options` - keyword list (or list of `{key, value}` pairs) that
      becomes `-key value` pairs in order.
    * `:args` - list of trailing positional arguments.

  Example:

      iex> #{inspect(__MODULE__)}.split_window_command(
      ...>   flags: [:h, :d],
      ...>   options: [c: "/tmp", l: "30%"],
      ...>   args: ["echo hi"]
      ...> )
      ["tmux", "split-window", "-h", "-d", "-c", "/tmp", "-l", "30%", "echo hi"]
  """

  @type flag :: atom() | String.t()
  @type option_key :: atom() | String.t()
  @type option :: {option_key(), term()}
  @type arg :: atom() | String.t() | number()

  @type build_option ::
          {:flags, [flag()]}
          | {:options, [option()]}
          | {:args, [arg()]}

  @type build_options :: [build_option()]

  @executable "tmux"

  # ---------------------------------------------------------------------------
  # Clients and sessions
  # ---------------------------------------------------------------------------

  @doc "Build `tmux attach-session`. Signature: `[-dErx] [-c working-directory] [-f flags] [-t target-session]`."
  @spec attach_session_command(build_options()) :: [String.t()]
  def attach_session_command(opts \\ []), do: build(["attach-session"], opts)

  @doc "Build `tmux detach-client`. Signature: `[-aP] [-E shell-command] [-s target-session] [-t target-client]`."
  @spec detach_client_command(build_options()) :: [String.t()]
  def detach_client_command(opts \\ []), do: build(["detach-client"], opts)

  @doc "Build `tmux has-session`. Signature: `[-t target-session]`."
  @spec has_session_command(build_options()) :: [String.t()]
  def has_session_command(opts \\ []), do: build(["has-session"], opts)

  @doc "Build `tmux kill-server`."
  @spec kill_server_command(build_options()) :: [String.t()]
  def kill_server_command(opts \\ []), do: build(["kill-server"], opts)

  @doc "Build `tmux kill-session`. Signature: `[-aC] [-t target-session]`."
  @spec kill_session_command(build_options()) :: [String.t()]
  def kill_session_command(opts \\ []), do: build(["kill-session"], opts)

  @doc "Build `tmux list-clients`. Signature: `[-r] [-F format] [-f filter] [-O sort-order] [-t target-session]`."
  @spec list_clients_command(build_options()) :: [String.t()]
  def list_clients_command(opts \\ []), do: build(["list-clients"], opts)

  @doc "Build `tmux list-commands`. Signature: `[-F format] [command]`."
  @spec list_commands_command(build_options()) :: [String.t()]
  def list_commands_command(opts \\ []), do: build(["list-commands"], opts)

  @doc "Build `tmux list-sessions`. Signature: `[-r] [-F format] [-f filter] [-O sort-order]`."
  @spec list_sessions_command(build_options()) :: [String.t()]
  def list_sessions_command(opts \\ []), do: build(["list-sessions"], opts)

  @doc "Build `tmux lock-client`. Signature: `[-t target-client]`."
  @spec lock_client_command(build_options()) :: [String.t()]
  def lock_client_command(opts \\ []), do: build(["lock-client"], opts)

  @doc "Build `tmux lock-server`."
  @spec lock_server_command(build_options()) :: [String.t()]
  def lock_server_command(opts \\ []), do: build(["lock-server"], opts)

  @doc "Build `tmux lock-session`. Signature: `[-t target-session]`."
  @spec lock_session_command(build_options()) :: [String.t()]
  def lock_session_command(opts \\ []), do: build(["lock-session"], opts)

  @doc "Build `tmux new-session`. Signature: `[-AdDEPX] [-c start-directory] [-e env] [-f flags] [-F format] [-n window-name] [-s session-name] [-t group-name] [-x width] [-y height] [shell-command]`."
  @spec new_session_command(build_options()) :: [String.t()]
  def new_session_command(opts \\ []), do: build(["new-session"], opts)

  @doc "Build `tmux refresh-client`. Signature: `[-cDlLRSU] [-A pane:state] [-B name:what:format] [-C size] [-f flags] [-r pane:report] [-t target-client] [adjustment]`."
  @spec refresh_client_command(build_options()) :: [String.t()]
  def refresh_client_command(opts \\ []), do: build(["refresh-client"], opts)

  @doc "Build `tmux rename-session`. Signature: `[-t target-session] new-name`."
  @spec rename_session_command(build_options()) :: [String.t()]
  def rename_session_command(opts \\ []), do: build(["rename-session"], opts)

  @doc "Build `tmux server-access`. Signature: `[-adlrw] [user]`."
  @spec server_access_command(build_options()) :: [String.t()]
  def server_access_command(opts \\ []), do: build(["server-access"], opts)

  @doc "Build `tmux show-messages`. Signature: `[-JT] [-t target-client]`."
  @spec show_messages_command(build_options()) :: [String.t()]
  def show_messages_command(opts \\ []), do: build(["show-messages"], opts)

  @doc "Build `tmux source-file`. Signature: `[-Fnqv] [-t target-pane] path ...`."
  @spec source_file_command(build_options()) :: [String.t()]
  def source_file_command(opts \\ []), do: build(["source-file"], opts)

  @doc "Build `tmux start-server`."
  @spec start_server_command(build_options()) :: [String.t()]
  def start_server_command(opts \\ []), do: build(["start-server"], opts)

  @doc "Build `tmux suspend-client`. Signature: `[-t target-client]`."
  @spec suspend_client_command(build_options()) :: [String.t()]
  def suspend_client_command(opts \\ []), do: build(["suspend-client"], opts)

  @doc "Build `tmux switch-client`. Signature: `[-ElnprZ] [-c target-client] [-O sort-order] [-t target-session] [-T key-table]`."
  @spec switch_client_command(build_options()) :: [String.t()]
  def switch_client_command(opts \\ []), do: build(["switch-client"], opts)

  # ---------------------------------------------------------------------------
  # Windows and panes
  # ---------------------------------------------------------------------------

  @doc "Build `tmux break-pane`. Signature: `[-abdP] [-F format] [-n window-name] [-s src-pane] [-t dst-window]`."
  @spec break_pane_command(build_options()) :: [String.t()]
  def break_pane_command(opts \\ []), do: build(["break-pane"], opts)

  @doc "Build `tmux capture-pane`. Signature: `[-aepPqCJMN] [-b buffer-name] [-E end-line] [-S start-line] [-t target-pane]`."
  @spec capture_pane_command(build_options()) :: [String.t()]
  def capture_pane_command(opts \\ []), do: build(["capture-pane"], opts)

  @doc "Build `tmux choose-client`. Signature: `[-NryZ] [-F format] [-f filter] [-K key-format] [-O sort-order] [-t target-pane] [template]`."
  @spec choose_client_command(build_options()) :: [String.t()]
  def choose_client_command(opts \\ []), do: build(["choose-client"], opts)

  @doc "Build `tmux choose-tree`. Signature: `[-GNrswyZ] [-F format] [-f filter] [-K key-format] [-O sort-order] [-t target-pane] [template]`."
  @spec choose_tree_command(build_options()) :: [String.t()]
  def choose_tree_command(opts \\ []), do: build(["choose-tree"], opts)

  @doc "Build `tmux copy-mode`. Signature: `[-deHMqSu] [-s src-pane] [-t target-pane]`."
  @spec copy_mode_command(build_options()) :: [String.t()]
  def copy_mode_command(opts \\ []), do: build(["copy-mode"], opts)

  @doc "Build `tmux customize-mode`. Signature: `[-NZ] [-F format] [-f filter] [-t target-pane] [template]`."
  @spec customize_mode_command(build_options()) :: [String.t()]
  def customize_mode_command(opts \\ []), do: build(["customize-mode"], opts)

  @doc "Build `tmux display-panes`. Signature: `[-bN] [-d duration] [-t target-client] [template]`."
  @spec display_panes_command(build_options()) :: [String.t()]
  def display_panes_command(opts \\ []), do: build(["display-panes"], opts)

  @doc "Build `tmux find-window`. Signature: `[-iCNrTZ] [-t target-pane] match-string`."
  @spec find_window_command(build_options()) :: [String.t()]
  def find_window_command(opts \\ []), do: build(["find-window"], opts)

  @doc "Build `tmux join-pane`. Signature: `[-bdfhv] [-l size] [-s src-pane] [-t dst-pane]`."
  @spec join_pane_command(build_options()) :: [String.t()]
  def join_pane_command(opts \\ []), do: build(["join-pane"], opts)

  @doc "Build `tmux kill-pane`. Signature: `[-a] [-t target-pane]`."
  @spec kill_pane_command(build_options()) :: [String.t()]
  def kill_pane_command(opts \\ []), do: build(["kill-pane"], opts)

  @doc "Build `tmux kill-window`. Signature: `[-a] [-t target-window]`."
  @spec kill_window_command(build_options()) :: [String.t()]
  def kill_window_command(opts \\ []), do: build(["kill-window"], opts)

  @doc "Build `tmux last-pane`. Signature: `[-deZ] [-t target-window]`."
  @spec last_pane_command(build_options()) :: [String.t()]
  def last_pane_command(opts \\ []), do: build(["last-pane"], opts)

  @doc "Build `tmux last-window`. Signature: `[-t target-session]`."
  @spec last_window_command(build_options()) :: [String.t()]
  def last_window_command(opts \\ []), do: build(["last-window"], opts)

  @doc "Build `tmux link-window`. Signature: `[-abdk] [-s src-window] [-t dst-window]`."
  @spec link_window_command(build_options()) :: [String.t()]
  def link_window_command(opts \\ []), do: build(["link-window"], opts)

  @doc "Build `tmux list-panes`. Signature: `[-ars] [-F format] [-f filter] [-O sort-order] [-t target]`."
  @spec list_panes_command(build_options()) :: [String.t()]
  def list_panes_command(opts \\ []), do: build(["list-panes"], opts)

  @doc "Build `tmux list-windows`. Signature: `[-ar] [-F format] [-f filter] [-O sort-order] [-t target-session]`."
  @spec list_windows_command(build_options()) :: [String.t()]
  def list_windows_command(opts \\ []), do: build(["list-windows"], opts)

  @doc "Build `tmux move-pane`. Signature: `[-bdfhv] [-l size] [-s src-pane] [-t dst-pane]`."
  @spec move_pane_command(build_options()) :: [String.t()]
  def move_pane_command(opts \\ []), do: build(["move-pane"], opts)

  @doc "Build `tmux move-window`. Signature: `[-abrdk] [-s src-window] [-t dst-window]`."
  @spec move_window_command(build_options()) :: [String.t()]
  def move_window_command(opts \\ []), do: build(["move-window"], opts)

  @doc "Build `tmux new-window`. Signature: `[-abdkPS] [-c start-directory] [-e env] [-F format] [-n window-name] [-t target-window] [shell-command]`."
  @spec new_window_command(build_options()) :: [String.t()]
  def new_window_command(opts \\ []), do: build(["new-window"], opts)

  @doc "Build `tmux next-layout`. Signature: `[-t target-window]`."
  @spec next_layout_command(build_options()) :: [String.t()]
  def next_layout_command(opts \\ []), do: build(["next-layout"], opts)

  @doc "Build `tmux next-window`. Signature: `[-a] [-t target-session]`."
  @spec next_window_command(build_options()) :: [String.t()]
  def next_window_command(opts \\ []), do: build(["next-window"], opts)

  @doc "Build `tmux pipe-pane`. Signature: `[-IOo] [-t target-pane] [shell-command]`."
  @spec pipe_pane_command(build_options()) :: [String.t()]
  def pipe_pane_command(opts \\ []), do: build(["pipe-pane"], opts)

  @doc "Build `tmux previous-layout`. Signature: `[-t target-window]`."
  @spec previous_layout_command(build_options()) :: [String.t()]
  def previous_layout_command(opts \\ []), do: build(["previous-layout"], opts)

  @doc "Build `tmux previous-window`. Signature: `[-a] [-t target-session]`."
  @spec previous_window_command(build_options()) :: [String.t()]
  def previous_window_command(opts \\ []), do: build(["previous-window"], opts)

  @doc "Build `tmux rename-window`. Signature: `[-t target-window] new-name`."
  @spec rename_window_command(build_options()) :: [String.t()]
  def rename_window_command(opts \\ []), do: build(["rename-window"], opts)

  @doc "Build `tmux resize-pane`. Signature: `[-DLMRTUZ] [-t target-pane] [-x width] [-y height] [adjustment]`."
  @spec resize_pane_command(build_options()) :: [String.t()]
  def resize_pane_command(opts \\ []), do: build(["resize-pane"], opts)

  @doc "Build `tmux resize-window`. Signature: `[-aADLRU] [-t target-window] [-x width] [-y height] [adjustment]`."
  @spec resize_window_command(build_options()) :: [String.t()]
  def resize_window_command(opts \\ []), do: build(["resize-window"], opts)

  @doc "Build `tmux respawn-pane`. Signature: `[-k] [-c start-directory] [-e env] [-t target-pane] [shell-command]`."
  @spec respawn_pane_command(build_options()) :: [String.t()]
  def respawn_pane_command(opts \\ []), do: build(["respawn-pane"], opts)

  @doc "Build `tmux respawn-window`. Signature: `[-k] [-c start-directory] [-e env] [-t target-window] [shell-command]`."
  @spec respawn_window_command(build_options()) :: [String.t()]
  def respawn_window_command(opts \\ []), do: build(["respawn-window"], opts)

  @doc "Build `tmux rotate-window`. Signature: `[-DUZ] [-t target-window]`."
  @spec rotate_window_command(build_options()) :: [String.t()]
  def rotate_window_command(opts \\ []), do: build(["rotate-window"], opts)

  @doc "Build `tmux select-layout`. Signature: `[-Enop] [-t target-pane] [layout-name]`."
  @spec select_layout_command(build_options()) :: [String.t()]
  def select_layout_command(opts \\ []), do: build(["select-layout"], opts)

  @doc "Build `tmux select-pane`. Signature: `[-DdeLlMmRUZ] [-T title] [-t target-pane]`."
  @spec select_pane_command(build_options()) :: [String.t()]
  def select_pane_command(opts \\ []), do: build(["select-pane"], opts)

  @doc "Build `tmux select-window`. Signature: `[-lnpT] [-t target-window]`."
  @spec select_window_command(build_options()) :: [String.t()]
  def select_window_command(opts \\ []), do: build(["select-window"], opts)

  @doc "Build `tmux split-window`. Signature: `[-bdfhIvPZ] [-c start-directory] [-e env] [-F format] [-l size] [-t target-pane] [shell-command]`."
  @spec split_window_command(build_options()) :: [String.t()]
  def split_window_command(opts \\ []), do: build(["split-window"], opts)

  @doc "Build `tmux swap-pane`. Signature: `[-dDUZ] [-s src-pane] [-t dst-pane]`."
  @spec swap_pane_command(build_options()) :: [String.t()]
  def swap_pane_command(opts \\ []), do: build(["swap-pane"], opts)

  @doc "Build `tmux swap-window`. Signature: `[-d] [-s src-window] [-t dst-window]`."
  @spec swap_window_command(build_options()) :: [String.t()]
  def swap_window_command(opts \\ []), do: build(["swap-window"], opts)

  @doc "Build `tmux unlink-window`. Signature: `[-k] [-t target-window]`."
  @spec unlink_window_command(build_options()) :: [String.t()]
  def unlink_window_command(opts \\ []), do: build(["unlink-window"], opts)

  # ---------------------------------------------------------------------------
  # Key bindings
  # ---------------------------------------------------------------------------

  @doc "Build `tmux bind-key`. Signature: `[-nr] [-N note] [-T key-table] key [command] [argument ...]`."
  @spec bind_key_command(build_options()) :: [String.t()]
  def bind_key_command(opts \\ []), do: build(["bind-key"], opts)

  @doc "Build `tmux list-keys`. Signature: `[-1aNr] [-F format] [-O sort-order] [-P prefix-string] [-T key-table] [key]`."
  @spec list_keys_command(build_options()) :: [String.t()]
  def list_keys_command(opts \\ []), do: build(["list-keys"], opts)

  @doc "Build `tmux send-keys`. Signature: `[-FHKlMRX] [-c target-client] [-N repeat-count] [-t target-pane] [key ...]`."
  @spec send_keys_command(build_options()) :: [String.t()]
  def send_keys_command(opts \\ []), do: build(["send-keys"], opts)

  @doc "Build `tmux send-prefix`. Signature: `[-2] [-t target-pane]`."
  @spec send_prefix_command(build_options()) :: [String.t()]
  def send_prefix_command(opts \\ []), do: build(["send-prefix"], opts)

  @doc "Build `tmux unbind-key`. Signature: `[-anq] [-T key-table] key`."
  @spec unbind_key_command(build_options()) :: [String.t()]
  def unbind_key_command(opts \\ []), do: build(["unbind-key"], opts)

  # ---------------------------------------------------------------------------
  # Options
  # ---------------------------------------------------------------------------

  @doc "Build `tmux set-option`. Signature: `[-aFgopqsuUw] [-t target-pane] option [value]`."
  @spec set_option_command(build_options()) :: [String.t()]
  def set_option_command(opts \\ []), do: build(["set-option"], opts)

  @doc "Build `tmux show-options`. Signature: `[-AgHpqsvw] [-t target-pane] [option]`."
  @spec show_options_command(build_options()) :: [String.t()]
  def show_options_command(opts \\ []), do: build(["show-options"], opts)

  @doc "Build `tmux set-window-option`. Signature: `[-aFgoqsuUw] [-t target-window] option [value]`."
  @spec set_window_option_command(build_options()) :: [String.t()]
  def set_window_option_command(opts \\ []), do: build(["set-window-option"], opts)

  @doc "Build `tmux show-window-options`. Signature: `[-v] [-t target-window] [option]`."
  @spec show_window_options_command(build_options()) :: [String.t()]
  def show_window_options_command(opts \\ []), do: build(["show-window-options"], opts)

  # ---------------------------------------------------------------------------
  # Hooks
  # ---------------------------------------------------------------------------

  @doc "Build `tmux set-hook`. Signature: `[-agRu] [-t target-pane] hook-name [command]`."
  @spec set_hook_command(build_options()) :: [String.t()]
  def set_hook_command(opts \\ []), do: build(["set-hook"], opts)

  @doc "Build `tmux show-hooks`. Signature: `[-g] [-t target-pane]`."
  @spec show_hooks_command(build_options()) :: [String.t()]
  def show_hooks_command(opts \\ []), do: build(["show-hooks"], opts)

  # ---------------------------------------------------------------------------
  # Environment
  # ---------------------------------------------------------------------------

  @doc "Build `tmux set-environment`. Signature: `[-gru] [-t target-pane] name [value]`."
  @spec set_environment_command(build_options()) :: [String.t()]
  def set_environment_command(opts \\ []), do: build(["set-environment"], opts)

  @doc "Build `tmux show-environment`. Signature: `[-gs] [-t target-pane] [name]`."
  @spec show_environment_command(build_options()) :: [String.t()]
  def show_environment_command(opts \\ []), do: build(["show-environment"], opts)

  # ---------------------------------------------------------------------------
  # Buffers
  # ---------------------------------------------------------------------------

  @doc "Build `tmux choose-buffer`. Signature: `[-NrZ] [-F format] [-f filter] [-O sort-order] [-t target-pane] [template]`."
  @spec choose_buffer_command(build_options()) :: [String.t()]
  def choose_buffer_command(opts \\ []), do: build(["choose-buffer"], opts)

  @doc "Build `tmux delete-buffer`. Signature: `[-b buffer-name]`."
  @spec delete_buffer_command(build_options()) :: [String.t()]
  def delete_buffer_command(opts \\ []), do: build(["delete-buffer"], opts)

  @doc "Build `tmux list-buffers`. Signature: `[-F format] [-f filter] [-O sort-order]`."
  @spec list_buffers_command(build_options()) :: [String.t()]
  def list_buffers_command(opts \\ []), do: build(["list-buffers"], opts)

  @doc "Build `tmux load-buffer`. Signature: `[-b buffer-name] [-t target-pane] path`."
  @spec load_buffer_command(build_options()) :: [String.t()]
  def load_buffer_command(opts \\ []), do: build(["load-buffer"], opts)

  @doc "Build `tmux paste-buffer`. Signature: `[-dpr] [-b buffer-name] [-s separator] [-t target-pane]`."
  @spec paste_buffer_command(build_options()) :: [String.t()]
  def paste_buffer_command(opts \\ []), do: build(["paste-buffer"], opts)

  @doc "Build `tmux save-buffer`. Signature: `[-a] [-b buffer-name] path`."
  @spec save_buffer_command(build_options()) :: [String.t()]
  def save_buffer_command(opts \\ []), do: build(["save-buffer"], opts)

  @doc "Build `tmux set-buffer`. Signature: `[-b buffer-name] [-t target-pane] data`."
  @spec set_buffer_command(build_options()) :: [String.t()]
  def set_buffer_command(opts \\ []), do: build(["set-buffer"], opts)

  # ---------------------------------------------------------------------------
  # Miscellaneous
  # ---------------------------------------------------------------------------

  @doc "Build `tmux clear-history`. Signature: `[-t target-pane]`."
  @spec clear_history_command(build_options()) :: [String.t()]
  def clear_history_command(opts \\ []), do: build(["clear-history"], opts)

  @doc "Build `tmux clear-prompt-history`. Signature: `[-T prompt-type]`."
  @spec clear_prompt_history_command(build_options()) :: [String.t()]
  def clear_prompt_history_command(opts \\ []), do: build(["clear-prompt-history"], opts)

  @doc "Build `tmux clock-mode`. Signature: `[-t target-pane]`."
  @spec clock_mode_command(build_options()) :: [String.t()]
  def clock_mode_command(opts \\ []), do: build(["clock-mode"], opts)

  @doc "Build `tmux command-prompt`. Signature: `[-1iN] [-I inputs] [-p prompts] [-t target-pane] [template]`."
  @spec command_prompt_command(build_options()) :: [String.t()]
  def command_prompt_command(opts \\ []), do: build(["command-prompt"], opts)

  @doc "Build `tmux confirm-before`. Signature: `[-p prompt] [-t target-pane] command`."
  @spec confirm_before_command(build_options()) :: [String.t()]
  def confirm_before_command(opts \\ []), do: build(["confirm-before"], opts)

  @doc "Build `tmux display-menu`. Signature: `[-c target-client] [-t target-pane] [-T title] [-x position] [-y position] name command ...`."
  @spec display_menu_command(build_options()) :: [String.t()]
  def display_menu_command(opts \\ []), do: build(["display-menu"], opts)

  @doc "Build `tmux display-message`. Signature: `[-aINpv] [-c target-client] [-d delay] [-t target-pane] [message]`."
  @spec display_message_command(build_options()) :: [String.t()]
  def display_message_command(opts \\ []), do: build(["display-message"], opts)

  @doc "Build `tmux if-shell`. Signature: `[-bF] [-t target-pane] shell-command command [else-command]`."
  @spec if_shell_command(build_options()) :: [String.t()]
  def if_shell_command(opts \\ []), do: build(["if-shell"], opts)

  @doc "Build `tmux run-shell`. Signature: `[-b] [-t target-pane] shell-command`."
  @spec run_shell_command(build_options()) :: [String.t()]
  def run_shell_command(opts \\ []), do: build(["run-shell"], opts)

  @doc "Build `tmux show-prompt-history`. Signature: `[-T prompt-type]`."
  @spec show_prompt_history_command(build_options()) :: [String.t()]
  def show_prompt_history_command(opts \\ []), do: build(["show-prompt-history"], opts)

  @doc "Build `tmux wait-for`. Signature: `[-L | -U | -S] name`."
  @spec wait_for_command(build_options()) :: [String.t()]
  def wait_for_command(opts \\ []), do: build(["wait-for"], opts)

  # ---------------------------------------------------------------------------
  # Internals
  # ---------------------------------------------------------------------------

  @spec build([String.t()], build_options()) :: [String.t()]
  defp build(tail, opts) do
    flags = Keyword.get(opts, :flags, [])
    options = Keyword.get(opts, :options, [])
    args = Keyword.get(opts, :args, [])

    [@executable | tail]
    |> Kernel.++(Enum.map(flags, &flag_to_string/1))
    |> Kernel.++(Enum.flat_map(options, &option_to_strings/1))
    |> Kernel.++(Enum.map(args, &to_string/1))
  end

  defp flag_to_string(flag) when is_atom(flag), do: "-" <> Atom.to_string(flag)

  defp flag_to_string("-" <> _ = flag), do: flag

  defp flag_to_string(flag) when is_binary(flag), do: "-" <> flag

  defp option_to_strings({key, value}) do
    [option_key_to_string(key), to_string(value)]
  end

  defp option_key_to_string(key) when is_atom(key), do: "-" <> Atom.to_string(key)

  defp option_key_to_string("-" <> _ = key), do: key

  defp option_key_to_string(key) when is_binary(key), do: "-" <> key
end
