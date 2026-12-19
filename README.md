# seiscomp3-gui-docker
SeisComP3 GUI utilities in a docker container

SeisComP3 is no more supported nor maintained.

**You should consider upgrading your setup to a SeisComP later version (currently version 7). See more on https://www.seiscomp.de/ and https://www.seiscomp.de/doc/base/tutorials/upgrading.html#tutorials-upgrade-v4.**

## Mac install

### XQuartz install

Install the latest version of XQuartz from : https://www.xquartz.org/

### Homebrew install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Docker install

```bash
brew install docker --cask
brew install docker-buildx
```

Start Docker Desktop (Applications folder) : it will start the docker daemon.

## Building and running Docker container

### Configuration overview
The file `compose.yaml` contains instructions to mount host
directories on the container.
Typically, when using SeiSComP GUI, you would need :
 * a directory containing `.cfg` personal configuration files for each application
 * a directory containing map tiles
 * directories containing travel time files for locators

By default, configuration files are expected on `$HOME/seiscomp3-gui/cfg` on the host computer. They are mounted on `$HOME/.seiscomp3` in the container. Your GUI license file (mandatory to run SeisComP3 GUI applications) should be placed under `$HOME/seiscomp3-gui/cfg/key` directory.

By default, map tiles directory is expected on `$HOME/seiscomp3-gui/maps` on the host computer. It is mounted on `/opt/seiscomp3/share/maps` in the container.

By default, NonLinLoc configuration and time travel files are expected on `$HOME/seiscomp3-gui/nll` on the host computer. It is mounted on `/opt/seiscomp3/share/nll` in the container.

By default, Hypo71PC configuration files and velocity models are expected to be found on `$HOME/seiscomp3-gui/hypo71` on the host computer. It is mounted on `/opt/seiscomp3/share/hypo71` in the container.

You can update the host path for each volume or comment the unused ones in the `compose.yaml` file, section `volumes`.

### Update configuration in practice
`compose.yaml` uses 4 environnement variables: `CFG_PATH`, `MAPS_PATH`, `NLL_PATH`, and `HYP071_PATH`, which describe the volume mount points on the host computer. 

These environment variables are defined in the _`.env`_ file (be carful, it is an hidden file). You can edit this file to change the host paths for each volume or comment the unused ones.

Alternatively, you can hardcode the host paths directly in the `compose.yaml` file, section `volumes`, instead of using environment variables.

### Build image and create container

#### Create image and container

```bash
docker compose create
```

#### Run the container

```bash
docker compose start
```

#### Stop the container

```bash
docker compose stop
```

## Running SeisComP GUI app

### Connect to container with SSH

```bash
ssh -Y -p 2223 sysop@localhost
```
### Start scolv (same applies for any other SeisComP GUI)

Place your SeisComP3 licence files in $HOME/seiscomp3-gui/cfg/key directory before lauching a GUI app.

Without option and with the default container configutation, scolv will use `$HOME/seiscomp3-gui/cfg/scolv.cfg` file from the host.
```bash
scolv
```

Scolv can be launched to point to a specific configuration file from `$HOME/seiscomp3-gui/cfg/` directory on the host.
```bash
scolv --config-file $HOME/.seiscomp3/my_scolv_config_file.cfg
```
### List of SeisComP GUI
* scolv : locator interface
* scrttv : waveform display interface
* scmv : station map interface
* scesv : event interface
* scqcv : station quality check interface

## Credits

This project was inspired by [Fred Massin](https://github.com/FMassin). Many thanks!!
