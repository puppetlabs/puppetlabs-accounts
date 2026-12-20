# frozen_string_literal: true

require 'spec_helper_acceptance'

test_key = 'AAAAB3NzaC1yc2EAAAABIwAAAQEA6NF8iallvQVp22WDkTkyrtvp9eWW6A8YVr+kz4TjGYe7gHzIw+niNltGEFHzD8+v1I2YJ6oXevct1YeS0o9HZyN1Q9qgCgzUFtdOKLv6IedplqoPkcmF0aYet2PkEDo3MlTBckFXPITAMzF8dJSIFo9D8Hfd' \
           'OV0IAdx4O7PtixWKn5y2hMNG0zQPyUecp4pzC6kivAIhyfHilFR61RGL+GPXQ2MWZWFYbAGjyiYJnAmCP3NOTd0jMZEnDkbUvxhMmBYSdETk1rRgm+R4LOzFUGaHqHDLKLX+FIPKcF96hrucXzcWyLbIbEgE98OHlnVYCzRdK8jlqm8tehUc9c9W' \
           'hQ=='
ecdsa_test_key = 'AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBNlpEm6+RwCiQXgQAb0P1asEAxCJDVtm/YYyUbdSifCbri98fjs1C/03pm9yLRQ0W/S70S8AhDCMjVFA07WzjOQ='
ecdsa_sk_test_key = 'AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBAjkGvdKC05udQc82xGWWSKHbmJyBoa/oCq+2FiU6udqQyx0uOEC3YZAjvygBSdIo5vCpDELqJxaNQGQEkeUyYYAAAAEc3NoOg=='

pp_accounts_define = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['hunner'],
  }

  $key_test = [#{'      '}
    'ssh-rsa #{test_key} vagrant',
    'command="/bin/echo Hello",from="myhost.example.com,192.168.1.1" ssh-rsa #{test_key} vagrant2',
    'ecdsa-sha2-nistp256 #{ecdsa_test_key} vagrant3',
    'sk-ecdsa-sha2-nistp256@openssh.com #{ecdsa_sk_test_key} vagrant4'
  ]

  accounts::user { 'hunner':
    groups               => ['root'],
    password             => 'hi',
    shell                => '/bin/true',
    home                 => '/test/hunner',
    home_mode            => '0700',
    managevim            => false,
    bashrc_content       => file('accounts/shell/bashrc'),
    bash_profile_content => file('accounts/shell/bash_profile'),
    sshkeys              => $key_test,
  }
PUPPETCODE

pp_without_managehome = <<-PUPPETCODE
  accounts::user { 'hunner':
    managehome => false,
    sshkeys    => [
      'ssh-rsa #{test_key} vagrant',
    ],
  }
PUPPETCODE

pp_with_managevim = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['hunner'],
  }

  $key_test = [#{'      '}
    'ssh-rsa #{test_key} vagrant',
    'command="/bin/echo Hello",from="myhost.example.com,192.168.1.1" ssh-rsa #{test_key} vagrant2',
    'ecdsa-sha2-nistp256 #{ecdsa_test_key} vagrant3',
    'sk-ecdsa-sha2-nistp256@openssh.com #{ecdsa_sk_test_key} vagrant4'
  ]

  accounts::user { 'hunner':
    groups               => ['root'],
    password             => 'hi',
    shell                => '/bin/true',
    home                 => '/test/hunner',
    home_mode            => '0700',
    managevim            => true,
    bashrc_content       => file('accounts/shell/bashrc'),
    bash_profile_content => file('accounts/shell/bash_profile'),
    sshkeys              => $key_test,
  }
PUPPETCODE

pp_locked_user = <<-PUPPETCODE
  accounts::user { 'hunner':
    locked => true,
  }
PUPPETCODE

pp_custom_group_name = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['first.last'],
  }
  accounts::user { 'first.last':
    group                => 'staff',
    password             => '!!',
    home                 => '/test/first.last',
    home_mode            => '0700',
  }
PUPPETCODE

pp_create_group_false = <<-PUPPETCODE
  accounts::user { 'grp_flse':
    group                => 'newgrp_1',
    create_group         => false,
    home                 => '/test/grp_flse',
  }
