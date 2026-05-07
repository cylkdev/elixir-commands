defmodule Commands.TerraformCmd do
  @moduledoc """
  Build and execute `terraform` invocations.

  Every public function comes in pairs:

    * `<name>_command/1` returns the command as `[exe | args]`.
    * `<name>/1` runs that command synchronously via `ElixirExec`.

  Each builder accepts a uniform option shape so any Terraform flag can
  be emitted without a per-command schema:

    * `:chdir`   - optional working directory; emitted as the global
      `-chdir=DIR` flag *before* the subcommand.
    * `:flags`   - list of bare flags. Atoms or strings are both
      accepted; each item becomes its own `-flag` argument.
    * `:options` - keyword list (or list of `{key, value}` pairs)
      emitted as single `-key=value` arguments, matching Terraform's
      CLI style.
    * `:args`    - list of trailing positional arguments.

  Example:

      iex> Commands.TerraformCmd.plan_command(
      ...>   chdir: "infra/prod",
      ...>   options: [out: "tfplan", "var-file": "prod.tfvars"],
      ...>   flags: ["detailed-exitcode"]
      ...> )
      ["terraform", "-chdir=infra/prod", "plan",
       "-detailed-exitcode", "-out=tfplan", "-var-file=prod.tfvars"]

  Flag/option signatures on each builder mirror the live documentation
  at https://developer.hashicorp.com/terraform/cli/commands.
  """

  @type flag :: atom() | String.t()
  @type option_key :: atom() | String.t()
  @type option :: {option_key(), term()}
  @type arg :: atom() | String.t() | number()

  @type build_option ::
          {:chdir, String.t()}
          | {:flags, [flag()]}
          | {:options, [option()]}
          | {:args, [arg()]}

  @type build_options :: [build_option()]

  @executable "terraform"

  # ---------------------------------------------------------------------------
  # Workflow
  # ---------------------------------------------------------------------------

  @doc "Build `terraform init`. Signature: `[-backend=true|false] [-backend-config=path|key=value] [-force-copy] [-from-module=SOURCE] [-get=true|false] [-input=true|false] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-plugin-dir=PATH] [-reconfigure] [-migrate-state] [-upgrade] [-lockfile=MODE] [-json]`."
  @spec init_command(build_options()) :: [String.t()]
  def init_command(opts \\ []), do: build(["init"], opts)

  @doc "Build `terraform validate`. Signature: `[-json] [-no-color] [-var=NAME=VALUE] [-var-file=FILENAME]`."
  @spec validate_command(build_options()) :: [String.t()]
  def validate_command(opts \\ []), do: build(["validate"], opts)

  @doc "Build `terraform plan`. Signature: `[-destroy] [-refresh-only] [-refresh=true|false] [-replace=ADDRESS] [-target=ADDRESS] [-invoke=ACTION] [-var=NAME=VALUE] [-var-file=FILENAME] [-compact-warnings] [-detailed-exitcode] [-generate-config-out=PATH] [-input=true|false] [-json] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-out=FILENAME] [-parallelism=N] [-state=PATH]`."
  @spec plan_command(build_options()) :: [String.t()]
  def plan_command(opts \\ []), do: build(["plan"], opts)

  @doc "Build `terraform apply`. Signature: `[-destroy] [-refresh-only] [-replace=ADDRESS] [-target=ADDRESS] [-var=NAME=VALUE] [-var-file=FILENAME] [-auto-approve] [-compact-warnings] [-input=true|false] [-invoke=ACTION] [-json] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-parallelism=N] [-state=PATH] [-state-out=PATH] [-backup=PATH] [PLAN]`."
  @spec apply_command(build_options()) :: [String.t()]
  def apply_command(opts \\ []), do: build(["apply"], opts)

  @doc "Build `terraform destroy`. Signature: `[-target=ADDRESS] [-var=NAME=VALUE] [-var-file=FILENAME] [-auto-approve] [-compact-warnings] [-input=true|false] [-json] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-parallelism=N] [-state=PATH] [-state-out=PATH] [-backup=PATH]`."
  @spec destroy_command(build_options()) :: [String.t()]
  def destroy_command(opts \\ []), do: build(["destroy"], opts)

  @doc "Build `terraform refresh`. Signature: `[-target=ADDRESS] [-var=NAME=VALUE] [-var-file=FILENAME] [-compact-warnings] [-input=true|false] [-json] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-parallelism=N] [-state=PATH] [-state-out=PATH] [-backup=PATH]`."
  @spec refresh_command(build_options()) :: [String.t()]
  def refresh_command(opts \\ []), do: build(["refresh"], opts)

  @doc "Build `terraform console`. Signature: `[-state=PATH] [-plan=PATH]`."
  @spec console_command(build_options()) :: [String.t()]
  def console_command(opts \\ []), do: build(["console"], opts)

  @doc "Build `terraform fmt`. Signature: `[-list=true|false] [-write=true|false] [-diff] [-check] [-no-color] [-recursive] [TARGET...]`."
  @spec fmt_command(build_options()) :: [String.t()]
  def fmt_command(opts \\ []), do: build(["fmt"], opts)

  @doc "Build `terraform test`. Signature: `[-cloud-run=SOURCE] [-filter=TESTFILE] [-json] [-junit-xml=PATH] [-test-directory=PATH] [-verbose] [-parallelism=N]`."
  @spec test_command(build_options()) :: [String.t()]
  def test_command(opts \\ []), do: build(["test"], opts)

  # ---------------------------------------------------------------------------
  # Inspection
  # ---------------------------------------------------------------------------

  @doc "Build `terraform show`. Signature: `[-no-color] [-json] [PATH]`."
  @spec show_command(build_options()) :: [String.t()]
  def show_command(opts \\ []), do: build(["show"], opts)

  @doc "Build `terraform output`. Signature: `[-json] [-raw] [-no-color] [-state=PATH] [NAME]`."
  @spec output_command(build_options()) :: [String.t()]
  def output_command(opts \\ []), do: build(["output"], opts)

  @doc "Build `terraform graph`. Signature: `[-plan=PATH] [-draw-cycles] [-type=TYPE] [-var=NAME=VALUE] [-var-file=FILENAME]`."
  @spec graph_command(build_options()) :: [String.t()]
  def graph_command(opts \\ []), do: build(["graph"], opts)

  @doc "Build `terraform get`. Signature: `[-update] [-no-color] [-var=NAME=VALUE] [-var-file=FILENAME]`."
  @spec get_command(build_options()) :: [String.t()]
  def get_command(opts \\ []), do: build(["get"], opts)

  @doc "Build `terraform version`. Signature: `[-json]`."
  @spec version_command(build_options()) :: [String.t()]
  def version_command(opts \\ []), do: build(["version"], opts)

  # ---------------------------------------------------------------------------
  # State management (`terraform state ...`)
  # ---------------------------------------------------------------------------

  @doc "Build `terraform state list`. Signature: `[-state=PATH] [-id=ID] [ADDRESS...]`."
  @spec state_list_command(build_options()) :: [String.t()]
  def state_list_command(opts \\ []), do: build(["state", "list"], opts)

  @doc "Build `terraform state show`. Signature: `[-state=PATH] ADDRESS`."
  @spec state_show_command(build_options()) :: [String.t()]
  def state_show_command(opts \\ []), do: build(["state", "show"], opts)

  @doc "Build `terraform state mv`. Signature: `[-dry-run] [-lock=true|false] [-lock-timeout=DURATION] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] [-backup-out=PATH] [-var=NAME=VALUE] [-var-file=FILENAME] SOURCE DESTINATION`."
  @spec state_mv_command(build_options()) :: [String.t()]
  def state_mv_command(opts \\ []), do: build(["state", "mv"], opts)

  @doc "Build `terraform state rm`. Signature: `[-dry-run] [-lock=true|false] [-lock-timeout=DURATION] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] [-var=NAME=VALUE] [-var-file=FILENAME] ADDRESS...`."
  @spec state_rm_command(build_options()) :: [String.t()]
  def state_rm_command(opts \\ []), do: build(["state", "rm"], opts)

  @doc "Build `terraform state pull`. Signature: `[-var=NAME=VALUE] [-var-file=FILENAME]`."
  @spec state_pull_command(build_options()) :: [String.t()]
  def state_pull_command(opts \\ []), do: build(["state", "pull"], opts)

  @doc "Build `terraform state push`. Signature: `[-force] [-ignore-remote-version] [-var=NAME=VALUE] [-var-file=FILENAME] PATH`."
  @spec state_push_command(build_options()) :: [String.t()]
  def state_push_command(opts \\ []), do: build(["state", "push"], opts)

  @doc "Build `terraform state replace-provider`. Signature: `[-auto-approve] [-lock=true|false] [-lock-timeout=DURATION] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] [-var=NAME=VALUE] [-var-file=FILENAME] FROM_PROVIDER_FQN TO_PROVIDER_FQN`."
  @spec state_replace_provider_command(build_options()) :: [String.t()]
  def state_replace_provider_command(opts \\ []),
    do: build(["state", "replace-provider"], opts)

  # ---------------------------------------------------------------------------
  # Workspaces (`terraform workspace ...`)
  # ---------------------------------------------------------------------------

  @doc "Build `terraform workspace list`. No flags."
  @spec workspace_list_command(build_options()) :: [String.t()]
  def workspace_list_command(opts \\ []), do: build(["workspace", "list"], opts)

  @doc "Build `terraform workspace new`. Signature: `[-lock=true|false] [-lock-timeout=DURATION] [-state=PATH] NAME`."
  @spec workspace_new_command(build_options()) :: [String.t()]
  def workspace_new_command(opts \\ []), do: build(["workspace", "new"], opts)

  @doc "Build `terraform workspace select`. Signature: `[-or-create] NAME`."
  @spec workspace_select_command(build_options()) :: [String.t()]
  def workspace_select_command(opts \\ []),
    do: build(["workspace", "select"], opts)

  @doc "Build `terraform workspace show`. No flags."
  @spec workspace_show_command(build_options()) :: [String.t()]
  def workspace_show_command(opts \\ []), do: build(["workspace", "show"], opts)

  @doc "Build `terraform workspace delete`. Signature: `[-force] [-lock=true|false] [-lock-timeout=DURATION] NAME`."
  @spec workspace_delete_command(build_options()) :: [String.t()]
  def workspace_delete_command(opts \\ []),
    do: build(["workspace", "delete"], opts)

  # ---------------------------------------------------------------------------
  # Providers (`terraform providers ...`)
  # ---------------------------------------------------------------------------

  @doc "Build `terraform providers`. Signature: `[-var=NAME=VALUE] [-var-file=FILENAME]`."
  @spec providers_command(build_options()) :: [String.t()]
  def providers_command(opts \\ []), do: build(["providers"], opts)

  @doc "Build `terraform providers lock`. Signature: `[-fs-mirror=PATH] [-net-mirror=URL] [-platform=OS_ARCH] [-enable-plugin-cache] [-var=NAME=VALUE] [-var-file=FILENAME] [PROVIDERS...]`."
  @spec providers_lock_command(build_options()) :: [String.t()]
  def providers_lock_command(opts \\ []),
    do: build(["providers", "lock"], opts)

  @doc "Build `terraform providers mirror`. Signature: `[-platform=OS_ARCH] [-lock-file=true|false] [-var=NAME=VALUE] [-var-file=FILENAME] TARGET-DIR`."
  @spec providers_mirror_command(build_options()) :: [String.t()]
  def providers_mirror_command(opts \\ []),
    do: build(["providers", "mirror"], opts)

  @doc "Build `terraform providers schema`. Signature: `-json [-var=NAME=VALUE] [-var-file=FILENAME]` (`-json` is required)."
  @spec providers_schema_command(build_options()) :: [String.t()]
  def providers_schema_command(opts \\ []),
    do: build(["providers", "schema"], opts)

  # ---------------------------------------------------------------------------
  # Resource lifecycle
  # ---------------------------------------------------------------------------

  @doc "Build `terraform taint`. Signature: `[-allow-missing] [-lock=true|false] [-lock-timeout=DURATION] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] [-var=NAME=VALUE] [-var-file=FILENAME] ADDRESS`."
  @spec taint_command(build_options()) :: [String.t()]
  def taint_command(opts \\ []), do: build(["taint"], opts)

  @doc "Build `terraform untaint`. Signature: `[-allow-missing] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] ADDRESS`."
  @spec untaint_command(build_options()) :: [String.t()]
  def untaint_command(opts \\ []), do: build(["untaint"], opts)

  @doc "Build `terraform import`. Signature: `[-config=PATH] [-input=true|false] [-lock=true|false] [-lock-timeout=DURATION] [-no-color] [-parallelism=N] [-var=NAME=VALUE] [-var-file=FILENAME] [-ignore-remote-version] [-state=PATH] [-state-out=PATH] [-backup=PATH] ADDRESS ID`."
  @spec import_command(build_options()) :: [String.t()]
  def import_command(opts \\ []), do: build(["import"], opts)

  @doc "Build `terraform force-unlock`. Signature: `[-force] LOCK_ID`."
  @spec force_unlock_command(build_options()) :: [String.t()]
  def force_unlock_command(opts \\ []), do: build(["force-unlock"], opts)

  # ---------------------------------------------------------------------------
  # Authentication
  # ---------------------------------------------------------------------------

  @doc "Build `terraform login`. Signature: `[HOSTNAME]` (defaults to app.terraform.io)."
  @spec login_command(build_options()) :: [String.t()]
  def login_command(opts \\ []), do: build(["login"], opts)

  @doc "Build `terraform logout`. Signature: `[HOSTNAME]`."
  @spec logout_command(build_options()) :: [String.t()]
  def logout_command(opts \\ []), do: build(["logout"], opts)

  # ---------------------------------------------------------------------------
  # Metadata (`terraform metadata ...`)
  # ---------------------------------------------------------------------------

  @doc "Build `terraform metadata functions`. Signature: `-json` (required)."
  @spec metadata_functions_command(build_options()) :: [String.t()]
  def metadata_functions_command(opts \\ []),
    do: build(["metadata", "functions"], opts)

  # ---------------------------------------------------------------------------
  # Internals
  # ---------------------------------------------------------------------------

  @spec build([String.t()], build_options()) :: [String.t()]
  defp build(tail, opts) do
    chdir = Keyword.get(opts, :chdir)
    flags = Keyword.get(opts, :flags, [])
    options = Keyword.get(opts, :options, [])
    args = Keyword.get(opts, :args, [])

    prefix =
      if chdir, do: [@executable, "-chdir=" <> to_string(chdir)], else: [@executable]

    prefix
    |> Kernel.++(tail)
    |> Kernel.++(Enum.map(flags, &flag_to_string/1))
    |> Kernel.++(Enum.map(options, &option_to_string/1))
    |> Kernel.++(Enum.map(args, &to_string/1))
  end

  defp flag_to_string(flag) when is_atom(flag), do: "-" <> Atom.to_string(flag)

  defp flag_to_string("-" <> _ = flag), do: flag

  defp flag_to_string(flag) when is_binary(flag), do: "-" <> flag

  defp option_to_string({key, value}),
    do: option_key_to_string(key) <> "=" <> to_string(value)

  defp option_key_to_string(key) when is_atom(key), do: "-" <> Atom.to_string(key)

  defp option_key_to_string("-" <> _ = key), do: key

  defp option_key_to_string(key) when is_binary(key), do: "-" <> key
end
