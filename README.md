# Dotfiles

Configuration files.

## Omarchy

Link the configs into place (from a clone at `~/Work/dotfiles`):

```bash
D=~/Work/dotfiles
ln -sfn $D/omarchy/.zshrc ~/.zshrc
ln -sfn $D/omarchy/starship.toml ~/.config/starship.toml
for dir in hypr ghostty mise zed; do rm -rf ~/.config/$dir; ln -sfn $D/omarchy/$dir ~/.config/$dir; done
rm -rf ~/.config/nvim; ln -sfn $D/nvim ~/.config/nvim

# Omarchy shell: bar layout, dock, idle and enabled plugins, plus my own plugins.
mkdir -p ~/.config/omarchy/plugins
ln -sfn $D/omarchy/omarchy/shell.json ~/.config/omarchy/shell.json
for plugin in $D/omarchy/omarchy/plugins/*/; do ln -sfn "${plugin%/}" ~/.config/omarchy/plugins/; done

# Third-party plugins shell.json puts on the bar.
omarchy plugin add https://github.com/camerontucker/omarchy-lenslink.git --yes
omarchy plugin add https://github.com/twiking/omacontrol.git --yes

omarchy-restart-shell
```

Omarchy writes `shell.json` through the link, so bar and dock changes made in
Omarchy show up here as changes to commit.
