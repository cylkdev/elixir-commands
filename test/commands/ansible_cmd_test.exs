defmodule Commands.AnsibleCmdTest do
  use ExUnit.Case, async: true

  alias Commands.AnsibleCmd

  describe "ad_hoc_command/1" do
    test "mixed short flag, short options, and pattern arg" do
      assert AnsibleCmd.ad_hoc_command(
               flags: [:C],
               options: [{:i, "hosts"}, {:m, "ping"}],
               args: ["webservers"]
             ) ==
               ["ansible", "-C", "-i", "hosts", "-m", "ping", "webservers"]
    end

    test "empty opts returns just the executable" do
      assert AnsibleCmd.ad_hoc_command() == ["ansible"]
    end
  end

  describe "playbook_command/1" do
    test "stacked verbosity, repeated -e, and playbook arg" do
      assert AnsibleCmd.playbook_command(
               flags: [:v, :v, :v],
               options: [
                 {:i, "hosts.ini"},
                 {:e, "@vars.yml"},
                 {:e, "env=prod"}
               ],
               args: ["site.yml"]
             ) ==
               [
                 "ansible-playbook",
                 "-v",
                 "-v",
                 "-v",
                 "-i",
                 "hosts.ini",
                 "-e",
                 "@vars.yml",
                 "-e",
                 "env=prod",
                 "site.yml"
               ]
    end

    test "long-name atom translates to --kebab-case" do
      assert AnsibleCmd.playbook_command(
               flags: [:list_tasks, :syntax_check],
               args: ["site.yml"]
             ) ==
               ["ansible-playbook", "--list-tasks", "--syntax-check", "site.yml"]
    end
  end

  describe "vault subcommands" do
    test "encrypt_string preserves the underscore subcommand name" do
      assert AnsibleCmd.vault_encrypt_string_command(
               flags: [:p],
               options: [{:n, "db_password"}],
               args: ["s3cr3t"]
             ) ==
               [
                 "ansible-vault",
                 "encrypt_string",
                 "-p",
                 "-n",
                 "db_password",
                 "s3cr3t"
               ]
    end

    test "rekey emits the rekey subcommand" do
      assert AnsibleCmd.vault_rekey_command(
               options: [{"new-vault-password-file", "new.txt"}],
               args: ["secrets.yml"]
             ) ==
               [
                 "ansible-vault",
                 "rekey",
                 "--new-vault-password-file",
                 "new.txt",
                 "secrets.yml"
               ]
    end
  end

  describe "galaxy nested subcommands" do
    test "collection install emits a 3-segment head" do
      assert AnsibleCmd.galaxy_collection_install_command(
               options: [{:r, "requirements.yml"}, {:p, "./collections"}]
             ) ==
               [
                 "ansible-galaxy",
                 "collection",
                 "install",
                 "-r",
                 "requirements.yml",
                 "-p",
                 "./collections"
               ]
    end

    test "role list with empty opts" do
      assert AnsibleCmd.galaxy_role_list_command() ==
               ["ansible-galaxy", "role", "list"]
    end
  end

  describe "config subcommands" do
    test "dump with long flag and short option" do
      assert AnsibleCmd.config_dump_command(
               flags: [:only_changed],
               options: [{:t, "all"}]
             ) ==
               ["ansible-config", "dump", "--only-changed", "-t", "all"]
    end
  end

  describe "atom & string handling in build/2" do
    test "1-char atom produces a short flag" do
      assert AnsibleCmd.ad_hoc_command(flags: [:v]) == ["ansible", "-v"]
    end

    test "multi-char atom produces a long flag with underscores converted" do
      assert AnsibleCmd.inventory_command(flags: [:list_hosts]) ==
               ["ansible-inventory", "--list-hosts"]
    end

    test "string flag with explicit single dash is kept as-is" do
      assert AnsibleCmd.ad_hoc_command(flags: ["-i"]) == ["ansible", "-i"]
    end

    test "string flag with explicit double dash is kept as-is" do
      assert AnsibleCmd.playbook_command(flags: ["--check"]) ==
               ["ansible-playbook", "--check"]
    end

    test "bare 1-char string becomes a short flag" do
      assert AnsibleCmd.ad_hoc_command(flags: ["v"]) == ["ansible", "-v"]
    end

    test "bare multi-char string becomes a long flag" do
      assert AnsibleCmd.ad_hoc_command(flags: ["list-hosts"]) ==
               ["ansible", "--list-hosts"]
    end

    test "option string key with dashes round-trips intact" do
      assert AnsibleCmd.playbook_command(options: [{"--vault-id", "dev@~/.vault"}]) ==
               ["ansible-playbook", "--vault-id", "dev@~/.vault"]
    end
  end

  describe "every binary builder returns just the head with empty opts" do
    test "all binary heads" do
      assert AnsibleCmd.ad_hoc_command() == ["ansible"]
      assert AnsibleCmd.playbook_command() == ["ansible-playbook"]
      assert AnsibleCmd.pull_command() == ["ansible-pull"]
      assert AnsibleCmd.console_command() == ["ansible-console"]
      assert AnsibleCmd.doc_command() == ["ansible-doc"]
      assert AnsibleCmd.inventory_command() == ["ansible-inventory"]

      assert AnsibleCmd.vault_create_command() == ["ansible-vault", "create"]
      assert AnsibleCmd.vault_decrypt_command() == ["ansible-vault", "decrypt"]
      assert AnsibleCmd.vault_edit_command() == ["ansible-vault", "edit"]
      assert AnsibleCmd.vault_view_command() == ["ansible-vault", "view"]
      assert AnsibleCmd.vault_encrypt_command() == ["ansible-vault", "encrypt"]

      assert AnsibleCmd.vault_encrypt_string_command() ==
               ["ansible-vault", "encrypt_string"]

      assert AnsibleCmd.vault_rekey_command() == ["ansible-vault", "rekey"]

      assert AnsibleCmd.config_list_command() == ["ansible-config", "list"]
      assert AnsibleCmd.config_dump_command() == ["ansible-config", "dump"]
      assert AnsibleCmd.config_view_command() == ["ansible-config", "view"]
      assert AnsibleCmd.config_init_command() == ["ansible-config", "init"]

      assert AnsibleCmd.config_validate_command() ==
               ["ansible-config", "validate"]

      assert AnsibleCmd.galaxy_collection_download_command() ==
               ["ansible-galaxy", "collection", "download"]

      assert AnsibleCmd.galaxy_collection_init_command() ==
               ["ansible-galaxy", "collection", "init"]

      assert AnsibleCmd.galaxy_collection_build_command() ==
               ["ansible-galaxy", "collection", "build"]

      assert AnsibleCmd.galaxy_collection_publish_command() ==
               ["ansible-galaxy", "collection", "publish"]

      assert AnsibleCmd.galaxy_collection_install_command() ==
               ["ansible-galaxy", "collection", "install"]

      assert AnsibleCmd.galaxy_collection_list_command() ==
               ["ansible-galaxy", "collection", "list"]

      assert AnsibleCmd.galaxy_collection_verify_command() ==
               ["ansible-galaxy", "collection", "verify"]

      assert AnsibleCmd.galaxy_role_init_command() ==
               ["ansible-galaxy", "role", "init"]

      assert AnsibleCmd.galaxy_role_remove_command() ==
               ["ansible-galaxy", "role", "remove"]

      assert AnsibleCmd.galaxy_role_delete_command() ==
               ["ansible-galaxy", "role", "delete"]

      assert AnsibleCmd.galaxy_role_list_command() ==
               ["ansible-galaxy", "role", "list"]

      assert AnsibleCmd.galaxy_role_search_command() ==
               ["ansible-galaxy", "role", "search"]

      assert AnsibleCmd.galaxy_role_import_command() ==
               ["ansible-galaxy", "role", "import"]

      assert AnsibleCmd.galaxy_role_setup_command() ==
               ["ansible-galaxy", "role", "setup"]

      assert AnsibleCmd.galaxy_role_info_command() ==
               ["ansible-galaxy", "role", "info"]

      assert AnsibleCmd.galaxy_role_install_command() ==
               ["ansible-galaxy", "role", "install"]
    end
  end
end