PUPPETCODE

pp_create_group_true = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['grp_true'],
  }
  accounts::user { 'grp_true':
    group                => 'newgrp_2',
    create_group         => true,
    home                 => '/test/grp_true',
  }
PUPPETCODE

pp_ignore_user_first_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['ignore_user'],
  }
  accounts::user { 'ignore_user':
    group                    => 'staff',
    password                 => 'foo',
  }
PUPPETCODE

pp_ignore_user_second_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['ignore_user'],
  }
  accounts::user { 'ignore_user':
    group                    => 'staff',
    password                 => '',
    ignore_password_if_empty => true,
  }
PUPPETCODE

pp_no_ignore_user_first_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['no_ignore_user'],
  }
  accounts::user { 'no_ignore_user':
    group                    => 'staff',
    password                 => 'foo',
  }
PUPPETCODE

pp_no_ignore_user_second_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['no_ignore_user'],
  }
  accounts::user { 'no_ignore_user':
    group                    => 'staff',
    password                 => '',
    ignore_password_if_empty => false,
  }
PUPPETCODE

pp_specd_user_first_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['specd_user'],
  }
  accounts::user { 'specd_user':
    group                    => 'staff',
    password                 => 'foo',
  }
PUPPETCODE

pp_specd_user_second_run = <<-PUPPETCODE
  file { '/test':
    ensure => directory,
    before => Accounts::User['specd_user'],
  }
  accounts::user { 'specd_user':
    group                    => 'staff',
    password                 => 'bar',
    ignore_password_if_empty => true,
  }
PUPPETCODE

pp_archive_homedir_before_user_deletion = <<-PUPPETCODE
  file { '/test/archives':
    ensure => 'directory',
    group  => 'archiver',
    mode   => '0700',
    owner  => 'archiver',
  }
  exec { 'backup homedir of specd_user':
    command => 'tar -czf /test/archives/specd_user.tar.gz specd_user',
    creates => '/test/specd_user.tar.gz',
    cwd     => '/home',
    path    => '/bin',
    require => File['/test/archives'],
  }
  accounts::user { 'specd_user':
    ensure          => 'absent',
    purge_user_home => true,
    require         => Exec['backup homedir of specd_user'],
  }
  accounts::user { 'archiver':
    ensure => 'present',
  }
PUPPETCODE

pp_user_with_duplicate_uid = <<-PUPPETCODE
  accounts::user { 'duplicate_user1':
    allowdupe    => true,
    uid          => '1234',
    sshkey_owner => 'duplicate_user1',
  }
  accounts::user { 'duplicate_user2':
    allowdupe    => true,
    uid          => '1234',
    sshkey_owner => 'duplicate_user1',
  }
PUPPETCODE

pp_user_with_sensitive_password = <<-PUPPETCODE
  accounts::user { 'sensitive_user':
    password => Sensitive('bar'),
  }
PUPPETCODE

pp_cleanup = <<-PUPPETCODE
  file { '/test':
    ensure  => 'absent',
    force   => true,
  }
PUPPETCODE

def lifecycle_pp(extra = '')
  <<~PUPPETCODE
    file { '/acctest':
      ensure => directory,
      before => Accounts::User['lifecycle'],
    }
    accounts::user { 'lifecycle':
      uid              => 4321,
      gid              => 4321,
      comment          => 'Lifecycle User',
      groups           => ['users'],
      home             => '/acctest/lifecycle',
      home_mode        => '0750',
      shell            => '/bin/sh',
      password_max_age => 90,
      forward_content  => "lifecycle@example.com\\n",
      #{extra}
    }
  PUPPETCODE
end

