# Custom multiline Fish prompt: grey separator, bold light-blue full path, green `$ `.
# Install: cp scripts/fish_prompt.fish ~/.config/fish/functions/fish_prompt.fish
#
# Tested on: Ubuntu 24.04.5 LTS (Noble), aarch64, kernel 6.17.0-PRoot-Distro,
# XFCE on Termux:X11 (DISPLAY=:0.0), Fish 3.7.0, Bash 5.2.21.
function fish_prompt
    set -l grey (set_color 909090)
    set -l light_blue_bold (set_color -o 5fafff)
    set -l green (set_color green)
    set -l normal (set_color normal)
    set -g fish_prompt_pwd_dir_length 0

    echo -s $grey "------------------------" $normal
    echo -s $light_blue_bold (prompt_pwd) $normal
    echo -n -s $green "\$ " $normal
end
