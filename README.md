# noctalia-dblab

Noctalia plugin (`dunderrrrrr/noctalia-dblab`) that shows a green **dblab** indicator in
the bar while the dblab SSH tunnel is running, e.g.:

```sh
ssh -N -S none -L2345:localhost:7002 user@host.com
```

## How it works

The bar widget runs `pgrep -af -- <match_pattern>` every few seconds (default
5s). If a process matches, it shows a green database glyph and the label; hover
for the matched command line. When nothing matches, the widget is hidden (or
shown dimmed if **Hide when inactive** is off). Click to re-check immediately.

## Install

```sh
mkdir -p "$XDG_DATA_HOME/noctalia/plugins"
git clone https://github.com/dunderrrrrr/noctalia-dblab \
  "$XDG_DATA_HOME/noctalia/plugins/noctalia-dblab"
```

### NixOS / home-manager

```nix
{ pkgs, ... }:
let
  noctalia-dblab = pkgs.fetchFromGitHub {
    owner = "dunderrrrrr";
    repo = "noctalia-dblab";
    rev = "main";
    hash = pkgs.lib.fakeHash; # replace with the real hash on first build
  };
in
{
  xdg.dataFile."noctalia/plugins/noctalia-dblab".source = noctalia-dblab;
}
```

Then add the widget to a bar section:

```nix
bar.main.end = [
  # ...
  "dunderrrrrr/noctalia-dblab:bar"
];
```

## Settings

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `match_pattern` | `string` | `^\S*ssh .*sub\.domain\.se` | `pgrep -f` regex for the tunnel process (any ssh to the host). |
| `label` | `string` | `dblab` | Text next to the icon. |
| `hide_when_inactive` | `bool` | `true` | Hide the widget while the tunnel is down. |
| `poll_seconds` | `int` | `5` | Check interval in seconds (1-60). |

Requires `pgrep` (procps) on `PATH`.