describe 'accounts::user define', unless: UNSUPPORTED_PLATFORMS.include?(os[:family]) do
  after(:all) do
    # Cleanup any files created to ensure tests can be ran multiple times
    apply_manifest(pp_cleanup, catch_failures: true)
  end

  describe 'main tests' do
    it 'creates groups of matching names, assigns non-matching group, manages homedir, manages other properties, gives key, makes dotfiles, managevim false' do
      apply_manifest(pp_accounts_define, catch_failures: true)

      expect(user('hunner')).to exist
      expect(user('hunner')).to belong_to_group 'hunner'
      expect(user('hunner')).to belong_to_group 'root'
      expect(user('hunner')).to have_login_shell '/bin/true'
      expect(user('hunner')).to have_home_directory '/test/hunner'
      expect(user('hunner')).to contain_password 'hi' unless os[:family] == 'solaris'

      expect(file('/test/hunner')).to be_directory
      expect(file('/test/hunner')).to be_mode 700
      expect(file('/test/hunner')).to be_owned_by 'hunner'
      expect(file('/test/hunner')).to be_grouped_into 'hunner'

      expect(file('/test/hunner/.bashrc')).to be_file
      expect(file('/test/hunner/.bashrc').content).to match %r{managed by Puppet}

      expect(file('/test/hunner/.bash_profile')).to be_file
      expect(file('/test/hunner/.bash_profile').content).to match %r{Get the aliases and functions}

      expect(file('/test/hunner/.vim')).not_to exist
    end
  end

  describe 'warn for sshkeys without managehome' do
    it 'creates groups of matching names, assigns non-matching group, manages homedir, manages other properties, gives key, makes dotfiles' do
      apply_manifest(pp_without_managehome, catch_failures: true) do |r|
        expect(r.stderr).to match(%r{Warning:.*ssh keys were passed for user hunner})
      end
    end
  end

  describe 'managevim set to true' do
    it '.vim file will be created' do
      apply_manifest(pp_with_managevim, catch_failures: true)
      expect(file('/test/hunner/.vim')).to be_directory
    end
  end

  describe 'locking users' do
    let(:login_shell) do
      case os[:family]
      when %r{debian|ubuntu} # Are there Debian-related distros besides Ubuntu?
        '/usr/sbin/nologin'
      when 'solaris'
        '/usr/bin/false'
      else
        '/sbin/nologin'
      end
    end

    it 'locks a user' do
      apply_manifest(pp_locked_user, catch_failures: true)
      expect(user('hunner')).to have_login_shell login_shell
    end
  end

  describe 'create user with custom group name' do
    it 'creates group of matching names, assigns non-matching group, manages homedir' do
      apply_manifest(pp_custom_group_name, catch_failures: true)

      expect(user('first.last')).to exist
      expect(user('first.last')).to belong_to_group 'staff'
      expect(user('first.last')).to have_home_directory '/test/first.last'

      expect(file('/test/first.last')).to be_directory
      expect(file('/test/first.last')).to be_mode 700
      expect(file('/test/first.last')).to be_owned_by 'first.last'
      expect(file('/test/first.last')).to be_grouped_into 'staff'
    end
  end

  describe 'group set to false does not create group' do
    it 'does not create group' do
      apply_manifest(pp_create_group_false, expect_failures: true) do |r|
        expect(r.stderr).to match(%r{(.*group '?newgrp_1'? does not exist.*|.*Unknown group `?newgrp_1'?.*)})
      end

      expect(user('grp_flse')).not_to exist
      expect(user('grp_flse')).not_to belong_to_group 'new_group_1'
    end
  end

  describe 'group set to true creates group' do
    it 'creates group' do
      apply_manifest(pp_create_group_true, catch_failures: true)

      expect(user('grp_true')).to exist
      expect(user('grp_true')).to belong_to_group 'newgrp_2'
    end
  end

  # Solaris does not offer a means of testing the password
  describe 'ignore password if ignore set to true', unless: os[:family] == 'solaris' do
    it 'creates group of matching names, assigns non-matching group, empty password, ignore true, ignores password' do
      apply_manifest(pp_ignore_user_first_run, catch_failures: true)
      apply_manifest(pp_ignore_user_second_run, catch_failures: true)

      expect(user('ignore_user')).to exist
      expect(user('ignore_user')).to contain_password 'foo'
    end
  end

  # Solaris does not offer a means of testing the password
  describe 'do not ignore password if ignore set to false', unless: os[:family] == 'solaris' do
    it 'creates group of matching names, assigns non-matching group, empty password, ignore false, should not ignore password' do
      apply_manifest(pp_no_ignore_user_first_run, catch_failures: true)
      apply_manifest(pp_no_ignore_user_second_run, catch_failures: true)

      expect(user('no_ignore_user')).to exist
      expect(user('no_ignore_user')).to contain_password ''
    end
  end

  describe 'do not ignore password if set and ignore set to true', unless: os[:family] == 'solaris' do
    it 'creates group of matching names, assigns non-matching group, specify password, ignore, should not ignore password' do
      apply_manifest(pp_specd_user_first_run, catch_failures: true)
      apply_manifest(pp_specd_user_second_run, catch_failures: true)

      expect(user('specd_user')).to exist
      expect(user('specd_user')).to contain_password 'bar'
    end
  end

  describe 'allow homedir archival before user deletion' do
    it 'allows creating one user before deleting another' do
      apply_manifest(pp_archive_homedir_before_user_deletion, catch_failures: true)

      expect(user('archiver')).to exist
      expect(user('specd_user')).not_to exist
      expect(file('/home/specd_user')).not_to exist
    end
  end

  describe 'create duplicate users with same uid' do
    it 'runs with no errors' do
      apply_manifest(pp_user_with_duplicate_uid, catch_failures: true)

      expect(user('duplicate_user1')).to exist
      expect(user('duplicate_user1')).to have_uid 1234

      expect(user('duplicate_user2')).to exist
      expect(user('duplicate_user2')).to have_uid 1234
    end
  end

  describe 'allow password to be a Sentitive type' do
    it 'runs with no errors' do
      apply_manifest(pp_user_with_sensitive_password, catch_failures: true)

      expect(user('sensitive_user')).to exist
      expect(user('sensitive_user')).to contain_password 'bar'
    end
  end

  describe 'lifecycle' do
    key_one = "'ssh-rsa #{test_key} lifecycle@one'"
    key_two = %('from="192.0.2.1",no-pty ecdsa-sha2-nistp256 #{ecdsa_test_key} lifecycle@two')

    after(:all) do
      apply_manifest(<<~PUPPETCODE, catch_failures: true)
        accounts::user { ['lifecycle', 'keypath']: ensure => absent }
        file { '/acctest':
          ensure => absent,
          force  => true,
        }
      PUPPETCODE
    end

    describe 'creating a user' do
      it 'manages the user and its primary group idempotently' do
        pp = lifecycle_pp("sshkeys => [#{key_one}, #{key_two}],")
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        expect(user('lifecycle')).to exist
        expect(user('lifecycle')).to have_uid 4321
        expect(user('lifecycle')).to belong_to_primary_group 'lifecycle'
        expect(user('lifecycle')).to belong_to_group 'users'
        expect(user('lifecycle')).to have_home_directory '/acctest/lifecycle'
        expect(user('lifecycle')).to have_login_shell '/bin/sh'
        expect(user('lifecycle').maximum_days_between_password_change).to eq 90
        expect(run_shell('getent passwd lifecycle').stdout.split(':')[4]).to eq 'Lifecycle User'
        expect(group('lifecycle')).to have_gid 4321
      end

      it 'manages the home directory and dotfiles' do
        expect(file('/acctest/lifecycle')).to be_directory
        expect(file('/acctest/lifecycle')).to be_mode 750
        expect(file('/acctest/lifecycle')).to be_owned_by 'lifecycle'
        expect(file('/acctest/lifecycle')).to be_grouped_into 'lifecycle'
        expect(file('/acctest/lifecycle/.vim')).to be_directory
        expect(file('/acctest/lifecycle/.forward')).to be_mode 644
        expect(file('/acctest/lifecycle/.forward').content).to eq "lifecycle@example.com\n"
      end

      it 'manages the ssh keys' do
        expect(file('/acctest/lifecycle/.ssh')).to be_directory
        expect(file('/acctest/lifecycle/.ssh')).to be_mode 700
        expect(file('/acctest/lifecycle/.ssh')).to be_owned_by 'lifecycle'
        expect(file('/acctest/lifecycle/.ssh/authorized_keys')).to be_mode 600
        expect(file('/acctest/lifecycle/.ssh/authorized_keys')).to be_owned_by 'lifecycle'
        content = file('/acctest/lifecycle/.ssh/authorized_keys').content
        expect(content).to match %r{^ssh-rsa #{Regexp.escape(test_key)} lifecycle_ssh-rsa_lifecycle@one_\h{32}$}
        expect(content).to match %r{^from="192\.0\.2\.1",no-pty ecdsa-sha2-nistp256 #{Regexp.escape(ecdsa_test_key)} lifecycle_ecdsa-sha2-nistp256_lifecycle@two_\h{32}$}
      end

      it 'restores the home directory mode' do
        run_shell('chmod 0755 /acctest/lifecycle')
        apply_manifest(lifecycle_pp("sshkeys => [#{key_one}, #{key_two}],"), catch_failures: true)
        expect(file('/acctest/lifecycle')).to be_mode 750
      end
    end

    describe 'updating a user' do
      it 'sets the account expiry date', unless: os[:family] == 'solaris' do
        pp = lifecycle_pp("sshkeys => [#{key_one}, #{key_two}], expiry => '2099-12-31',")
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        days = (Date.new(2099, 12, 31) - Date.new(1970, 1, 1)).to_i
        expect(run_shell('getent shadow lifecycle').stdout.split(':')[7]).to eq days.to_s
      end

      it 'keeps ssh keys removed from sshkeys without purge_sshkeys' do
        apply_manifest(lifecycle_pp("sshkeys => [#{key_one}],"), catch_failures: true)
        expect(file('/acctest/lifecycle/.ssh/authorized_keys').content).to match %r{lifecycle@two}
      end

      it 'purges ssh keys removed from sshkeys with purge_sshkeys' do
        pp = lifecycle_pp("sshkeys => [#{key_one}], purge_sshkeys => true,")
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        content = file('/acctest/lifecycle/.ssh/authorized_keys').content
        expect(content).to match %r{lifecycle@one}
        expect(content).not_to match %r{lifecycle@two}
      end

      it 'removes unlisted groups with membership inclusive' do
        run_shell('usermod -a -G adm lifecycle')
        pp = lifecycle_pp("sshkeys => [#{key_one}], membership => 'inclusive',")
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        expect(user('lifecycle')).to belong_to_group 'users'
        expect(user('lifecycle')).not_to belong_to_group 'adm'
      end
    end

    describe 'removing a user' do
      it 'removes the user, its group and home directory' do
        pp = "accounts::user { 'lifecycle': ensure => absent, home => '/acctest/lifecycle' }"
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        expect(user('lifecycle')).not_to exist
        expect(group('lifecycle')).not_to exist
        expect(file('/acctest/lifecycle')).not_to exist
      end
    end

    describe 'ssh keys in a custom path' do
      it 'manages the key file with the given owner and group' do
        pp = <<~PUPPETCODE
          file { ['/acctest', '/acctest/keys']:
            ensure => directory,
            before => Accounts::User['keypath'],
          }
          accounts::user { 'keypath':
            home               => '/acctest/keypath',
            sshkey_custom_path => '/acctest/keys/%s',
            sshkey_owner       => 'root',
            sshkey_group       => 'root',
            sshkeys            => ['ssh-rsa #{test_key} keypath@one'],
          }
        PUPPETCODE
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        expect(file('/acctest/keys/keypath')).to be_owned_by 'root'
        expect(file('/acctest/keys/keypath')).to be_grouped_into 'root'
        expect(file('/acctest/keys/keypath')).to be_mode 600
        expect(file('/acctest/keys/keypath').content).to match %r{^ssh-rsa #{Regexp.escape(test_key)} keypath_ssh-rsa_keypath@one_\h{32}$}
        expect(file('/acctest/keypath/.ssh/authorized_keys')).not_to exist
      end

      it 'removes the key file with the user' do
        pp = "accounts::user { 'keypath': ensure => absent, home => '/acctest/keypath', sshkey_custom_path => '/acctest/keys/%s' }"
        apply_manifest(pp, catch_failures: true)
        apply_manifest(pp, catch_changes: true)

        expect(user('keypath')).not_to exist
        expect(file('/acctest/keys/keypath')).not_to exist
      end
    end
  end
end
