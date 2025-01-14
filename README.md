# Reproducing CVE-2022-0492

Advanced Ethical Hacking Project

## Introduction

CVE-2022-0492, also known as "Carpediem" is a vulnerability of the linux kernel that was [reported](https://www.openwall.com/lists/oss-security/2022/02/04/1) by Huawei researchers Yiqi Sun and Kevin Wang in 2022, building on a proof of concept attack identified by [Felix Wihelm in 2019](https://twitter.com/_fel1x/status/1151487051986087936), targeting process containers.

The attack exploits a vulnerability of the Control Groups v1 feature of the linux kernel, and allows a user with certain root privileges in a container to run arbitrary commands on the host machine, effectively breaking out of the container.

## Quick Overview of Containerization

Control groups are the workhorse of container solutions such as Docker, Kubernetes, Apptainer (formerly Singularity), as well as LXC, and essentially allow a host kernel to separate processes into loosely isolated groups, allowing for more efficient resource utilization and more granular privilege separation. 

In contrast with virtualization, whereby a different kernel is run by a guest on top of (para-)virtualized hardware, containers use the host kernel for system calls, requiring reduced resource overhead. Being part of the host OS process tree, containers provide a light-weight solution for isolating programs and their dependencies, as well as controlling resource utilization. At the same time, reduced isolation (vis-à-vis virtualized systems) implies that a compromised container may access directly the host kernel, with potential security implications for the host system, as well as other containers running on it. The attack hereby reproduced exploits a vulnerability of the linux kernel [prior to version 4.15](https://packetstorm.news/files/id/166444), as well as a vulnerability of control groups v1 (now superseded by control groups v2 on most distributions, for instance [Debian GNU/Linux](https://www.debian.org/releases/bullseye/amd64/release-notes/ch-whats-new.en.html#cgroupv2) and [RedHat](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/9.5_release_notes/index#deprecated-functionalities-shells-and-command-line-tools)).

The linux kernel provides process containerization through the ```cgroups``` feature. The vulnerability hearby reproduced concerns [cgroups_v1](https://docs.kernel.org/admin-guide/cgroup-v1/cgroups.html). While nowadays most distributions are shipped with ```cgroups_v2```, version 1 is still available on hybrid systems supporting backward compatibility, as was for instance the default on Debian GNU/Linux up to Bullseye (currently oldstable).

A user with root privileges on the host can thus access all container processes, as well as reading and writing files directly to any container running on the host without the need to "entering" it. Similarly, if a root user on a container has the right capabilities (and has ```uid=0```), then it is effectively a root process on the host.

## Vulnerability

The vulernability, as reported by Felix Wihelm, concerns the linux kernel prior to version ..., 


## Exploit

## Additional vulnerabilities

## References

### CVE
1. https://twitter.com/_fel1x/status/1151487051986087936
2. https://www.openwall.com/lists/oss-security/2022/02/04/1

### Cgroups documentation
3. https://docs.kernel.org/admin-guide/cgroup-v1/cgroups.html

### Reverse shells

---

## Installation

## Running attack

## Mitigations
