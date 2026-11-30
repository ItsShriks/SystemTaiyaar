# 🛠️ System Taiyaar 🚀 (macOS)

Sets up a fresh Mac and keeps its rc files. This is the **macOS** branch; Linux machines use the [Ubuntu](https://github.com/ItsShriks/SystemTaiyaar/tree/Ubuntu) branch.

---

## ⚡ Quick Start

This detects the OS, clones only the matching branch to `~/SystemTaiyaar`, and opens the menu:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/ItsShriks/SystemTaiyaar/macOS/bootstrap.sh)"
```

Or clone it yourself:

```bash
git clone --single-branch --branch macOS https://github.com/ItsShriks/SystemTaiyaar.git ~/SystemTaiyaar
```

---

## ⚙️ Steps

```bash
./setup.sh              # Menu
./setup.sh all          # essentials rc ssh apps docker ros
./setup.sh ssh docker   # Just these steps
```

| Step | Script | What it does |
|---|---|---|
| `essentials` | `Bootup/essentials.sh` | Homebrew (with Xcode tools), git, node, git name and email (saved in `~/.gitconfig.local`) |
| `ssh` | `Bootup/ssh-keygen.sh` | Ed25519 key, shown and copied to the clipboard for you to add to GitHub or GitLab |
| `ros` | `Bootup/ROS.sh` | Pixi and the RoboStack environments in `~/robostack` |
| `clean` | `Bootup/clean.sh` | Homebrew and Conda cleanup, then `npx mac-cleaner-cli` |
| `apps` | `Bootup/install.sh` | Checkbox menu of the [Brewfile](Brewfile) apps, then installs what stays ticked |
| `docker` | `Bootup/docker.sh` | Docker Desktop and XQuartz, optional image build |
| `rc` | `Bootup/rc.sh` | Copies `rc files/` (zsh, git config, global gitignore) into `$HOME`; re-run it after changing them in the repo. Anything it replaces goes to `~/.system-taiyaar-backup`. Your git name and email stay out of the repo in `~/.gitconfig.local` |
| `update` | `Bootup/update.sh` | Updates Homebrew and Conda packages |
| `maintain` | `Bootup/maintain.sh` | `update` (with `brew upgrade --greedy`), moves `~/Downloads` to iCloud Drive without overwriting, then `clean` |

Every step can be re-run safely. `clean`, `update` and `maintain` are not part of `all`.

---

## 📦 Pixi and RoboStack

See the [RoboStack Getting Started Guide](https://robostack.github.io/GettingStarted.html). `./setup.sh ros` asks which environments to install from [pixi.toml](robostack/pixi.toml), then you activate them from any folder with the functions in [.zsh_aliases](rc%20files/.zsh_aliases). Inside a ROS workspace that has its own `pixi.toml` they use that workspace instead, and `exit` leaves the ROS shell:

```bash
rosex2 # ROS2 Humble
rosex  # ROS Noetic
```

## 🐍 Conda Setup (Alternative)

```bash
conda env create -f conda_env/ros.yml
conda env create -f conda_env/ros2.yml
```

---

## 🙋‍♂️ About the Author

[Shrikar Nakhye](https://www.linkedin.com/in/shrikar-n-053262188/)

🎓 M.Sc. Autonomous Systems | Robotics & Automation Enthusiast

📍 Bonn, Germany

📧 [nakhyeshrikar@icloud.com](mailto:nakhyeshrikar@icloud.com)

---

## 🤝 Contributing

Contributions, suggestions, or new install ideas are welcome!
Feel free to fork the repo and open a pull request.
