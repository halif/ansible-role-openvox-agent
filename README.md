# Ansible Role: OpenVox Agent

[![CI](https://github.com/halif/ansible-role-openvox-agent/actions/workflows/ci.yml/badge.svg)](https://github.com/halif/ansible-role-openvox-agent/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/halif/ansible-role-openvox-agent)](LICENSE)
![Ansible](https://img.shields.io/badge/Ansible-%E2%89%A5%202.14-EE0000?logo=ansible&logoColor=white)
![OpenVox](https://img.shields.io/badge/OpenVox-9.x-6A4C93)

An Ansible role for installing and configuring OpenVox Agent 9. The role follows
many of the conventions used by [`halif/ansible-role-openvox`](https://github.com/halif/ansible-role-openvox).

## Requirements and supported platforms

- Ansible Core >= 2.14.
- Root privileges on the managed host (`become: true`).
- Internet access to the official Vox Pupuli APT or YUM repository, unless repository
  management is disabled and the repository is configured separately.
- The OpenVox Server must already be installed and reachable by managed agents.

### Package platforms

OpenVox publishes OpenVox 9 agent packages for the following platform families:

| Distribution | Version | Repository package |
|---|---:|---|
| Ubuntu | 22.04, 24.04, 26.04 | `openvox9-release-ubuntu<VERSION>.deb` |
| Debian | 12, 13 | `openvox9-release-debian<VERSION>.deb` |
| Enterprise Linux (RHEL, Rocky, AlmaLinux) | 9 | `openvox9-release-el-9.noarch.rpm` |

Debian 12 is supported for `openvox-agent`. OpenVox Server 9 packages are not
published for Debian 12, but this role installs the agent only.

### Experimental openSUSE Leap support

The OpenVox 9 upstream package matrix currently lists SLES 15 and SLES 16, but
does not list openSUSE Leap as an officially built/tested platform. This role
therefore treats openSUSE Leap 16.1 as **experimental** and uses the SLES 16
release RPM (`openvox9-release-sles-16.noarch.rpm`) as a compatibility path.
Do not treat this as vendor-supported until the Molecule scenario and a real
host test have passed. Tumbleweed and older Leap releases are not included.

RHEL 9 is handled by the same EL9/DNF tasks as Rocky Linux and AlmaLinux. The
Molecule integration tests use Rocky Linux 9 and AlmaLinux 9; the role does not
attempt to register RHEL hosts with Subscription Manager or configure Red Hat
subscriptions.

## Molecule and CI coverage

| Operating system | Molecule scenario | CI status |
|---|---|---|
| Ubuntu 24.04 | `default` | Passed |
| Debian 12 | `debian12` | Passed |
| Debian 13 | `debian13` | Passed |
| Rocky Linux 9 | `rocky9` | Passed |
| AlmaLinux 9 | `alma9` | Passed |
| openSUSE Leap 16.1 | `opensuse_leap16` | Experimental; pending |

Ubuntu 22.04 and 26.04 are included in the package target matrix but do not yet
have dedicated Molecule scenarios. RHEL 9 uses the shared EL9 implementation
but is not tested directly in CI because it requires an appropriately registered
RHEL environment.

## Role variables

All defaults are defined in `defaults/main.yml`.

### OpenVox version and package

```yaml
openvox_agent_version: "9"
openvox_agent_package_name: "openvox-agent"
openvox_agent_service_name: "puppet"
```

### Server connection and agent identity

```yaml
openvox_agent_server: "puppet.example.org"  # Required
openvox_agent_server_port: 8140
openvox_agent_certname: "{{ ansible_fqdn }}"
openvox_agent_environment: "production"
openvox_agent_runinterval: "30m"
```

`openvox_agent_server` must be set explicitly. The value should resolve from
the agent and match a name covered by the OpenVox Server certificate.

### Repository management

```yaml
openvox_agent_manage_repository: true
openvox_agent_apt_update: true
openvox_agent_dnf_update: true
openvox_agent_zypper_update: true
openvox_agent_apt_repository_url: "https://apt.voxpupuli.org"
openvox_agent_yum_repository_url: "https://yum.voxpupuli.org"
```

The role installs the matching release package and configures the package
repository and signing key. For openSUSE Leap 16.1, the SLES 16 release RPM is
used experimentally. Set `openvox_agent_manage_repository: false` when the
repository is managed outside this role.

### Service management

```yaml
openvox_agent_manage_service: true
openvox_agent_service_enabled: true
openvox_agent_service_state: "started"
```

The OpenVox Agent systemd unit is named `puppet`. OpenVox retains the
Puppet-compatible service and executable names.

### Optional command symlink

```yaml
openvox_agent_manage_command_symlink: true
openvox_agent_command_symlink: "/usr/local/bin/puppet"
openvox_agent_command_path: "/opt/puppetlabs/bin/puppet"
```

When enabled, the role creates `/usr/local/bin/puppet` as a symlink to the
OpenVox command installed by the package.

## Example playbook

```yaml
---
- name: Install OpenVox Agent
  hosts: openvox_agents
  become: true

  roles:
    - role: halif.openvox_agent
      vars:
        openvox_agent_server: "puppet.example.org"
        openvox_agent_certname: "{{ inventory_hostname }}"
        openvox_agent_environment: "production"
```

## What the role does

1. Validates the target operating system and required connection settings.
2. Imports the official OpenVox RPM signing key on RPM-based platforms.
3. Configures the official APT, DNF or Zypper repository using the matching release package.
4. Installs `openvox-agent`.
5. Configures `/etc/puppetlabs/puppet/puppet.conf`.
6. Optionally creates the `puppet` command symlink.
7. Enables and starts the `puppet` systemd service.
8. Checks that the OpenVox CLI is executable.

## Certificate enrollment

The role installs and configures the agent, then starts its service. It does
not automatically sign certificate requests on the OpenVox Server. With manual
CA approval enabled, review and sign the agent's certificate request on the
server using the CA tooling appropriate for your OpenVox Server deployment.

A successful service start does not by itself prove that the agent has checked
in or received a catalog. Network reachability, DNS, firewall rules, server
configuration, and certificate approval must also be correct.

## Testing

Molecule scenarios cover Ubuntu 24.04, Debian 12/13, Rocky Linux 9 and AlmaLinux
9. The experimental openSUSE Leap 16.1 scenario uses the SLES 16 release RPM
and is not considered supported until it passes CI and a real-host test.

```bash
ansible-galaxy collection install -r requirements.yml
python -m pip install ansible-core molecule "molecule-plugins[docker]"
molecule test -s default          # Ubuntu 24.04
molecule test -s debian12         # Debian 12
molecule test -s debian13         # Debian 13
molecule test -s rocky9           # Rocky Linux 9
molecule test -s alma9            # AlmaLinux 9
molecule test -s opensuse_leap16  # openSUSE Leap 16.1 (experimental)
```

The main GitHub Actions workflow runs Yamllint, Ansible Lint and the Ubuntu,
Debian, Rocky and AlmaLinux Molecule scenarios. The separate
`ci-opensuse.yml` workflow runs the experimental openSUSE scenario.

A `Makefile` is included for local development:

```bash
make lint
make syntax
make test
make test-alma9
make test-opensuse
make clean
```

## License

MIT
