# XFCE vs LXDE vs LXQt vs Openbox on Debian in VirtualBox

Dec 9, 2026 · @Max

## Recommendation

Use **Xfce 4.20 on X11** for a Debian 13 guest running the .NET SDK, VS Code and web/API work. **LXQt 2.1 on X11** is a close second if you want a Qt desktop and slightly lower RAM use. Avoid LXDE for new installs. Use bare Openbox only if you enjoy assembling your own desktop.

Why, in short:

- **.NET does not care which desktop you run.** The SDK, `dotnet` CLI, Kestrel and ASP.NET Core behave identically on all four. The desktop only affects VS Code's sign-in storage (keyring), clipboard and window resizing in VirtualBox.
- **Xfce is the path of least friction.** VS Code (Electron) detects the keyring automatically under Xfce; under LXQt, LXDE and Openbox you set it by hand once.
- **RAM differences are small at 4–8 GB.** The desktops differ by roughly 100–250 MB at idle. VS Code with the C# Dev Kit plus a running API will use far more than that (approximate, from typical use).
- **Stay on X11 in VirtualBox.** Wayland sessions for Xfce and LXQt are still experimental, and VirtualBox's clipboard support for Wayland guests has only recently been fixed.
- **LXDE and Openbox are near the end of their road.** Openbox has had no upstream release since 2015, and Debian's `lxde-common` package was flagged for autoremoval from testing in late 2026.

## At a glance

