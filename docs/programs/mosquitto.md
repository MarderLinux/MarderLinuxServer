# mosquitto

Messages between devices of a smart home (MQTT).

```sh
sudo emperor install mosquitto
```

mosquitto passes messages between the devices of a smart home. At first only this computer can connect:

```sh
sudo systemctl enable --now mosquitto
mosquitto_sub -t 'home/#' -v
mosquitto_pub -t home/kitchen -m 21.5      # in a second terminal
```

For devices in your network, create a user and add two lines to `/etc/mosquitto/mosquitto.conf`:

```sh
sudo mosquitto_passwd -c /etc/mosquitto/passwords home
sudo chown root:mosquitto /etc/mosquitto/passwords
sudo chmod 640 /etc/mosquitto/passwords
```

```
listener 1883
password_file /etc/mosquitto/passwords
```

```sh
echo 'add element inet filter open_tcp { 1883 }' | sudo tee /etc/nftables.d/mosquitto.nft
sudo systemctl reload nftables
sudo systemctl restart mosquitto
```
