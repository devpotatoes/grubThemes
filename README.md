# GRUB Themes

A collection of custom GRUB themes designed to bring a clean and modern look to your bootloader.

The repository includes simple installation and uninstallation scripts, making it easy to install, manage, and remove themes.

## Features

- **Clean Themes**: A variety of themes to personalize your GRUB boot screen.
- **Easy Installation**: Install any theme with a single command.
- **Clean Uninstallation**: Easily uninstall a theme when you no longer need it.

## Usage

Clone the repository to your local machine.

### Install a theme

Use the `install.sh` script.

The script requires two arguments:

- `themeName`: The script requires two arguments.
- `bootTimeout`: The boot menu timeout in seconds.

```bash
sudo ./install.sh <themeName> <bootTimeout>
```

### Uninstalling a theme

Use the `uninstall.sh` script.

```bash
sudo ./uninstalling.sh <themeName>
```