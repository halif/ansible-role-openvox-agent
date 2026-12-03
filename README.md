# Ansible Role: OpenVox Agent

[![CI](https://github.com/halif/ansible-role-openvox-agent/actions/workflows/ci.yml/badge.svg)](https://github.com/halif/ansible-role-openvox-agent/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/halif/ansible-role-openvox-agent)](LICENSE)
![Ansible](https://img.shields.io/badge/Ansible-%E2%89%A5%202.14-EE0000?logo=ansible&logoColor=white)
![OpenVox](https://img.shields.io/badge/OpenVox-9.x-6A4C93)
![Platforms](https://img.shields.io/badge/platforms-Ubuntu%20%7C%20Debian%20%7C%20Rocky-E95420)

An Ansible role for installing and configuring OpenVox Agent on Ubuntu, Debian and Rocky Linux 9.
The role follows the structure and conventions of
[`halif/ansible-role-openvox`](https://github.com/halif/ansible-role-openvox).

## Requirements and supported platforms

- Ansible Core >= 2.14.
- Root privileges on the managed host (`become: true`).
- Internet access to the official Vox Pupuli APT or YUM repository, unless repository
  management is disabled and the repository is configured separately.
- The OpenVox Server must already be installed and reachable by managed agents.

### Supported platforms

| Distribution | Version | Codename | Agent package available |
|---|---:|---|---|
| Ubuntu | 22.04 | Jammy | Yes |
| Ubuntu | 24.04 | Noble | Yes |
| Ubuntu | 26.04 | Resolute | Yes |
| Debian | 12 | Bookworm | Yes |
| Debian | 13 | Trixie | Yes |
| Rocky Linux | 9 | EL 9 | Yes |

Debian 12 is supported for `openvox-agent`. OpenVox Server 9 packages are not
published for Debian 12, but this role installs the agent only.

### Molecule and CI coverage

| Operating system | Molecule scenario | CI |
|---|---|---|
| Ubuntu 24.04 | `default` | Passed |
| Debian 12 | `debian12` | Passed |
| Debian 13 | `debian13` | Passed |
| Rocky Linux 9 | `rocky9` | Added; pending first run |

Ubuntu 22.04/26.04 are included in the supported package matrix but do not yet
have dedicated Molecule scenarios. Rocky Linux 9 is the first Red Hat-family
target. AlmaLinux and RHEL will be added after the Rocky Linux 9 CI run.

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

`openvox_agent_server` must be set explicitly. OpenVox 9 agents should not rely
on an implicit server hostname. The value should resolve from the agent and
match a name covered by the OpenVox Server certificate.

### Repository management

```yaml
openvox_agent_manage_repository: true
openvox_agent_apt_update: true
openvox_agent_dnf_update: true
openvox_agent_apt_repository_url: "https://apt.voxpupuli.org"
openvox_agent_yum_repository_url: "https://yum.voxpupuli.org"
```

The role installs the matching release package, for example
`openvox9-release-ubuntu24.04.deb`, `openvox9-release-debian12.deb`,
`openvox9-release-debian13.deb` or `openvox9-release-el-9.noarch.rpm`. The
release package configures the official APT/YUM source and signing key. Set
`openvox_agent_manage_repository: false` when the repository is managed outside
this role.

### Service management

```yaml
openvox_agent_manage_service: true
openvox_agent_service_enabled: true
openvox_agent_service_state: "started"
```

The OpenVox Agent systemd unit is named `puppet`. This is intentional: OpenVox
retains the Puppet-compatible service and executable names.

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

1. Validates the target Ubuntu, Debian or Rocky Linux release and required connection settings.
2. Installs the package-manager repository prerequisites.
3. Configures the official OpenVox APT or DNF repository using the matching release
   package.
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

Molecule scenarios cover Ubuntu 24.04, Debian 12, Debian 13 and Rocky Linux 9. They
test package installation, generated configuration, service state, command
availability and idempotence. The Rocky Linux 9 test image is based on the
maintained `rockylinux/rockylinux:9` image, which already includes systemd; the
Dockerfile installs only the additional Ansible test dependencies. The scenario
mounts cgroups and uses the host cgroup namespace for systemd in Docker.

```bash
ansible-galaxy collection install -r requirements.yml
python -m pip install ansible-core molecule "molecule-plugins[docker]"
molecule test -s default    # Ubuntu 24.04
molecule test -s debian12   # Debian 12
molecule test -s debian13   # Debian 13
molecule test -s rocky9     # Rocky Linux 9
```

The GitHub Actions workflow runs Yamllint, Ansible Lint and the four Molecule
scenarios. Ubuntu 24.04 and Debian 12/13 have passed CI. Rocky Linux 9 remains
pending until its image build and Molecule scenario complete successfully in
GitHub Actions.

A `Makefile` is included for local development:

```bash
make lint
make syntax
make test              # Ubuntu 24.04 + Debian 12/13 + Rocky Linux 9
make test-debian12
make test-debian13
make test-rocky9
make clean
```

## License

MIT