Versions are those in Debian 13 "trixie" ([Debian release announcement](https://www.debian.org/News/2025/20250809.en.html)). Ratings are relative, for this VM use case.

| Criterion | Xfce 4.20 | LXQt 2.1 | LXDE 13 | Openbox 3.6.1 (alone) |
| --- | --- | --- | --- | --- |
| Toolkit | GTK3 | Qt 6 | GTK2 (some GTK3) | none (X11 WM only) |
| Upstream activity | Active; 4.22 due Q1 2027 | Active; 2.4 released April 2026 | Minimal maintenance | No release since July 2015 |
| Software compatibility | Very good | Very good | Good, dated look for GTK3/4 apps | Good, but you add every tool |
| Stability in VirtualBox (X11) | Very good | Very good | Good | Good |
| VS Code keyring | Auto-detected | Manual setting | Manual setting | Manual setting |
| .NET SDK / web dev | Same on all | Same on all | Same on all | Same on all |
| Idle RAM (approx.) | Highest of the four | Low | Lower | Lowest |
| Features out of the box | Most complete | Complete | Basic | Bare: menu + windows |
| Wayland | Experimental | Experimental | None (X11 only) | None (X11 only) |
| Online feedback | Broadly positive; VM display glitches reported on newest releases | Positive; Wayland not daily-driver ready | "Is it dead?" threads; distros dropping it | Loved by tinkerers; keyring and setup friction |
| Verdict | **Recommended** | **Good alternative** | Avoid for new installs | Only for hobbyists |

## Software and library compatibility

All four run any X11 app, so VS Code, Firefox, Chromium, Postman, DBeaver, Docker Desktop alternatives and JetBrains tools work on each. The differences are in theming, integration and what comes preinstalled.

- **Xfce** uses GTK3, the same toolkit as most Debian desktop apps. GTK3 and GTK4 apps look native. Thunar, settings panels, a screenshot tool and a notification daemon are included.
- **LXQt** is built on Qt 6, the same base as KDE Plasma 6. Qt apps look native; GTK apps work but need a GTK theme set to match. Its file dialog and theming for Qt 5 apps need extra compatibility packages ([OSnews on LXQt 2.0](https://www.osnews.com/story/139332/lxqt-2-0-0-released-completes-move-to-qt-6/)).
- **LXDE** is mostly GTK2 with partial GTK3 ports. Modern GTK3/GTK4 apps run but look inconsistent next to its own tools. GTK upstream itself has cut GTK3 to one release a year ([Phoronix](https://phoronix.com/news/gtk3-annual-release-cadence)), so GTK2 is far behind.
- **Openbox alone** is a window manager, not a desktop. You add a panel (tint2), launcher, file manager, notification daemon, polkit agent and keyring yourself. Each missing piece shows up later as an app that silently fails, such as a sign-in or a mount prompt.

For your stack (VS Code, browser, terminal, Docker/Podman, database clients), Xfce and LXQt both give a complete, consistent desktop with no extra assembly.

## Stability and reliability in VirtualBox

On X11 with current Guest Additions, all four are stable; most VM problems come from Guest Additions and the graphics setting, not the desktop.

- **Window auto-resize and clipboard** depend on `VBoxClient`, which Guest Additions start in the X11 session. These work the same under Xfce, LXQt, LXDE and Openbox on X11. On Wayland the X11 helpers do not apply (see the Wayland section).
- **Keep Guest Additions in step with the host.** Mismatched versions are the most common cause of broken resize and display settings, for example in [Whonix forum reports](https://forums.whonix.org/t/latest-vbox-virtualbox-7-2-14-174565-win-update-broke-moniter-display-settings/23444) after host upgrades. Debian packages the ISO as `virtualbox-guest-additions-iso`, at 7.2.8 in testing in 2026 ([Debian tracker](https://tracker.debian.org/pkg/src:virtualbox-guest-additions-iso)).
- **Fatal X errors** reported by VirtualBox 7.2 Linux guests (`VBoxClient VMSVGA` errors) were usually fixed by reinstalling Guest Additions ([linux.org thread](https://www.linux.org/threads/virtualbox-7-2-linux-guests-keep-freezing.60006/post-288219)).
- **A Debian 13 guest issue:** a Debian bug report (#1119137, October 2025) described CPU stalls running a trixie guest under VirtualBox 7.2 ([report](https://lists.debian.org/debian-amd64/2025/10/msg00024.html)). It is kernel-related and affects every desktop equally. Keep the guest kernel and VirtualBox updated.
- **Xfce's compositor** (xfwm4) can cause redraw lag or tearing on the virtual GPU. Turning it off in Window Manager Tweaks → Compositor is a common fix. LXDE and Openbox have no compositor; LXQt uses Openbox by default, so none either.
- **Desktop component crashes** are rare on all four. Xfce and LXQt are actively patched; LXDE and Openbox get distro-only fixes, so bugs there tend to stay.

## .NET SDK and app compatibility

The desktop has no effect on the .NET SDK, runtime, `dotnet build/run/test`, ASP.NET Core or EF Core. What differs is VS Code's integration, mainly the keyring.

**.NET on Debian 13**

- Microsoft supports .NET 10, 9 and 8 on Debian 13 and 12 ([Microsoft Learn](https://learn.microsoft.com/dotnet/core/install/linux-debian)).
- Install from the Microsoft feed: add `packages-microsoft-prod.deb` for Debian 13, then `sudo apt-get install -y dotnet-sdk-10.0` ([Microsoft Learn](https://learn.microsoft.com/dotnet/core/install/linux-debian)).
- Users report that only .NET 10 packages appear in the Debian 13 feed, with 8 and 9 missing ([dotnet/core #10158](https://github.com/dotnet/core/issues/10158)). If you need .NET 8 or 9 side by side, use the `dotnet-install.sh` script instead.

**VS Code keyring (the one real desktop difference)**

- VS Code stores sign-in tokens (GitHub, Azure, Copilot, C# Dev Kit account) through Electron's `safeStorage`, which needs a libsecret keyring such as gnome-keyring.
- Electron recognises Xfce as a desktop with gnome-keyring, along with GNOME, Cinnamon and a few others ([Obsidian forum, citing Electron docs](https://forum.obsidian.md/t/mxlinux-with-i3-and-obsidian-secret-storage/115851)). LXQt, LXDE and Openbox are not on that list.
- On those three you see "An OS keyring couldn't be identified". Fix: install `gnome-keyring` and `libsecret-1-0`, then add `"password-store": "gnome-libsecret"` to VS Code's `argv.json`, or launch with `--password-store=gnome-libsecret` ([VSCodium #1561](https://github.com/VSCodium/vscodium/issues/1561)).
- Install VS Code from Microsoft's `.deb`/apt repo, not a sandboxed package; sandboxed builds add their own keyring problems.

**Other .NET dev points (same on all four desktops)**

- Raise the inotify watch limit (`fs.inotify.max_user_watches`) if `dotnet watch` or VS Code reports too many files.
- Web debugging opens a browser in the guest; Firefox ESR or Chromium work the same everywhere.
- If you later build Avalonia or other GUI .NET apps, they run on X11 on all four.

## General use and performance

With 4–8 GB and 2–4 cores, all four feel fast; build times and VS Code responsiveness depend on CPU, disk and VirtualBox settings, not the desktop.

**Idle RAM, as measured by others** (methods and versions differ, so compare within a row only):

| Test | Openbox | LXDE | LXQt | Xfce |
| --- | --- | --- | --- | --- |
| [LXDE blog](https://blog.lxde.org/?p=1117), Debian in VirtualBox, older versions | 58 MB | 78 MB | 95 MB | 89 MB |
| [EndeavourOS forum](https://forum.endeavouros.com/t/comparing-performance-of-lightweight-des/26310), Arch | 351 MB | — | 348 MB (with Openbox) | 545 MB |
| [ComputingForGeeks](https://computingforgeeks.com/desktop-environment-ram-usage/), Ubuntu 26.04, desktop cost over base | — | — | 318 MiB (LXQt 2.3) | — |

The gap between lightest and heaviest is a few hundred MB. VS Code with the C# extension, a `dotnet` build server and a browser tab will use roughly 1.5–3 GB (approximate), so the desktop choice barely moves the total at 4 GB and not at all at 8 GB.

**Day-to-day use**

- **Xfce:** most complete settings, panel plugins, display and keyboard tools. Least time spent configuring.
- **LXQt:** complete and tidy; slightly fewer polished settings tools than Xfce.
- **LXDE:** usable but dated; some settings tools are thin.
- **Openbox:** fastest and smallest, but menus, panel and autostart are edited by hand in XML and text files.

**VirtualBox settings that matter more than the desktop:** VMSVGA graphics, 128 MB video memory, 3D acceleration off unless you need it, host I/O cache on, and the project folder on the guest's own disk rather than a shared folder (shared folders are slow for builds and file watching).

## X11 vs Wayland

Use X11 for all four in this VM. Only Xfce and LXQt offer Wayland at all, and both call it experimental.

| Desktop | X11 | Wayland in Debian 13 version | Outlook |
| --- | --- | --- | --- |
| Xfce 4.20 | Default, mature | Experimental; needs an outside compositor such as Labwc or Wayfire ([It's FOSS](https://itsfoss.com/news/xfce-4-20-release/)) | 4.22 continues stabilising, not aiming for X11 parity ([Xfce roadmap](https://wiki.xfce.org/releng/wayland_roadmap)); own compositor xfwl4 in progress |
| LXQt 2.1 | Default, mature | Optional and experimental via `lxqt-wayland-session` ([Phoronix](https://phoronix.com/news/LXQt-2.1-Released)) | X11 to be kept indefinitely; 2.4 (2026) improved Wayland further |
| LXDE 13 | Only option | None | X11 only |
| Openbox 3.6.1 | Only option | None (X11 window manager) | No development |

**Why X11 is the better choice inside VirtualBox**

- Xfce 4.20's own notes warn its Wayland support is for advanced users and may be buggy or incomplete ([Xfce 4.20 tour](https://xfce.org/about/tour?lang=en)).
- openSUSE describes LXQt's Wayland session as experimental and likely not ready for daily use ([openSUSE News](https://news.opensuse.org/2025/01/13/LXQt-Wayland-support-is-now-here/)).
- VirtualBox shared clipboard did not work for Wayland guests on any distro until a fix; users now report it working with VirtualBox 7.2.10 by running `VBoxClient --wayland` ([Whonix forum](https://forums.whonix.org/t/shared-clipboard-fixed/23258/4)). On X11 it works without extra steps.
- VS Code, Electron apps and most dev tools are tested mainly on X11 or XWayland, so X11 avoids a whole class of input-method, scaling and screen-sharing bugs.

## User feedback online

Xfce and LXQt get mostly practical, positive feedback; LXDE and Openbox threads are dominated by maintenance worries and setup friction.

**Xfce**

- Debian users report that Xfce on X11 in both host and guest gives working resize-to-VM and shared clipboard ([debian-user, Jan 2025](https://lists.debian.org/debian-user/2025/01/msg00638.html)).
- Testers of Xubuntu 26.04 saw many display problems in VirtualBox 7.2.6 that did not happen on Ubuntu or Kubuntu, which some attributed to the move from Xorg to Wayland ([Ubuntu Discourse](https://discourse.ubuntu.com/t/xubuntu-26-04-in-virtualbox-7-2-6-has-many-display-issues/78045)). Debian 13 ships Xfce 4.20 on X11, so this mainly warns against Wayland experiments.
- Recurring complaint: Xfce's Wayland work is slow; 4.22 is expected in Q1 2027 ([Phoronix](https://phoronix.com/news/Xfce-4.22-Roadmap)).

**LXQt**

- Praised for low RAM, active development and Qt 6; Wayland is the main open area ([LinuxToday on LXQt 2.4](https://www.linuxtoday.com/blog/lxqt-2-4-desktop-environment-released-with-more-wayland-improvements/)).
- Some users find its RAM use higher than LXDE's and see little gain over it ([LinuxQuestions](https://www.linuxquestions.org/questions/showthread.php?p=5892702)).
- Whonix users switching to LXQt on Wayland lost VirtualBox clipboard until the `VBoxClient --wayland` fix ([Whonix forum](https://forums.whonix.org/t/need-some-help-with-contributing-to-virtualbox-to-fix-shared-clipboard/22673)).

**LXDE**

- Lubuntu dropped LXDE because development slowed and the GTK3 port stalled ([Launchpad answer](https://answers.launchpad.net/ubuntu/+question/695488)).
- In Debian, `lxde-common` was marked for autoremoval from testing on 30 Nov 2026 over a dependency bug ([Debian tracker](https://tracker.debian.org/lxde-common)). It is still in Debian 13 stable, but its future in Debian 14 is uncertain.

**Openbox**

- Last upstream release 3.6.1 on 1 July 2015 ([Wikipedia](https://www.wikipedia.org/wiki/ObConf)); distros carry their own patches (Debian has 28 not forwarded upstream, per the [Debian tracker](https://tracker.debian.org/pkg/openbox)).
- Common thread: Electron apps such as VS Code cannot find the keyring under plain Openbox until `--password-store=gnome` or `gnome-libsecret` is set ([VSCodium #1561](https://github.com/VSCodium/vscodium/issues/1561)).

## Suggested VM setup

1. Create the VM with 6 GB RAM (4 minimum), 4 vCPUs, VMSVGA graphics, 128 MB video memory, 3D acceleration off, and a 60 GB+ dynamic disk.
2. Install Debian 13 from the netinst ISO; in tasksel pick only "Xfce" and "standard system utilities".
3. Install build tools and headers (`build-essential`, `dkms`, `linux-headers-amd64`), then Guest Additions matching your host's VirtualBox version. Reboot and pick the Xfce (X11) session.
4. If you see redraw lag, turn off the Xfce compositor in Window Manager Tweaks.
5. Add the Microsoft feed and install `dotnet-sdk-10.0`; use `dotnet-install.sh` for .NET 8 or 9.
6. Install VS Code from Microsoft's apt repo, plus the C# Dev Kit. On LXQt or Openbox, also install `gnome-keyring` and set `"password-store": "gnome-libsecret"` in `argv.json`.
7. Keep source code on the guest disk, not a VirtualBox shared folder; sync with Git.

## Sources

- [Debian 13 "trixie" release announcement](https://www.debian.org/News/2025/20250809.en.html)
- [Install .NET on Debian — Microsoft Learn](https://learn.microsoft.com/dotnet/core/install/linux-debian)
- [dotnet/core #10158: .NET 8 and 9 packages missing on Debian 13](https://github.com/dotnet/core/issues/10158)
- [Xfce Wayland roadmap](https://wiki.xfce.org/releng/wayland_roadmap) and [Xfce 4.20 tour](https://xfce.org/about/tour?lang=en)
- [Phoronix: Xfce 4.22 roadmap](https://phoronix.com/news/Xfce-4.22-Roadmap)
- [Phoronix: LXQt 2.1 released](https://phoronix.com/news/LXQt-2.1-Released)
- [openSUSE: LXQt Wayland support](https://news.opensuse.org/2025/01/13/LXQt-Wayland-support-is-now-here/)
- [Debian tracker: openbox](https://tracker.debian.org/pkg/openbox), [lxde-common](https://tracker.debian.org/lxde-common), [Guest Additions ISO](https://tracker.debian.org/pkg/src:virtualbox-guest-additions-iso)
- [Whonix forum: Wayland shared clipboard fixed](https://forums.whonix.org/t/shared-clipboard-fixed/23258/4)
- [VSCodium #1561: OS keyring not identified](https://github.com/VSCodium/vscodium/issues/1561)
- RAM figures: [LXDE blog](https://blog.lxde.org/?p=1117), [EndeavourOS forum](https://forum.endeavouros.com/t/comparing-performance-of-lightweight-des/26310), [ComputingForGeeks](https://computingforgeeks.com/desktop-environment-ram-usage/)

---

Yes, mostly. LXQt doesn't include a compositor of its own. With the usual window manager, Openbox, nothing composites unless you add one such as picom. You can check which window manager it's using in LXQt Session Settings → Basic Settings. If it's xfwm4 or KWin, both of which LXQt supports, a compositor is running after all.

It doesn't make LXQt more stable, though. A compositor in a VM mostly affects how smooth things look, not whether things crash.

- **What the Xfce compositor can cause in VirtualBox:** slow redraws, laggy window dragging, and sometimes flicker or tearing. It doesn't cause crashes, freezes or lost work.
- **It's a single checkbox.** Turn off Xfce's compositor and it behaves like LXQt with Openbox: both are plain X11 window managers with nothing compositing.
- **No compositor has a small cost.** You lose shadows and transparency, and you can still see tearing when scrolling or playing video. VirtualBox's virtual GPU tears to some degree either way.
- **Stability in the VM comes from elsewhere:** Guest Additions that match the host version, the VMSVGA graphics setting, an up-to-date guest kernel, and staying on X11. Those apply equally to Xfce and LXQt.

So LXQt is a bit lighter and has one less thing to tune out of the box. Once Xfce's compositor is off, I'd expect the two to be equally stable in VirtualBox.

I can reword that bullet in the doc so it doesn't read as "LXQt is more stable."

---

Install them. For a dev VM where you'll copy commands, URLs and code between host and guest all day, the benefits clearly outweigh the downsides, and the downsides are manageable.

**Pros for you**

- **Auto-resize:** the Debian desktop matches the VirtualBox window or full screen, instead of staying at a fixed resolution.
- **Shared clipboard:** you can copy and paste between host and guest, such as error messages, connection strings and docs. This is probably the biggest daily win.
- **Drag and drop** of files between host and guest.
- **Shared folders**, handy for moving occasional files in and out.
- **Time sync:** the guest clock stays correct after the host sleeps or the VM is paused. A wrong clock can break HTTPS, NuGet restores, Git and auth tokens in your APIs.
- **Smoother mouse and display.** The pointer moves freely between host and guest, and the display is better integrated.

**Cons for you**

- **Kernel modules can break after updates.** Guest Additions build kernel modules for each kernel version. After a Debian kernel update they sometimes fail to rebuild, and resize or clipboard stop working until you reinstall. Keeping `linux-headers-amd64`, `build-essential` and `dkms` installed avoids most of this.
- **Version mismatch with the host.** When you upgrade VirtualBox on the host, older Guest Additions in the guest may misbehave. You then reinstall from Devices → Insert Guest Additions CD image.
- **Slow shared folders for development.** Shared folders are slow for `dotnet build`, `npm install` and file watching, and file permissions on them can be awkward. Keep your projects on the guest's own disk and use Git.
- **Less isolation.** Clipboard, drag and drop, and shared folders are channels between host and guest. That matters only if you run untrusted code in the VM. You can set the clipboard to one direction or disable it per VM.
- **Secure Boot.** If the VM uses EFI with Secure Boot, the modules must be signed or they won't load. Most VirtualBox VMs don't use Secure Boot, so this rarely matters.

**What you get without them**

The Debian kernel already includes the basic VirtualBox graphics and guest drivers, so the VM boots and runs fine. But automatic resize, shared clipboard, drag and drop, and shared folders all need the Guest Additions programs. Without them you'd set a fixed resolution and move files over the network or Git.

**My suggestion**

1. Install Guest Additions from the ISO that matches your host's VirtualBox version.
2. Enable the clipboard, bidirectional or host-to-guest only.
3. Leave drag and drop off unless you need it.
4. Use a shared folder only to move files, not for source code.
5. Take a VM snapshot before big kernel or VirtualBox upgrades, so a broken update is a one-click rollback.

---

A VirtualBox shared folder looks like a normal folder, but it behaves quite differently from a Linux disk. Builds and dev tools touch thousands of small files and depend on details that shared folders don't handle well.

**1. It's slow for small files**

`dotnet build`, `dotnet restore` and `npm install` read and write many small files in `bin/`, `obj/`, `node_modules` and NuGet folders. Every file operation on a shared folder goes from the guest through VirtualBox to the host. Builds and Git commands can be several times slower than on the guest's own disk.

**2. The guest isn't told when files change**

Linux tools learn about changes through inotify, which doesn't work on shared folders for edits made on the host. So if you edit on the host:

- `dotnet watch` and hot reload may not restart.
- VS Code's explorer and Git panel in the guest won't refresh.
- Test watchers won't notice changes.

You can force polling, for example with `DOTNET_USE_POLLING_FILE_WATCHER=1`, but polling is slower and uses more CPU.

**3. Permissions and ownership don't work like Linux**

Files show up as owned by root and the `vboxsf` group, and `chmod` changes don't stick. As a result:

- Shell scripts lose or gain executable bits.
- Git reports every file as changed unless you set `core.fileMode false`.
- Your user must be in the `vboxsf` group to access the folder at all.

**4. Symlinks are blocked by default**

Some npm packages, front-end tooling and some build setups need symlinks. They fail with errors that are hard to trace back to the shared folder.

**5. Case-sensitivity clashes (if your host is Windows or macOS)**

Linux treats `Program.cs` and `program.cs` as different files, but Windows and default macOS disks treat them as the same. Git renames that only change case, and .NET or npm paths that differ only in case, can break or overwrite each other.

**6. File locking and mixed builds**

- Git's lock files, SQLite databases and some build servers rely on file locking, which is unreliable over shared folders. That leads to errors such as "index.lock exists".
- If you build the same folder on both the host and the guest, their `bin/` and `obj/` outputs collide and give confusing build errors.

**What to do instead**

- **Keep code on the guest's disk** (for example `~/src`), and move it with Git: push to GitHub or GitLab, or to a bare repo, and pull on the other side.
- **To edit from the host**, connect from the host's VS Code to the VM with VS Code Remote-SSH. The code stays on the fast Linux disk, file watching works, and you still use your host editor.
- **Use the shared folder only as a drop box** for things like a database dump, a certificate, a screenshot or an installer: copy in, then copy out.

---

