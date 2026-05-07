defmodule Commands.AnsibleCmd do
  @moduledoc """
  Build Ansible CLI invocations.

  Wraps the operational `ansible*` family: `ansible`, `ansible-playbook`,
  `ansible-pull`, `ansible-console`, `ansible-doc`, `ansible-inventory`,
  `ansible-vault`, `ansible-config`, and `ansible-galaxy`.

  Each public function returns the command as `[exe | args]`.

  Builders accept a uniform option shape:

    * `:flags`   - bare flags. 1-char atoms emit `-x`; multi-char atoms
      emit `--x-y` (underscores → dashes); strings starting with `-` or
      `--` are kept as-is; bare 1-char strings → `-x`, longer strings
      → `--xxx`.
    * `:options` - `[{key, value}]` pairs emitted as space-separated
      `--key value` (or `-k value` for 1-char keys). Repeat the same
      key to repeat the option.
    * `:args`    - trailing positional arguments (host pattern,
      playbook paths, vault file paths, etc.).

  Example:

      iex> Commands.AnsibleCmd.playbook_command(
      ...>   options: [{:i, "hosts.ini"}, {:e, "env=prod"}],
      ...>   flags: [:C, :D],
      ...>   args: ["site.yml"]
      ...> )
      ["ansible-playbook", "-C", "-D", "-i", "hosts.ini",
       "-e", "env=prod", "site.yml"]

  Flag/option signatures on each builder mirror the live documentation
  at https://docs.ansible.com/ansible/latest/cli/.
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

  # ---------------------------------------------------------------------------
  # ansible (ad-hoc)
  # ---------------------------------------------------------------------------

  @doc "Build `ansible`. Signature: `[-h] [--version] [-v] [-b] [--become-method BECOME_METHOD] [--become-user BECOME_USER] [-K | --become-password-file BECOME_PASSWORD_FILE] [-i INVENTORY] [--list-hosts] [-l SUBSET] [--flush-cache] [-P POLL_INTERVAL] [-B SECONDS] [-o] [-t TREE] [--private-key PRIVATE_KEY_FILE] [-u REMOTE_USER] [-c CONNECTION] [-T TIMEOUT] [--ssh-common-args SSH_COMMON_ARGS] [--sftp-extra-args SFTP_EXTRA_ARGS] [--scp-extra-args SCP_EXTRA_ARGS] [--ssh-extra-args SSH_EXTRA_ARGS] [-k | --connection-password-file CONNECTION_PASSWORD_FILE] [-C] [-D] [-e EXTRA_VARS] [--vault-id VAULT_IDS] [-J | --vault-password-file VAULT_PASSWORD_FILES] [-f FORKS] [-M MODULE_PATH] [--playbook-dir BASEDIR] [--task-timeout TASK_TIMEOUT] [-a MODULE_ARGS] [-m MODULE_NAME] pattern`."
  @spec ad_hoc_command(build_options()) :: [String.t()]
  def ad_hoc_command(opts \\ []), do: build(["ansible"], opts)

  # ---------------------------------------------------------------------------
  # ansible-playbook
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-playbook`. Signature: `[-h] [--version] [-v] [--private-key PRIVATE_KEY_FILE] [-u REMOTE_USER] [-c CONNECTION] [-T TIMEOUT] [--ssh-common-args SSH_COMMON_ARGS] [--sftp-extra-args SFTP_EXTRA_ARGS] [--scp-extra-args SCP_EXTRA_ARGS] [--ssh-extra-args SSH_EXTRA_ARGS] [-k | --connection-password-file CONNECTION_PASSWORD_FILE] [--force-handlers] [-b] [--become-method BECOME_METHOD] [--become-user BECOME_USER] [-K | --become-password-file BECOME_PASSWORD_FILE] [-t TAGS] [--skip-tags SKIP_TAGS] [-C] [-D] [-i INVENTORY] [--list-hosts] [-l SUBSET] [--flush-cache] [-e EXTRA_VARS] [--vault-id VAULT_IDS] [-J | --vault-password-file VAULT_PASSWORD_FILES] [-f FORKS] [-M MODULE_PATH] [--syntax-check] [--list-tasks] [--list-tags] [--step] [--start-at-task START_AT_TASK] playbook [playbook ...]`."
  @spec playbook_command(build_options()) :: [String.t()]
  def playbook_command(opts \\ []), do: build(["ansible-playbook"], opts)

  # ---------------------------------------------------------------------------
  # ansible-pull
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-pull`. Signature: `[-h] [--version] [-v] [--private-key PRIVATE_KEY_FILE] [-u REMOTE_USER] [-c CONNECTION] [-T TIMEOUT] [--ssh-common-args SSH_COMMON_ARGS] [--sftp-extra-args SFTP_EXTRA_ARGS] [--scp-extra-args SCP_EXTRA_ARGS] [--ssh-extra-args SSH_EXTRA_ARGS] [-k | --connection-password-file CONNECTION_PASSWORD_FILE] [--vault-id VAULT_IDS] [-J | --vault-password-file VAULT_PASSWORD_FILES] [-e EXTRA_VARS] [-t TAGS] [--skip-tags SKIP_TAGS] [-i INVENTORY] [--list-hosts] [-l SUBSET] [--flush-cache] [-M MODULE_PATH] [-K | --become-password-file BECOME_PASSWORD_FILE] [--purge] [-o] [-s SLEEP] [-f] [-d DEST] [-U URL] [--full] [-C CHECKOUT] [--accept-host-key] [-m MODULE_NAME] [--verify-commit] [--clean] [--track-subs] [--check] [--diff] [playbook.yml ...]`."
  @spec pull_command(build_options()) :: [String.t()]
  def pull_command(opts \\ []), do: build(["ansible-pull"], opts)

  # ---------------------------------------------------------------------------
  # ansible-console
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-console`. Signature: `[-h] [--version] [-v] [-b] [--become-method BECOME_METHOD] [--become-user BECOME_USER] [-K | --become-password-file BECOME_PASSWORD_FILE] [-i INVENTORY] [--list-hosts] [-l SUBSET] [--flush-cache] [--private-key PRIVATE_KEY_FILE] [-u REMOTE_USER] [-c CONNECTION] [-T TIMEOUT] [--ssh-common-args SSH_COMMON_ARGS] [--sftp-extra-args SFTP_EXTRA_ARGS] [--scp-extra-args SCP_EXTRA_ARGS] [--ssh-extra-args SSH_EXTRA_ARGS] [-k | --connection-password-file CONNECTION_PASSWORD_FILE] [-C] [-D] [--vault-id VAULT_IDS] [-J | --vault-password-file VAULT_PASSWORD_FILES] [-f FORKS] [-M MODULE_PATH] [--playbook-dir BASEDIR] [-e EXTRA_VARS] [--task-timeout TASK_TIMEOUT] [--step] [pattern]`."
  @spec console_command(build_options()) :: [String.t()]
  def console_command(opts \\ []), do: build(["ansible-console"], opts)

  # ---------------------------------------------------------------------------
  # ansible-doc
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-doc`. Signature: `[-h] [--version] [-v] [-M MODULE_PATH] [--playbook-dir BASEDIR] [-t {become,cache,callback,cliconf,connection,httpapi,inventory,lookup,netconf,shell,vars,module,strategy,test,filter,role,keyword}] [-j] [-r ROLES_PATH] [-e ENTRY_POINT | -s | -F | -l | --metadata-dump] [--no-fail-on-errors] [plugin ...]`."
  @spec doc_command(build_options()) :: [String.t()]
  def doc_command(opts \\ []), do: build(["ansible-doc"], opts)

  # ---------------------------------------------------------------------------
  # ansible-inventory
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-inventory`. Signature: `[-h] [--version] [-v] [-i INVENTORY] [-l SUBSET] [--flush-cache] [--vault-id VAULT_IDS] [-J | --vault-password-file VAULT_PASSWORD_FILES] [--playbook-dir BASEDIR] [-e EXTRA_VARS] [--list] [--host HOST] [--graph] [-y] [--toml] [--vars] [--export] [--output OUTPUT_FILE] [group]`."
  @spec inventory_command(build_options()) :: [String.t()]
  def inventory_command(opts \\ []), do: build(["ansible-inventory"], opts)

  # ---------------------------------------------------------------------------
  # ansible-vault
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-vault create`. Signature: `[--encrypt-vault-id ID] [--skip-tty-check] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file`."
  @spec vault_create_command(build_options()) :: [String.t()]
  def vault_create_command(opts \\ []), do: build(["ansible-vault", "create"], opts)

  @doc "Build `ansible-vault decrypt`. Signature: `[--output FILE] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file [file ...]`."
  @spec vault_decrypt_command(build_options()) :: [String.t()]
  def vault_decrypt_command(opts \\ []), do: build(["ansible-vault", "decrypt"], opts)

  @doc "Build `ansible-vault edit`. Signature: `[--encrypt-vault-id ID] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file`."
  @spec vault_edit_command(build_options()) :: [String.t()]
  def vault_edit_command(opts \\ []), do: build(["ansible-vault", "edit"], opts)

  @doc "Build `ansible-vault view`. Signature: `[--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file [file ...]`."
  @spec vault_view_command(build_options()) :: [String.t()]
  def vault_view_command(opts \\ []), do: build(["ansible-vault", "view"], opts)

  @doc "Build `ansible-vault encrypt`. Signature: `[--encrypt-vault-id ID] [--output FILE] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file [file ...]`."
  @spec vault_encrypt_command(build_options()) :: [String.t()]
  def vault_encrypt_command(opts \\ []), do: build(["ansible-vault", "encrypt"], opts)

  @doc "Build `ansible-vault encrypt_string`. Signature: `[--encrypt-vault-id ID] [--output FILE] [--show-input] [--stdin-name NAME] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] [-n NAME] [-p] [string ...]`."
  @spec vault_encrypt_string_command(build_options()) :: [String.t()]
  def vault_encrypt_string_command(opts \\ []),
    do: build(["ansible-vault", "encrypt_string"], opts)

  @doc "Build `ansible-vault rekey`. Signature: `[--encrypt-vault-id ID] [--new-vault-id NEW_ID] [--new-vault-password-file FILE] [--vault-id VAULT_IDS] [--vault-password-file FILE] [-J] file [file ...]`."
  @spec vault_rekey_command(build_options()) :: [String.t()]
  def vault_rekey_command(opts \\ []), do: build(["ansible-vault", "rekey"], opts)

  # ---------------------------------------------------------------------------
  # ansible-config
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-config list`. Signature: `[-f FORMAT] [-c CONFIG_FILE] [-t TYPE]`."
  @spec config_list_command(build_options()) :: [String.t()]
  def config_list_command(opts \\ []), do: build(["ansible-config", "list"], opts)

  @doc "Build `ansible-config dump`. Signature: `[-f FORMAT] [--only-changed | --changed-only] [-c CONFIG_FILE] [-t TYPE]`."
  @spec config_dump_command(build_options()) :: [String.t()]
  def config_dump_command(opts \\ []), do: build(["ansible-config", "dump"], opts)

  @doc "Build `ansible-config view`. Signature: `[-c CONFIG_FILE] [-t TYPE]`."
  @spec config_view_command(build_options()) :: [String.t()]
  def config_view_command(opts \\ []), do: build(["ansible-config", "view"], opts)

  @doc "Build `ansible-config init`. Signature: `[--disabled] [-f FORMAT] [-c CONFIG_FILE] [-t TYPE]`."
  @spec config_init_command(build_options()) :: [String.t()]
  def config_init_command(opts \\ []), do: build(["ansible-config", "init"], opts)

  @doc "Build `ansible-config validate`. Signature: `[-f FORMAT] [-c CONFIG_FILE] [-t TYPE]`."
  @spec config_validate_command(build_options()) :: [String.t()]
  def config_validate_command(opts \\ []),
    do: build(["ansible-config", "validate"], opts)

  # ---------------------------------------------------------------------------
  # ansible-galaxy collection
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-galaxy collection download`. Signature: `[--clear-response-cache] [--no-cache] [--pre] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-n | --no-deps] [-p DOWNLOAD_PATH] [-r REQUIREMENTS_FILE] [-s SERVER] [collection ...]`."
  @spec galaxy_collection_download_command(build_options()) :: [String.t()]
  def galaxy_collection_download_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "download"], opts)

  @doc "Build `ansible-galaxy collection init`. Signature: `[--collection-skeleton PATH] [--init-path PATH] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-e EXTRA_VARS] [-f | --force] [-s SERVER] collection_name`."
  @spec galaxy_collection_init_command(build_options()) :: [String.t()]
  def galaxy_collection_init_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "init"], opts)

  @doc "Build `ansible-galaxy collection build`. Signature: `[--output-path PATH] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-f | --force] [-s SERVER] [collection ...]`."
  @spec galaxy_collection_build_command(build_options()) :: [String.t()]
  def galaxy_collection_build_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "build"], opts)

  @doc "Build `ansible-galaxy collection publish`. Signature: `[--import-timeout TIMEOUT] [--no-wait] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-s SERVER] collection.tar.gz`."
  @spec galaxy_collection_publish_command(build_options()) :: [String.t()]
  def galaxy_collection_publish_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "publish"], opts)

  @doc "Build `ansible-galaxy collection install`. Signature: `[--clear-response-cache] [--disable-gpg-verify] [--force-with-deps] [--ignore-signature-status-codes] [--keyring KEYRING] [--no-cache] [--offline] [--pre] [--required-valid-signature-count N] [--signature SIG] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-U | --upgrade] [-c | --ignore-certs] [-f | --force] [-i | --ignore-errors] [-n | --no-deps] [-p COLLECTIONS_PATH] [-r REQUIREMENTS_FILE] [-s SERVER] [collection ...]`."
  @spec galaxy_collection_install_command(build_options()) :: [String.t()]
  def galaxy_collection_install_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "install"], opts)

  @doc "Build `ansible-galaxy collection list`. Signature: `[--format FORMAT] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-p COLLECTIONS_PATH] [-s SERVER] [collection]`."
  @spec galaxy_collection_list_command(build_options()) :: [String.t()]
  def galaxy_collection_list_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "list"], opts)

  @doc "Build `ansible-galaxy collection verify`. Signature: `[--ignore-signature-status-codes] [--keyring KEYRING] [--offline] [--required-valid-signature-count N] [--signature SIG] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-i | --ignore-errors] [-p COLLECTIONS_PATH] [-r REQUIREMENTS_FILE] [-s SERVER] [collection ...]`."
  @spec galaxy_collection_verify_command(build_options()) :: [String.t()]
  def galaxy_collection_verify_command(opts \\ []),
    do: build(["ansible-galaxy", "collection", "verify"], opts)

  # ---------------------------------------------------------------------------
  # ansible-galaxy role
  # ---------------------------------------------------------------------------

  @doc "Build `ansible-galaxy role init`. Signature: `[--init-path PATH] [--offline] [--role-skeleton PATH] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [--type TYPE] [-c | --ignore-certs] [-e EXTRA_VARS] [-f | --force] [-s SERVER] role_name`."
  @spec galaxy_role_init_command(build_options()) :: [String.t()]
  def galaxy_role_init_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "init"], opts)

  @doc "Build `ansible-galaxy role remove`. Signature: `[--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-p ROLES_PATH] [-s SERVER] role [role ...]`."
  @spec galaxy_role_remove_command(build_options()) :: [String.t()]
  def galaxy_role_remove_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "remove"], opts)

  @doc "Build `ansible-galaxy role delete`. Signature: `[--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-s SERVER] github_user github_repo`."
  @spec galaxy_role_delete_command(build_options()) :: [String.t()]
  def galaxy_role_delete_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "delete"], opts)

  @doc "Build `ansible-galaxy role list`. Signature: `[--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-p ROLES_PATH] [-s SERVER] [role]`."
  @spec galaxy_role_list_command(build_options()) :: [String.t()]
  def galaxy_role_list_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "list"], opts)

  @doc "Build `ansible-galaxy role search`. Signature: `[--author AUTHOR] [--galaxy-tags TAGS] [--platforms PLATFORMS] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-s SERVER] [search ...]`."
  @spec galaxy_role_search_command(build_options()) :: [String.t()]
  def galaxy_role_search_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "search"], opts)

  @doc "Build `ansible-galaxy role import`. Signature: `[--branch BRANCH] [--no-wait] [--role-name ROLE_NAME] [--status] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-s SERVER] github_user github_repo`."
  @spec galaxy_role_import_command(build_options()) :: [String.t()]
  def galaxy_role_import_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "import"], opts)

  @doc "Build `ansible-galaxy role setup`. Signature: `[--list] [--remove SECRET_ID] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-p ROLES_PATH] [-s SERVER] source github_user github_repo secret`."
  @spec galaxy_role_setup_command(build_options()) :: [String.t()]
  def galaxy_role_setup_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "setup"], opts)

  @doc "Build `ansible-galaxy role info`. Signature: `[--offline] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-p ROLES_PATH] [-s SERVER] role_name [role_name ...]`."
  @spec galaxy_role_info_command(build_options()) :: [String.t()]
  def galaxy_role_info_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "info"], opts)

  @doc "Build `ansible-galaxy role install`. Signature: `[--force-with-deps] [--timeout TIMEOUT] [--token TOKEN | --api-key KEY] [-c | --ignore-certs] [-f | --force] [-g | --keep-scm-meta] [-i | --ignore-errors] [-n | --no-deps] [-p ROLES_PATH] [-r ROLE_FILE] [-s SERVER] [role ...]`."
  @spec galaxy_role_install_command(build_options()) :: [String.t()]
  def galaxy_role_install_command(opts \\ []),
    do: build(["ansible-galaxy", "role", "install"], opts)

  # ---------------------------------------------------------------------------
  # Internals
  # ---------------------------------------------------------------------------

  @spec build([String.t()], build_options()) :: [String.t()]
  defp build(head, opts) do
    flags = Keyword.get(opts, :flags, [])
    options = Keyword.get(opts, :options, [])
    args = Keyword.get(opts, :args, [])

    head
    |> Kernel.++(Enum.map(flags, &flag_to_string/1))
    |> Kernel.++(Enum.flat_map(options, &option_to_strings/1))
    |> Kernel.++(Enum.map(args, &to_string/1))
  end

  defp flag_to_string(flag) when is_atom(flag), do: dash_for(Atom.to_string(flag))

  defp flag_to_string("-" <> _ = flag), do: flag

  defp flag_to_string(flag) when is_binary(flag), do: dash_for(flag)

  defp option_to_strings({key, value}),
    do: [option_key_to_string(key), to_string(value)]

  defp option_key_to_string(key) when is_atom(key),
    do: dash_for(Atom.to_string(key))

  defp option_key_to_string("-" <> _ = key), do: key

  defp option_key_to_string(key) when is_binary(key), do: dash_for(key)

  defp dash_for(name) do
    normalized = String.replace(name, "_", "-")
    if String.length(normalized) == 1, do: "-" <> normalized, else: "--" <> normalized
  end
end
