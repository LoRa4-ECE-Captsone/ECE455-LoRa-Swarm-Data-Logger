Raspberry Pi Receiving Node - Developed and configured by Bryan Topercer.


The Raspberry Pi operates as a standalone LoRa receiving station. It receives sensor measurements through a USB-connected RAK11300 module, processes incoming packets using receiver.py, and uploads measurements to Supabase.

1. Required Hardware

Raspberry Pi 4, RAK11300 LoRa receiver assembly, LoRa antenna, USB data transfer cable, MicroSD card, Raspberry Pi power supply, Wi-Fi connection

2. Raspberry Pi Setup

Install Raspberry Pi OS using Raspberry Pi Imager. (Tutorials online for this)

Connect remotely using:

ssh pi@raspberrypi.local

Verify internet connectivity: ping -c 4 google.com

Obtain the wireless MAC address if network registration is required:

cat /sys/class/net/wlan0/address - you will need to register this with UW-Madison to connect to UW-Net

3. LoRa Receiver Configuration

Attach the antenna and connect the RAK11300 receiver to the Raspberry Pi using a USB data cable.

Verify USB connectivity: lsusb (RAK11300 should show up)

4. Software Installation

Install the required system packages (enter these in terminal)

sudo apt update

sudo apt install git python3 python3-pip python3-venv

Next, clone the project repository:

git clone https://github.com/LoRa4-ECE-Captsone/ECE455-LoRa-Swarm-Data-Logger.git

Then, navigate to the UI directory on GitHub:

cd ECE455-LoRa-Swarm-Data-Logger/ui

Create and activate a Python virtual environment:

python3 -m venv .venv

source .venv/bin/activate

Install the receiver dependencies:

pip install meshtastic supabase python-dotenv

5. Supabase Configuration

Create an environment configuration file:

nano .env

Enter the Supabase project credentials (find these in your Supabase database):

SUPABASE_URL="YOUR_PROJECT_URL"

SUPABASE_SECRET_KEY="YOUR_SECRET_KEY"

Save the file and restrict access:

chmod 600 .env

6. Manual Receiver Testing

Execute the receiver script:

python receiver.py

Transmit a sensor packet with fake data and verify that the receiver successfully processes the measurements and uploads them to Supabase.

The receiver source code is located in the ui directory of this repository.

7. Automatic Startup Configuration - Create a Linux systemd service to automatically execute receiver.py whenever the Raspberry Pi boots.

sudo nano /etc/systemd/system/lakeswarm.service

Enter the following example service configuration:

[Unit]
Description=Lake Swarm Monitor LoRa Receiver
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/ECE455-LoRa-Swarm-Data-Logger/ui
ExecStart=/home/pi/ECE455-LoRa-Swarm-Data-Logger/ui/.venv/bin/python receiver.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target

Save the file using Ctrl+O, press Enter, and exit using Ctrl+X.

Enter in terminal:

sudo systemctl daemon-reload

sudo systemctl enable --now lakeswarm.service

Verify operation:

sudo systemctl status lakeswarm.service - The service should display active (running).

Monitor incoming packets and database uploads:

sudo journalctl -u lakeswarm.service -f

8. Remote Data Access

Sensor measurements uploaded to Supabase can be accessed through the deployed Streamlit dashboard:

https://ece455-lora-swarm-data-logger.streamlit.app/
