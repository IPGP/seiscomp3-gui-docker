#!/bin/bash

docker compose start
ssh -Y -p 2223 sysop@localhost


# scolv --config-file $HOME/.seiscomp3/scolv_psk_revosima_cuvier.cfg

